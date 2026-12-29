import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';
import '../milo/milo_avatar.dart';

class TaskSpeaking extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskSpeaking({
    super.key,
    this.activityId = 'talk-time',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskSpeaking> createState() => _TaskSpeakingState();
}

class _SpeakingPrompt {
  final String phrase;
  final String icon;
  final String tip;

  const _SpeakingPrompt({
    required this.phrase,
    required this.icon,
    required this.tip,
  });
}

class _TaskSpeakingState extends State<TaskSpeaking> {
  int _currentIndex = 0;
  bool _isListening = false;
  bool _hasSpoken = false;
  String _statusMessage = 'Tap mic & read aloud! 🎙️';

  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _recordingStreamSub;
  Timer? _recordingTimer;
  Timer? _advanceTimer;

  late final String _sessionId;
  late final DateTime _startedAt;
  int _micInteractionCount = 0;
  int _recordingStartedCount = 0;
  int _recordingCompletedCount = 0;
  int _promptsAttempted = 0;
  bool _permissionDenied = false;
  String _permissionStatus = 'unknown';

  final List<_SpeakingPrompt> _prompts = const [
    _SpeakingPrompt(phrase: 'Brave Little Lion', icon: '🦁', tip: 'Say it loud and clear!'),
    _SpeakingPrompt(phrase: 'Sparkle Star', icon: '⭐', tip: 'Emphasize the "Sp" sound!'),
    _SpeakingPrompt(phrase: 'I Love Learning', icon: '❤️', tip: 'Speak with a big smile!'),
  ];

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    WidgetsBinding.instance.addPostFrameCallback((_) => _emitPartialMetrics());
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _recordingTimer?.cancel();
    _recordingStreamSub?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _stopRecordingSafely({bool markCompleted = false}) async {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
        if (markCompleted) {
          _recordingCompletedCount++;
        }
      }
    } catch (_) {
      // Graceful error recovery
    } finally {
      await _recordingStreamSub?.cancel();
      _recordingStreamSub = null;
    }
  }

  ActivityResult _buildResult(ActivityCompletionStatus status) {
    final now = DateTime.now().toUtc();
    final engagementRate = _prompts.isNotEmpty
        ? double.parse((_recordingStartedCount / _prompts.length).toStringAsFixed(2))
        : 0.0;

    return ActivityResult(
      id: _sessionId,
      activityId: widget.activityId,
      domain: 'speaking',
      difficultyLevel: 1,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _prompts.length,
      correctCount: 0,
      firstTryCorrectCount: 0,
      wrongCount: 0,
      attemptsPerItem: null,
      domainData: {
        'promptsAttempted': _promptsAttempted,
        'micInteractionCount': _micInteractionCount,
        'recordingStartedCount': _recordingStartedCount,
        'recordingCompletedCount': _recordingCompletedCount,
        'micEngagementRate': engagementRate,
        'permissionStatus': _permissionStatus,
        'permissionDenied': _permissionDenied,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _advancePrompt() {
    if (_currentIndex + 1 < _prompts.length) {
      setState(() {
        _currentIndex++;
        _hasSpoken = false;
        _statusMessage = 'Tap mic & read aloud! 🎙️';
      });
      _emitPartialMetrics();
    } else {
      final finalResult = _buildResult(ActivityCompletionStatus.completed);
      widget.onComplete(finalResult);
    }
  }

  void _startSpeaking() async {
    if (_isListening) return;

    _micInteractionCount++;
    _emitPartialMetrics();

    bool hasPermission = false;
    try {
      hasPermission = await _recorder.hasPermission();
    } catch (_) {
      hasPermission = false;
    }

    if (!hasPermission) {
      setState(() {
        _permissionDenied = true;
        _permissionStatus = 'denied';
        _statusMessage = 'Microphone permission needed! You can still continue 🎙️';
      });
      _emitPartialMetrics();

      // Permission denial does not force abandonment; child can continue
      _advanceTimer = Timer(const Duration(milliseconds: 2200), () {
        if (!mounted) return;
        _advancePrompt();
      });
      return;
    }

    _permissionStatus = 'granted';
    _permissionDenied = false;

    try {
      final stream = await _recorder.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ));

      _recordingStartedCount++;
      _promptsAttempted = _currentIndex + 1;
      _recordingStreamSub = stream.listen((_) {}); // Discard buffer; no file created

      setState(() {
        _isListening = true;
        _hasSpoken = false;
        _statusMessage = 'Listening to you... 🎙️';
      });
      _emitPartialMetrics();

      _recordingTimer = Timer(const Duration(milliseconds: 3000), () async {
        if (!mounted) return;
        await _stopRecordingSafely(markCompleted: true);
        if (mounted) {
          setState(() {
            _isListening = false;
            _hasSpoken = true;
            _statusMessage = 'Voice recorded! 🎙️';
          });
          _emitPartialMetrics();

          _advanceTimer = Timer(const Duration(milliseconds: 1400), () {
            if (!mounted) return;
            _advancePrompt();
          });
        }
      });
    } catch (_) {
      await _stopRecordingSafely();
      if (mounted) {
        setState(() {
          _isListening = false;
          _statusMessage = 'Microphone issue. Moving on! 🎙️';
        });
        _emitPartialMetrics();
        _advanceTimer = Timer(const Duration(milliseconds: 1400), () {
          if (!mounted) return;
          _advancePrompt();
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final prompt = _prompts[_currentIndex];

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
                  Text('🗣️', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Echo Star — Talk Time',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Phrase ${_currentIndex + 1} of ${_prompts.length}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.grape, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Speaking Card
        Expanded(
          child: TmCard(
            padding: const EdgeInsets.all(24),
            borderColor: AppColors.grape,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const MiloAvatar(size: 72, mood: MiloMood.happy),
                  const SizedBox(height: 12),
                Text(
                  prompt.icon,
                  style: const TextStyle(fontSize: 52),
                ),
                const SizedBox(height: 12),
                Text(
                  '"${prompt.phrase}"',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  prompt.tip,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 24),

                // Mic Button
                GestureDetector(
                  onTap: _isListening ? null : _startSpeaking,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: _isListening ? AppColors.coral : AppColors.grape,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening ? AppColors.coral : AppColors.grape).withValues(alpha: 0.35),
                          blurRadius: _isListening ? 24 : 12,
                          spreadRadius: _isListening ? 6 : 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: _hasSpoken
                        ? AppColors.mint
                        : _permissionDenied
                            ? AppColors.coral
                            : AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ],
    );
  }
}
