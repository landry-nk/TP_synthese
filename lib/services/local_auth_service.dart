import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../models/auth_user.dart';
import 'auth_service.dart';
import 'database_service.dart';
import 'preferences_service.dart';

class LocalAuthService implements AuthService {
  LocalAuthService(this._database, this._preferences);

  final DatabaseService _database;
  final PreferencesService _preferences;
  final Pbkdf2 _passwordHasher = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );

  @override
  AuthUser? get currentUser => _preferences.currentUser;

  @override
  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final normalizedName = displayName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedName.isEmpty) {
      throw const AuthException('Entre ton nom.');
    }
    if (!_isValidEmail(normalizedEmail)) {
      throw const AuthException('Entre une adresse courriel valide.');
    }
    if (password.length < 8) {
      throw const AuthException('Le mot de passe doit contenir au moins 8 caractères.');
    }
    if (await _database.findAccountByEmail(normalizedEmail) != null) {
      throw const AuthException('Un compte existe déjà avec cette adresse.');
    }

    final salt = _newSalt();
    final account = AccountRecord(
      user: AuthUser(id: 0, displayName: normalizedName, email: normalizedEmail),
      passwordHash: await _deriveHash(password, salt),
      salt: salt,
    );
    final id = await _database.createAccount(account);
    final user = AuthUser(
      id: id,
      displayName: normalizedName,
      email: normalizedEmail,
    );
    await _preferences.saveSession(user);
    return user;
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final account = await _database.findAccountByEmail(normalizedEmail);
    if (account == null) {
      throw const AuthException('Adresse courriel ou mot de passe incorrect.');
    }
    final candidate = await _deriveHash(password, account.salt);
    if (!_constantTimeEquals(candidate, account.passwordHash)) {
      throw const AuthException('Adresse courriel ou mot de passe incorrect.');
    }
    await _preferences.saveSession(account.user);
    return account.user;
  }

  @override
  Future<void> logout() => _preferences.clearSession();

  String _newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  Future<String> _deriveHash(String password, String salt) async {
    final key = await _passwordHasher.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: base64Url.decode(base64Url.normalize(salt)),
    );
    final bytes = await key.extractBytes();
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

  bool _constantTimeEquals(String first, String second) {
    if (first.length != second.length) return false;
    var difference = 0;
    for (var index = 0; index < first.length; index++) {
      difference |= first.codeUnitAt(index) ^ second.codeUnitAt(index);
    }
    return difference == 0;
  }
}
