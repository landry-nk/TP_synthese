import 'package:flutter_test/flutter_test.dart';
import 'package:hoopslife_synthese/models/auth_user.dart';
import 'package:hoopslife_synthese/locator.dart';
import 'package:hoopslife_synthese/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoopslife_synthese/services/auth_service.dart';
import 'package:hoopslife_synthese/services/database_service.dart';
import 'package:hoopslife_synthese/services/preferences_service.dart';
import 'package:hoopslife_synthese/services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mocks/fake_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<DatabaseService>(FakeDatabaseService());
    getIt.registerSingleton(
      PreferencesService(await SharedPreferences.getInstance()),
    );
    getIt.registerSingleton<WeatherService>(FakeWeatherService());
    getIt.registerSingleton<AuthService>(
      FakeAuthService(
        user: const AuthUser(id: 1, displayName: 'Alex', email: 'alex@test.ca'),
      ),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('application starts and changes between primary pages', (
    tester,
  ) async {
    await tester.pumpWidget(const HoopsLifeApp());
    await tester.pumpAndSettle();

    expect(find.text('HoopsLife'), findsOneWidget);
    expect(
      find.text('Ton jeu commence\nbien avant le terrain.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Aujourd’hui'));
    await tester.pumpAndSettle();
    expect(find.text('Suivi du jour'), findsOneWidget);

    await tester.tap(find.text('Objectifs'));
    await tester.pumpAndSettle();
    expect(find.text('Mes objectifs'), findsOneWidget);

    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Thème sombre'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Météo des entraînements'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Météo des entraînements'), findsOneWidget);
  });

  testWidgets('new event can be saved from its navigation route', (
    tester,
  ) async {
    await tester.pumpWidget(const HoopsLifeApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Entraînement de tirs',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    final database = getIt<DatabaseService>() as FakeDatabaseService;
    expect(database.events, hasLength(1));
    expect(database.events.single.title, 'Entraînement de tirs');
    expect(find.text('Entraînement de tirs'), findsOneWidget);
  });

  testWidgets('new user can open the account creation form and register', (
    tester,
  ) async {
    await getIt.reset();
    getIt.registerSingleton<DatabaseService>(FakeDatabaseService());
    getIt.registerSingleton(
      PreferencesService(await SharedPreferences.getInstance()),
    );
    getIt.registerSingleton<WeatherService>(FakeWeatherService());
    getIt.registerSingleton<AuthService>(FakeAuthService());

    await tester.pumpWidget(const HoopsLifeApp());
    await tester.pumpAndSettle();
    expect(find.text('Me connecter'), findsOneWidget);

    await tester.tap(find.text('Pas encore de compte ? Crée-en un'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('auth-name')), 'Alex');
    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-password')),
      'basketball123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-confirm-password')),
      'basketball123',
    );
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ton jeu commence\nbien avant le terrain.'),
      findsOneWidget,
    );
  });
}
