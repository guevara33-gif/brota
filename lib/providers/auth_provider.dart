import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

/// Estado de sesión y perfil del usuario en tiempo real.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service}) : _service = service ?? AuthService() {
    _authSub = _service.authStateChanges.listen(_onAuthChanged);
  }

  final AuthService _service;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  bool _isLoading = false;
  String? _errorMessage;
  UserProfile? _profile;
  String? _uid;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserProfile? get profile => _profile;
  String? get uid => _uid;

  /// Nombre a mostrar aun si el documento de perfil no ha llegado.
  String get displayName =>
      _profile?.displayName ?? _service.currentUser?.displayName ?? '';

  String get email => _profile?.email ?? _service.currentUser?.email ?? '';

  void _onAuthChanged(User? user) {
    _profileSub?.cancel();
    _profileSub = null;
    _uid = user?.uid;
    _profile = null;
    if (user != null) {
      _profileSub = _service.watchProfile(user.uid).listen(
        (UserProfile? p) {
          _profile = p;
          notifyListeners();
        },
        onError: (Object _) {},
      );
    }
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) =>
      _run(() => _service.signIn(email: email, password: password));

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() =>
          _service.register(name: name, email: email, password: password));

  Future<bool> resetPassword(String email) =>
      _run(() => _service.sendPasswordReset(email));

  Future<void> logout() async {
    await _profileSub?.cancel();
    _profileSub = null;
    await _service.signOut();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Ocurrió un error inesperado. Intenta de nuevo.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
