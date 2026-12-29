import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/session_result.dart';
import '../common/tm_card.dart';

class TaskMemory extends StatefulWidget {
  final String activityId;
  final void Function(ActivityResult result) onComplete;
  final void Function(ActivityResult partialResult)? onMetricsChanged;

  const TaskMemory({
    super.key,
    this.activityId = 'memory-quest',
    required this.onComplete,
    this.onMetricsChanged,
  });

  @override
  State<TaskMemory> createState() => _TaskMemoryState();
}

class _CardItem {
  final int id;
  final String icon;
  final String name;
  bool isFlipped;
  bool isMatched;

  _CardItem({
    required this.id,
    required this.icon,
    required this.name,
  })  : isFlipped = false,
        isMatched = false;
}

class _TaskMemoryState extends State<TaskMemory> {
  late List<_CardItem> _cards;
  int? _firstFlippedIndex;
  bool _isProcessing = false;
  int _matchesFound = 0;
  final int _totalPairs = 3;

  late final String _sessionId;
  late final DateTime _startedAt;
  int _totalFlips = 0;
  int _wrongMatchCount = 0;
  int _gameResets = 0;
  Timer? _flipTimer;
  Timer? _completionTimer;

  @override
  void initState() {
    super.initState();
    _sessionId = const Uuid().v4();
    _startedAt = DateTime.now().toUtc();
    _initGame();
    WidgetsBinding.instance.addPostFrameCallback((_) => _emitPartialMetrics());
  }

  @override
  void dispose() {
    _flipTimer?.cancel();
    _completionTimer?.cancel();
    super.dispose();
  }

  ActivityResult _buildResult(ActivityCompletionStatus status) {
    final now = DateTime.now().toUtc();
    final totalPairAttempts = _matchesFound + _wrongMatchCount;
    final successRate = totalPairAttempts > 0
        ? double.parse(((_matchesFound / totalPairAttempts) * 100).toStringAsFixed(1))
        : 0.0;

    return ActivityResult(
      id: _sessionId,
      activityId: widget.activityId,
      domain: 'memory',
      difficultyLevel: 1,
      startedAt: _startedAt,
      endedAt: now,
      completionStatus: status,
      totalItems: _totalPairs,
      correctCount: _matchesFound,
      firstTryCorrectCount: 0,
      wrongCount: _wrongMatchCount,
      attemptsPerItem: null,
      domainData: {
        'totalFlips': _totalFlips,
        'totalPairAttempts': totalPairAttempts,
        'pairsMatched': _matchesFound,
        'wrongMatches': _wrongMatchCount,
        'matchSuccessRate': successRate,
        'gameResets': _gameResets,
      },
    );
  }

  void _emitPartialMetrics() {
    widget.onMetricsChanged?.call(_buildResult(ActivityCompletionStatus.abandoned));
  }

  void _initGame({bool isReset = false}) {
    if (isReset) {
      _gameResets++;
    }
    final icons = [
      {'icon': '🦊', 'name': 'Milo'},
      {'icon': '🚀', 'name': 'Rocket'},
      {'icon': '⭐', 'name': 'Star'},
    ];

    List<_CardItem> list = [];
    int idCounter = 0;
    for (var item in icons) {
      list.add(_CardItem(id: idCounter++, icon: item['icon']!, name: item['name']!));
      list.add(_CardItem(id: idCounter++, icon: item['icon']!, name: item['name']!));
    }
    list.shuffle();
    _cards = list;
    _firstFlippedIndex = null;
    _isProcessing = false;
    _matchesFound = 0;
    if (isReset) {
      _emitPartialMetrics();
    }
  }

  void _onCardTap(int index) {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched) {
      return;
    }

    _totalFlips++;
    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstFlippedIndex == null) {
      _firstFlippedIndex = index;
      _emitPartialMetrics();
    } else {
      final firstIdx = _firstFlippedIndex!;
      _firstFlippedIndex = null;
      _isProcessing = true;

      if (_cards[firstIdx].icon == _cards[index].icon) {
        // Matched!
        setState(() {
          _cards[firstIdx].isMatched = true;
          _cards[index].isMatched = true;
          _matchesFound++;
          _isProcessing = false;
        });
        _emitPartialMetrics();

        if (_matchesFound == _totalPairs) {
          _completionTimer = Timer(const Duration(milliseconds: 600), () {
            if (mounted) {
              final finalResult = _buildResult(ActivityCompletionStatus.completed);
              widget.onComplete(finalResult);
            }
          });
        }
      } else {
        // No match - count 1 wrong match and flip back after delay
        _wrongMatchCount++;
        _emitPartialMetrics();

        _flipTimer = Timer(const Duration(milliseconds: 900), () {
          if (mounted) {
            setState(() {
              _cards[firstIdx].isFlipped = false;
              _cards[index].isFlipped = false;
              _isProcessing = false;
            });
            _emitPartialMetrics();
          }
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Instruction & Status
        TmCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text('🧠', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Find matching pairs!',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Pairs: $_matchesFound / $_totalPairs',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.mint,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 3x2 Memory Grid
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.85,
            ),
            itemCount: _cards.length,
            itemBuilder: (context, index) {
              final card = _cards[index];
              final isRevealed = card.isFlipped || card.isMatched;

              return GestureDetector(
                onTap: () => _onCardTap(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  decoration: BoxDecoration(
                    color: card.isMatched
                        ? AppColors.mint.withValues(alpha: 0.25)
                        : isRevealed
                            ? Colors.white
                            : AppColors.grape,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: card.isMatched
                          ? AppColors.mint
                          : isRevealed
                              ? AppColors.line
                              : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.grape.withValues(alpha: isRevealed ? 0.08 : 0.25),
                        offset: const Offset(0, 4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: isRevealed
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                card.icon,
                                style: const TextStyle(fontSize: 44),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                card.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: card.isMatched ? AppColors.mint : AppColors.inkSoft,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            '❓',
                            style: TextStyle(fontSize: 34),
                          ),
                  ),
                ),
              );
            },
          ),
        ),

        // Help reset button
        Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _initGame(isReset: true)),
            icon: const Icon(Icons.refresh_rounded, color: AppColors.inkSoft, size: 18),
            label: const Text('Restart Cards 🔄', style: TextStyle(color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
