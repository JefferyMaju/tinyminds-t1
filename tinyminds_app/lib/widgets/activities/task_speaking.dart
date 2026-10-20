import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../common/tm_card.dart';
import '../milo/milo_avatar.dart';

class TaskSpeaking extends StatefulWidget {
  final VoidCallback onComplete;
  const TaskSpeaking({super.key, required this.onComplete});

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

  final List<_SpeakingPrompt> _prompts = const [
    _SpeakingPrompt(phrase: 'Brave Little Lion', icon: '🦁', tip: 'Say it loud and clear!'),
    _SpeakingPrompt(phrase: 'Sparkle Star', icon: '⭐', tip: 'Emphasize the "Sp" sound!'),
    _SpeakingPrompt(phrase: 'I Love Learning', icon: '❤️', tip: 'Speak with a big smile!'),
  ];

  void _startSpeaking() async {
    setState(() {
      _isListening = true;
      _hasSpoken = false;
    });

    // Simulate voice capture
    await Future.delayed(const Duration(milliseconds: 2200));

    if (mounted) {
      setState(() {
        _isListening = false;
        _hasSpoken = true;
      });

      // Advance to next prompt after short celebration
      Timer(const Duration(milliseconds: 1600), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _prompts.length) {
          setState(() {
            _currentIndex++;
            _hasSpoken = false;
          });
        } else {
          widget.onComplete();
        }
      });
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const MiloAvatar(size: 80, mood: MiloMood.happy),
                const SizedBox(height: 16),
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
                  _isListening
                      ? 'Listening to you... 🎙️'
                      : _hasSpoken
                          ? 'Super clear speech! ⭐⭐⭐'
                          : 'Tap mic & read aloud! 🗣️',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: _hasSpoken ? AppColors.mint : AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
