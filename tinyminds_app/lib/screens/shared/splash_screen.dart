import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../widgets/common/progress_bar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _progress = 8;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => _progress = 100);
    });
    Future.delayed(const Duration(milliseconds: 2100), () {
      if (mounted) context.go('/welcome');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [AppColors.paper, Color(0xFFEDE7FF)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiloAvatar(size: 168, mood: MiloMood.cheer),
                  const SizedBox(height: 24),
                  Text('TinyMinds', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: AppColors.grape, fontSize: 48)),
                  const SizedBox(height: 8),
                  Text('LEARN  •  PLAY  •  GROW', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.inkSoft, letterSpacing: 6)),
                  const SizedBox(height: 32),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOut,
                    width: 210,
                    child: TmProgressBar(value: _progress, tone: AppColors.grape),
                  ),
                  const SizedBox(height: 12),
                  Text('Waking up your learning buddy…', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
