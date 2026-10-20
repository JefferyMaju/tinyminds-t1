import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../common/tm_card.dart';

class TaskReading extends StatefulWidget {
  final VoidCallback onComplete;
  const TaskReading({super.key, required this.onComplete});

  @override
  State<TaskReading> createState() => _TaskReadingState();
}

class _ReadingQuestItem {
  final String title;
  final String sentence;
  final String question;
  final List<String> options;
  final String correctOption;
  final String icon;

  const _ReadingQuestItem({
    required this.title,
    required this.sentence,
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

  final List<_ReadingQuestItem> _items = const [
    _ReadingQuestItem(
      title: 'Milo in the Forest 🌳',
      sentence: 'Milo the fox sees a green leaf on the tree.',
      question: 'What color is the leaf that Milo sees?',
      options: ['Red', 'Green', 'Blue', 'Yellow'],
      correctOption: 'Green',
      icon: '🍃',
    ),
    _ReadingQuestItem(
      title: 'The Friendly Bee 🐝',
      sentence: 'The sweet bee made honey in the big tree.',
      question: 'Which word has the double "ee" sound?',
      options: ['Bee', 'Sun', 'Fox', 'Fly'],
      correctOption: 'Bee',
      icon: '🍯',
    ),
    _ReadingQuestItem(
      title: 'Night Sky Stars ⭐',
      sentence: 'The moon shines bright while Milo goes to sleep.',
      question: 'When does the moon shine?',
      options: ['Morning', 'Night', 'Afternoon', 'Noon'],
      correctOption: 'Night',
      icon: '🌙',
    ),
  ];

  void _onSelect(String option) {
    if (_isAnswered) return;
    setState(() {
      _selectedOption = option;
      _isAnswered = true;
    });

    final isCorrect = option == _items[_currentIndex].correctOption;
    if (isCorrect) {
      Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _items.length) {
          setState(() {
            _currentIndex++;
            _selectedOption = null;
            _isAnswered = false;
          });
        } else {
          widget.onComplete();
        }
      });
    } else {
      Timer(const Duration(milliseconds: 1200), () {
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
                    'Word Explorer & Story',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Story ${_currentIndex + 1} of ${_items.length}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.grape, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Story card
        TmCard(
          padding: const EdgeInsets.all(20),
          borderColor: AppColors.grape,
          child: Column(
            children: [
              Row(
                children: [
                  Text(item.icon, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.grape.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  item.sentence,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '❓ ${item.question}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.grape,
                ),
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
