import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool sound;
  final bool bigText;
  final bool easyFont;
  final bool highContrast;
  final bool reduceMotion;
  final String buddy; // milo | pip | tango | nova

  const AppSettings({
    this.sound = true,
    this.bigText = false,
    this.easyFont = false,
    this.highContrast = false,
    this.reduceMotion = false,
    this.buddy = 'milo',
  });

  AppSettings copyWith({bool? sound, bool? bigText, bool? easyFont,
    bool? highContrast, bool? reduceMotion, String? buddy}) => AppSettings(
    sound: sound ?? this.sound, bigText: bigText ?? this.bigText,
    easyFont: easyFont ?? this.easyFont, highContrast: highContrast ?? this.highContrast,
    reduceMotion: reduceMotion ?? this.reduceMotion, buddy: buddy ?? this.buddy,
  );
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void toggle(String key) {
    state = switch (key) {
      'sound'        => state.copyWith(sound: !state.sound),
      'bigText'      => state.copyWith(bigText: !state.bigText),
      'easyFont'     => state.copyWith(easyFont: !state.easyFont),
      'highContrast' => state.copyWith(highContrast: !state.highContrast),
      'reduceMotion' => state.copyWith(reduceMotion: !state.reduceMotion),
      _              => state,
    };
  }

  void setBuddy(String id) => state = state.copyWith(buddy: id);

  Future<void> persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', state.sound);
    await prefs.setBool('bigText', state.bigText);
    await prefs.setBool('easyFont', state.easyFont);
    await prefs.setBool('highContrast', state.highContrast);
    await prefs.setBool('reduceMotion', state.reduceMotion);
    await prefs.setString('buddy', state.buddy);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppSettings(
      sound: prefs.getBool('sound') ?? true,
      bigText: prefs.getBool('bigText') ?? false,
      easyFont: prefs.getBool('easyFont') ?? false,
      highContrast: prefs.getBool('highContrast') ?? false,
      reduceMotion: prefs.getBool('reduceMotion') ?? false,
      buddy: prefs.getString('buddy') ?? 'milo',
    );
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);
