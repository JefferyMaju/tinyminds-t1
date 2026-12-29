import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';
import '../milo/milo_avatar.dart';

class TaskRhymeHero extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskRhymeHero({
    super.key,
    this.activityId = 'rhyme-hero',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskRhymeHero> createState() => _TaskRhymeHeroState();
}

class _RhymePrompt {
  final String baseWord;
  final String icon;
  final String clue;
  final List<String> rhymeIdeas;

  const _RhymePrompt({
    required this.baseWord,
    required this.icon,
    required this.clue,
    required this.rhymeIdeas,
  });
}

class _TaskRhymeHeroState extends State<TaskRhymeHero> {
  int _currentIndex = 0;
  bool _isListening = false;
  bool _hasSpoken = false;
  String _statusMessage = 'Tap mic & speak a rhyming word! 🎙️';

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

  final List<_RhymePrompt> _prompts = const [
    _RhymePrompt(
      baseWord: 'CAT',
      icon: '🐱',
      clue: 'Say a word that rhymes with CAT!',
      rhymeIdeas: ['HAT', 'BAT', 'MAT'],
    ),
    _RhymePrompt(
      baseWord: 'STAR',
      icon: '⭐',
      clue: 'Say a word that rhymes with STAR!',
      rhymeIdeas: ['CAR', 'FAR', 'JAR'],
    ),
    _RhymePrompt(
      baseWord: 'SUN',
      icon: '☀️',
      clue: 'Say a word that rhymes with SUN!',
      rhymeIdeas: ['RUN', 'FUN', 'BUN'],
    ),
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
      difficultyLevel: 2,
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
        _statusMessage = 'Tap mic & speak a rhyming word! 🎙️';
      });
      _emitPartialMetrics();
    } else {
      final finalResult = _buildResult(ActivityCompletionStatus.completed);
      widget.onComplete(finalResult);
    }
  }

  Future<void> _toggleMic() async {
    _micInteractionCount++;

    if (_isListening) {
      // Stop recording
      await _stopRecordingSafely(markCompleted: true);
      setState(() {
        _isListening = false;
        _hasSpoken = true;
        _promptsAttempted++;
        _statusMessage = 'Awesome rhyming voice! ⭐';
      });
      _emitPartialMetrics();

      _advanceTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) _advancePrompt();
      });
    } else {
      // Start recording
      try {
        final hasPermission = await _recorder.hasPermission();
        if (!hasPermission) {
          setState(() {
            _permissionDenied = true;
            _permissionStatus = 'denied';
            _statusMessage = 'Microphone permission needed 🎤';
          });
          _emitPartialMetrics();
          return;
        }

        _permissionDenied = false;
        _permissionStatus = 'granted';

        const config = RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        );

        final stream = await _recorder.startStream(config);
        _recordingStreamSub = stream.listen((_) {});

        _recordingStartedCount++;
        setState(() {
          _isListening = true;
          _statusMessage = 'Listening… Say your rhyme! 🎵';
        });
        _emitPartialMetrics();

        // Safe auto-stop after 4 seconds
        _recordingTimer = Timer(const Duration(seconds: 4), () async {
          if (mounted && _isListening) {
            await _stopRecordingSafely(markCompleted: true);
            setState(() {
              _isListening = false;
              _hasSpoken = true;
              _promptsAttempted++;
              _statusMessage = 'Great rhyming! ⭐';
            });
            _emitPartialMetrics();

            _advanceTimer = Timer(const Duration(milliseconds: 1200), () {
              if (mounted) _advancePrompt();
            });
          }
        });
      } catch (e) {
        setState(() {
          _isListening = false;
          _statusMessage = 'Could not access mic. Tap to try again!';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _prompts[_currentIndex];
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
                  Text('🎵', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Rhyme Hero',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Rhyme ${_currentIndex + 1} of ${_prompts.length}',
                style: TextStyle(fontWeight: FontWeight.w700, color: primary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Rhyme Prompt Card
        TmCard(
          padding: const EdgeInsets.all(22),
          borderColor: primary,
          child: Column(
            children: [
              const MiloAvatar(size: 80, mood: MiloMood.happy),
              const SizedBox(height: 14),
              Text(
                prompt.clue,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${prompt.icon}  ${prompt.baseWord}',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: primary),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: prompt.rhymeIdeas.map((idea) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Chip(
                      label: Text(idea, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: MiloThemePalette.of(context).line),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Status message
        Text(
          _statusMessage,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _isListening
                ? AppColors.coral
                : _hasSpoken
                    ? AppColors.mint
                    : AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 14),

        // Big Mic Button
        Center(
          child: GestureDetector(
            onTap: _toggleMic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: _isListening ? AppColors.coral : primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isListening ? AppColors.coral : primary).withValues(alpha: 0.35),
                    blurRadius: _isListening ? 22 : 12,
                    spreadRadius: _isListening ? 6 : 2,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
