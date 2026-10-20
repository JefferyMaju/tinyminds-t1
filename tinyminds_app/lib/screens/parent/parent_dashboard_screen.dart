import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/common/progress_bar.dart';
import '../../providers/child_provider.dart';
import '../../models/domain.dart';

class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childAsync = ref.watch(childStateProvider);
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 120,
          pinned: true,
          backgroundColor: AppColors.mint,
          flexibleSpace: FlexibleSpaceBar(
            title: const Text('Parent Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
          ),
          actions: [
            TextButton(
              onPressed: () => context.go('/welcome'),
              child: const Text('Switch', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Child info
            childAsync.when(
              data: (c) => TmCard(
                borderColor: AppColors.mint.withValues(alpha: 0.4),
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Text(c.avatar, style: const TextStyle(fontSize: 42)),
                  const SizedBox(width: 14),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.ink)),
                    Text('Age ${c.age} · ${c.grade}', style: const TextStyle(color: AppColors.inkSoft, fontSize: 14)),
                    Text('🔥 ${c.streak}-day streak  |  ⭐ ${c.stars} stars', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ]),
                ]),
              ),
              loading: () => const CircularProgressIndicator(), error: (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 20),
            // Domain scores
            const Text("This Week's Learning Profile", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink)),
            const SizedBox(height: 12),
            profileAsync.when(
              data: (profile) => Column(
                children: kDomains.map((d) {
                  final score = profile.scores[d.id] ?? 50;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TmProgressBar(
                      value: score.toDouble(),
                      tone: AppColors.bandTone(score),
                      label: '${d.icon} ${d.label}',
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(), error: (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 24),
            // Quick actions
            const Text("Quick Actions", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _ActionCard(icon: '📋', title: 'Fill Survey', sub: 'Update your observations', color: AppColors.mint, onTap: () {})),
              const SizedBox(width: 10),
              Expanded(child: _ActionCard(icon: '📈', title: 'View Report', sub: "See this week's summary",  color: AppColors.grape, onTap: () {})),
            ]),
          ])),
        ),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String icon, title, sub;
  final Color color;
  final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.title, required this.sub, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TmCard(
      onTap: onTap,
      borderColor: color.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(icon, style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
        Text(sub,   style: const TextStyle(color: AppColors.inkSoft, fontSize: 12)),
      ]),
    );
  }
}
