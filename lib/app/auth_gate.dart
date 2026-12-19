import 'package:flutter/material.dart';

import '../core/services/auth_service.dart';
import '../features/auth/login_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'main_shell.dart';

/// Decides which screen to show: onboarding, login or the main app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final auth = AuthService.instance;
        if (!auth.onboardingDone) return const OnboardingScreen();
        if (!auth.isLoggedIn) return const LoginScreen();
        return const MainShell();
      },
    );
  }
}
