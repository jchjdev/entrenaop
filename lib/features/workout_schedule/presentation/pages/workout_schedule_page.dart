import 'dart:async';

import 'package:entrenaop/core/navigation/section_refresh_boundary.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/workout_schedule/domain/entities/scheduled_workout.dart';
import 'package:workout_editor_ui/device_activity_summary_card.dart';
import 'package:entrenaop/features/workout_schedule/presentation/bloc/workout_schedule_cubit.dart';
import 'package:entrenaop/features/workout_schedule/presentation/bloc/workout_schedule_state.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/presentation/open_workout_prompt.dart';
import 'package:entrenaop/features/workouts/presentation/widgets/workout_library_search_controls.dart';
import 'package:entrenaop/features/workouts/presentation/widgets/workout_modality_icon.dart';
import 'package:entrenaop/features/workouts/presentation/workout_library_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/adaptive_program_progress.dart';

import '../prepare_scheduled_workout.dart';
import '../widgets/week_swipe_region.dart';
import '../widgets/coach_plan_coincidence_notice.dart';
import '../widgets/empty_workout_day_card.dart';
import '../widgets/scheduled_workout_repeat_button.dart';

class WorkoutSchedulePage extends StatefulWidget {
  const WorkoutSchedulePage({
    super.key,
    this.focusedWorkoutId,
    this.externalResults,
    this.getPreview,
  });

  final String? focusedWorkoutId;
  final ValueListenable<int>? externalResults;
  final SchedulePreviewLoader? getPreview;

  @override
  State<WorkoutSchedulePage> createState() => _WorkoutSchedulePageState();
}

class _WorkoutSchedulePageState extends State<WorkoutSchedulePage> {
  @override
  void initState() {
    super.initState();
    widget.externalResults?.addListener(_refreshResults);
  }

  void _refreshResults() {
    if (mounted) context.read<WorkoutScheduleCubit>().refreshItems();
  }

  @override
  void didUpdateWidget(covariant WorkoutSchedulePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.externalResults != widget.externalResults) {
      oldWidget.externalResults?.removeListener(_refreshResults);
      widget.externalResults?.addListener(_refreshResults);
    }
  }

  @override
  void dispose() {
    widget.externalResults?.removeListener(_refreshResults);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionRefreshBoundary(
      location: '/plan/week',
      onVisible: () => context.read<WorkoutScheduleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Volver',
            onPressed: context.pop,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Mi semana'),
        ),
        floatingActionButton:
            BlocBuilder<WorkoutScheduleCubit, WorkoutScheduleState>(
              buildWhen: (previous, current) =>
                  previous.programs != current.programs ||
                  previous.items != current.items ||
                  previous.hasLoaded != current.hasLoaded ||
                  previous.selectedDay != current.selectedDay,
              builder: (context, state) =>
                  !state.hasLoaded || state.selectedItems.isEmpty
                  ? const SizedBox.shrink()
                  : state.currentProgram != null
                  ? FloatingActionButton.small(
                      onPressed: () => _showTemplatePicker(context, state),
                      tooltip: 'Añadir entrenamiento al día',
                      child: const Icon(Icons.add_rounded),
                    )
                  : FloatingActionButton.extended(
                      onPressed: () => _showTemplatePicker(context, state),
                      tooltip: 'Añadir entrenamiento al día',
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Añadir entrenamiento'),
                    ),
            ),
        body: BlocConsumer<WorkoutScheduleCubit, WorkoutScheduleState>(
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage &&
              current.errorMessage != null,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          },
          builder: (context, state) {
            if (state.status == WorkoutScheduleStatus.initial ||
                (state.status == WorkoutScheduleStatus.loading &&
                    !state.hasLoaded)) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == WorkoutScheduleStatus.failure &&
                !state.hasLoaded) {
              return _Failure(
                onRetry: context.read<WorkoutScheduleCubit>().load,
              );
            }
            return WeekSwipeRegion(
              onChangeWeek: context.read<WorkoutScheduleCubit>().changeWeek,
              child: _ScheduleContent(
                state: state,
                focusedWorkoutId: widget.focusedWorkoutId,
                getPreview: widget.getPreview,
              ),
            );
          },
        ),
      ),
    );
  }
}

