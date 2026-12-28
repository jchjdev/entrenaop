import 'package:entrenaop/features/workouts/domain/services/local_workout_session.dart';
import 'package:entrena_ui/entrena_ui.dart' show EntrenaProgramCard;
import 'package:entrenaop/core/navigation/section_refresh_boundary.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_wordmark.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/dashboard/domain/entities/preparation_overview.dart';
import 'package:entrenaop/features/dashboard/domain/repositories/home_favorites_repository.dart';
import 'package:entrenaop/features/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'package:entrenaop/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:entrenaop/features/dashboard/presentation/home_day_selection.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/home_favorites.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/preparation_next_step_card.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/preparation_status_label.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/home_tools_section.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/home_section_heading.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/preparation_goal.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/adaptive_program_progress.dart';
import 'package:entrenaop/features/workout_schedule/domain/entities/scheduled_workout.dart';
import 'package:entrenaop/features/workouts/domain/entities/open_workout_session.dart';
import 'package:entrenaop/features/workout_schedule/presentation/widgets/coach_plan_coincidence_notice.dart';
import 'package:entrenaop/features/workout_schedule/presentation/widgets/empty_workout_day_card.dart';
import 'package:flutter/material.dart';
import 'package:entrenaop/core/presentation/images/editorial_cover_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:entrenaop/features/guided_programs/domain/guided_program_repository.dart';
import 'package:entrenaop/features/guided_programs/presentation/home_guided_programs.dart';
import 'package:entrenaop/features/trainers/presentation/student_navigation.dart';
import 'package:entrenaop/features/trainers/presentation/widgets/home_professional_hub.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.favoritesRepository,
    required this.userId,
    this.guidedPrograms,
    this.localSession,
  });

  final HomeFavoritesRepository favoritesRepository;
  final String userId;
  final LocalWorkoutSession? localSession;
  final GuidedProgramRepository? guidedPrograms;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // La recarga de programas también debe ocurrir si el resumen responde en el mismo frame.
  int _guidedRefreshVersion = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    widget.localSession?.retrySync();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (GoRouter.maybeOf(context)?.state.uri.path == '/home') {
          _refresh();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    widget.localSession?.retrySync();
    setState(() => _guidedRefreshVersion++);
    await Future.wait([
      context.read<DashboardCubit>().load(),
      if (StudentNavigationScope.maybeOf(context) case final navigation?)
        navigation.refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) => SectionRefreshBoundary(
    location: '/home',
    onVisible: _refresh,
    child: Scaffold(
      appBar: AppBar(
        title: const EntrenaWordmark(width: 148),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 840) ...[
            IconButton(
              tooltip: 'Actualizar resumen',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: BlocConsumer<DashboardCubit, DashboardState>(
        listener: (context, state) {
          if (state.status == DashboardStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final overview = state.overview;
          final id = widget.localSession?.latest(widget.userId);
          if (overview == null && id != null) {
            return Center(
              child: FilledButton.icon(
                onPressed: () async {
                  await context.push('/plan/week/active/$id');
                  if (mounted) await _refresh();
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Retomar entrenamiento'),
              ),
            );
          }
          if (overview == null &&
              (state.status == DashboardStatus.initial ||
                  state.status == DashboardStatus.loading)) {
            return const Center(child: CircularProgressIndicator());
          }
          if (overview == null) {
            return Center(
              child: FilledButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar cargar Inicio'),
              ),
            );
          }
          return _DashboardContent(
            overview: overview,
            refreshing: state.status == DashboardStatus.loading,
            favoritesRepository: widget.favoritesRepository,
            userId: widget.userId,
            guidedPrograms: widget.guidedPrograms,
            guidedRefreshVersion: _guidedRefreshVersion,
            onRefresh: _refresh,
          );
        },
      ),
    ),
  );
}

class _DashboardContent extends StatefulWidget {
  const _DashboardContent({
    required this.overview,
    required this.refreshing,
    required this.favoritesRepository,
    required this.userId,
    required this.guidedPrograms,
    required this.guidedRefreshVersion,
    required this.onRefresh,
  });
  final PreparationOverview overview;
  final bool refreshing;
  final HomeFavoritesRepository favoritesRepository;
  final String userId;
  final GuidedProgramRepository? guidedPrograms;
  final int guidedRefreshVersion;
  final Future<void> Function() onRefresh;

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  late DateTime _selectedDay = _initialDay();

  DateTime _initialDay() {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = widget.overview.weekStart;
    return today.isBefore(start) ||
            !today.isBefore(start.add(const Duration(days: 7)))
        ? start
        : today;
  }

  @override
  void didUpdateWidget(covariant _DashboardContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!DateUtils.isSameDay(
      oldWidget.overview.weekStart,
      widget.overview.weekStart,
    )) {
      _selectedDay = _initialDay();
    }
  }

  Future<void> _open(String route) async {
    await context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final overview = widget.overview;
    final dayWorkouts = homeWorkoutsForDay(overview, _selectedDay);
    final dayWorkout = dayWorkouts.firstOrNull;
    final resumableDayExecutionId =
        dayWorkout?.status == ScheduledWorkoutStatus.inProgress
        ? dayWorkout?.executionId
        : null;
    final complete = overview.weeklyWorkouts
        .where((w) => w.status == ScheduledWorkoutStatus.completed)
        .length;
    final pending = overview.weeklyWorkouts
        .where(
          (w) =>
              w.status == ScheduledWorkoutStatus.planned ||
              w.status == ScheduledWorkoutStatus.inProgress,
        )
        .length;
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          6,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.refreshing)
                    const LinearProgressIndicator(minHeight: 2),
                  for (final workout in overview.openWorkouts)
                    if (workout.id != resumableDayExecutionId) ...[
                      _OpenWorkoutCard(workout: workout, onOpen: _open),
                      const SizedBox(height: 16),
                    ],
                  _CompactWeek(
                    weekStart: overview.weekStart,
                    selectedDay: _selectedDay,
                    workouts: overview.weeklyWorkouts,
                    onSelect: (day) => setState(() => _selectedDay = day),
                  ),
                  if (overview.weeklyWorkouts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        '$complete completadas · $pending pendientes esta semana',
                        style: TextStyle(
                          color: context.visuals.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  const SizedBox(height: 22),
                  CoachPlanCoincidenceNotice(
                    workouts: overview.weeklyWorkouts,
                    day: _selectedDay,
                  ),
                  _DayHero(
                    overview: overview,
                    selectedDay: _selectedDay,
                    items: dayWorkouts,
                    onOpen: _open,
                  ),
                  const SizedBox(height: 24),
                  HomeProfessionalHub(
                    onOpen: (route) async => context.go(route),
                  ),
                  _PreparationsSection(overview: overview, onOpen: _open),
                  const SizedBox(height: 24),
                  if (widget.guidedPrograms case final repository?)
                    HomeGuidedPrograms(
                      key: ValueKey('guided-${widget.userId}'),
                      repository: repository,
                      refreshVersion: widget.guidedRefreshVersion,
                      onOpen: _open,
                    ),
                  const HomeToolsSection(),
                  const SizedBox(height: 24),
                  HomeFavorites(
                    key: ValueKey(widget.userId),
                    repository: widget.favoritesRepository,
                    userId: widget.userId,
                    onOpen: (route) async {
                      if (Uri.parse(route).path == '/my-trainer') {
                        context.go(route);
                      } else {
                        await _open(route);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenWorkoutCard extends StatelessWidget {
  const _OpenWorkoutCard({required this.workout, required this.onOpen});

  final OpenWorkoutSession workout;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final started = workout.startedAt.toLocal();
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final date = DateUtils.isSameDay(started, today)
        ? 'Empezada hoy'
        : DateUtils.isSameDay(started, yesterday)
        ? 'Empezada ayer'
        : 'Empezada el ${_homeLongDay(started)}';
    return EntrenaCard(
      tone: EntrenaCardTone.accent,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sesión en curso',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text(workout.name, style: Theme.of(context).textTheme.titleMedium),
          Text(date, style: TextStyle(color: context.visuals.textMuted)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => onOpen('/plan/week/active/${workout.id}'),
            child: const Text('Continuar sesión'),
          ),
        ],
      ),
    );
  }
}

class _CompactWeek extends StatelessWidget {
  const _CompactWeek({
    required this.weekStart,
    required this.selectedDay,
    required this.workouts,
    required this.onSelect,
  });
  final DateTime weekStart;
  final DateTime selectedDay;
  final List<ScheduledWorkout> workouts;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeSectionHeading(
        title: _homeMonth(weekStart),
        action: TextButton(
          onPressed: () =>
              context.push('/plan/week?date=${homeDateParam(selectedDay)}'),
          child: const Text('Ver semana'),
        ),
      ),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) {
          final scroll =
              constraints.maxWidth < 300 ||
              MediaQuery.textScalerOf(context).scale(14) > 23;
          final days = List.generate(7, (index) {
            final day = DateUtils.dateOnly(
              weekStart.add(Duration(days: index)),
            );
            final selected = DateUtils.isSameDay(day, selectedDay);
            final items = workouts
                .where(
                  (item) =>
                      DateUtils.isSameDay(item.scheduledDate, day) &&
                      item.status != ScheduledWorkoutStatus.skipped,
                )
                .toList();
            final color = selected
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurface;
            return Semantics(
              label: '${_homeLongDay(day)}, ${items.length} sesiones',
              selected: selected,
              button: true,
              child: Material(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : context.visuals.surfaceLow,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  key: ValueKey('home-day-${homeDateParam(day)}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onSelect(day),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 2,
                    ),
                    child: Column(
                      children: [
                        Text(
                          ['L', 'M', 'X', 'J', 'V', 'S', 'D'][index],
                          style: TextStyle(color: color, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w900,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox.square(
                          dimension: 5,
                          child: items.isEmpty
                              ? null
                              : DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected
                                        ? color
                                        : items.every(
                                            (w) =>
                                                w.status ==
                                                ScheduledWorkoutStatus
                                                    .completed,
                                          )
                                        ? context.visuals.success
                                        : Theme.of(context)
                                              .colorScheme
                                              .secondary,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          });
          if (scroll) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (index, day) in days.indexed) ...[
                    if (index > 0) const SizedBox(width: 5),
                    SizedBox(width: 48, child: day),
                  ],
                ],
              ),
            );
          }
          return Row(
            children: [
              for (final (index, day) in days.indexed) ...[
                if (index > 0) const SizedBox(width: 5),
                Expanded(child: day),
              ],
            ],
          );
        },
      ),
    ],
  );
}

class _DayHero extends StatelessWidget {
  const _DayHero({
    required this.overview,
    required this.selectedDay,
    required this.items,
    required this.onOpen,
  });
  final PreparationOverview overview;
  final DateTime selectedDay;
  final List<ScheduledWorkout> items;
  final Future<void> Function(String route) onOpen;

  @override
  Widget build(BuildContext context) {
    final item = items.firstOrNull;
    final program = overview.activeProgram;
    // Conservamos la ayuda inicial y una revisión real. Un plan guardado no
    // sustituye al resumen del día cuando no hay sesiones en esa fecha.
    if (item?.status != ScheduledWorkoutStatus.inProgress &&
        !items.any(
          (workout) =>
              workout.source == ScheduledWorkoutSource.coach &&
              workout.status != ScheduledWorkoutStatus.skipped,
        ) &&
        ((program?.needsReview == true && program?.proRequired != true) ||
            (item == null &&
                overview.weeklyWorkouts.isEmpty &&
                !overview.programs.any((program) => program.isStarted)))) {
      return PreparationNextStepCard(
        savedGoalCount: overview.goals.length,
        program: program,
        nextStep: overview.nextStep,
        goalNeedingAssessment: overview.goalNeedingAssessment,
      );
    }
    final today = DateUtils.isSameDay(selectedDay, DateTime.now());
    final label = today ? 'Tu sesión de hoy' : _homeLongDay(selectedDay);
    final next =
        overview.weeklyWorkouts
            .where(
              (w) =>
                  w.scheduledDate.isAfter(selectedDay) &&
                  w.status == ScheduledWorkoutStatus.planned,
            )
            .toList()
          ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    if (item == null) {
      return EmptyWorkoutDayCard(
        day: selectedDay,
        description: next.isEmpty
            ? 'Puedes consultar el resto de tu semana en el calendario.'
            : 'Próxima sesión pautada: ${_homeLongDay(next.first.scheduledDate)}.',
        action: OutlinedButton.icon(
          onPressed: () =>
              onOpen('/plan/week?date=${homeDateParam(selectedDay)}'),
          icon: const Icon(Icons.calendar_view_week_rounded),
          label: const Text('Ver mi semana'),
        ),
      );
    }
    final completed = item.status == ScheduledWorkoutStatus.completed;
    final inProgress = item.status == ScheduledWorkoutStatus.inProgress;
    final abandoned = item.status == ScheduledWorkoutStatus.abandoned;
    final skipped = item.status == ScheduledWorkoutStatus.skipped;
    final title = item.templateName;
    final description = completed
        ? 'Sesión completada. Consulta lo que has registrado.'
        : inProgress
        ? 'Tienes una sesión en curso.'
        : abandoned
        ? 'Sesión terminada sin completar.'
        : skipped
        ? 'Esta sesión se ha omitido.'
        : item.source == ScheduledWorkoutSource.coach
        ? item.isSelfAssigned
              ? 'Sesión que te has pautado desde Trainer'
              : 'Sesión pautada por ${item.coachName ?? 'tu preparador'}'
        : item.preparationGoalId != null
        ? 'Sesión de ${overview.programs.where((p) => p.goalId == item.preparationGoalId).firstOrNull?.name ?? 'tu preparación'}'
        : 'Sesión que has añadido a tu semana';
    final action = skipped
        ? 'Ver mi semana'
        : inProgress
        ? 'Retomar sesión'
        : completed || abandoned
        ? 'Ver resultado'
        : 'Ver entrenamiento';
    final route = homeWorkoutRoute(item);
    return EntrenaCard(
      tone: EntrenaCardTone.accent,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            completed
                ? 'SESIÓN COMPLETADA'
                : inProgress
                ? 'SESIÓN EN CURSO'
                : label.toUpperCase(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.secondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(description, style: TextStyle(color: context.visuals.textMuted)),
          if (item.estimatedDurationMinutes case final minutes?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '$minutes min previstos',
                style: TextStyle(color: context.visuals.textMuted),
              ),
            ),
          if (items.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${items.length} sesiones en esta fecha',
                style: TextStyle(color: context.visuals.textMuted),
              ),
            ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => onOpen(route),
            icon: Icon(
              inProgress
                  ? Icons.play_arrow_rounded
                  : completed
                  ? Icons.receipt_long_outlined
                  : Icons.arrow_forward_rounded,
            ),
            label: Text(action),
          ),
        ],
      ),
    );
  }
}

class _PreparationsSection extends StatelessWidget {
  const _PreparationsSection({required this.overview, required this.onOpen});
  final PreparationOverview overview;
  final Future<void> Function(String route) onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeSectionHeading(
        title: 'Preparaciones',
        action: TextButton.icon(
          onPressed: () => onOpen('/plan/goal'),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Añadir'),
        ),
      ),
      const SizedBox(height: 10),
      if (overview.goals.isEmpty)
        EntrenaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Las preparaciones que añadas aparecerán aquí',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Elige una prueba del catálogo. Podrás gestionar tu preparación y conservar su historial.',
                style: TextStyle(color: context.visuals.textMuted),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => onOpen('/plan/goal'),
                child: const Text('Explorar preparaciones'),
              ),
            ],
          ),
        )
      else
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (index, goal) in overview.goals.indexed) ...[
                if (index > 0) const SizedBox(width: 10),
                SizedBox(
                  width: 250,
                  child: _PreparationCard(
                    goal: goal,
                    progress: overview.programs
                        .where((p) => p.goalId == goal.id)
                        .firstOrNull,
                    onOpen: onOpen,
                  ),
                ),
              ],
            ],
          ),
        ),
    ],
  );
}

