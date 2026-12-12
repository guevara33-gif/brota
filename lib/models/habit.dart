import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';

/// Hábito almacenado en `users/{uid}/habits/{habitId}`.
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.colorIndex,
    required this.weeklyGoal,
    required this.completedDates,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int iconIndex;
  final int colorIndex;

  /// Días por semana que el usuario se propone cumplir (1–7).
  final int weeklyGoal;

  /// Días cumplidos en formato `yyyy-MM-dd`.
  final List<String> completedDates;
  final DateTime createdAt;

  bool isDoneOn(DateTime day) => completedDates.contains(DateKeys.of(day));

  bool get isDoneToday => isDoneOn(DateTime.now());

  /// Racha actual: días consecutivos cumplidos terminando hoy
  /// (o ayer, si hoy todavía no se marca).
  int get currentStreak {
    final Set<String> done = completedDates.toSet();
    DateTime cursor = DateKeys.dayOnly(DateTime.now());
    if (!done.contains(DateKeys.of(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (done.contains(DateKeys.of(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Mejor racha registrada en el historial guardado.
  int get bestStreak {
    if (completedDates.isEmpty) return 0;
    final List<DateTime> days = completedDates
        .where(DateKeys.isValidKey)
        .map(DateTime.parse)
        .toSet()
        .toList()
      ..sort();
    int best = 0;
    int run = 0;
    DateTime? prev;
    for (final DateTime d in days) {
      run = (prev != null && d.difference(prev).inDays == 1) ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  /// Días cumplidos en la semana actual (lunes a domingo).
  int get doneThisWeek {
    final DateTime today = DateKeys.dayOnly(DateTime.now());
    final DateTime monday = today.subtract(Duration(days: today.weekday - 1));
    int count = 0;
    for (int i = 0; i < 7; i++) {
      if (isDoneOn(monday.add(Duration(days: i)))) count++;
    }
    return count;
  }

  Map<String, dynamic> toCreateMap() => <String, dynamic>{
        'name': name,
        'iconIndex': iconIndex,
        'colorIndex': colorIndex,
        'weeklyGoal': weeklyGoal,
        'completedDates': completedDates,
        'createdAt': FieldValue.serverTimestamp(),
      };

  factory Habit.fromFirestore(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data();
    final Object? created = data['createdAt'];
    final Object? dates = data['completedDates'];
    return Habit(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      iconIndex: (data['iconIndex'] as num?)?.toInt() ?? 0,
      colorIndex: (data['colorIndex'] as num?)?.toInt() ?? 0,
      weeklyGoal: (data['weeklyGoal'] as num?)?.toInt() ?? 7,
      completedDates: dates is List
          ? dates.whereType<String>().toList(growable: false)
          : const <String>[],
      // Mientras el servidor asigna la marca de tiempo puede venir nula.
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}
