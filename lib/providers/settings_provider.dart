import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cihaza kaydedilen uygulama ayarları: tema ve ilk açılış tanıtımı.
/// shared_preferences: küçük anahtar-değer verisini telefonda saklar
/// (uygulama kapanınca kaybolmaz).
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
      : _themeMode = _readTheme(_prefs.getString(_themeKey)),
        _onboardingSeen = _prefs.getBool(_onboardingKey) ?? false;

  static const _themeKey = 'theme_mode';
  static const _onboardingKey = 'onboarding_seen';

  final SharedPreferences _prefs;
  ThemeMode _themeMode;
  bool _onboardingSeen;

  ThemeMode get themeMode => _themeMode;
  bool get onboardingSeen => _onboardingSeen;

  static ThemeMode _readTheme(String? value) => ThemeMode.values.firstWhere(
        (m) => m.name == value,
        orElse: () => ThemeMode.system,
      );

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_themeKey, mode.name);
  }

  Future<void> completeOnboarding() async {
    if (_onboardingSeen) return;
    _onboardingSeen = true;
    notifyListeners();
    await _prefs.setBool(_onboardingKey, true);
  }
}
