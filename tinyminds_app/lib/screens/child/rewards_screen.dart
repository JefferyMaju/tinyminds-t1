import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/common/tm_button.dart';
import '../../api/mock_api.dart';
import '../../models/badge.dart';

final _badgesProvider = FutureProvider((_) => MockApi.getBadges());

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  void _showBadgeDialog(BuildContext context, AppBadge badge, bool locked) {
    final c = Color(badge.color);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            // Badge Avatar
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: locked ? const Color(0xFFEEEEEE) : c.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: locked ? AppColors.line : c,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (locked ? AppColors.inkSoft : c).withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: locked
                    ? const Icon(Icons.lock_rounded, color: AppColors.inkSoft, size: 40)
                    : Text(badge.icon, style: const TextStyle(fontSize: 44)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              badge.title,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: (locked ? AppColors.inkSoft : AppColors.mint).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                locked ? '🔒 LOCKED BADGE' : '🏆 EARNED BADGE',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: locked ? AppColors.inkSoft : AppColors.mint,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              locked ? 'How to unlock this badge:' : 'Achievement Unlocked:',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                badge.how,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (locked) ...[
              TmButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/child/play');
                },
                child: const Text('Play Quests to Unlock 🚀'),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.sun.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('⭐', style: TextStyle(fontSize: 18)),
                    SizedBox(width: 6),
                    Text(
                      '+50 Stars Awarded',
                      style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TmButton(
                variant: TmButtonVariant.mint,
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Awesome! 🎉'),
              ),
            ],
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badgesAsync = ref.watch(_badgesProvider);
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('My Rewards 🏆', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
      ),
      body: badgesAsync.when(
        data: (badges) {
          final earned = badges.where((b) => b.earned).toList();
          final locked = badges.where((b) => !b.earned).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                '${earned.length} Badges Earned! 🌟',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: primary),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap any badge to see your trophies & unlock secrets!',
                style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
                children: earned
                    .map((b) => _BadgeTile(
                          badge: b,
                          onTap: () => _showBadgeDialog(context, b, false),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),
              const Text(
                'Keep going to unlock… 🔒',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
                children: locked
                    .map((b) => _BadgeTile(
                          badge: b,
                          locked: true,
                          onTap: () => _showBadgeDialog(context, b, true),
                        ))
                    .toList(),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final AppBadge badge;
  final bool locked;
  final VoidCallback onTap;

  const _BadgeTile({
    required this.badge,
    required this.onTap,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = Color(badge.color);
    return TmCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      borderColor: locked ? AppColors.line.withValues(alpha: 0.5) : c.withValues(alpha: 0.4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: locked ? const Color(0xFFEEEEEE) : c.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: locked
                  ? const Icon(Icons.lock_outline_rounded, color: AppColors.inkSoft, size: 24)
                  : Text(badge.icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 11,
              color: locked ? AppColors.inkSoft : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
