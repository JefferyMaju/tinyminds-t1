import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/milo/milo_avatar.dart';
import '../../widgets/common/tm_card.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/child_provider.dart';

class ChildSettingsScreen extends ConsumerWidget {
  const ChildSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final childAsync = ref.watch(childStateProvider);

    void toggle(String key) => notifier.toggle(key);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: const Text('My Profile 👤', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          // Child card
          childAsync.when(
            data: (c) => TmCard(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                MiloAvatar(size: 80, buddy: settings.buddy),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.ink)),
                  Text('Age ${c.age} · ${c.grade}', style: const TextStyle(color: AppColors.inkSoft, fontSize: 14)),
                  Text('Member since ${c.joined}', style: const TextStyle(color: AppColors.inkSoft, fontSize: 12)),
                ]),
              ]),
            ),
            loading: () => const CircularProgressIndicator(), error: (_, _) => const SizedBox(),
          ),
          const SizedBox(height: 20),
          // Buddy picker
          const Text('Choose your buddy', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: ['milo', 'pip', 'tango', 'nova'].map((b) {
            final on = settings.buddy == b;
            final primary = Theme.of(context).colorScheme.primary;
            return GestureDetector(
              onTap: () => notifier.setBuddy(b),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: on ? primary : Colors.transparent, width: 4),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(children: [
                  MiloAvatar(size: 66, buddy: b, animate: false),
                  const SizedBox(height: 4),
                  Text(b[0].toUpperCase() + b.substring(1), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: on ? primary : AppColors.inkSoft)),
                ]),
              ),
            );
          }).toList()),
          const SizedBox(height: 20),
          // Accessibility toggles
          const Text('Accessibility', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink)),
          const SizedBox(height: 10),
          TmCard(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _Toggle(label: '🔊 Sound effects', on: settings.sound,        onChanged: (_) => toggle('sound')),
              _Toggle(label: '📖 Easy-reading font', on: settings.easyFont, onChanged: (_) => toggle('easyFont')),
              _Toggle(label: '🔤 Bigger text',    on: settings.bigText,     onChanged: (_) => toggle('bigText')),
              _Toggle(label: '🌗 High contrast',  on: settings.highContrast,onChanged: (_) => toggle('highContrast')),
              _Toggle(label: '🎭 Reduce motion',  on: settings.reduceMotion,onChanged: (_) => toggle('reduceMotion')),
            ]),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => context.go('/welcome'),
            child: const Center(child: Text('Switch account', style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.w800, fontSize: 15))),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;
  const _Toggle({required this.label, required this.on, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.ink))),
        Switch(value: on, onChanged: onChanged, activeThumbColor: AppColors.grape),
      ]),
    );
  }
}

