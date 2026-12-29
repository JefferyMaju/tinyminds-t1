import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'theme/app_theme.dart';
import 'providers/app_settings_provider.dart';
import 'screens/shared/splash_screen.dart';
import 'screens/shared/welcome_screen.dart';
import 'screens/child/child_shell.dart';
import 'screens/child/child_home_screen.dart';
import 'screens/child/play_screen.dart';
import 'screens/child/rewards_screen.dart';
import 'screens/child/progress_screen.dart';
import 'screens/child/settings_screen.dart';
import 'screens/parent/parent_shell.dart';
import 'screens/parent/parent_dashboard_screen.dart';
import 'screens/teacher/teacher_shell.dart';
import 'screens/teacher/teacher_dashboard_screen.dart';

import 'screens/parent/parent_login_screen.dart';
import 'screens/teacher/teacher_login_screen.dart';
import 'screens/child/activity_session_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: TinyMindsApp()));
}

class TinyMindsApp extends ConsumerWidget {
  const TinyMindsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final theme = AppTheme.build(
      buddy: settings.buddy,
      highContrast: settings.highContrast,
      easyFont: settings.easyFont,
      bigText: settings.bigText,
    );
    return MaterialApp.router(
      title: 'TinyMinds',
      theme: theme,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),

    // Parent Login & Dashboard
    GoRoute(path: '/parent/login', builder: (_, _) => const ParentLoginScreen()),

    // Teacher Login & Dashboard
    GoRoute(path: '/teacher/login', builder: (_, _) => const TeacherLoginScreen()),

    // Interactive Game Activity Session Route
    GoRoute(
      path: '/child/activity/:id',
      builder: (context, state) {
        final activityId = state.pathParameters['id'] ?? 'word-explorer';
        return ActivitySessionScreen(activityId: activityId);
      },
    ),

    // Child shell (tab navigation)
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => ChildShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/child/home', builder: (_, _) => const ChildHomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/child/play', builder: (_, _) => const PlayScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/child/rewards', builder: (_, _) => const RewardsScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/child/progress', builder: (_, _) => const ProgressScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/child/settings', builder: (_, _) => const ChildSettingsScreen())]),
      ],
    ),

    // Parent shell
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => ParentShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/parent/dashboard', builder: (_, _) => const ParentDashboardScreen())]),
      ],
    ),

    // Teacher shell
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => TeacherShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/teacher/dashboard', builder: (_, _) => const TeacherDashboardScreen())]),
      ],
    ),
  ],
);
