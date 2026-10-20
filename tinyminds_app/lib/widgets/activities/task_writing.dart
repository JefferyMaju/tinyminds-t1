import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../common/tm_card.dart';

class TaskWriting extends StatefulWidget {
  final VoidCallback onComplete;
  const TaskWriting({super.key, required this.onComplete});

  @override
  State<TaskWriting> createState() => _TaskWritingState();
}

class _WordPuzzle {
  final String targetWord;
  final String icon;
  final String hint;

  const _WordPuzzle({
    required this.targetWord,
    required this.icon,
    required this.hint,
  });
}

class _TaskWritingState extends State<TaskWriting> {
  int _currentIndex = 0;
  late List<String> _scrambledTiles;
  final List<String?> _placedLetters = [];

  final List<_WordPuzzle> _puzzles = const [
    _WordPuzzle(targetWord: 'CAT', icon: '🐱', hint: 'Spell the animal that purrs!'),
    _WordPuzzle(targetWord: 'SUN', icon: '☀️', hint: 'Spell the bright star in the day sky!'),
    _WordPuzzle(targetWord: 'STAR', icon: '⭐', hint: 'Spell the shiny twinkle at night!'),
  ];

  @override
  void initState() {
    super.initState();
    _loadPuzzle();
  }

  void _loadPuzzle() {
    final puzzle = _puzzles[_currentIndex];
    final letters = puzzle.targetWord.split('')..shuffle();
    _scrambledTiles = letters;
    _placedLetters.clear();
    for (int i = 0; i < puzzle.targetWord.length; i++) {
      _placedLetters.add(null);
    }
  }

  void _onTapScrambled(int index) {
    if (index >= _scrambledTiles.length) return;
    final letter = _scrambledTiles[index];

    // Find first empty slot
    final emptyIndex = _placedLetters.indexOf(null);
    if (emptyIndex != -1) {
      setState(() {
        _placedLetters[emptyIndex] = letter;
        _scrambledTiles.removeAt(index);
      });

      // Check if word complete
      if (!_placedLetters.contains(null)) {
        final currentWord = _placedLetters.join('');
        if (currentWord == _puzzles[_currentIndex].targetWord) {
          // Success!
          Timer(const Duration(milliseconds: 900), () {
            if (!mounted) return;
            if (_currentIndex + 1 < _puzzles.length) {
              setState(() {
                _currentIndex++;
                _loadPuzzle();
              });
            } else {
              widget.onComplete();
            }
          });
        }
      }
    }
  }

  void _onTapSlot(int slotIndex) {
    final letter = _placedLetters[slotIndex];
    if (letter != null) {
      setState(() {
        _scrambledTiles.add(letter);
        _placedLetters[slotIndex] = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = _puzzles[_currentIndex];
    final isComplete = !_placedLetters.contains(null) && _placedLetters.join('') == puzzle.targetWord;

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
                  Text('✏️', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Word Builder',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Word ${_currentIndex + 1} of ${_puzzles.length}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.coral, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Word Target Card
        TmCard(
          padding: const EdgeInsets.all(24),
          borderColor: AppColors.coral,
          child: Column(
            children: [
              Text(puzzle.icon, style: const TextStyle(fontSize: 54)),
              const SizedBox(height: 10),
              Text(
                puzzle.hint,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
              ),
              const SizedBox(height: 20),

              // Letter Slots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(puzzle.targetWord.length, (index) {
                  final letter = _placedLetters[index];
                  return GestureDetector(
                    onTap: () => _onTapSlot(index),
                    child: Container(
                      width: 54,
                      height: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: letter != null
                            ? (isComplete ? AppColors.mint : AppColors.grape)
                            : AppColors.grape.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: letter != null ? Colors.transparent : AppColors.grape,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          letter ?? '_',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: letter != null ? Colors.white : AppColors.grape,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Available Scrambled Tiles
        const Text(
          'Tap letters to spell the word:',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: List.generate(_scrambledTiles.length, (index) {
            final letter = _scrambledTiles[index];
            return GestureDetector(
              onTap: () => _onTapScrambled(index),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.08),
                      offset: const Offset(0, 4),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),

        const Spacer(),
        if (isComplete)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.mint.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('⭐', style: TextStyle(fontSize: 20)),
                SizedBox(width: 8),
                Text(
                  'Spelled Correctly! Moving to next...',
                  style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.mint, fontSize: 14),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}
