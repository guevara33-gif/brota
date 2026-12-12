/// Utilidades de fecha sin dependencias externas.
/// Los días se guardan como texto `yyyy-MM-dd` en hora local.
abstract final class DateKeys {
  static String of(DateTime d) {
    final String m = d.month.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static String today() => of(DateTime.now());

  static DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Lista de los últimos [count] días, del más antiguo a hoy.
  static List<DateTime> lastDays(int count) {
    final DateTime today = dayOnly(DateTime.now());
    return List<DateTime>.generate(
      count,
      (int i) => today.subtract(Duration(days: count - 1 - i)),
    );
  }

  static const List<String> weekdayInitials = <String>[
    'L', 'M', 'M', 'J', 'V', 'S', 'D',
  ];

  static const List<String> _weekdays = <String>[
    'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo',
  ];

  static const List<String> _months = <String>[
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
    'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  /// Ej.: "sábado, 12 de diciembre".
  static String longLabel(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} de ${_months[d.month - 1]}';

  static final RegExp _keyRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static bool isValidKey(String key) => _keyRegex.hasMatch(key);
}
