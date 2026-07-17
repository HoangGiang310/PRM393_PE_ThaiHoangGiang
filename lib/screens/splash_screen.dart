import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_indicator.dart';
import 'auth/sign_in_screen.dart';
import 'home/home_screen.dart';

/// Shown briefly on app start while [AuthProvider] performs its
/// session check, then routes to Home (if signed in) or Sign In.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(
          body: LoadingIndicator(message: 'Checking session...'),
        );
      case AuthStatus.authenticated:
        return const HomeScreen();
      case AuthStatus.unauthenticated:
        return const SignInScreen();
    }
  }
}
