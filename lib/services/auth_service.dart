import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/form_validators.dart';
import '../models/user_profile.dart';

/// Error controlado con mensaje en español apto para mostrar al usuario.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Firebase Authentication (correo/contraseña) + perfil en Cloud Firestore.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final String cleanName = FormValidators.collapseSpaces(name);
    final String cleanEmail = email.trim().toLowerCase();

    // Revalidación defensiva: nunca confiar solo en la UI.
    final String? error = FormValidators.validateName(cleanName) ??
        FormValidators.validateEmail(cleanEmail) ??
        FormValidators.validateNewPassword(password);
    if (error != null) throw AuthFailure(error);

    try {
      final UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final User? user = cred.user;
      if (user == null) {
        throw const AuthFailure('No se pudo completar el registro.');
      }
      await user.updateDisplayName(cleanName);
      await _userDoc(user.uid).set(
        UserProfile(
          uid: user.uid,
          displayName: cleanName,
          email: cleanEmail,
          createdAt: DateTime.now(),
        ).toMap(),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapError(e.code));
    } on FirebaseException {
      throw const AuthFailure(
        'Tu cuenta se creó, pero no pudimos guardar tu perfil. Intenta de nuevo.',
      );
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapError(e.code));
    }
  }

  /// Envía correo de restablecimiento. Siempre responde igual para no
  /// revelar si el correo está registrado (evita enumeración de cuentas).
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed' ||
          e.code == 'too-many-requests') {
        throw AuthFailure(_mapError(e.code));
      }
    }
  }

  Stream<UserProfile?> watchProfile(String uid) => _userDoc(uid)
      .snapshots()
      .map((DocumentSnapshot<Map<String, dynamic>> d) =>
          d.exists ? UserProfile.fromFirestore(d) : null);

  Future<void> signOut() => _auth.signOut();

  String _mapError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este correo.';
      case 'weak-password':
        return 'La contraseña es demasiado débil.';
      case 'invalid-email':
        return 'El formato del correo no es válido.';
      // Mensaje genérico para no revelar qué dato es incorrecto.
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera unos minutos.';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet.';
      default:
        return 'Ocurrió un error. Intenta de nuevo.';
    }
  }
}
