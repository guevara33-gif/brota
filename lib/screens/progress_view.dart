import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/habit.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';

/// Pestaña de progreso: estadísticas, mapa de calor de 28 días y perfil.
class ProgressView extends StatelessWidget {
  const ProgressView({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Tus hábitos quedan guardados en la nube.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final HabitProvider hp = context.watch<HabitProvider>();
    final AuthProvider auth = context.watch<AuthProvider>();
    final String initial =
        auth.displayName.isEmpty ? '?' : auth.displayName[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: <Widget>[
        Text('Tu progreso', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            _StatTile(
              icon: Icons.local_fire_department_rounded,
              color: AppTheme.accent,
              value: '${hp.bestEverStreak}',
              label: 'Mejor racha',
            ),
            const SizedBox(width: 12),
            _StatTile(
              icon: Icons.percent_rounded,
              color: AppTheme.primary,
              value: '${(hp.completionRate(30) * 100).round()}%',
              label: 'Últimos 30 días',
            ),
            const SizedBox(width: 12),
            _StatTile(
              icon: Icons.spa_rounded,
              color: const Color(0xFF4C8DAE),
              value: '${hp.habits.length}',
              label: 'Hábitos',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Últimas 4 semanas', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('Cada cuadro es un día; más intenso = más hábitos cumplidos.',
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                _Heatmap(values: hp.dailyCompletion(28)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (hp.habits.isNotEmpty) ...<Widget>[
          Text('Meta semanal', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...hp.habits.map((Habit h) => _GoalRow(habit: h)),
          const SizedBox(height: 20),
        ],
        Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(initial,
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700)),
            ),
            title: Text(auth.displayName,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle:
                Text(auth.email, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: 'Cerrar sesión',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => _confirmLogout(context),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            '${AppConstants.appName} · por ${AppConstants.author}',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, color: color),
              const SizedBox(height: 10),
              Text(value, style: theme.textTheme.headlineMedium),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final List<DateTime> days = DateKeys.lastDays(values.length);
    // Alinea la cuadrícula para que cada columna sea un día de la semana.
    final int leading = days.first.weekday - 1;
    final int cells = leading + values.length;
    final int rows = (cells / 7).ceil();

    return Column(
      children: <Widget>[
        Row(
          children: DateKeys.weekdayInitials
              .map((String d) => Expanded(
                    child: Center(
                      child: Text(d,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 12)),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 6),
        for (int r = 0; r < rows; r++)
          Row(
            children: List<Widget>.generate(7, (int c) {
              final int i = r * 7 + c - leading;
              final bool valid = i >= 0 && i < values.length;
              final double v = valid ? values[i] : 0;
              return Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: !valid
                          ? Colors.transparent
                          : v == 0
                              ? AppTheme.outline
                              : AppTheme.primary
                                  .withValues(alpha: 0.25 + 0.75 * v),
                    ),
                    child: valid && i == values.length - 1
                        ? const Icon(Icons.circle, size: 6, color: Colors.white)
                        : null,
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final Color color = AppTheme.colorAt(habit.colorIndex);
    final double ratio =
        (habit.doneThisWeek / habit.weeklyGoal).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          Icon(AppTheme.iconAt(habit.iconIndex), color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(habit.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text('${habit.doneThisWeek}/${habit.weeklyGoal}'),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
