import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;

  User? get user => _user;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    _user = _authService.currentUser;
    _authService.authStateChanges.listen((data) {
      _user = data.session?.user;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) async {
    await _authService.signInWithEmailPassword(email: email, password: password);
  }

  Future<void> signUp(String email, String password) async {
    await _authService.signUp(email: email, password: password);
  }

  Future<void> verifyOTP(String email, String token) async {
    await _authService.verifyOTP(email: email, token: token);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}