Future<void> _showTemplatePicker(
  BuildContext context,
  WorkoutScheduleState state,
) async {
  final cubit = context.read<WorkoutScheduleCubit>();
  unawaited(cubit.loadLibrary());
  final selected = await showModalBottomSheet<WorkoutTemplateSummary>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => BlocProvider.value(
      value: cubit,
      child: _TemplatePicker(date: state.selectedDay),
    ),
  );
  if (selected == null || !context.mounted) return;
  final success = await context.read<WorkoutScheduleCubit>().schedule(selected);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        success
            ? '“${selected.name}” añadida a ${_longDate(state.selectedDay)}.'
            : 'No hemos podido añadir la sesión.',
      ),
    ),
  );
}

class _ScheduleContent extends StatefulWidget {
  const _ScheduleContent({
    required this.state,
    this.focusedWorkoutId,
    this.getPreview,
  });
  final SchedulePreviewLoader? getPreview;

  final WorkoutScheduleState state;
  final String? focusedWorkoutId;

  @override
  State<_ScheduleContent> createState() => _ScheduleContentState();
}

class _ScheduleContentState extends State<_ScheduleContent> {
  final _focusedKey = GlobalKey();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusSession();
  }

  @override
  void didUpdateWidget(covariant _ScheduleContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusedWorkoutId != widget.focusedWorkoutId) _focused = false;
    _focusSession();
  }

  void _focusSession() {
    if (_focused || widget.focusedWorkoutId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _focused) return;
      final target = _focusedKey.currentContext;
      if (target == null) return;
      _focused = true;
      Scrollable.ensureVisible(target, alignment: .1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return RefreshIndicator(
      onRefresh: context.read<WorkoutScheduleCubit>().load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WeekHeader(state: state),
                  const SizedBox(height: 14),
                  if (state.currentProgram case final program?)
                    _ProgramProgressCard(
                      program: program,
                      displayedWeek: state.weekStart,
                    ),
                  _DaySelector(state: state),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _longDate(state.selectedDay),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              state.selectedItems.isEmpty
                                  ? 'Sin sesión pautada'
                                  : '${state.selectedItems.length} ${state.selectedItems.length == 1 ? 'sesión' : 'sesiones'}',
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      if (state.status == WorkoutScheduleStatus.loading)
                        const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CoachPlanCoincidenceNotice(
                    workouts: state.selectedItems,
                    day: state.selectedDay,
                  ),
                  if (state.selectedItems.isEmpty)
                    EmptyWorkoutDayCard(
                      day: state.selectedDay,
                      description: 'Aquí aparecerán las sesiones que tengas para esta fecha.',
                      action: OutlinedButton.icon(
                        onPressed: () => _showTemplatePicker(context, state),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Añadir entrenamiento al día'),
                      ),
                    )
                  else
                    ...state.selectedItems.map(
                      (item) => Padding(
                        key: item.id == widget.focusedWorkoutId
                            ? _focusedKey
                            : null,
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ScheduledWorkoutCard(
                          item: item,
                          getPreview: widget.getPreview,
                          busy: state.busyItemId == item.id,
                        ),
                      ),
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

class _ProgramProgressCard extends StatelessWidget {
  const _ProgramProgressCard({
    required this.program,
    required this.displayedWeek,
  });
  final AdaptiveProgramProgress program;
  final DateTime displayedWeek;

  @override
  Widget build(BuildContext context) {
    final week = program.currentWeek;
    final future = week != null && displayedWeek.isAfter(week);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(program.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              program.proRequired
                  ? 'Consulta tu plan y tus resultados. Para empezar nuevas sesiones del plan, activa Pro.'
                  : program.message,
            ),
            if (future &&
                program.isStarted &&
                !program.isPaused &&
                program.status != 'complete')
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Esta semana futura aún no tiene sesiones. Se preparará con tu evolución; no tienes que crearla.',
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (!program.isPaused && week != null && displayedWeek != week)
                  TextButton.icon(
                    onPressed: () => context
                        .read<WorkoutScheduleCubit>()
                        .changeWeek(week.difference(displayedWeek).inDays ~/ 7),
                    icon: const Icon(Icons.event_available_outlined),
                    label: const Text('Ir a mis entrenamientos'),
                  ),
                TextButton(
                  onPressed: () => context.push(
                    '/plan/goal/${program.goalId}/${program.proRequired ? 'plan' : 'training'}',
                  ),
                  child: Text(
                    program.proRequired
                        ? 'Consultar mi plan'
                        : program.isPaused
                        ? 'Retomar mi programa'
                        : program.needsReview
                        ? 'Revisar lo pendiente'
                        : program.isStarted
                        ? 'Ver mi programa'
                        : 'Empezar mi programa',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({required this.state});

  final WorkoutScheduleState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Semana anterior',
          onPressed: () => context.read<WorkoutScheduleCubit>().changeWeek(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Column(
            children: [
              const Text(
                'SEMANA',
                style: TextStyle(
                  color: Color(0xFFFF8A50),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${_shortDate(state.weekStart)} – ${_shortDate(state.weekEnd)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Semana siguiente',
          onPressed: () => context.read<WorkoutScheduleCubit>().changeWeek(1),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _DaySelector extends StatelessWidget {
  const _DaySelector({required this.state});

  final WorkoutScheduleState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 6.0;
        // Evitar un segundo gesto horizontal: si no caben siete días legibles,
        // se distribuyen en filas y deslizar sigue cambiando de semana.
        final minWidth = MediaQuery.textScalerOf(context)
            .scale(36)
            .clamp(44.0, double.infinity);
        final columns =
            ((constraints.maxWidth + spacing) / (minWidth + spacing))
                .floor()
                .clamp(1, 7);
        final dayWidth =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(7, (index) {
            final day = state.weekStart.add(Duration(days: index));
            final selected = _sameDate(day, state.selectedDay);
            final count = state.items
                .where((item) => _sameDate(item.scheduledDate, day))
                .length;
            return SizedBox(
              width: dayWidth,
              child: InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: () =>
                    context.read<WorkoutScheduleCubit>().selectDay(day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: dayWidth,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : context.visuals.surface,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: selected
                          ? Colors.transparent
                          : context.visuals.outline,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _weekdays[index],
                        style: TextStyle(
                          color: selected
                              ? Theme.of(context).colorScheme.onPrimary
                              : context.visuals.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          color: selected
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: count == 0
                              ? Colors.transparent
                              : selected
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ScheduledWorkoutCard extends StatelessWidget {
  const _ScheduledWorkoutCard({
    required this.item,
    required this.busy,
    required this.getPreview,
  });
  final SchedulePreviewLoader? getPreview;

  final ScheduledWorkout item;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final canModify =
        item.status == ScheduledWorkoutStatus.planned &&
        item.preparationGoalId == null &&
        item.source != ScheduledWorkoutSource.coach;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy
            ? null
            : () => item.status == ScheduledWorkoutStatus.planned
                  ? _preview(context)
                  : _open(context),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _SourceBadge(source: item.source),
                  const Spacer(),
                  if (busy)
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  if (canModify)
                    PopupMenuButton<_ScheduleAction>(
                      enabled: !busy,
                      tooltip: 'Opciones',
                      onSelected: (action) => switch (action) {
                        _ScheduleAction.reschedule => _reschedule(context),
                        _ScheduleAction.cancel => _cancel(context),
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: _ScheduleAction.reschedule,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.event_repeat_rounded),
                            title: Text('Reprogramar'),
                          ),
                        ),
                        PopupMenuItem(
                          value: _ScheduleAction.cancel,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.event_busy_outlined),
                            title: Text('Retirar de la semana'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.templateName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (item.preparationGoalId != null) ...[
                const SizedBox(height: 6),
                const Text(
                  'Sesión oficial pautada por EntrenaOP',
                  style: TextStyle(
                    color: Color(0xFFFFA477),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (item.isSelfAssigned)
                const Text('Para mí · pautada desde Trainer')
              else if (item.coachName case final name?)
                Text('Preparador: $name'),
              if (item.coachNote?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text(
                  '${item.isSelfAssigned ? 'Mis indicaciones' : 'Indicaciones del preparador'}: ${item.coachNote}',
                ),
              ],
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _Meta(
                    icon: Icons.schedule_rounded,
                    text: item.scheduledTime == null
                        ? 'Sin hora'
                        : item.scheduledTime!.substring(0, 5),
                  ),
                  if (item.estimatedDurationMinutes case final minutes?)
                    _Meta(icon: Icons.timelapse_rounded, text: '$minutes min'),
                  _Meta(
                    icon: Icons.history_rounded,
                    text: 'v${item.templateVersion}',
                  ),
                  _Meta(
                    icon: _statusIcon(item.status),
                    text: _statusLabel(item.status),
                  ),
                ],
              ),
              for (final result in item.deviceResults) ...[
                DeviceActivitySummaryCard(result: result),
                if (result.provider == 'garmin' && result.state == 'review')
                  TextButton.icon(
                    onPressed: () => context.push('/profile/garmin-activities'),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Revisar datos de Garmin'),
                  ),
              ],
              if (item.status == ScheduledWorkoutStatus.planned ||
                  item.status == ScheduledWorkoutStatus.inProgress) ...[
                const SizedBox(height: 16),
                if (item.status == ScheduledWorkoutStatus.planned) ...[
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _preview(context),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Ver entrenamiento'),
                  ),
                  const SizedBox(height: 8),
                ],
                FilledButton.icon(
                  onPressed: busy ? null : () => _open(context),
                  icon: Icon(
                    item.status == ScheduledWorkoutStatus.inProgress
                        ? Icons.play_circle_outline_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    item.status == ScheduledWorkoutStatus.inProgress
                        ? 'Continuar sesión'
                        : 'Comenzar sesión',
                  ),
                ),
              ],
              if (item.hasResult) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: busy ? null : () => _open(context),
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: const Text('Ver resultado'),
                ),
                if (item.canRepeat) ...[
                  const SizedBox(height: 8),
                  ScheduledWorkoutRepeatButton(
                    resuming: item.repeatExecutionId != null,
                    onPressed: busy
                        ? null
                        : () => _start(context, repeat: true),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    if (item.hasResult) {
      await context.push('/assessment/history/workouts/${item.executionId}');
      if (context.mounted) await context.read<WorkoutScheduleCubit>().load();
      return;
    }
    if (item.status == ScheduledWorkoutStatus.planned ||
        item.status == ScheduledWorkoutStatus.inProgress) {
      await _start(context);
    }
  }

  Future<void> _preview(BuildContext context) async {
    final date = item.scheduledDate.toIso8601String().split('T').first;
    await context.push(
      '/plan/week/session/${Uri.encodeComponent(item.id)}?date=$date',
    );
    if (context.mounted) await context.read<WorkoutScheduleCubit>().load();
  }

  Future<void> _start(BuildContext context, {bool repeat = false}) async {
    final cubit = context.read<WorkoutScheduleCubit>();
    final resuming = repeat
        ? item.repeatExecutionId != null
        : item.status == ScheduledWorkoutStatus.inProgress;
    final plan = resuming
        ? null
        : await prepareScheduledWorkout(context, item, getPreview);
    if (!context.mounted || !resuming && plan == null) return;
    await startWithOpenWorkoutPrompt(context, () async {
      final executionId = await (repeat
          ? cubit.repeat(item.id)
          : cubit.start(item.id));
      if (executionId != null && context.mounted) {
        await context.push('/plan/week/active/$executionId', extra: plan);
        if (context.mounted) await cubit.load();
      }
    });
  }

  Future<void> _reschedule(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: item.scheduledDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      helpText: 'Reprogramar sesión',
    );
    if (selected == null || !context.mounted) return;
    await context.read<WorkoutScheduleCubit>().reschedule(item.id, selected);
  }

  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Retirar sesión'),
        content: const Text(
          'La sesión desaparecerá de la semana, pero su plantilla y su historial no se borrarán.',
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => dialogContext.pop(true),
            child: const Text('Retirar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<WorkoutScheduleCubit>().cancel(item.id);
    }
  }
}

class _TemplatePicker extends StatefulWidget {
  const _TemplatePicker({required this.date});

  final DateTime date;

  @override
  State<_TemplatePicker> createState() => _TemplatePickerState();
}

class _TemplatePickerState extends State<_TemplatePicker> {
  final _search = TextEditingController();
  LibrarySessionType? _type;
  LibrarySessionDuration? _duration;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _search.clear();
    _type = null;
    _duration = null;
  });

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        child: SizedBox(
          height: (MediaQuery.sizeOf(context).height - keyboardInset) * 0.75,
          child: BlocBuilder<WorkoutScheduleCubit, WorkoutScheduleState>(
            builder: (context, state) {
              final filter = WorkoutLibraryFilter(
                query: _search.text,
                type: _type,
                duration: _duration,
              );
              final personal = state.personalTemplates
                  .where(filter.matches)
                  .toList();
              final public = state.publicTemplates
                  .where(filter.matches)
                  .toList();
              final total =
                  state.personalTemplates.length + state.publicTemplates.length;
              // Cabecera, filtros y resultados se desplazan juntos para dejar
              // espacio al teclado y al texto ampliado sin recortar controles.
              return ListView(
                key: const ValueKey('schedule-template-picker-list'),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Añadir sesión',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _longDate(widget.date),
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  if (state.libraryStatus == ScheduleLibraryStatus.initial ||
                      state.libraryStatus == ScheduleLibraryStatus.loading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.libraryStatus == ScheduleLibraryStatus.failure)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No hemos podido cargar las sesiones para añadir.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => context
                                .read<WorkoutScheduleCubit>()
                                .loadLibrary(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: WorkoutLibrarySearchControls(
                        controller: _search,
                        filter: filter,
                        onQueryChanged: (_) => setState(() {}),
                        onTypeChanged: (value) => setState(() => _type = value),
                        onDurationChanged: (value) =>
                            setState(() => _duration = value),
                        onReset: _reset,
                        resultCount: personal.length + public.length,
                        totalCount: total,
                      ),
                    ),
                    if (personal.isEmpty && public.isEmpty)
                      ListTile(
                        title: Text(
                          total == 0 ? 'No hay sesiones disponibles.' : 'No hay sesiones que coincidan con tu búsqueda.',
                        ),
                      ),
                    if (personal.isNotEmpty) ...[
                      const _PickerSectionTitle('Mis sesiones'),
                      ...personal.map(
                        (template) => _TemplateTile(template: template),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (public.isNotEmpty) ...[
                      const _PickerSectionTitle('Biblioteca'),
                      ...public.map(
                        (template) => _TemplateTile(template: template),
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template});

  final WorkoutTemplateSummary template;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: WorkoutModalityIcon(
          isRunning: template.isRunning,
          isHybrid: template.isHybrid,
          color: const Color(0xFFFF8A50),
        ),
        title: Text(template.name),
        subtitle: Text(
          template.estimatedDurationMinutes == null
              ? 'Versión ${template.version}'
              : '${template.estimatedDurationMinutes} min · versión ${template.version}',
        ),
        trailing: const Icon(Icons.add_circle_outline_rounded),
        onTap: () => context.pop(template),
      ),
    );
  }
}

class _PickerSectionTitle extends StatelessWidget {
  const _PickerSectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source});
  final ScheduledWorkoutSource source;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x26FF8A50),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        switch (source) {
          ScheduledWorkoutSource.library => 'BIBLIOTECA',
          ScheduledWorkoutSource.user => 'PERSONAL',
          ScheduledWorkoutSource.preparation => 'PREPARACIÓN',
          ScheduledWorkoutSource.algorithm => 'ADAPTATIVA',
          ScheduledWorkoutSource.coach => 'ENTRENADOR',
        },
        style: const TextStyle(
          color: Color(0xFFFFB08A),
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white54),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Colors.white60)),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Reintentar'),
      ),
    );
  }
}

enum _ScheduleAction { reschedule, cancel }

const _weekdays = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
const _months = [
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

String _shortDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1].substring(0, 3)}';

String _longDate(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${date.day} de ${_months[date.month - 1]}';

const _weekdayNames = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

bool _sameDate(DateTime left, DateTime right) =>
    left.year == right.year &&
    left.month == right.month &&
    left.day == right.day;

String _statusLabel(ScheduledWorkoutStatus status) => switch (status) {
  ScheduledWorkoutStatus.planned => 'Pendiente',
  ScheduledWorkoutStatus.inProgress => 'En curso',
  ScheduledWorkoutStatus.completed => 'Completada',
  ScheduledWorkoutStatus.abandoned => 'Abandonada',
  ScheduledWorkoutStatus.skipped => 'Omitida',
};

IconData _statusIcon(ScheduledWorkoutStatus status) => switch (status) {
  ScheduledWorkoutStatus.planned => Icons.pending_outlined,
  ScheduledWorkoutStatus.inProgress => Icons.play_circle_outline_rounded,
  ScheduledWorkoutStatus.completed => Icons.check_circle_outline_rounded,
  ScheduledWorkoutStatus.abandoned => Icons.cancel_outlined,
  ScheduledWorkoutStatus.skipped => Icons.skip_next_rounded,
};
