import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Central auth state used across the app. Listens to Supabase's
/// auth state stream so the UI reacts automatically to sign in/out,
/// and exposes loading + error state for the Sign Up / Sign In forms.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  StreamSubscription<AuthState>? _authSub;

  AuthStatus status = AuthStatus.unknown;
  bool isLoading = false;
  String? errorMessage;

  User? get currentUser => _authService.currentUser;
  String? get userId => currentUser?.id;

  AuthProvider() {
    // Session check on app start.
    status = _authService.isSignedIn
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;

    _authSub = _authService.authStateChanges.listen((data) {
      status = data.session != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      notifyListeners();
    });
  }

  Future<bool> signUp(String email, String password) async {
    return _runAuthAction(() => _authService.signUp(
          email: email,
          password: password,
        ));
  }

  Future<bool> signIn(String email, String password) async {
    return _runAuthAction(() => _authService.signIn(
          email: email,
          password: password,
        ));
  }

  Future<bool> _runAuthAction(
    Future<AuthResponse> Function() action,
  ) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Unexpected error: $e';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    isLoading = true;
    notifyListeners();
    await _authService.signOut();
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
