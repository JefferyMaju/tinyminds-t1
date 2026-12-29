import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/activity.dart';
import '../../models/session_result.dart';
import '../../providers/child_provider.dart';
import '../../providers/activity_results_provider.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../widgets/common/tm_button.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/activities/task_memory.dart';
import '../../widgets/activities/task_listening.dart';
import '../../widgets/activities/task_speaking.dart';
import '../../widgets/activities/task_reading.dart';
import '../../widgets/activities/task_writing.dart';
import '../../widgets/activities/task_sequence_star.dart';
import '../../widgets/activities/task_word_explorer.dart';
import '../../widgets/activities/task_letter_tracer.dart';
import '../../widgets/activities/task_listen_catch.dart';
import '../../widgets/activities/task_rhyme_hero.dart';

class ActivitySessionScreen extends ConsumerStatefulWidget {
  final String activityId;
  const ActivitySessionScreen({super.key, required this.activityId});

  @override
  ConsumerState<ActivitySessionScreen> createState() => _ActivitySessionScreenState();
}

class _ActivitySessionScreenState extends ConsumerState<ActivitySessionScreen> {
  bool _isFinished = false;
  bool _isExiting = false;
  late Activity _activity;
  late DateTime _sessionStartTime;
  ActivityResult? _currentMetrics;
  ActivityResult? _savedResult;

  @override
  void initState() {
    super.initState();
    _activity = activityById(widget.activityId);
    _sessionStartTime = DateTime.now().toUtc();
    _currentMetrics = ActivityResult(
      id: const Uuid().v4(),
      activityId: widget.activityId,
      domain: _activity.domain,
      difficultyLevel: 1,
      startedAt: _sessionStartTime,
      endedAt: _sessionStartTime,
      completionStatus: ActivityCompletionStatus.abandoned,
      totalItems: 3,
    );
  }

  void _onMetricsChanged(ActivityResult partialResult) {
    if (_isFinished || _isExiting) return;
    _currentMetrics = partialResult;
  }

  void _onGameComplete(ActivityResult result) {
    if (_savedResult != null) return; // Prevent duplicate saves

    final completedResult = result.copyWith(
      completionStatus: ActivityCompletionStatus.completed,
      endedAt: DateTime.now().toUtc(),
    );
    _savedResult = completedResult;
    _currentMetrics = completedResult;

    // Save to in-memory provider history
    ref.read(activityResultsProvider.notifier).addResult(completedResult);

    // Add stars & increment adventures in global Riverpod state
    ref.read(childStateProvider.notifier).update((c) => c.copyWith(
          stars: c.stars + 20,
          adventuresDone: c.adventuresDone + 1,
        ));

    setState(() {
      _isFinished = true;
    });
  }

