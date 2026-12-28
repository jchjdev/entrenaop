import 'package:flutter/material.dart';

import '../../domain/entities/workout_execution.dart';
import '../../domain/entities/workout_template.dart';
import '../../domain/services/workout_block_timeline.dart';
import '../../domain/services/workout_rest_plan.dart';
import 'workout_execution_labels.dart';
import 'workout_rest_editor.dart';
import 'workout_execution_layout.dart';
import 'workout_exercise_technique.dart';

class WorkoutNextHint extends StatelessWidget {
  const WorkoutNextHint({
    required this.current,
    required this.next,
    this.emphasize = false,
    super.key,
  });
  final WorkoutExecutionSet current, next;
  final bool emphasize;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            'Después · ${next.exerciseName} · ${workoutTargetLabel(next)}',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
              color: emphasize ? Theme.of(context).colorScheme.primary : null,
            ),
          ),
        ),
        if (current.exerciseId != next.exerciseId)
          IconButton(
            tooltip: 'Ver técnica de ${next.exerciseName}',
            onPressed: () => showWorkoutTechnique(context, next),
            icon: const Icon(Icons.info_outline_rounded),
          ),
      ],
    ),
  );
}

class WorkoutPreparation extends StatefulWidget {
  const WorkoutPreparation({
    required this.name,
    required this.sets,
    required this.onStart,
    this.settings,
    super.key,
  });
  final String name;
  final List<WorkoutExecutionSet> sets;
  final void Function(Set<int>, {Map<String, int> rests}) onStart;
  final Widget? settings;
  @override
  State<WorkoutPreparation> createState() => _WorkoutPreparationState();
}

class _WorkoutPreparationState extends State<WorkoutPreparation> {
  final manual = <int>{};
  final rests = <String, int>{};
  late final groups = workoutRestGroups(widget.sets);
  late final blocks = <int, List<WorkoutExecutionSet>>{};
  @override
  void initState() {
    super.initState();
    for (final set in widget.sets) {
      (blocks[set.blockOrder] ??= []).add(set);
    }
  }

  @override
  Widget build(BuildContext context) => WorkoutExecutionFrame(
    actions: FilledButton.icon(
      onPressed: () => widget.onStart(Set.of(manual), rests: Map.of(rests)),
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Empezar entrenamiento'),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.name, style: Theme.of(context).textTheme.headlineSmall),
        for (final block in blocks.values) _block(context, block),
        if (groups.isNotEmpty)
          WorkoutRestEditor(
            groups: groups,
            overrides: rests,
            onChange: (group, seconds) =>
                setState(() => group.adjust(rests, seconds)),
          ),
        ?widget.settings,
      ],
    ),
  );
  Widget _block(BuildContext context, List<WorkoutExecutionSet> sets) {
    final first = sets.first;
    final order = first.blockOrder;
    final timed = supportsTimedBlock(sets);
    final emom = first.blockFormat == WorkoutBlockFormat.emom;
    final tabata = first.blockFormat == WorkoutBlockFormat.tabata;
    final rounds = sets.map((s) => s.setOrder).toSet().length;
    final format = first.blockFormat;
    final byItem = <(int, String), List<WorkoutExecutionSet>>{};
    for (final set in sets) {
      (byItem[(set.itemOrder, set.exerciseId)] ??= []).add(set);
    }
    final straight = first.blockFormat == WorkoutBlockFormat.straightSets;
    final summary = straight
        ? '${byItem.length} ${byItem.length == 1 ? 'ejercicio' : 'ejercicios'} · ${sets.length} ${sets.length == 1 ? 'serie' : 'series'}'
        : emom
        ? 'EMOM · ${sets.length} min · Descansa hasta el siguiente minuto'
        : tabata
        ? 'Tabata · ${sets.length} × 20 s / 10 s'
        : format == WorkoutBlockFormat.amrap
        ? 'AMRAP · ${workoutClock(first.blockTimeCapSeconds ?? 0)}'
        : '$rounds ${rounds == 1 ? 'ronda' : 'rondas'} · ${sets.length} ${sets.length == 1 ? 'serie' : 'series'}';
    return Card(
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              first.blockName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              summary,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
            const Divider(height: 24),
            for (final item in byItem.values)
              _PreparationExercise(
                sets: item,
                showRest:
                    !emom &&
                    !tabata &&
                    !straight &&
                    format != WorkoutBlockFormat.circuit &&
                    format != WorkoutBlockFormat.superset,
              ),
            if (timed) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final option in [false, true])
                    ChoiceChip(
                      selected: manual.contains(order) == option,
                      onSelected: (_) => setState(() {
                        if (option) {
                          manual.add(order);
                        } else {
                          manual.remove(order);
                        }
                      }),
                      label: Text(
                        option ? 'Confirmar cada cambio' : 'Continuo',
                      ),
                    ),
                ],
              ),
              Text(
                manual.contains(order)
                    ? 'Toca Siguiente para pasar al próximo ejercicio.'
                    : 'El reloj avanza con la pantalla bloqueada. Puedes pausarlo en cualquier momento.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreparationExercise extends StatelessWidget {
  const _PreparationExercise({required this.sets, required this.showRest});
  final List<WorkoutExecutionSet> sets;
  final bool showRest;

  String _target(WorkoutExecutionSet set, {bool includeRir = true}) => [
    workoutTargetLabel(set),
    if (set.targetLoadKg case final kg?) '${workoutNumber(kg)} kg',
    if (includeRir && set.targetRir != null)
      'RIR ${workoutNumber(set.targetRir!)}',
    if (set.targetRpe case final rpe?) 'RPE ${workoutNumber(rpe)}',
    if (showRest && set.restAfterSeconds > 0)
      'Descanso ${workoutClock(set.restAfterSeconds)}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final first = sets.first;
    final straight = first.blockFormat == WorkoutBlockFormat.straightSets;
    final rir = sets.map((set) => set.targetRir).whereType<double>().toList();
    final progression =
        straight &&
        rir.length == sets.length &&
        rir.toSet().length > 1 &&
        sets.every(
          (s) =>
              _target(s, includeRir: false) ==
              _target(first, includeRir: false),
        );
    final targets = [
      for (final set in sets) _target(set, includeRir: !progression),
    ];
    final summary = targets.toSet().length == 1
        ? [
            '${sets.length > 1 && straight ? '${sets.length} × ' : ''}${targets.first}',
            if (progression)
              'RIR por serie · ${rir.map(workoutNumber).join(' → ')}',
          ].join('\n')
        : [
            for (final (i, label) in targets.indexed)
              '${straight ? 'Serie' : 'Paso'} ${i + 1} · $label',
          ].join('\n');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  first.exerciseName,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(summary, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ver técnica de ${first.exerciseName}',
            onPressed: () => showWorkoutTechnique(context, first),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
    );
  }
}
