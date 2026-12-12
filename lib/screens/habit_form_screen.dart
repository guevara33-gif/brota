import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/form_validators.dart';
import '../core/utils/ui_feedback.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';

/// Pantalla 4: crear o editar un hábito.
class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.habit?.name ?? '');
  late int _icon = widget.habit?.iconIndex ?? 0;
  late int _color = widget.habit?.colorIndex ?? 0;
  late int _goal = widget.habit?.weeklyGoal ?? 7;
  bool _saving = false;

  bool get _isEditing => widget.habit != null;

  static const List<String> _suggestions = <String>[
    'Tomar 2 L de agua',
    'Caminar 20 min',
    'Leer 10 páginas',
    'Meditar',
    'Dormir antes de las 11',
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final String? error = await context.read<HabitProvider>().save(
          habitId: widget.habit?.id,
          name: _name.text,
          iconIndex: _icon,
          colorIndex: _color,
          weeklyGoal: _goal,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showErrorSnackBar(context, error);
      return;
    }
    showSuccessSnackBar(
        context, _isEditing ? 'Hábito actualizado' : 'Hábito plantado 🌱');
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final Habit habit = widget.habit!;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('¿Eliminar hábito?'),
        content: Text('Se borrará “${habit.name}” y todo su historial.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    final String? error = await context.read<HabitProvider>().delete(habit.id);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showErrorSnackBar(context, error);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color selected = AppTheme.colorAt(_color);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar hábito' : 'Nuevo hábito'),
        actions: <Widget>[
          if (_isEditing)
            IconButton(
              tooltip: 'Eliminar',
              onPressed: _saving ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: <Widget>[
              // Vista previa en vivo.
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: selected.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(AppTheme.iconAt(_icon), size: 48, color: selected),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              TextFormField(
                controller: _name,
                enabled: !_saving,
                maxLength: AppConstants.maxHabitNameLength,
                textCapitalization: TextCapitalization.sentences,
                validator: FormValidators.validateHabitName,
                decoration: const InputDecoration(
                  labelText: 'Nombre del hábito',
                  hintText: 'Ej. Leer 10 páginas',
                ),
              ),
              if (!_isEditing)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _suggestions
                      .map((String s) => ActionChip(
                            label: Text(s),
                            onPressed: () => setState(() => _name.text = s),
                          ))
                      .toList(),
                ),
              const SizedBox(height: AppConstants.spacingLg),
              Text('Ícono', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List<Widget>.generate(AppTheme.habitIcons.length,
                    (int i) {
                  final bool isSel = i == _icon;
                  return Semantics(
                    selected: isSel,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _icon = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isSel
                              ? selected.withValues(alpha: 0.16)
                              : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSel ? selected : AppTheme.outline,
                            width: isSel ? 2 : 1,
                          ),
                        ),
                        child: Icon(AppTheme.habitIcons[i],
                            color: isSel ? selected : AppTheme.muted),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              Text('Color', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List<Widget>.generate(AppTheme.habitColors.length,
                    (int i) {
                  final bool isSel = i == _color;
                  return Semantics(
                    selected: isSel,
                    button: true,
                    label: 'Color ${i + 1}',
                    child: GestureDetector(
                      onTap: () => setState(() => _color = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.habitColors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel ? AppTheme.onSurface : Colors.white,
                            width: 3,
                          ),
                        ),
                        child: isSel
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 22)
                            : null,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Meta semanal',
                        style: theme.textTheme.titleMedium),
                  ),
                  Text(
                    _goal == 7 ? 'Todos los días' : '$_goal días por semana',
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(color: selected, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Slider(
                value: _goal.toDouble(),
                min: 1,
                max: 7,
                divisions: 6,
                activeColor: selected,
                label: '$_goal',
                onChanged: _saving
                    ? null
                    : (double v) => setState(() => _goal = v.round()),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: selected),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(_isEditing ? 'Guardar cambios' : 'Plantar hábito'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
