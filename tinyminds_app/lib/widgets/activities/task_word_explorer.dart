import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';

class TaskWordExplorer extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskWordExplorer({
    super.key,
    this.activityId = 'word-explorer',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskWordExplorer> createState() => _TaskWordExplorerState();
}

class _WordDetectiveClue {
  final String clue;
  final String soundBadge;
  final String icon;
  final List<String> wordOptions;
  final String correctWord;

  const _WordDetectiveClue({
    required this.clue,
    required this.soundBadge,
    required this.icon,
    required this.wordOptions,
    required this.correctWord,
  });
}

class _TaskWordExplorerState extends State<TaskWordExplorer> {
  int _currentIndex = 0;
  String? _selectedWord;
  bool _isAnswered = false;
  Timer? _advanceTimer;

  late final String _sessionId;
  late final DateTime _startedAt;
  int _correctCount = 0;
  int _firstTryCorrectCount = 0;
  int _wrongCount = 0;
  int _wrongAttemptsThisItem = 0;
  late List<int?> _attemptsPerItem;

  final List<_WordDetectiveClue> _clues = const [
    _WordDetectiveClue(
      clue: 'Find the word with the double "ee" vowel sound!',
      soundBadge: 'Phonics: /ee/',
      icon: '🌳',
      wordOptions: ['Tree', 'Boat', 'Fish', 'Cloud'],
      correctWord: 'Tree',
    ),
    _WordDetectiveClue(
      clue: 'Spot the sight word: "WHERE"!',
      soundBadge: 'Sight Word: Where',
      icon: '🔍',
      wordOptions: ['When', 'Where', 'There', 'What'],
      correctWord: 'Where',
    ),
    _WordDetectiveClue(
      clue: 'Which word starts with the "BL" blend sound?',
      soundBadge: 'Blend: /bl/',
      icon: '🌊',
      wordOptions: ['Frog', 'Blue', 'Star', 'Drop'],
      correctWord: 'Blue',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    _attemptsPerItem = List<int?>.filled(_clues.length, null);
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
      domain: 'reading',
      difficultyLevel: 2,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _clues.length,
      correctCount: _correctCount,
      firstTryCorrectCount: _firstTryCorrectCount,
      wrongCount: _wrongCount,
      attemptsPerItem: List<int?>.from(_attemptsPerItem),
      domainData: {
        'wordsExplored': _correctCount,
        'wrongChoices': _wrongCount,
        'totalAttempts': totalAttempts,
        'attemptEfficiency': efficiency,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _onSelectWord(String word) {
    if (_isAnswered) return;
    setState(() {
      _selectedWord = word;
      _isAnswered = true;
    });

    final isCorrect = word == _clues[_currentIndex].correctWord;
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
            _selectedWord = null;
            _isAnswered = false;
          });
          _emitPartialMetrics();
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
            _selectedWord = null;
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
                  Text('🧩', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Word Explorer',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Clue ${_currentIndex + 1} of ${_clues.length}',
                style: TextStyle(fontWeight: FontWeight.w700, color: primary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Clue Card
        TmCard(
          padding: const EdgeInsets.all(20),
          borderColor: primary,
          child: Column(
            children: [
              Text(clue.icon, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  clue.soundBadge,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                clue.clue,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.ink,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Word Detective Cards (2x2 Grid)
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.6,
            children: clue.wordOptions.map((word) {
              final isChosen = _selectedWord == word;
              final isCorrect = word == clue.correctWord;

              Color bg = Colors.white;
              Color border = MiloThemePalette.of(context).line;
              Color textCol = AppColors.ink;

              if (_isAnswered && isChosen) {
                if (isCorrect) {
                  bg = AppColors.mint;
                  border = AppColors.mint;
                  textCol = Colors.white;
                } else {
                  bg = AppColors.coral;
                  border = AppColors.coral;
                  textCol = Colors.white;
                }
              }

              return GestureDetector(
                onTap: () => _onSelectWord(word),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x102A2350),
                        offset: const Offset(0, 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      word,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: textCol,
                      ),
                    ),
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