class _PreparationCard extends StatelessWidget {
  const _PreparationCard({
    required this.goal,
    required this.progress,
    required this.onOpen,
  });
  final PreparationGoal goal;
  final AdaptiveProgramProgress? progress;
  final Future<void> Function(String route) onOpen;

  @override
  Widget build(BuildContext context) {
    final status = preparationStatusLabel(progress);
    return EntrenaProgramCard(
      title: goal.program.name,
      label: status,
      icon: Icons.flag_outlined,
      onTap: goal.id == null ? null : () => onOpen('/plan/goal/${goal.id}'),
      coverImage: editorialCoverProvider(goal.program.cover?.cardUrl),
      focalX: goal.program.cover?.focalX ?? 0.5,
      focalY: goal.program.cover?.focalY ?? 0.5,
      detail: goal.targetDate == null
          ? 'Sin fecha objetivo'
          : 'Pruebas · ${goal.targetDate!.day}/${goal.targetDate!.month}/${goal.targetDate!.year}',
      actionLabel: 'Ver preparación →',
    );
  }
}

const _homeMonths = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];
const _homeWeekdays = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];
String _homeMonth(DateTime date) =>
    '${_homeMonths[date.month - 1]} ${date.year}';
String _homeLongDay(DateTime date) =>
    '${_homeWeekdays[date.weekday - 1]} ${date.day} de ${_homeMonths[date.month - 1]}';
