import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';

class TaskListenCatch extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskListenCatch({
    super.key,
    this.activityId = 'listen-catch',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskListenCatch> createState() => _TaskListenCatchState();
}

class _CatchClue {
  final String audioPrompt;
  final String clueText;
  final String targetId;
  final List<Map<String, String>> items; // [ {id, icon, label} ]

  const _CatchClue({
    required this.audioPrompt,
    required this.clueText,
    required this.targetId,
    required this.items,
  });
}

class _TaskListenCatchState extends State<TaskListenCatch> {
  int _currentIndex = 0;
  String? _selectedId;
  bool _isAnswered = false;
  bool _isPlayingAudio = false;
  Timer? _advanceTimer;

  final FlutterTts _tts = FlutterTts();
  late final String _sessionId;
  late final DateTime _startedAt;
  int _correctCount = 0;
  int _firstTryCorrectCount = 0;
  int _wrongCount = 0;
  int _wrongAttemptsThisItem = 0;
  late List<int?> _attemptsPerItem;
  late List<int> _audioPlaysPerItem;

  final List<_CatchClue> _clues = const [
    _CatchClue(
      audioPrompt: 'Listen carefully! Catch the blue dolphin jumping in the waves! 🐬',
      clueText: 'Catch the blue dolphin! 🐬',
      targetId: 'dolphin',
      items: [
        {'id': 'dolphin', 'icon': '🐬', 'label': 'Blue Dolphin'},
        {'id': 'cat', 'icon': '🐱', 'label': 'Orange Cat'},
        {'id': 'frog', 'icon': '🐸', 'label': 'Green Frog'},
        {'id': 'car', 'icon': '🚗', 'label': 'Red Car'},
      ],
    ),
    _CatchClue(
      audioPrompt: 'Milo says: Catch the flying rocket heading for the moon! 🚀',
      clueText: 'Catch the flying rocket! 🚀',
      targetId: 'rocket',
      items: [
        {'id': 'star', 'icon': '⭐', 'label': 'Yellow Star'},
        {'id': 'rocket', 'icon': '🚀', 'label': 'Fast Rocket'},
        {'id': 'apple', 'icon': '🍎', 'label': 'Red Apple'},
        {'id': 'dog', 'icon': '🐶', 'label': 'Little Dog'},
      ],
    ),
    _CatchClue(
      audioPrompt: 'Super ears ready! Catch the golden crown with shiny jewels! 👑',
      clueText: 'Catch the golden crown! 👑',
      targetId: 'crown',
      items: [
        {'id': 'plane', 'icon': '✈️', 'label': 'Big Plane'},
        {'id': 'bee', 'icon': '🐝', 'label': 'Busy Bee'},
        {'id': 'crown', 'icon': '👑', 'label': 'Golden Crown'},
        {'id': 'cookie', 'icon': '🍪', 'label': 'Sweet Cookie'},
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    _attemptsPerItem = List<int?>.filled(_clues.length, null);
    _audioPlaysPerItem = List<int>.filled(_clues.length, 0);
    _initTts();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _emitPartialMetrics();
      _playAudioClue();
    });
  }

  void _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    _tts.setStartHandler(() {
      if (mounted) setState(() => _isPlayingAudio = true);
    });

    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlayingAudio = false);
    });

    _tts.setErrorHandler((msg) {
      if (mounted) setState(() => _isPlayingAudio = false);
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _advanceTimer?.cancel();
    super.dispose();
  }

  ActivityResult _buildResult(ActivityCompletionStatus status) {
    final now = DateTime.now().toUtc();
    final initialPlays = _audioPlaysPerItem.where((p) => p > 0).length;
    final replays = _audioPlaysPerItem.map((p) => p > 1 ? p - 1 : 0).toList();
    final totalReplays = replays.fold<int>(0, (sum, r) => sum + r);
    final totalAttempts = _correctCount + _wrongCount;
    final efficiency = totalAttempts > 0
        ? double.parse(((_correctCount / totalAttempts) * 100).toStringAsFixed(1))
        : 0.0;

    return ActivityResult(
      id: _sessionId,
      activityId: widget.activityId,
      domain: 'listening',
      difficultyLevel: 1,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _clues.length,
      correctCount: _correctCount,
      firstTryCorrectCount: _firstTryCorrectCount,
      wrongCount: _wrongCount,
      attemptsPerItem: List<int?>.from(_attemptsPerItem),
      domainData: {
        'initialAudioPlays': initialPlays,
        'audioReplaysTotal': totalReplays,
        'totalAttempts': totalAttempts,
        'attemptEfficiency': efficiency,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _playAudioClue() async {
    await _tts.stop();
    _audioPlaysPerItem[_currentIndex]++;
    _emitPartialMetrics();

    final promptText = _clues[_currentIndex].audioPrompt.replaceAll(
      RegExp(r'[\u{1F300}-\u{1F9FF}]', unicode: true),
      '',
    );
    await _tts.speak(promptText);
  }

  void _onCatchItem(String itemId) {
    if (_isAnswered) return;
    _tts.stop();

    setState(() {
      _selectedId = itemId;
      _isAnswered = true;
      _isPlayingAudio = false;
    });

    final isCorrect = itemId == _clues[_currentIndex].targetId;
    if (isCorrect) {
      _correctCount++;
      if (_wrongAttemptsThisItem == 0) {
        _firstTryCorrectCount++;
      }
      _attemptsPerItem[_currentIndex] = 1 + _wrongAttemptsThisItem;
      _wrongAttemptsThisItem = 0;
      _emitPartialMetrics();

      _advanceTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _clues.length) {
          setState(() {
            _currentIndex++;
            _selectedId = null;
            _isAnswered = false;
          });
          _emitPartialMetrics();
          _playAudioClue();
        } else {
          final result = _buildResult(ActivityCompletionStatus.completed);
          widget.onComplete(result);
        }
      });
    } else {
      _wrongCount++;
      _wrongAttemptsThisItem++;
      _attemptsPerItem[_currentIndex] = _wrongAttemptsThisItem;
      _emitPartialMetrics();

      _advanceTimer = Timer(const Duration(milliseconds: 1100), () {
        if (mounted) {
          setState(() {
            _selectedId = null;
            _isAnswered = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clue = _clues[_currentIndex];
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
                  Text('🎧', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Listen & Catch',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Catch ${_currentIndex + 1} of ${_clues.length}',
                style: TextStyle(fontWeight: FontWeight.w700, color: primary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Big Audio Speaker Clue Card
        TmCard(
          padding: const EdgeInsets.all(20),
          borderColor: primary,
          child: Column(
            children: [
              GestureDetector(
                onTap: _playAudioClue,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: _isPlayingAudio ? primary : primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: primary, width: 3),
                    boxShadow: _isPlayingAudio
                        ? [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.45),
                              blurRadius: 18,
                              spreadRadius: 4,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      _isPlayingAudio ? '🔊' : '🔈',
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isPlayingAudio ? 'Listening to clue… 👂' : 'Tap speaker to hear clue! 🔈',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: primary),
              ),
              const SizedBox(height: 6),
              Text(
                clue.clueText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Catch Items (2x2 Grid)
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: clue.items.map((item) {
              final itemId = item['id']!;
              final isChosen = _selectedId == itemId;
              final isCorrect = itemId == clue.targetId;

              Color bg = Colors.white;
              Color border = MiloThemePalette.of(context).line;

              if (_isAnswered && isChosen) {
                if (isCorrect) {
                  bg = AppColors.mint.withValues(alpha: 0.25);
                  border = AppColors.mint;
                } else {
                  bg = AppColors.coral.withValues(alpha: 0.25);
                  border = AppColors.coral;
                }
              }

              return GestureDetector(
                onTap: () => _onCatchItem(itemId),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: border, width: isChosen ? 4 : 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x102A2350),
                        offset: Offset(0, 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item['icon']!, style: const TextStyle(fontSize: 44)),
                      const SizedBox(height: 6),
                      Text(
                        item['label']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
