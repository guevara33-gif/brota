import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/form_validators.dart';
import '../models/habit.dart';

class HabitFailure implements Exception {
  const HabitFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// CRUD de hábitos en tiempo real sobre `users/{uid}/habits`.
class HabitService {
  HabitService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _habits(String uid) =>
      _db.collection('users').doc(uid).collection('habits');

  /// Stream en tiempo real: cualquier cambio (en este u otro dispositivo)
  /// se refleja al instante.
  Stream<List<Habit>> watchHabits(String uid) => _habits(uid)
      .orderBy('createdAt')
      .limit(AppConstants.maxHabits)
      .snapshots()
      .map((QuerySnapshot<Map<String, dynamic>> s) =>
          s.docs.map(Habit.fromFirestore).toList(growable: false));

  Future<void> createHabit({
    required String uid,
    required String name,
    required int iconIndex,
    required int colorIndex,
    required int weeklyGoal,
  }) async {
    final Habit habit = Habit(
      id: '',
      name: _cleanName(name),
      iconIndex: iconIndex,
      colorIndex: colorIndex,
      weeklyGoal: weeklyGoal.clamp(1, 7),
      completedDates: const <String>[],
      createdAt: DateTime.now(),
    );
    await _guard(() => _habits(uid).add(habit.toCreateMap()));
  }

  Future<void> updateHabit({
    required String uid,
    required String habitId,
    required String name,
    required int iconIndex,
    required int colorIndex,
    required int weeklyGoal,
  }) {
    return _guard(() => _habits(uid).doc(habitId).update(<String, dynamic>{
          'name': _cleanName(name),
          'iconIndex': iconIndex,
          'colorIndex': colorIndex,
          'weeklyGoal': weeklyGoal.clamp(1, 7),
        }));
  }

  Future<void> deleteHabit({required String uid, required String habitId}) =>
      _guard(() => _habits(uid).doc(habitId).delete());

  /// Marca o desmarca un día. Usa una transacción para no perder cambios
  /// hechos desde otro dispositivo y recorta el historial antiguo.
  Future<void> toggleDay({
    required String uid,
    required String habitId,
    required DateTime day,
  }) {
    final String key = DateKeys.of(day);
    final String cutoff = DateKeys.of(
      DateTime.now().subtract(const Duration(days: AppConstants.historyDays)),
    );
    final DocumentReference<Map<String, dynamic>> ref =
        _habits(uid).doc(habitId);

    return _guard(() => _db.runTransaction<void>((Transaction tx) async {
          final DocumentSnapshot<Map<String, dynamic>> snap = await tx.get(ref);
          if (!snap.exists) throw const HabitFailure('El hábito ya no existe.');
          final Object? raw = snap.data()?['completedDates'];
          final Set<String> dates = raw is List
              ? raw.whereType<String>().toSet()
              : <String>{};
          if (!dates.remove(key)) dates.add(key);
          dates.removeWhere((String d) => d.compareTo(cutoff) < 0);
          final List<String> sorted = dates.toList()..sort();
          tx.update(ref, <String, dynamic>{'completedDates': sorted});
        }));
  }

  String _cleanName(String name) {
    final String clean = FormValidators.collapseSpaces(name);
    final String? error = FormValidators.validateHabitName(clean);
    if (error != null) throw HabitFailure(error);
    return clean;
  }

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on HabitFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw HabitFailure(
        e.code == 'permission-denied'
            ? 'No tienes permiso para esta acción.'
            : 'No se pudo guardar. Revisa tu conexión.',
      );
    }
  }
}
