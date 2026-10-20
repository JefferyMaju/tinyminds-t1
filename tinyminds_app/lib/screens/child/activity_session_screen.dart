import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../models/activity.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../widgets/common/tm_button.dart';
import '../../widgets/common/tm_card.dart';
import '../../providers/child_provider.dart';
import '../../widgets/activities/task_memory.dart';
import '../../widgets/activities/task_listening.dart';
import '../../widgets/activities/task_speaking.dart';
import '../../widgets/activities/task_reading.dart';
import '../../widgets/activities/task_writing.dart';

class ActivitySessionScreen extends ConsumerStatefulWidget {
  final String activityId;
  const ActivitySessionScreen({super.key, required this.activityId});

  @override
  ConsumerState<ActivitySessionScreen> createState() => _ActivitySessionScreenState();
}

class _ActivitySessionScreenState extends ConsumerState<ActivitySessionScreen> {
  bool _isFinished = false;
  late Activity _activity;

  @override
  void initState() {
    super.initState();
    _activity = activityById(widget.activityId);
  }

  void _onGameComplete() {
    // Add stars & increment adventures in global Riverpod state
    ref.read(childStateProvider.notifier).update((c) => c.copyWith(
          stars: c.stars + 20,
          adventuresDone: c.adventuresDone + 1,
        ));

    setState(() {
      _isFinished = true;
    });
  }

  Widget _buildGameWidget() {
    switch (_activity.domain) {
      case 'memory':
        return TaskMemory(onComplete: _onGameComplete);
      case 'listening':
        return TaskListening(onComplete: _onGameComplete);
      case 'speaking':
        return TaskSpeaking(onComplete: _onGameComplete);
      case 'writing':
        return TaskWriting(onComplete: _onGameComplete);
      case 'reading':
      default:
        return TaskReading(onComplete: _onGameComplete);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, size: 28, color: AppColors.ink),
          onPressed: () => context.pop(),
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
    );
  }

  Widget _buildFinishView() {
    return Center(
      child: TmCard(
        padding: const EdgeInsets.all(24),
        borderColor: AppColors.grape,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiloAvatar(size: 100, mood: MiloMood.cheer),
            const SizedBox(height: 16),
            const Text(
              'Quest Complete! 🎉',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: AppColors.grape),
            ),
            const SizedBox(height: 8),
            Text(
              'Awesome job playing ${_activity.title}!\nYou earned 20 bonus stars and boosted your ${_activity.domain} skills!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.inkSoft, height: 1.4),
            ),
            const SizedBox(height: 20),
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
    );
  }
}