  void _handleExit() {
    if (_isExiting) return;
    _isExiting = true;

    if (!_isFinished && _savedResult == null) {
      final now = DateTime.now().toUtc();
      final elapsed = now.difference(_sessionStartTime).inSeconds;
      final abandonedResult = (_currentMetrics ??
              ActivityResult(
                id: const Uuid().v4(),
                activityId: widget.activityId,
                domain: _activity.domain,
                difficultyLevel: 1,
                startedAt: _sessionStartTime,
                endedAt: now,
                totalItems: 3,
              ))
          .copyWith(
        completionStatus: ActivityCompletionStatus.abandoned,
        endedAt: now,
        durationSeconds: elapsed,
      );

      _savedResult = abandonedResult;
      ref.read(activityResultsProvider.notifier).addResult(abandonedResult);
    }

    if (mounted) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        try {
          context.pop();
        } catch (_) {}
      }
    }
  }

  Widget _buildGameWidget() {
    switch (_activity.id) {
      // Memory domain
      case 'memory-quest':
        return TaskMemory(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );
      case 'sequence-star':
        return TaskSequenceStar(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );

      // Listening domain
      case 'sound-detective':
        return TaskListening(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );
      case 'listen-catch':
        return TaskListenCatch(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );

      // Speaking domain
      case 'talk-time':
        return TaskSpeaking(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );
      case 'rhyme-hero':
        return TaskRhymeHero(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );

      // Writing domain
      case 'word-builder':
        return TaskWriting(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );
      case 'letter-tracer':
        return TaskLetterTracer(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );

      // Reading domain
      case 'word-explorer':
        return TaskWordExplorer(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );
      case 'story-quest':
        return TaskReading(
          activityId: _activity.id,
          onComplete: _onGameComplete,
          onMetricsChanged: _onMetricsChanged,
        );

      // Domain-based fallback
      default:
        switch (_activity.domain) {
          case 'memory':
            return TaskMemory(
              activityId: _activity.id,
              onComplete: _onGameComplete,
              onMetricsChanged: _onMetricsChanged,
            );
          case 'listening':
            return TaskListening(
              activityId: _activity.id,
              onComplete: _onGameComplete,
              onMetricsChanged: _onMetricsChanged,
            );
          case 'speaking':
            return TaskSpeaking(
              activityId: _activity.id,
              onComplete: _onGameComplete,
              onMetricsChanged: _onMetricsChanged,
            );
          case 'writing':
            return TaskWriting(
              activityId: _activity.id,
              onComplete: _onGameComplete,
              onMetricsChanged: _onMetricsChanged,
            );
          case 'reading':
          default:
            return TaskReading(
              activityId: _activity.id,
              onComplete: _onGameComplete,
              onMetricsChanged: _onMetricsChanged,
            );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleExit();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, size: 28, color: AppColors.ink),
            onPressed: _handleExit,
          ),
          title: Text(
            '${_activity.icon} ${_activity.title}',
            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 18),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.sun.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('⭐', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 4),
                  Text('+20', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _isFinished ? _buildFinishView() : _buildGameWidget(),
          ),
        ),
      ),
    );
  }

  Widget _buildFinishView() {
    final result = _savedResult;
    final durationSecs = result?.durationSeconds ?? 0;
    final mins = durationSecs ~/ 60;
    final secs = durationSecs % 60;
    final durationStr = mins > 0 ? '${mins}m ${secs}s' : '${secs}s';

    final primary = Theme.of(context).colorScheme.primary;

    return Center(
      child: SingleChildScrollView(
        child: TmCard(
          padding: const EdgeInsets.all(24),
          borderColor: primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MiloAvatar(size: 100, mood: MiloMood.cheer),
              const SizedBox(height: 16),
              Text(
                'Quest Complete! 🎉',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: primary),
              ),
              const SizedBox(height: 8),
              Text(
                'Awesome job playing ${_activity.title}!\nYou earned 20 bonus stars and boosted your ${_activity.domain} skills!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.inkSoft, height: 1.4),
              ),
              const SizedBox(height: 16),

              // Genuine Stats Card
              if (result != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('⏱️ Time', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(durationStr, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
                        ],
                      ),
                      if (result.domain == 'memory') ...[
                        Column(
                          children: [
                            const Text('🃏 Pairs', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.correctCount}/${result.totalItems}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('🎯 Accuracy', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.accuracyPercent ?? 0}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.mint)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('⚡ Efficiency', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.matchSuccessRate ?? 0}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.coral)),
                          ],
                        ),
                      ] else if (result.domain == 'speaking') ...[
                        Column(
                          children: [
                            const Text('🎙️ Prompts', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.domainData['recordingStartedCount'] ?? 0}/${result.totalItems}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('🌟 Engagement', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${((result.micEngagementRate ?? 0) * 100).toInt()}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.grape)),
                          ],
                        ),
                      ] else ...[
                        Column(
                          children: [
                            const Text('✅ Correct', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.correctCount}/${result.totalItems}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('🎯 Accuracy', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.accuracyPercent ?? 0}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.mint)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('⚡ Efficiency', style: TextStyle(fontSize: 12, color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${result.attemptEfficiencyPercent ?? 0}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.coral)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.sun.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.sun, width: 2),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('⭐', style: TextStyle(fontSize: 28)),
                    SizedBox(width: 10),
                    Text(
                      '+20 Stars Earned!',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.ink),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TmButton(
                onPressed: () {
                  setState(() {
                    _isFinished = false;
                    _savedResult = null;
                    _isExiting = false;
                    _sessionStartTime = DateTime.now().toUtc();
                    _currentMetrics = null;
                  });
                },
                variant: TmButtonVariant.mint,
                child: const Text('Play Again 🔄'),
              ),
              const SizedBox(height: 10),
              TmButton(
                onPressed: () {
                  context.go('/child/play');
                },
                child: const Text('Back to Adventures 🗺️'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

