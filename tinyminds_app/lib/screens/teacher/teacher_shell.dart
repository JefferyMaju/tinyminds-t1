import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';

class TeacherShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const TeacherShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.line, width: 3)),
        ),
        child: SafeArea(
          top: false,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _Tab(icon: '🏠', label: 'Dashboard', index: 0, shell: shell),
          ]),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String icon, label;
  final int index;
  final StatefulNavigationShell shell;
  const _Tab({required this.icon, required this.label, required this.index, required this.shell});

  @override
  Widget build(BuildContext context) {
    final on = shell.currentIndex == index;
    return GestureDetector(
      onTap: () => shell.goBranch(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 26)),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: on ? AppColors.sky : AppColors.inkSoft)),
        ]),
      ),
    );
  }
}
