import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../widgets/common/tm_card.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = [
      _Role(
        id: 'child',
        icon: '🧒',
        title: "I'm a kid",
        sub: 'Play games and go on adventures',
        color: AppColors.grape,
        route: '/child/home',
      ),
      _Role(
        id: 'parent',
        icon: '🏡',
        title: "I'm a parent",
        sub: "Follow your child's learning journey",
        color: AppColors.mint,
        route: '/parent/login',
      ),
      _Role(
        id: 'teacher',
        icon: '🧑‍🏫',
        title: "I'm a teacher",
        sub: 'Support your students in class',
        color: AppColors.sky,
        route: '/teacher/login',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 30),
              const MiloAvatar(size: 110, mood: MiloMood.happy),
              const SizedBox(height: 20),
              Text(
                'Welcome to TinyMinds',
                style: Theme.of(context).textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Fun games that grow with you.\nWho is using the app today?',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.inkSoft,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ...roles.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TmCard(
                      onTap: () => context.go(r.route),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: r.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                r.icon,
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.sub,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppColors.inkSoft),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '→',
                            style: TextStyle(
                              fontSize: 26,
                              color: r.color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Role {
  final String id, icon, title, sub, route;
  final Color color;
  const _Role({
    required this.id,
    required this.icon,
    required this.title,
    required this.sub,
    required this.color,
    required this.route,
  });
}
