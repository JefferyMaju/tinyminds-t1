import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';

class ChildShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const ChildShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: MiloThemePalette.of(context).line, width: 3)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _TabItem(icon: '🏠', label: 'Home',     index: 0, shell: shell),
              _TabItem(icon: '🎮', label: 'Play',     index: 1, shell: shell),
              _TabItem(icon: '🏆', label: 'Rewards',  index: 2, shell: shell),
              _TabItem(icon: '📊', label: 'Progress', index: 3, shell: shell),
              _TabItem(icon: '👤', label: 'Me',       index: 4, shell: shell),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String icon, label;
  final int index;
  final StatefulNavigationShell shell;

  const _TabItem({required this.icon, required this.label, required this.index, required this.shell});

  @override
  Widget build(BuildContext context) {
    final on = shell.currentIndex == index;
    final primary = Theme.of(context).colorScheme.primary;

    return Expanded(
      child: GestureDetector(
        onTap: () => shell.goBranch(index, initialLocation: index == shell.currentIndex),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: on ? primary.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(icon, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: on ? primary : AppColors.inkSoft)),
          ]),
        ),
      ),
    );
  }
}
