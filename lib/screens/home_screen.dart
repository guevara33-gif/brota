import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/ui_feedback.dart';
import '../models/habit.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/brand_image.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';
import 'progress_view.dart';

/// Pantalla 3 (funcionalidad principal): hábitos del día y progreso.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _openForm([Habit? habit]) {
    final HabitProvider habits = context.read<HabitProvider>();
    if (habit == null && !habits.canAddMore) {
      showErrorSnackBar(
          context, 'Llegaste al límite de ${AppConstants.maxHabits} hábitos.');
      return;
    }
    Navigator.of(context)
        .pushNamed(AppConstants.routeHabitForm, arguments: habit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _tab == 0
              ? _TodayView(key: const ValueKey<int>(0), onEdit: _openForm)
              : const ProgressView(key: ValueKey<int>(1)),
        ),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuevo hábito'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (int i) => setState(() => _tab = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Hoy',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progreso',
          ),
        ],
      ),
    );
  }
}

class _TodayView extends StatelessWidget {
  const _TodayView({super.key, required this.onEdit});

  final void Function([Habit? habit]) onEdit;

  String _greeting() {
    final int h = DateTime.now().hour;
    if (h < 12) return 'Buenos días';
    if (h < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final HabitProvider hp = context.watch<HabitProvider>();
    final String name = context.select<AuthProvider, String>(
        (AuthProvider a) => a.displayName.split(' ').first);

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  DateKeys.longLabel(DateTime.now()).toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.muted,
                    letterSpacing: 1.1,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name.isEmpty ? '${_greeting()} 🌱' : '${_greeting()}, $name 🌱',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 20),
                _SummaryCard(hp: hp),
              ],
            ),
          ),
        ),
        if (hp.isLoading)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (hp.streamError != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(hp.streamError!, style: theme.textTheme.bodyLarge),
            ),
          )
        else if (hp.habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(onCreate: () => onEdit()),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            sliver: SliverList.separated(
              itemCount: hp.habits.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int i) {
                final Habit habit = hp.habits[i];
                return HabitCard(
                  key: ValueKey<String>(habit.id),
                  habit: habit,
                  pending: hp.isPending(habit.id),
                  onEdit: () => onEdit(habit),
                  onToggle: () async {
                    final String? error = await hp.toggleToday(habit);
                    if (error != null && context.mounted) {
                      showErrorSnackBar(context, error);
                    }
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.hp});

  final HabitProvider hp;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int total = hp.habits.length;
    final int done = hp.doneToday;
    final bool allDone = total > 0 && done == total;
    final String message = total == 0
        ? 'Crea tu primer hábito para empezar.'
        : allDone
            ? '¡Día completo! Tu jardín florece.'
            : 'Te faltan ${total - done} para completar el día.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: <Widget>[
          ProgressRing(
            progress: hp.todayProgress,
            size: 92,
            strokeWidth: 10,
            color: AppTheme.accent,
            trackColor: Colors.white.withValues(alpha: 0.18),
            child: Text(
              '${(hp.todayProgress * 100).round()}%',
              style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$done de $total hábitos',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Icon(Icons.local_fire_department_rounded,
                        color: AppTheme.accent, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      'Mejor racha activa: ${hp.bestCurrentStreak}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (allDone) ...<Widget>[
            const SizedBox(width: 8),
            const BrandImage(
              asset: AppConstants.imgAllDone,
              size: 48,
              fallbackIcon: Icons.celebration_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const BrandImage(
            asset: AppConstants.imgEmptyHabits,
            size: 160,
            fallbackIcon: Icons.yard_outlined,
          ),
          const SizedBox(height: 20),
          Text('Tu jardín está vacío',
              style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            'Agrega un hábito pequeño, como “Tomar agua” o “Leer 10 minutos”.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 220,
            child: OutlinedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Crear hábito'),
            ),
          ),
        ],
      ),
    );
  }
}
