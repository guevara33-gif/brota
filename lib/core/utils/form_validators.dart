import '../constants/app_constants.dart';

/// Validadores y sanitizadores de entradas (OWASP MASVS-CODE / M4).
/// Las mismas restricciones se repiten del lado servidor en firestore.rules.
abstract final class FormValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Letras (incluye acentos y ñ), espacios, punto, apóstrofo y guion.
  static final RegExp _nameRegex =
      RegExp(r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ .'-]{2,30}$");

  /// Nombre de hábito: letras, números, espacios y puntuación básica.
  static final RegExp _habitNameRegex =
      RegExp(r"^[A-Za-z0-9ÁÉÍÓÚÜÑáéíóúüñ .,'!¡?¿()-]{2,40}$");

  static const int maxEmailLength = 254;
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;

  /// Elimina espacios extremos y colapsa espacios repetidos.
  static String collapseSpaces(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String? validateName(String? value) {
    final String v = collapseSpaces(value ?? '');
    if (v.isEmpty) return 'Ingresa tu nombre.';
    if (v.length < 2 || v.length > 30) {
      return 'El nombre debe tener entre 2 y 30 caracteres.';
    }
    if (!_nameRegex.hasMatch(v)) {
      return 'Usa solo letras, espacios, punto, apóstrofo o guion.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ingresa tu correo electrónico.';
    if (v.length > maxEmailLength || !_emailRegex.hasMatch(v)) {
      return 'Ingresa un correo electrónico válido.';
    }
    return null;
  }

  /// Para el login solo se exige que no esté vacía (no revelar la política).
  static String? validateLoginPassword(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Ingresa tu contraseña.';
    if (v.length > maxPasswordLength) return 'Contraseña demasiado larga.';
    return null;
  }

  /// Política de registro: 8+ caracteres, al menos una letra y un número.
  static String? validateNewPassword(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Crea una contraseña.';
    if (v.length < minPasswordLength) {
      return 'Debe tener al menos $minPasswordLength caracteres.';
    }
    if (v.length > maxPasswordLength) return 'Contraseña demasiado larga.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Combina letras y números.';
    }
    return null;
  }

  static String? validateHabitName(String? value) {
    final String v = collapseSpaces(value ?? '');
    if (v.isEmpty) return 'Dale un nombre a tu hábito.';
    if (v.length < AppConstants.minHabitNameLength ||
        v.length > AppConstants.maxHabitNameLength) {
      return 'Entre ${AppConstants.minHabitNameLength} y '
          '${AppConstants.maxHabitNameLength} caracteres.';
    }
    if (!_habitNameRegex.hasMatch(v)) {
      return 'Evita símbolos especiales.';
    }
    return null;
  }

  /// Puntaje 0–4 para el indicador visual de fuerza de contraseña.
  static int passwordStrength(String v) {
    int score = 0;
    if (v.length >= 8) score++;
    if (v.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[a-z]').hasMatch(v)) score++;
    if (RegExp(r'[0-9]').hasMatch(v) && RegExp(r'[^A-Za-z0-9]').hasMatch(v)) {
      score++;
    }
    return score;
  }
}
