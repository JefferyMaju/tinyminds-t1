import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/common/progress_bar.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../providers/child_provider.dart';
import '../../models/domain.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  String _getRankTitle(int score) {
    if (score >= 80) return 'Superstar ⭐';
    if (score >= 65) return 'Hero in Training 🚀';
    if (score >= 50) return 'Rising Explorer 🌱';
    return 'Magic Learner ✨';
  }

  int _getStarCount(int score) {
    if (score >= 80) return 5;
    if (score >= 65) return 4;
    if (score >= 50) return 3;
    if (score >= 35) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final childAsync = ref.watch(childStateProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('My Superpowers ⚡', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
      ),
      body: profileAsync.when(
        data: (profile) {
          final primary = Theme.of(context).colorScheme.primary;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              // Cheerful Mascot Banner
              TmCard(
                padding: const EdgeInsets.all(18),
                borderColor: primary,
                child: Row(
                  children: [
                    const MiloAvatar(size: 70, mood: MiloMood.cheer),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          childAsync.when(
                            data: (c) => Text(
                              'Superpowers of ${c.name}! 🌟',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: primary),
                            ),
                            loading: () => Text('My Superpowers 🌟',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: primary)),
                            error: (_, _) => Text('My Superpowers 🌟',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: primary)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Every game you play makes your brain and voice stronger!',
                            style: TextStyle(color: AppColors.inkSoft, fontSize: 13, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            const Text('Superpower Skills Map',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19, color: AppColors.ink)),
            const SizedBox(height: 6),
            const Text(
              'Train your superpowers to earn more stars and badges!',
              style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
            ),
            const SizedBox(height: 14),

            // Superpower Cards
            ...kDomains.map((d) {
              final score = profile.scores[d.id] ?? 50;
              final stars = _getStarCount(score);
              final rankTitle = _getRankTitle(score);
              final domColor = Color(d.color);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TmCard(
                  padding: const EdgeInsets.all(16),
                  borderColor: domColor.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: domColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(d.icon, style: const TextStyle(fontSize: 24)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.superpower,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  rankTitle,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: domColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Star rating
                          Row(
                            children: List.generate(5, (index) {
                              return Text(
                                index < stars ? '⭐' : '⚪',
                                style: TextStyle(fontSize: index < stars ? 14 : 10),
                              );
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TmProgressBar(
                        value: score.toDouble(),
                        tone: domColor,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Power Level: $score% ⚡',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/child/play'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: domColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Train Power',
                                    style: TextStyle(color: domColor, fontSize: 11, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.arrow_forward_rounded, size: 13, color: domColor),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
