import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/tm_card.dart';
import '../../providers/child_provider.dart';
import '../../models/activity.dart';
import '../../api/mock_api.dart';
import '../../models/domain.dart';

final _recommendProvider = FutureProvider((ref) async {
  final profile = await ref.watch(profileProvider.future);
  return MockApi.getRecommendations(profile);
});

class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key});

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> {
  String _selectedCategory = 'all';

  final List<Map<String, String>> _categories = const [
    {'id': 'all', 'label': 'All Games 🎮'},
    {'id': 'memory', 'label': 'Memory 🧠'},
    {'id': 'listening', 'label': 'Listening 👂'},
    {'id': 'speaking', 'label': 'Speaking 🗣️'},
    {'id': 'reading', 'label': 'Reading 📖'},
    {'id': 'writing', 'label': 'Writing ✏️'},
  ];

  void _showLockedDialog(BuildContext context, Activity activity) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Text('🔒', style: TextStyle(fontSize: 26)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                activity.title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activity.tagline,
              style: const TextStyle(color: AppColors.inkSoft, fontSize: 14),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '🌟 Complete ${activity.unlockIn ?? 1} more level in reading to unlock this quest!',
                style: TextStyle(fontWeight: FontWeight.w700, color: Theme.of(ctx).colorScheme.primary, fontSize: 13),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Got it! 👍', style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(ctx).colorScheme.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recAsync = ref.watch(_recommendProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Choose Your Adventure 🎮',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
      ),
      body: recAsync.when(
        data: (rec) {
          final primary = rec['primary'] as Activity;

          // Filter activities based on selected category
          List<Activity> displayedActivities = kActivities;
          if (_selectedCategory != 'all') {
            displayedActivities = kActivities.where((a) => a.domain == _selectedCategory).toList();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              // Category Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategory == cat['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 12),
                      child: FilterChip(
                        label: Text(cat['label']!),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            _selectedCategory = cat['id']!;
                          });
                        },
                        selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                        checkmarkColor: Theme.of(context).colorScheme.primary,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: isSelected ? Theme.of(context).colorScheme.primary : AppColors.inkSoft,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected ? Theme.of(context).colorScheme.primary : AppColors.line,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),

              // Recommended card (if viewing all)
              if (_selectedCategory == 'all') ...[
                _ActivityCard(
                  activity: primary,
                  featured: true,
                  onTap: () => context.push('/child/activity/${primary.id}'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'More Activities',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink),
                ),
                const SizedBox(height: 10),
              ],

              // Activities List
              ...displayedActivities.map((a) {
                if (_selectedCategory == 'all' && a.id == primary.id) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ActivityCard(
                    activity: a,
                    onTap: () {
                      if (a.locked) {
                        _showLockedDialog(context, a);
                      } else {
                        context.push('/child/activity/${a.id}');
                      }
                    },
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

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final bool featured;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.activity,
    required this.onTap,
    this.featured = false,
  });

  @override
  Widget build(BuildContext context) {
    final domColor = Color(kDomains.firstWhere((d) => d.id == activity.domain, orElse: () => kDomains[0]).color);
    final primary = Theme.of(context).colorScheme.primary;

    return TmCard(
      onTap: onTap,
      borderColor: featured ? primary : null,
      padding: EdgeInsets.all(featured ? 20 : 16),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: domColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(activity.icon, style: const TextStyle(fontSize: 30)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (featured)
                  Text(
                    'RECOMMENDED FOR TODAY ⚡',
                    style: TextStyle(
                      color: primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                Text(
                  activity.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: featured ? 18 : 16,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  activity.tagline,
                  style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _Chip('Level ${activity.level}', AppColors.grape),
                    const SizedBox(width: 6),
                    _Chip('${activity.mins} min', AppColors.mint),
                    const SizedBox(width: 6),
                    _Chip(activity.domain.toUpperCase(), domColor),
                  ],
                ),
              ],
            ),
          ),
          if (activity.locked)
            const Text('🔒', style: TextStyle(fontSize: 22))
          else
            Icon(Icons.play_circle_fill_rounded, color: domColor, size: 34),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  const _Chip(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

