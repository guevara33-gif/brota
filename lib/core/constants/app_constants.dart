/// Constantes globales de Brota.
abstract final class AppConstants {
  static const String appName = 'Brota';
  static const String appTagline = 'Pequeños hábitos, grandes cambios';
  static const String author = 'Ana Gabriela Guevara Martinez';

  /// Rutas nombradas.
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeHome = '/home';
  static const String routeHabitForm = '/habit-form';

  /// Imágenes de marca (ver assets/images/).
  static const String imgLogo = 'assets/images/logo.png';
  static const String imgEmptyHabits = 'assets/images/empty_habits.png';
  static const String imgAllDone = 'assets/images/all_done.png';

  /// Límites de negocio (también se validan en firestore.rules).
  static const int maxHabits = 30;
  static const int maxHabitNameLength = 40;
  static const int minHabitNameLength = 2;
  static const int historyDays = 120;

  /// Espaciado y radios.
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  static const double radiusSm = 10.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 24.0;
}
