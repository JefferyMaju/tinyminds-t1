import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../common/tm_card.dart';

class TaskListening extends StatefulWidget {
  final VoidCallback onComplete;
  const TaskListening({super.key, required this.onComplete});

  @override
  State<TaskListening> createState() => _TaskListeningState();
}

class _SoundQuestion {
  final String audioPrompt;
  final String phoneme;
  final String correctWord;
  final List<Map<String, String>> options; // [ {icon, word} ]

  const _SoundQuestion({
    required this.audioPrompt,
    required this.phoneme,
    required this.correctWord,
    required this.options,
  });
}

class _TaskListeningState extends State<TaskListening> {
  int _currentIndex = 0;
  String? _selectedWord;
  bool _isAnswered = false;
  bool _isPlayingAudio = false;

  final List<_SoundQuestion> _questions = const [
    _SoundQuestion(
      audioPrompt: 'Listen! Which animal starts with the sound /b/? 🐶 🐱 🐻 🐸',
      phoneme: 'Sound: /b/ as in Bear',
      correctWord: 'Bear',
      options: [
        {'icon': '🐻', 'word': 'Bear'},
        {'icon': '🐱', 'word': 'Cat'},
        {'icon': '🐶', 'word': 'Dog'},
        {'icon': '🐸', 'word': 'Frog'},
      ],
    ),
    _SoundQuestion(
      audioPrompt: 'Which word rhymes with "Sun"? 🌞 🏃 🚗 🍎',
      phoneme: 'Rhyme: -un sound',
      correctWord: 'Run',
      options: [
        {'icon': '🚗', 'word': 'Car'},
        {'icon': '🏃', 'word': 'Run'},
        {'icon': '🍎', 'word': 'Apple'},
        {'icon': '⭐', 'word': 'Star'},
      ],
    ),
    _SoundQuestion(
      audioPrompt: 'Listen! Which thing starts with the /sh/ sound? 🚢 🚗 ✈️ 🚲',
      phoneme: 'Sound: /sh/ as in Ship',
      correctWord: 'Ship',
      options: [
        {'icon': '✈️', 'word': 'Plane'},
        {'icon': '🚲', 'word': 'Bike'},
        {'icon': '🚢', 'word': 'Ship'},
        {'icon': '🚗', 'word': 'Car'},
      ],
    ),
  ];

  void _playSound() async {
    setState(() => _isPlayingAudio = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) setState(() => _isPlayingAudio = false);
  }

  void _onSelectOption(String word) {
    if (_isAnswered) return;
    setState(() {
      _selectedWord = word;
      _isAnswered = true;
    });

    final isCorrect = word == _questions[_currentIndex].correctWord;
    if (isCorrect) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _questions.length) {
          setState(() {
            _currentIndex++;
            _selectedWord = null;
            _isAnswered = false;
          });
        } else {
          widget.onComplete();
        }
      });
    } else {
      // Allow retry after short delay
      Future.delayed(const Duration(milliseconds: 1200), () {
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
    final q = _questions[_currentIndex];

    return Column(
      children: [
        // Question Header
        TmCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text('👂', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Sound Detective',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Question ${_currentIndex + 1} of ${_questions.length}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.sky, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Big Audio Speaker Card
        TmCard(
          padding: const EdgeInsets.all(20),
          borderColor: AppColors.sky,
          child: Column(
            children: [
              GestureDetector(
                onTap: _playSound,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _isPlayingAudio ? AppColors.sun : AppColors.sky.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (_isPlayingAudio)
                        BoxShadow(
                          color: AppColors.sun.withValues(alpha: 0.5),
                          blurRadius: 18,
                          spreadRadius: 4,
                        ),
                    ],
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
                q.audioPrompt,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink, height: 1.3),
              ),
              const SizedBox(height: 6),
              Text(
                q.phoneme,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.sky, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 4 Options Grid
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: q.options.map((opt) {
              final word = opt['word']!;
              final icon = opt['icon']!;
              final isSelected = _selectedWord == word;
              final isCorrect = word == q.correctWord;

              Color bgColor = Colors.white;
              Color borderColor = AppColors.line;
              if (isSelected) {
                bgColor = isCorrect ? AppColors.mint.withValues(alpha: 0.25) : AppColors.coral.withValues(alpha: 0.2);
                borderColor = isCorrect ? AppColors.mint : AppColors.coral;
              }

              return GestureDetector(
                onTap: () => _onSelectOption(word),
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(icon, style: const TextStyle(fontSize: 38)),
                      const SizedBox(height: 6),
                      Text(
                        word,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.ink,
                        ),
                      ),
                      if (isSelected && isCorrect)
                        const Text('Great job! ⭐', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.mint, fontSize: 11)),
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
