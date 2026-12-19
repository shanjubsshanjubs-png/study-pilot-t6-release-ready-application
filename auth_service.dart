import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

class AuthResult {
  const AuthResult.ok() : error = null;
  const AuthResult.fail(String message) : error = message;

  final String? error;
  bool get success => error == null;
}

class _Account {
  _Account({required this.user, required this.password});

  final AppUser user;
  final String password;
}

/// Local, in-memory authentication used for this task.
/// The screens only talk to this class, so it can be replaced by a real
/// backend (for example Firebase Auth) later without touching the UI.
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  final List<_Account> _accounts = [
    _Account(
      user: const AppUser(
        name: 'Demo Student',
        email: 'student@demo.com',
        role: UserRole.student,
      ),
      password: '123456',
    ),
    _Account(
      user: const AppUser(
        name: 'Demo Mentor',
        email: 'mentor@demo.com',
        role: UserRole.mentor,
      ),
      password: '123456',
    ),
  ];

  AppUser? _currentUser;
  bool _onboardingDone = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get onboardingDone => _onboardingDone;

  void completeOnboarding() {
    _onboardingDone = true;
    notifyListeners();
  }

  Future<AuthResult> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final account = _find(email);
    if (account == null || account.password != password) {
      return const AuthResult.fail('Incorrect email or password');
    }
    _currentUser = account.user;
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (_find(email) != null) {
      return const AuthResult.fail('An account with this email already exists');
    }
    final user = AppUser(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: role,
    );
    _accounts.add(_Account(user: user, password: password));
    _currentUser = user;
    notifyListeners();
    return const AuthResult.ok();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  _Account? _find(String email) {
    final key = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.user.email == key) return account;
    }
    return null;
  }
}
