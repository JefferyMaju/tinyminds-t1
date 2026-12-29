import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';

class TaskSequenceStar extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskSequenceStar({
    super.key,
    this.activityId = 'sequence-star',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskSequenceStar> createState() => _TaskSequenceStarState();
}

class _StarPad {
  final int id;
  final String name;
  final String icon;
  final Color color;

  const _StarPad({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

class _TaskSequenceStarState extends State<TaskSequenceStar> {
  static const List<_StarPad> _pads = [
    _StarPad(id: 0, name: 'Ruby', icon: '⭐', color: AppColors.coral),
    _StarPad(id: 1, name: 'Sapphire', icon: '🌟', color: AppColors.sky),
    _StarPad(id: 2, name: 'Sun', icon: '✨', color: AppColors.sun),
    _StarPad(id: 3, name: 'Emerald', icon: '💫', color: AppColors.mint),
  ];

  // 3 sequence challenges: 2 items, 3 items, 4 items
  final List<List<int>> _sequences = const [
    [0, 2],       // Ruby -> Sun
    [1, 3, 0],    // Sapphire -> Emerald -> Ruby
    [2, 1, 3, 0], // Sun -> Sapphire -> Emerald -> Ruby
  ];

  int _currentRound = 0;
  int _playerStep = 0;
  int? _activeGlowPad;
  bool _isPlayingSequence = false;
  bool _isSuccessAnim = false;
  String _hintText = 'Watch the sequence light up! 👀';

  late final String _sessionId;
  late final DateTime _startedAt;
  int _correctCount = 0;
  int _firstTryCorrectCount = 0;
  int _wrongCount = 0;
  int _wrongAttemptsThisRound = 0;
  late List<int?> _attemptsPerItem;

  Timer? _sequenceTimer;
  Timer? _advanceTimer;

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    _attemptsPerItem = List<int?>.filled(_sequences.length, null);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _emitPartialMetrics();
      _playCurrentSequence();
    });
  }

  @override
  void dispose() {
    _sequenceTimer?.cancel();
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
      domain: 'memory',
      difficultyLevel: 2,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _sequences.length,
      correctCount: _correctCount,
      firstTryCorrectCount: _firstTryCorrectCount,
      wrongCount: _wrongCount,
      attemptsPerItem: List<int?>.from(_attemptsPerItem),
      domainData: {
        'totalFlips': totalAttempts,
        'totalPairAttempts': totalAttempts,
        'sequencesCompleted': _correctCount,
        'wrongSequences': _wrongCount,
        'totalAttempts': totalAttempts,
        'attemptEfficiency': efficiency,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _playCurrentSequence() {
    _sequenceTimer?.cancel();
    setState(() {
      _isPlayingSequence = true;
      _playerStep = 0;
      _activeGlowPad = null;
      _hintText = 'Watch the star sequence light up! 👀';
    });

    final currentSeq = _sequences[_currentRound];
    int stepIndex = 0;

    void flashNext() {
      if (!mounted) return;
      if (stepIndex < currentSeq.length) {
        final padId = currentSeq[stepIndex];
        setState(() {
          _activeGlowPad = padId;
        });

        _sequenceTimer = Timer(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          setState(() {
            _activeGlowPad = null;
          });
          stepIndex++;
          _sequenceTimer = Timer(const Duration(milliseconds: 250), flashNext);
        });
      } else {
        setState(() {
          _isPlayingSequence = false;
          _hintText = 'Now tap the stars in the exact order! ✨';
        });
      }
    }

    _sequenceTimer = Timer(const Duration(milliseconds: 500), flashNext);
  }

  void _onPadTapped(int padId) {
    if (_isPlayingSequence || _isSuccessAnim) return;

    final currentSeq = _sequences[_currentRound];
    final expectedPad = currentSeq[_playerStep];

    // Quick visual feedback
    setState(() {
      _activeGlowPad = padId;
    });
    Timer(const Duration(milliseconds: 200), () {
      if (mounted && !_isPlayingSequence) {
        setState(() {
          _activeGlowPad = null;
        });
      }
    });

    if (padId == expectedPad) {
      // Correct step
      _playerStep++;
      if (_playerStep >= currentSeq.length) {
        // Round completed successfully!
        _correctCount++;
        if (_wrongAttemptsThisRound == 0) {
          _firstTryCorrectCount++;
        }
        _attemptsPerItem[_currentRound] = 1 + _wrongAttemptsThisRound;
        _wrongAttemptsThisRound = 0;
        _emitPartialMetrics();

        setState(() {
          _isSuccessAnim = true;
          _hintText = 'Brilliant memory! 🌟';
        });

        _advanceTimer = Timer(const Duration(milliseconds: 1000), () {
          if (!mounted) return;
          if (_currentRound + 1 < _sequences.length) {
            setState(() {
              _currentRound++;
              _isSuccessAnim = false;
            });
            _emitPartialMetrics();
            _playCurrentSequence();
          } else {
            final result = _buildResult(ActivityCompletionStatus.completed);
            widget.onComplete(result);
          }
        });
      } else {
        setState(() {
          _hintText = 'Great! Tap step ${_playerStep + 1} of ${currentSeq.length} ⭐';
        });
      }
    } else {
      // Mistake!
      _wrongCount++;
      _wrongAttemptsThisRound++;
      _attemptsPerItem[_currentRound] = _wrongAttemptsThisRound;
      _emitPartialMetrics();

      setState(() {
        _hintText = 'Oops! Watch again and try! 🔁';
      });

      _advanceTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        _playCurrentSequence();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  Text('🌟', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Sequence Star',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Pattern ${_currentRound + 1} of ${_sequences.length}',
                style: TextStyle(fontWeight: FontWeight.w700, color: primary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Hint Bubble
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _isSuccessAnim ? AppColors.mint.withValues(alpha: 0.15) : AppColors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isSuccessAnim ? AppColors.mint : MiloThemePalette.of(context).line,
              width: 2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_isSuccessAnim ? '🎉' : '💡', style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _hintText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _isSuccessAnim ? AppColors.mint : AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2x2 Glowing Star Constellation Grid
        Expanded(
          child: Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                physics: const NeverScrollableScrollPhysics(),
                children: _pads.map((pad) {
                  final isGlowing = _activeGlowPad == pad.id;
                  return GestureDetector(
                    onTap: () => _onPadTapped(pad.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      decoration: BoxDecoration(
                        color: isGlowing ? pad.color : pad.color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: pad.color,
                          width: isGlowing ? 4 : 2,
                        ),
                        boxShadow: isGlowing
                            ? [
                                BoxShadow(
                                  color: pad.color.withValues(alpha: 0.6),
                                  blurRadius: 20,
                                  spreadRadius: 4,
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            pad.icon,
                            style: TextStyle(fontSize: isGlowing ? 46 : 38),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pad.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: isGlowing ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
