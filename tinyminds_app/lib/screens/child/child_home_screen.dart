import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/common/tm_button.dart';
import '../../providers/child_provider.dart';
import '../../providers/app_settings_provider.dart';
import '../../models/domain.dart';

class ChildHomeScreen extends ConsumerStatefulWidget {
  const ChildHomeScreen({super.key});
  @override
  ConsumerState<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends ConsumerState<ChildHomeScreen> {
  int _miloMoodIndex = 0;
  bool _chestOpened = false;

  final List<MiloMood> _moods = [
    MiloMood.cheer,
    MiloMood.happy,
    MiloMood.think,
    MiloMood.listen,
  ];

  final List<String> _miloQuotes = [
    'You are a superstar today! Ready for an adventure? ✨',
    'I love practicing reading and words with you! 📚',
    'Your brain is super strong! Let\'s earn stars! ⭐',
    'High five! Let\'s go play fun games together! 🚀',
  ];

  @override
  void initState() {
    super.initState();
    ref.read(childStateProvider.notifier).load();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _tapMilo() {
    setState(() {
      _miloMoodIndex = (_miloMoodIndex + 1) % _moods.length;
    });
  }

  void _openChest(BuildContext context) {
    if (_chestOpened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You already opened today\'s Star Chest! Come back tomorrow for more! 🌟'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _chestOpened = true);
    ref.read(childStateProvider.notifier).update((c) => c.copyWith(stars: c.stars + 15));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const Text('🎁', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            const Text(
              'Daily Star Chest Opened! 🎉',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.grape),
            ),
            const SizedBox(height: 8),
            const Text(
              'You found +15 bonus stars for logging in today!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.inkSoft, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.sun.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('⭐', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 8),
                  Text('+15 Stars Added', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TmButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Awesome! 🚀'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final childAsync = ref.watch(childStateProvider);
    final profileAsync = ref.watch(profileProvider);
    final buddy = settings.buddy;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context, childAsync, buddy, profileAsync),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Interactive Milo Speech Bubble
                GestureDetector(
                  onTap: _tapMilo,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.sun.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.sun.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Text('💬', style: TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _miloQuotes[_miloMoodIndex],
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.ink),
                          ),
                        ),
                        const Text('👉 Tap Milo!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.grape)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Daily Quests Card
                const Text('Daily Missions 🎯', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink)),
                const SizedBox(height: 10),
                TmCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _MissionRow(
                        icon: '📖',
                        title: 'Play Word Explorer Quest',
                        reward: '+10 ⭐',
                        completed: false,
                        onTap: () => context.push('/child/activity/word-explorer'),
                      ),
                      const Divider(height: 20, color: AppColors.line),
                      _MissionRow(
                        icon: '🧠',
                        title: 'Complete 1 Memory Match',
                        reward: '+10 ⭐',
                        completed: false,
                        onTap: () => context.push('/child/activity/memory-quest'),
                      ),
                      const Divider(height: 20, color: AppColors.line),
                      _MissionRow(
                        icon: '🗣️',
                        title: 'Practice with Echo Star',
                        reward: '+10 ⭐',
                        completed: false,
                        onTap: () => context.push('/child/activity/talk-time'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Daily Mystery Star Chest Card
                GestureDetector(
                  onTap: () => _openChest(context),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFB300), Color(0xFFFF8F00)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFB300).withValues(alpha: 0.35),
                          offset: const Offset(0, 6),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(_chestOpened ? '✨' : '🎁', style: const TextStyle(fontSize: 44)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _chestOpened ? 'Star Chest Claimed! ⭐' : 'Daily Mystery Chest 🎁',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                              Text(
                                _chestOpened ? 'Come back tomorrow for +15 stars!' : 'Tap to open today\'s reward chest!',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            _chestOpened ? 'Done ✔️' : 'OPEN ✨',
                            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFFF8F00), fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Play Games Carousel
                const Text('Adventure Quick Play 🎮', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _QuickGameTile(
                        title: 'Memory Match',
                        icon: '🧠',
                        domain: 'Memory',
                        color: AppColors.mint,
                        onTap: () => context.push('/child/activity/memory-quest'),
                      ),
                      _QuickGameTile(
                        title: 'Sound Detective',
                        icon: '👂',
                        domain: 'Listening',
                        color: AppColors.sky,
                        onTap: () => context.push('/child/activity/sound-detective'),
                      ),
                      _QuickGameTile(
                        title: 'Word Builder',
                        icon: '✏️',
                        domain: 'Writing',
                        color: AppColors.coral,
                        onTap: () => context.push('/child/activity/word-builder'),
                      ),
                      _QuickGameTile(
                        title: 'Echo Star',
                        icon: '🗣️',
                        domain: 'Speaking',
                        color: AppColors.grape,
                        onTap: () => context.push('/child/activity/talk-time'),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AsyncValue child, String buddy, AsyncValue profile) {
    final palette = MiloThemePalette.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.gradient,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              // Greeting + buddy
              Row(
                children: [
                  Expanded(
                    child: child.when(
                      data: (c) => Text(
                        '${_greeting()}, ${c.name}! 👋\nReady to learn today?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      loading: () => Text(
                        '${_greeting()}, Alex! 👋\nReady to learn today?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      error: (_, _) => const Text(
                        'Hi there! 👋\nReady to learn today?',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: _tapMilo,
                    child: MiloAvatar(size: 85, buddy: buddy, mood: _moods[_miloMoodIndex]),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Stats bar
              child.when(
                data: (c) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatPill(label: 'Stars', value: '${c.stars}', icon: '⭐'),
                    _StatPill(label: 'Adventures', value: '${c.adventuresDone}', icon: '🗺️'),
                    _StatPill(label: 'Streak', value: '${c.streak} days', icon: '🔥'),
                  ],
                ),
                loading: () => const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatPill(label: 'Stars', value: '120', icon: '⭐'),
                    _StatPill(label: 'Adventures', value: '23', icon: '🗺️'),
                    _StatPill(label: 'Streak', value: '7 days', icon: '🔥'),
                  ],
                ),
                error: (_, _) => const SizedBox(),
              ),
              const SizedBox(height: 20),

              // Today's Adventure Quick-play card
              TmCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text('⚡', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 8),
                        Text(
                          "Today's Adventure",
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    profile.when(
                      data: (p) {
                        final domain = domainById(p.focus);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${domain.icon} ${domain.childLabel}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.grape),
                            ),
                            const SizedBox(height: 4),
                            Text(p.focusNote, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
                            const SizedBox(height: 14),
                            TmButton(
                              onPressed: () => context.push('/child/activity/word-explorer'),
                              child: const Text("Let's Go! 🚀"),
                            ),
                          ],
                        );
                      },
                      loading: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('📖 Reading Quest',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.grape)),
                          const SizedBox(height: 4),
                          const Text('Building reading confidence with fun word games.',
                              style: TextStyle(color: AppColors.inkSoft, fontSize: 13)),
                          const SizedBox(height: 14),
                          TmButton(
                            onPressed: () => context.push('/child/activity/word-explorer'),
                            child: const Text("Let's Go! 🚀"),
                          ),
                        ],
                      ),
                      error: (_, _) => TmButton(
                        onPressed: () => context.go('/child/play'),
                        child: const Text("Play now 🎮"),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label, value, icon;
  const _StatPill({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _MissionRow extends StatelessWidget {
  final String icon, title, reward;
  final bool completed;
  final VoidCallback onTap;

  const _MissionRow({
    required this.icon,
    required this.title,
    required this.reward,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: completed ? AppColors.inkSoft : AppColors.ink,
                decoration: completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: completed ? AppColors.mint.withValues(alpha: 0.2) : AppColors.sun.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              completed ? 'Claimed ✔️' : reward,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11,
                color: completed ? AppColors.mint : AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickGameTile extends StatelessWidget {
  final String title, icon, domain;
  final Color color;
  final VoidCallback onTap;

  const _QuickGameTile({
    required this.title,
    required this.icon,
    required this.domain,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.ink),
            ),
            const SizedBox(height: 2),
            Text(
              domain,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 10, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

