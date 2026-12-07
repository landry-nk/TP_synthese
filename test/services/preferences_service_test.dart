import 'package:flutter_test/flutter_test.dart';
import 'package:hoopslife_synthese/models/auth_user.dart';
import 'package:hoopslife_synthese/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('reads defaults and persists user preferences', () async {
    final preferences = PreferencesService(
      await SharedPreferences.getInstance(),
    );

    expect(preferences.isDarkMode, isFalse);
    expect(preferences.lastSearch, isEmpty);
    expect(preferences.city, 'Montréal');
    expect(preferences.dailyWaterTarget, 2000);

    await preferences.setDarkMode(true);
    await preferences.setLastSearch('match');
    await preferences.setCity('Québec');
    await preferences.setDailyWaterTarget(2500);
    const user = AuthUser(
      id: 3,
      displayName: 'Alex',
      email: 'alex@example.com',
    );
    await preferences.saveSession(user);

    expect(preferences.isDarkMode, isTrue);
    expect(preferences.lastSearch, 'match');
    expect(preferences.city, 'Québec');
    expect(preferences.dailyWaterTarget, 2500);
    expect(preferences.currentUser?.id, 3);
    expect(preferences.currentUser?.displayName, 'Alex');
    expect(preferences.currentUser?.email, 'alex@example.com');
    await preferences.clearSession();
    expect(preferences.currentUser, isNull);
  });
}
