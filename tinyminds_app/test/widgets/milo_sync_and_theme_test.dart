import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tinyminds/theme/app_theme.dart';
import 'package:tinyminds/providers/app_settings_provider.dart';
import 'package:tinyminds/providers/child_provider.dart';
import 'package:tinyminds/widgets/milo/milo_avatar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Milo Dynamic Theme Palette Tests', () {
    test('Palettes define distinct primary and secondary colors for each buddy', () {
      final milo = MiloThemePalette.forBuddy('milo');
      final pip = MiloThemePalette.forBuddy('pip');
      final tango = MiloThemePalette.forBuddy('tango');
      final nova = MiloThemePalette.forBuddy('nova');
      final fallback = MiloThemePalette.forBuddy('unknown');

      // Milo (Classic Grape)
      expect(milo.primary, AppColors.grape);
      expect(milo.secondary, AppColors.mint);

      // Pip (Electric Sky Bear)
      expect(pip.primary, AppColors.sky);
      expect(pip.secondary, AppColors.mint);

      // Tango (Sunny Coral)
      expect(tango.primary, AppColors.coral);
      expect(tango.secondary, AppColors.sun);

      // Nova (Galaxy Pink)
      expect(nova.primary, AppColors.pink);
      expect(nova.secondary, AppColors.grape);

      // Fallback defaults to milo
      expect(fallback.primary, milo.primary);
    });

    test('MiloThemePalette.toExtension preserves all theme tokens', () {
      final pip = MiloThemePalette.forBuddy('pip');
      final ext = pip.toExtension();

      expect(ext.palette.primary, AppColors.sky);
      expect(ext.palette.secondary, AppColors.mint);
      expect(ext.palette.primaryDark, const Color(0xFF1E8DBE));
      expect(ext.palette.gradient.first, AppColors.sky);
    });
  });

  group('Milo Selection & Synchronization Tests', () {
    testWidgets('MiloAvatar reflects globally selected buddy from appSettingsProvider', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: MiloAvatar(size: 80),
            ),
          ),
        ),
      );
      await tester.pump();

      // Default buddy is milo
      expect(container.read(appSettingsProvider).buddy, 'milo');

      // Change buddy to pip
      await container.read(appSettingsProvider.notifier).setBuddy('pip');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(container.read(appSettingsProvider).buddy, 'pip');

      // Verify childStateProvider reactively derives the canonical buddy
      expect(container.read(childStateProvider).value?.buddy, 'pip');

      // Verify persistence was updated in mock SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('buddy'), 'pip');
    });

    testWidgets('MiloAvatar respects explicit buddy override', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: MiloAvatar(size: 80, buddy: 'tango'),
            ),
          ),
        ),
      );
      await tester.pump();

      // Explicit override displays tango even if global is milo
      expect(container.read(appSettingsProvider).buddy, 'milo');
      final avatarFinder = find.byType(MiloAvatar);
      expect(avatarFinder, findsOneWidget);
      final avatarWidget = tester.widget<MiloAvatar>(avatarFinder);
      expect(avatarWidget.buddy, 'tango');
    });
  });
}
