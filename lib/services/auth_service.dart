import '../models/auth_user.dart';

abstract class AuthService {
  AuthUser? get currentUser;
  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  });
  Future<AuthUser> login({required String email, required String password});
  Future<void> logout();
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
