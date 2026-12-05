import 'package:flutter/foundation.dart';

import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._preferences)
    : isDarkMode = _preferences.isDarkMode,
      city = _preferences.city,
      dailyWaterTarget = _preferences.dailyWaterTarget;

  final PreferencesService _preferences;
  bool isDarkMode;
  String city;
  int dailyWaterTarget;

  Future<void> toggleTheme(bool value) async {
    isDarkMode = value;
    notifyListeners();
    await _preferences.setDarkMode(value);
  }

  Future<void> updateCity(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(value, 'value');
    city = trimmed;
    notifyListeners();
    await _preferences.setCity(trimmed);
  }

  Future<void> updateWaterTarget(int value) async {
    if (value < 250 || value > 10000) {
      throw ArgumentError.value(value, 'value');
    }
    dailyWaterTarget = value;
    notifyListeners();
    await _preferences.setDailyWaterTarget(value);
  }
}
