import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';

/// Lista de hábitos sincronizada en tiempo real con Cloud Firestore.
class HabitProvider extends ChangeNotifier {
  HabitProvider({HabitService? service})
      : _service = service ?? HabitService();

  final HabitService _service;
  StreamSubscription<List<Habit>>? _sub;
  String? _uid;

  List<Habit> _habits = const <Habit>[];
  bool _isLoading = true;
  String? _streamError;

  /// Ids con un cambio pendiente: evita dobles toques mientras se guarda.
  final Set<String> _pending = <String>{};

  List<Habit> get habits => _habits;
  bool get isLoading => _isLoading;
  String? get streamError => _streamError;
  bool isPending(String id) => _pending.contains(id);
  bool get canAddMore => _habits.length < AppConstants.maxHabits;

  int get doneToday => _habits.where((Habit h) => h.isDoneToday).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get bestCurrentStreak => _habits.fold<int>(
      0, (int m, Habit h) => h.currentStreak > m ? h.currentStreak : m);

  int get bestEverStreak => _habits.fold<int>(
      0, (int m, Habit h) => h.bestStreak > m ? h.bestStreak : m);

  /// Fracción de hábitos cumplidos en cada uno de los últimos [days] días.
  List<double> dailyCompletion(int days) {
    final List<DateTime> range = DateKeys.lastDays(days);
    return range.map((DateTime d) {
      final List<Habit> active = _habits
          .where((Habit h) => !DateKeys.dayOnly(h.createdAt).isAfter(d))
          .toList();
      if (active.isEmpty) return 0.0;
      return active.where((Habit h) => h.isDoneOn(d)).length / active.length;
    }).toList();
  }

  /// Promedio de cumplimiento en los últimos [days] días (0–1).
  double completionRate(int days) {
    final List<double> values = dailyCompletion(days);
    if (values.isEmpty) return 0;
    return values.reduce((double a, double b) => a + b) / values.length;
  }

  /// Llamado por ProxyProvider cada vez que cambia la sesión.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _habits = const <Habit>[];
    _streamError = null;
    _pending.clear();
    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true;
    _sub = _service.watchHabits(uid).listen(
      (List<Habit> list) {
        _habits = list;
        _isLoading = false;
        _streamError = null;
        notifyListeners();
      },
      onError: (Object _) {
        _isLoading = false;
        _streamError = 'No pudimos cargar tus hábitos.';
        notifyListeners();
      },
    );
  }

  Future<String?> toggleToday(Habit habit) async {
    final String? uid = _uid;
    if (uid == null || _pending.contains(habit.id)) return null;
    _pending.add(habit.id);
    notifyListeners();
    try {
      await _service.toggleDay(uid: uid, habitId: habit.id, day: DateTime.now());
      return null;
    } on HabitFailure catch (e) {
      return e.message;
    } finally {
      _pending.remove(habit.id);
      notifyListeners();
    }
  }

  /// Crea o actualiza. Devuelve un mensaje de error o `null` si salió bien.
  Future<String?> save({
    String? habitId,
    required String name,
    required int iconIndex,
    required int colorIndex,
    required int weeklyGoal,
  }) async {
    final String? uid = _uid;
    if (uid == null) return 'Tu sesión expiró.';
    try {
      if (habitId == null) {
        if (!canAddMore) {
          return 'Puedes tener hasta ${AppConstants.maxHabits} hábitos.';
        }
        await _service.createHabit(
          uid: uid,
          name: name,
          iconIndex: iconIndex,
          colorIndex: colorIndex,
          weeklyGoal: weeklyGoal,
        );
      } else {
        await _service.updateHabit(
          uid: uid,
          habitId: habitId,
          name: name,
          iconIndex: iconIndex,
          colorIndex: colorIndex,
          weeklyGoal: weeklyGoal,
        );
      }
      return null;
    } on HabitFailure catch (e) {
      return e.message;
    }
  }

  Future<String?> delete(String habitId) async {
    final String? uid = _uid;
    if (uid == null) return 'Tu sesión expiró.';
    try {
      await _service.deleteHabit(uid: uid, habitId: habitId);
      return null;
    } on HabitFailure catch (e) {
      return e.message;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
