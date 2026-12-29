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

  AppSettings copyWith({
    bool? sound,
    bool? bigText,
    bool? easyFont,
    bool? highContrast,
    bool? reduceMotion,
    String? buddy,
  }) => AppSettings(
    sound: sound ?? this.sound,
    bigText: bigText ?? this.bigText,
    easyFont: easyFont ?? this.easyFont,
    highContrast: highContrast ?? this.highContrast,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    buddy: buddy ?? this.buddy,
  );
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  final AppSettings? _initial;
  AppSettingsNotifier([this._initial]);

  @override
  AppSettings build() {
    if (_initial != null) {
      return _initial;
    }
    _loadFromDisk();
    return const AppSettings();
  }

  Future<void> _loadFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loadedBuddy = prefs.getString('buddy') ?? 'milo';
      state = AppSettings(
        sound: prefs.getBool('sound') ?? true,
        bigText: prefs.getBool('bigText') ?? false,
        easyFont: prefs.getBool('easyFont') ?? false,
        highContrast: prefs.getBool('highContrast') ?? false,
        reduceMotion: prefs.getBool('reduceMotion') ?? false,
        buddy: loadedBuddy,
      );
    } catch (_) {}
  }

  void toggle(String key) {
    state = switch (key) {
      'sound'        => state.copyWith(sound: !state.sound),
      'bigText'      => state.copyWith(bigText: !state.bigText),
      'easyFont'     => state.copyWith(easyFont: !state.easyFont),
      'highContrast' => state.copyWith(highContrast: !state.highContrast),
      'reduceMotion' => state.copyWith(reduceMotion: !state.reduceMotion),
      _              => state,
    };
    persist();
  }

  Future<void> setBuddy(String id) async {
    if (state.buddy == id) return;
    state = state.copyWith(buddy: id);
    await persist();
  }

  Future<void> persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound', state.sound);
      await prefs.setBool('bigText', state.bigText);
      await prefs.setBool('easyFont', state.easyFont);
      await prefs.setBool('highContrast', state.highContrast);
      await prefs.setBool('reduceMotion', state.reduceMotion);
      await prefs.setString('buddy', state.buddy);
    } catch (_) {}
  }

  Future<void> load() async {
    await _loadFromDisk();
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

