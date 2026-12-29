import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';

class TaskReading extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskReading({
    super.key,
    this.activityId = 'story-quest',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskReading> createState() => _TaskReadingState();
}

class _StoryQuestChapter {
  final String title;
  final String passage;
  final String question;
  final List<String> options;
  final String correctOption;
  final String icon;

  const _StoryQuestChapter({
    required this.title,
    required this.passage,
    required this.question,
    required this.options,
    required this.correctOption,
    required this.icon,
  });
}

class _TaskReadingState extends State<TaskReading> {
  int _currentIndex = 0;
  String? _selectedOption;
  bool _isAnswered = false;
  Timer? _advanceTimer;

  late final String _sessionId;
  late final DateTime _startedAt;
  int _correctCount = 0;
  int _firstTryCorrectCount = 0;
  int _wrongCount = 0;
  int _wrongAttemptsThisItem = 0;
  late List<int?> _attemptsPerItem;

  final List<_StoryQuestChapter> _items = const [
    _StoryQuestChapter(
      title: 'Chapter 1: The Secret Treehouse 🌳',
      passage:
          'Milo followed a trail of golden acorns deep into Whispering Woods. High up in a giant oak tree, he discovered a cozy secret treehouse with a wooden rope ladder!',
      question: 'Where did Milo find the secret treehouse?',
      options: ['In a giant oak tree', 'Inside a dark cave', 'Under a stone bridge', 'Near the pond'],
      correctOption: 'In a giant oak tree',
      icon: '🏡',
    ),
    _StoryQuestChapter(
      title: 'Chapter 2: The Whispering River 🚣',
      passage:
          'Pip the bear was floating in a tiny wooden canoe on the sparkling river. Milo waved from the riverbank, and Pip threw him a shiny red life jacket so they could paddle together.',
      question: 'What did Pip throw to Milo from the canoe?',
      options: ['A red life jacket', 'A fishing net', 'A blue backpack', 'A yellow sun hat'],
      correctOption: 'A red life jacket',
      icon: '⛵',
    ),
    _StoryQuestChapter(
      title: 'Chapter 3: The Starlight Campfire ⭐',
      passage:
          'As night fell, Tango and Nova gathered crunchy pine twigs to start a warm campfire. Together, they roasted sweet golden marshmallows and watched shooting stars cross the violet sky.',
      question: 'What sweet treat did the friends roast by the campfire?',
      options: ['Golden marshmallows', 'Crunchy apples', 'Berry muffins', 'Warm corn'],
      correctOption: 'Golden marshmallows',
      icon: '🔥',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    _attemptsPerItem = List<int?>.filled(_items.length, null);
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
      difficultyLevel: 1,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _items.length,
      correctCount: _correctCount,
      firstTryCorrectCount: _firstTryCorrectCount,
      wrongCount: _wrongCount,
      attemptsPerItem: List<int?>.from(_attemptsPerItem),
      domainData: {
        'storiesRead': _correctCount,
        'wrongChoicesMade': _wrongCount,
        'totalAttempts': totalAttempts,
        'attemptEfficiency': efficiency,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _onSelect(String option) {
    if (_isAnswered) return;
    setState(() {
      _selectedOption = option;
      _isAnswered = true;
    });

    final isCorrect = option == _items[_currentIndex].correctOption;
    if (isCorrect) {
      _correctCount++;
      if (_wrongAttemptsThisItem == 0) {
        _firstTryCorrectCount++;
      }
      _attemptsPerItem[_currentIndex] = 1 + _wrongAttemptsThisItem;
      _wrongAttemptsThisItem = 0;
      _emitPartialMetrics();

      _advanceTimer = Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _items.length) {
          setState(() {
            _currentIndex++;
            _selectedOption = null;
            _isAnswered = false;
          });
        } else {
          final finalResult = _buildResult(ActivityCompletionStatus.completed);
          widget.onComplete(finalResult);
        }
      });
    } else {
      _wrongCount++;
      _wrongAttemptsThisItem++;
      _attemptsPerItem[_currentIndex] = _wrongAttemptsThisItem;
      _emitPartialMetrics();

      _advanceTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) {
          setState(() {
            _selectedOption = null;
            _isAnswered = false;
          });
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final item = _items[_currentIndex];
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
                  Text('📖', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Story Quest 📖',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Chapter ${_currentIndex + 1} of ${_items.length}',
                style: TextStyle(fontWeight: FontWeight.w700, color: primary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Illustrated Story Adventure Card
        TmCard(
          padding: const EdgeInsets.all(20),
          borderColor: primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(item.icon, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primary.withValues(alpha: 0.15)),
                ),
                child: Text(
                  item.passage,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'QUESTION',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: primary, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.question,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Options Grid
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: item.options.map((opt) {
              final isSelected = _selectedOption == opt;
              final isCorrect = opt == item.correctOption;

              Color bgColor = Colors.white;
              Color borderColor = AppColors.line;
              if (isSelected) {
                bgColor = isCorrect ? AppColors.mint.withValues(alpha: 0.2) : AppColors.coral.withValues(alpha: 0.2);
                borderColor = isCorrect ? AppColors.mint : AppColors.coral;
              }

              return GestureDetector(
                onTap: () => _onSelect(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.05),
                        offset: const Offset(0, 3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      opt,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: isSelected && isCorrect ? AppColors.mint : AppColors.ink,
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
