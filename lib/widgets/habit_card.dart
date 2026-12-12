import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/habit.dart';

/// Tarjeta de un hábito: toque en el círculo para marcar hoy,
/// toque en la tarjeta para editar.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.pending,
    required this.onToggle,
    required this.onEdit,
  });

  final Habit habit;
  final bool pending;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = AppTheme.colorAt(habit.colorIndex);
    final bool done = habit.isDoneToday;
    final int streak = habit.currentStreak;
    final List<DateTime> week = DateKeys.lastDays(7);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: done ? color.withValues(alpha: 0.10) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: done ? color.withValues(alpha: 0.45) : AppTheme.outline,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(AppTheme.iconAt(habit.iconIndex), color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: streak > 0 ? AppTheme.accent : AppTheme.muted,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            streak == 1 ? '1 día' : '$streak días',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${habit.doneThisWeek}/${habit.weeklyGoal} sem.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: week
                            .map(
                              (DateTime d) => Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: habit.isDoneOn(d)
                                      ? color
                                      : color.withValues(alpha: 0.15),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: done
                      ? 'Desmarcar ${habit.name}'
                      : 'Marcar ${habit.name} como hecho hoy',
                  child: InkResponse(
                    onTap: pending ? null : onToggle,
                    radius: 30,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? color : Colors.transparent,
                        border: Border.all(color: color, width: 2.4),
                      ),
                      child: pending
                          ? Padding(
                              padding: const EdgeInsets.all(13),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: done ? Colors.white : color,
                              ),
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (Widget c, Animation<double> a) =>
                                  ScaleTransition(scale: a, child: c),
                              child: done
                                  ? const Icon(
                                      Icons.check_rounded,
                                      key: ValueKey<bool>(true),
                                      color: Colors.white,
                                      size: 28,
                                    )
                                  : const SizedBox(key: ValueKey<bool>(false)),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
