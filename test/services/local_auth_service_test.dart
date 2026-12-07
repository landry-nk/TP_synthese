import 'package:flutter_test/flutter_test.dart';
import 'package:hoopslife_synthese/services/auth_service.dart';
import 'package:hoopslife_synthese/services/local_auth_service.dart';
import 'package:hoopslife_synthese/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/fake_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeDatabaseService database;
  late PreferencesService preferences;
  late LocalAuthService auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = FakeDatabaseService();
    preferences = PreferencesService(await SharedPreferences.getInstance());
    auth = LocalAuthService(database, preferences);
  });

  test('registers a local account with a salted password hash', () async {
    final user = await auth.register(
      displayName: '  Alex  ',
      email: '  Alex@Example.com ',
      password: 'basketball123',
    );

    expect(user.id, 1);
    expect(user.displayName, 'Alex');
    expect(user.email, 'alex@example.com');
    expect(auth.currentUser?.id, user.id);
    expect(database.accounts, hasLength(1));
    expect(database.accounts.single.passwordHash, isNot('basketball123'));
    expect(database.accounts.single.salt, isNotEmpty);
    expect(
      database.accounts.single.passwordHash,
      isNot(database.accounts.single.salt),
    );
  });

  test('rejects invalid registration data and duplicate accounts', () async {
    await expectLater(
      auth.register(
        displayName: ' ',
        email: 'alex@example.com',
        password: 'basketball123',
      ),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      auth.register(
        displayName: 'Alex',
        email: 'not-an-email',
        password: 'basketball123',
      ),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      auth.register(
        displayName: 'Alex',
        email: 'alex@example.com',
        password: 'short',
      ),
      throwsA(isA<AuthException>()),
    );

    await auth.register(
      displayName: 'Alex',
      email: 'alex@example.com',
      password: 'basketball123',
    );
    await expectLater(
      auth.register(
        displayName: 'Alex 2',
        email: 'ALEX@EXAMPLE.COM',
        password: 'basketball123',
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test(
    'logs in with normalized email and rejects incorrect credentials',
    () async {
      await auth.register(
        displayName: 'Alex',
        email: 'alex@example.com',
        password: 'basketball123',
      );
      await auth.logout();
      expect(auth.currentUser, isNull);

      final user = await auth.login(
        email: '  ALEX@EXAMPLE.COM ',
        password: 'basketball123',
      );
      expect(user.email, 'alex@example.com');
      expect(auth.currentUser?.id, user.id);

      await auth.logout();
      await expectLater(
        auth.login(email: 'alex@example.com', password: 'wrong-password'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        auth.login(email: 'missing@example.com', password: 'basketball123'),
        throwsA(isA<AuthException>()),
      );
    },
  );
}
