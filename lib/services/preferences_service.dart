import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

class PreferencesService {
  PreferencesService(this._preferences);

  final SharedPreferences _preferences;

  bool get isDarkMode => _preferences.getBool('dark_mode') ?? false;
  String get lastSearch => _preferences.getString('last_search') ?? '';
  String get city => _preferences.getString('city') ?? 'Montréal';
  int get dailyWaterTarget => _preferences.getInt('daily_water_target') ?? 2000;
  AuthUser? get currentUser {
    final id = _preferences.getInt('auth_user_id');
    final name = _preferences.getString('auth_user_name');
    final email = _preferences.getString('auth_user_email');
    if (id == null || name == null || email == null) return null;
    return AuthUser(id: id, displayName: name, email: email);
  }

  Future<void> setDarkMode(bool value) =>
      _preferences.setBool('dark_mode', value);

  Future<void> setLastSearch(String value) =>
      _preferences.setString('last_search', value);

  Future<void> setCity(String value) => _preferences.setString('city', value);

  Future<void> setDailyWaterTarget(int value) =>
      _preferences.setInt('daily_water_target', value);

  Future<void> saveSession(AuthUser user) async {
    await _preferences.setInt('auth_user_id', user.id);
    await _preferences.setString('auth_user_name', user.displayName);
    await _preferences.setString('auth_user_email', user.email);
  }

  Future<void> clearSession() async {
    await _preferences.remove('auth_user_id');
    await _preferences.remove('auth_user_name');
    await _preferences.remove('auth_user_email');
  }
}
