import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';

class TaskLetterTracer extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskLetterTracer({
    super.key,
    this.activityId = 'letter-tracer',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskLetterTracer> createState() => _TaskLetterTracerState();
}

class _LetterTraceChallenge {
  final String letter;
  final String phoneme;
  final String hint;
  final List<Offset> waypoints; // Normalized coordinates (0.0 - 1.0)

  const _LetterTraceChallenge({
    required this.letter,
    required this.phoneme,
    required this.hint,
    required this.waypoints,
  });
}

class _TaskLetterTracerState extends State<TaskLetterTracer> {
  int _currentIndex = 0;
  final List<Offset> _touchPoints = [];
  int _hitWaypointIndex = 0;
  bool _isSuccessAnim = false;
  Timer? _advanceTimer;

  late final String _sessionId;
  late final DateTime _startedAt;
  int _correctCount = 0;
  int _firstTryCorrectCount = 0;
  int _wrongCount = 0;
  int _wrongAttemptsThisLetter = 0;
  late List<int?> _attemptsPerItem;

  // 3 Letter Tracing Challenges: A, L, T
  final List<_LetterTraceChallenge> _challenges = const [
    _LetterTraceChallenge(
      letter: 'L',
      phoneme: 'Sound: /l/ as in Lion',
      hint: 'Trace down from top to bottom, then turn right! 🦁',
      waypoints: [
        Offset(0.35, 0.20),
        Offset(0.35, 0.50),
        Offset(0.35, 0.80),
        Offset(0.65, 0.80),
      ],
    ),
    _LetterTraceChallenge(
      letter: 'T',
      phoneme: 'Sound: /t/ as in Tiger',
      hint: 'Trace across the top, then straight down the middle! 🐯',
      waypoints: [
        Offset(0.20, 0.22),
        Offset(0.50, 0.22),
        Offset(0.80, 0.22),
        Offset(0.50, 0.50),
        Offset(0.50, 0.80),
      ],
    ),
    _LetterTraceChallenge(
      letter: 'A',
      phoneme: 'Sound: /a/ as in Apple',
      hint: 'Trace up the mountain, down the hill, and across! 🍎',
      waypoints: [
        Offset(0.25, 0.80),
        Offset(0.50, 0.20),
        Offset(0.75, 0.80),
        Offset(0.35, 0.55),
        Offset(0.65, 0.55),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    _attemptsPerItem = List<int?>.filled(_challenges.length, null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _emitPartialMetrics());
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    super.dispose();
  }

  ActivityResult _buildResult(ActivityCompletionStatus status) {
    final now = DateTime.now().toUtc();
    final totalAttempts = _correctCount + _wrongCount;
    final efficiency = totalAttempts > 0
        ? double.parse(((_correctCount / totalAttempts) * 100).toStringAsFixed(1))
        : 0.0;

    return ActivityResult(
      id: _sessionId,
      activityId: widget.activityId,
      domain: 'writing',
      difficultyLevel: 1,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _challenges.length,
      correctCount: _correctCount,
      firstTryCorrectCount: _firstTryCorrectCount,
      wrongCount: _wrongCount,
      attemptsPerItem: List<int?>.from(_attemptsPerItem),
      domainData: {
        'lettersTraced': _correctCount,
        'traceRetries': _wrongCount,
        'totalAttempts': totalAttempts,
        'attemptEfficiency': efficiency,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _handleTouch(Offset localPos, Size canvasSize) {
    if (_isSuccessAnim) return;

    final challenge = _challenges[_currentIndex];
    final normPos = Offset(localPos.dx / canvasSize.width, localPos.dy / canvasSize.height);

    setState(() {
      _touchPoints.add(localPos);
    });

    // Check distance to next waypoint
    if (_hitWaypointIndex < challenge.waypoints.length) {
      final target = challenge.waypoints[_hitWaypointIndex];
      final dist = (normPos - target).distance;
      if (dist < 0.14) {
        setState(() {
          _hitWaypointIndex++;
        });

        // Check if all waypoints hit
        if (_hitWaypointIndex >= challenge.waypoints.length) {
          _onCompleteLetter();
        }
      }
    }
  }

  void _onCompleteLetter() {
    _correctCount++;
    if (_wrongAttemptsThisLetter == 0) {
      _firstTryCorrectCount++;
    }
    _attemptsPerItem[_currentIndex] = 1 + _wrongAttemptsThisLetter;
    _wrongAttemptsThisLetter = 0;
    _emitPartialMetrics();

    setState(() {
      _isSuccessAnim = true;
    });

    _advanceTimer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (_currentIndex + 1 < _challenges.length) {
        setState(() {
          _currentIndex++;
          _touchPoints.clear();
          _hitWaypointIndex = 0;
          _isSuccessAnim = false;
        });
        _emitPartialMetrics();
      } else {
        final result = _buildResult(ActivityCompletionStatus.completed);
        widget.onComplete(result);
      }
    });
  }

  void _handleTouchEnd() {
    if (_isSuccessAnim) return;
    final challenge = _challenges[_currentIndex];

    // If child lifted finger before connecting all waypoints, count a retry
    if (_hitWaypointIndex < challenge.waypoints.length) {
      if (_touchPoints.length > 5) {
        _wrongCount++;
        _wrongAttemptsThisLetter++;
        _attemptsPerItem[_currentIndex] = _wrongAttemptsThisLetter;
        _emitPartialMetrics();
      }
      setState(() {
        _touchPoints.clear();
        _hitWaypointIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final challenge = _challenges[_currentIndex];
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        // Header
        TmCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text('🔤', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Letter Tracer',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Letter ${_currentIndex + 1} of ${_challenges.length}',
                style: TextStyle(fontWeight: FontWeight.w700, color: primary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Hint card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _isSuccessAnim ? AppColors.mint.withValues(alpha: 0.15) : AppColors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isSuccessAnim ? AppColors.mint : MiloThemePalette.of(context).line,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Text(_isSuccessAnim ? '⭐' : '✍️', style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _isSuccessAnim ? 'Sparkle Trail Complete! ✨' : challenge.hint,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: _isSuccessAnim ? AppColors.mint : AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Trace Canvas
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  return GestureDetector(
                    onPanStart: (details) => _handleTouch(details.localPosition, size),
                    onPanUpdate: (details) => _handleTouch(details.localPosition, size),
                    onPanEnd: (_) => _handleTouchEnd(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: _isSuccessAnim ? AppColors.mint : MiloThemePalette.of(context).line,
                          width: 3.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x122A2350),
                            offset: Offset(0, 6),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: CustomPaint(
                          painter: _TracerPainter(
                            letter: challenge.letter,
                            waypoints: challenge.waypoints,
                            hitCount: _hitWaypointIndex,
                            trailPoints: List.from(_touchPoints),
                            strokeColor: primary,
                            isSuccess: _isSuccessAnim,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '👆 Touch & drag through the numbered sparkle dots to trace!',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
        ),
      ],
    );
  }
}

class _TracerPainter extends CustomPainter {
  final String letter;
  final List<Offset> waypoints;
  final int hitCount;
  final List<Offset> trailPoints;
  final Color strokeColor;
  final bool isSuccess;

  const _TracerPainter({
    required this.letter,
    required this.waypoints,
    required this.hitCount,
    required this.trailPoints,
    required this.strokeColor,
    required this.isSuccess,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;

    // 1. Ghost letter template in background
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: size.width * 0.72,
          fontWeight: FontWeight.w900,
          color: AppColors.paper,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );

    // 2. Sparkle player trail
    if (trailPoints.length > 1) {
      final trailPaint = Paint()
        ..color = isSuccess ? AppColors.mint : strokeColor
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path()..moveTo(trailPoints.first.dx, trailPoints.first.dy);
      for (int i = 1; i < trailPoints.length; i++) {
        path.lineTo(trailPoints[i].dx, trailPoints[i].dy);
      }
      canvas.drawPath(path, trailPaint);
    }

    // 3. Numbered Guide Waypoints
    for (int i = 0; i < waypoints.length; i++) {
      final norm = waypoints[i];
      final pos = Offset(norm.dx * size.width, norm.dy * size.height);
      final isHit = i < hitCount;

      p.style = PaintingStyle.fill;
      p.color = isHit
          ? AppColors.mint
          : (i == hitCount ? strokeColor : AppColors.line);
      canvas.drawCircle(pos, 16, p);

      p.style = PaintingStyle.stroke;
      p.color = Colors.white;
      p.strokeWidth = 3;
      canvas.drawCircle(pos, 16, p);

      final numPainter = TextPainter(
        text: TextSpan(
          text: isHit ? '✓' : '${i + 1}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      numPainter.paint(
        canvas,
        Offset(pos.dx - numPainter.width / 2, pos.dy - numPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_TracerPainter old) => true;
}
