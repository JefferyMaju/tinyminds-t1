import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/common/progress_bar.dart';
import '../../api/mock_api.dart';
import '../../models/student.dart';
import '../../models/domain.dart';

final _studentsProvider = FutureProvider((_) => MockApi.getStudents());

class TeacherDashboardScreen extends ConsumerWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(_studentsProvider);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 120, pinned: true, backgroundColor: AppColors.sky,
          flexibleSpace: const FlexibleSpaceBar(
            title: Text('Teacher Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          actions: [
            TextButton(onPressed: () => context.go('/welcome'),
              child: const Text('Switch', style: TextStyle(color: Colors.white))),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(delegate: SliverChildListDelegate([
            const Text('My Students', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.ink)),
            const SizedBox(height: 14),
            studentsAsync.when(
              data: (students) => Column(
                children: students.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _StudentCard(student: s),
                )).toList(),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ])),
        ),
      ]),
    );
  }
}

class _StudentCard extends StatelessWidget {
  final Student student;
  const _StudentCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final lowestDomain = kDomains.reduce((a, b) => (student.scores[a.id] ?? 70) < (student.scores[b.id] ?? 70) ? a : b);
    final lowestScore  = student.scores[lowestDomain.id] ?? 50;
    return TmCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(student.avatar, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(student.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink)),
            Text('${student.grade} · Last active: ${student.last}', style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: student.observed ? AppColors.mint.withValues(alpha: 0.12) : AppColors.line,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(student.observed ? 'Surveyed ✓' : 'No survey',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: student.observed ? AppColors.mint : AppColors.inkSoft)),
          ),
        ]),
        const SizedBox(height: 12),
        Text('${lowestDomain.icon} Needs support: ${lowestDomain.label} — ${AppColors.bandLabel(lowestScore)}',
          style: TextStyle(color: AppColors.bandTone(lowestScore), fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 8),
        TmProgressBar(value: lowestScore.toDouble(), tone: AppColors.bandTone(lowestScore)),
      ]),
    );
  }
}
