import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/user_repository.dart';

enum AuthStatus { loading, signedOut, signedIn }

/// Holds the login state. Screens listen to it and rebuild when it changes.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final UserRepository _repository;

  AuthStatus status = AuthStatus.loading;
  AppUser? user;

  /// Called once when the app starts. Restores the previous login, if any.
  Future<void> init() async {
    try {
      final int? id = await _repository.getSessionUserId();
      if (id != null) {
        user = await _repository.getById(id);
      }
    } catch (e) {
      debugPrint('Could not restore session: $e');
    }
    status = user == null ? AuthStatus.signedOut : AuthStatus.signedIn;
    notifyListeners();
  }

  /// Returns null on success, or an error message.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final AppUser? found = await _repository.login(email, password);
      if (found == null) return 'Incorrect email or password.';
      await _repository.setSessionUserId(found.id);
      user = found;
      status = AuthStatus.signedIn;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Login failed: $e');
      return friendlyError(e);
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      return null;
    } catch (e) {
      debugPrint('Register failed: $e');
      return friendlyError(e);
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final AppUser? current = user;
    if (current == null) return 'You are not signed in.';
    try {
      await _repository.changePassword(
        userId: current.id,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return null;
    } catch (e) {
      debugPrint('Change password failed: $e');
      return friendlyError(e);
    }
  }

  Future<void> logout() async {
    await _repository.setSessionUserId(null);
    user = null;
    status = AuthStatus.signedOut;
    notifyListeners();
  }
}
