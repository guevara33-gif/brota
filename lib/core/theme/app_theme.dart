import 'package:flutter/material.dart';

/// Paleta de Brota: verdes botánicos con acentos cálidos.
abstract final class AppTheme {
  static const Color background = Color(0xFFF4F7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF2F6B4F);
  static const Color primaryDark = Color(0xFF1E4634);
  static const Color accent = Color(0xFFF2A65A);
  static const Color onSurface = Color(0xFF1C2A22);
  static const Color muted = Color(0xFF66766C);
  static const Color outline = Color(0xFFDDE6DF);
  static const Color error = Color(0xFFC62828);

  /// Colores que el usuario puede asignar a cada hábito (índice guardado en Firestore).
  static const List<Color> habitColors = <Color>[
    Color(0xFF2F6B4F), // bosque
    Color(0xFF4C8DAE), // lago
    Color(0xFFF2A65A), // mandarina
    Color(0xFFD9606E), // frambuesa
    Color(0xFF8A6FC9), // lavanda
    Color(0xFF3FA796), // menta
    Color(0xFFC9A227), // miel
    Color(0xFF6D7A88), // pizarra
  ];

  /// Íconos disponibles para los hábitos (índice guardado en Firestore).
  static const List<IconData> habitIcons = <IconData>[
    Icons.water_drop_rounded,
    Icons.directions_run_rounded,
    Icons.menu_book_rounded,
    Icons.self_improvement_rounded,
    Icons.bedtime_rounded,
    Icons.restaurant_rounded,
    Icons.fitness_center_rounded,
    Icons.edit_note_rounded,
    Icons.music_note_rounded,
    Icons.code_rounded,
    Icons.local_florist_rounded,
    Icons.savings_rounded,
  ];

  static Color colorAt(int index) =>
      habitColors[index.clamp(0, habitColors.length - 1)];

  static IconData iconAt(int index) =>
      habitIcons[index.clamp(0, habitIcons.length - 1)];

  static ThemeData get lightTheme {
    const ColorScheme colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD7EBDD),
      onPrimaryContainer: primaryDark,
      secondary: accent,
      onSecondary: Color(0xFF3A2208),
      secondaryContainer: Color(0xFFFDE6CF),
      onSecondaryContainer: Color(0xFF5A3410),
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: Color(0xFFE9F0EA),
      onSurfaceVariant: muted,
      outline: outline,
      outlineVariant: Color(0xFFE8EEE9),
      error: error,
      onError: Colors.white,
      errorContainer: Color(0xFFFDE4E4),
      onErrorContainer: error,
      shadow: Color(0x1A1C2A22),
    );

    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          color: onSurface,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: onSurface),
        bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: muted),
        labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(color: muted),
        border: border(outline, 1.2),
        enabledBorder: border(outline, 1.2),
        focusedBorder: border(primary, 1.8),
        errorBorder: border(error, 1.4),
        focusedErrorBorder: border(error, 1.8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: outline, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: primaryDark,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
