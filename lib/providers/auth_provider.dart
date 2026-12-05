import 'package:flutter/foundation.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService) : user = _authService.currentUser;

  final AuthService _authService;
  AuthUser? user;
  bool isBusy = false;
  String? error;

  bool get isAuthenticated => user != null;

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await _run(() async {
      user = await _authService.register(
        displayName: displayName,
        email: email,
        password: password,
      );
    });
  }

  Future<void> login({required String email, required String password}) async {
    await _run(() async {
      user = await _authService.login(email: email, password: password);
    });
  }

  Future<void> logout() async {
    await _run(() async {
      await _authService.logout();
      user = null;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    isBusy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } on AuthException catch (exception) {
      error = exception.message;
      rethrow;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}
