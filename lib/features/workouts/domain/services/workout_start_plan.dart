import '../entities/workout_execution.dart';
import '../entities/workout_template.dart';
import 'local_workout_session.dart';

/// Solo usa la pauta leída. Los identificadores de cada serie son locales
/// hasta que el servidor materializa la ejecución al confirmar.
List<WorkoutExecutionSet> preparationSets(
  WorkoutTemplate template, {
  bool omitWarmup = false,
  int? restSeconds,
}) {
  final sets = <WorkoutExecutionSet>[];
  for (final (order, block) in template.blocks.indexed) {
    if (omitWarmup && block.attachedWarmup) continue;
    final rows = <WorkoutExecutionSet>[];
    for (final (index, item) in block.items.indexed) {
      final last = index == block.items.length - 1;
      for (final set in item.sets) {
        final rest = switch (block.format) {
          WorkoutBlockFormat.circuit =>
            last ? block.restAfterSeconds : set.restAfterSeconds,
          WorkoutBlockFormat.superset ||
          WorkoutBlockFormat.intervals => last ? block.restAfterSeconds : 0,
          WorkoutBlockFormat.emom => 60,
          WorkoutBlockFormat.tabata => last ? 0 : 10,
          _ => set.restAfterSeconds,
        };
        rows.add(
          WorkoutExecutionSet(
            id: '$order:$index:${set.order}',
            blockOrder: order,
            blockName: block.name,
            blockFormat: block.format,
            blockTimeCapSeconds: block.timeCapSeconds,
            itemOrder: index,
            exerciseId: item.exerciseId,
            exerciseName: item.exerciseName,
            exerciseDescription: item.exerciseDescription,
            itemInstructions: item.notes,
            setOrder: set.order,
            restAfterSeconds:
                rest > 0 &&
                    restSeconds != null &&
                    block.format == WorkoutBlockFormat.straightSets
                ? restSeconds
                : rest,
            targetReps: set.targetReps,
            targetDurationSeconds: set.targetDurationSeconds,
            targetDistanceMeters: set.targetDistanceMeters,
            targetLoadKg: set.targetLoadKg,
            targetRpe: set.targetRpe,
            targetRir: set.targetRir,
            performancePrescription: set.performancePrescription,
            targetPaceMinSecondsPerKm: set.targetPaceMinSecondsPerKm,
            targetPaceMaxSecondsPerKm: set.targetPaceMaxSecondsPerKm,
            runningStep: set.runningStep,
            recoveryType: set.recoveryType,
            recoveryDurationSeconds: set.recoveryDurationSeconds,
            recoveryDistanceMeters: set.recoveryDistanceMeters,
            status: WorkoutSetStatus.pending,
          ),
        );
      }
    }
    rows.sort((a, b) {
      if (a.isGrouped) {
        final round = a.setOrder.compareTo(b.setOrder);
        if (round != 0) return round;
      }
      final item = a.itemOrder.compareTo(b.itemOrder);
      return item != 0 ? item : a.setOrder.compareTo(b.setOrder);
    });
    sets.addAll(rows);
  }
  return sets;
}

class WorkoutStartPlan {
  WorkoutStartPlan({
    required List<WorkoutExecutionSet> sets,
    required Set<int> manualBlocks,
    required Map<String, int> rests,
    this.screenAwake = false,
    this.withPhone = false,
  }) : _sets = List.unmodifiable(sets),
       _manual = Set.unmodifiable(manualBlocks),
       _rests = Map.unmodifiable(rests);

  final List<WorkoutExecutionSet> _sets;
  final Set<int> _manual;
  final Map<String, int> _rests;
  final bool screenAwake, withPhone;

  /// Los UUID de las series solo existen al iniciar. Se comprueba cada bloque
  /// completo para no trasladar una pausa a otro ejercicio si cambió la pauta.
  WorkoutSessionOptions bind(List<WorkoutExecutionSet> actual) {
    final manual = <int>{};
    final rests = <String, int>{};
    final byBlock = <int, List<WorkoutExecutionSet>>{};
    for (final set in actual) {
      (byBlock[set.blockOrder] ??= []).add(set);
    }
    final plan = <int, List<WorkoutExecutionSet>>{};
    for (final set in _sets) {
      (plan[set.blockOrder] ??= []).add(set);
    }
    if (plan.length == byBlock.length) {
      final blocks = byBlock.values.iterator;
      for (final entry in plan.entries) {
        blocks.moveNext();
        final remote = blocks.current;
        final local = entry.value;
        if (local.length != remote.length ||
            !local.indexed.every(
              (e) =>
                  e.$2.exerciseId == remote[e.$1].exerciseId &&
                  e.$2.blockFormat == remote[e.$1].blockFormat,
            )) {
          continue;
        }
        if (_manual.contains(entry.key)) manual.add(remote.first.blockOrder);
        for (final (i, set) in local.indexed) {
          if (_rests[set.id] case final seconds?) rests[remote[i].id] = seconds;
        }
      }
    }
    return (manualBlocks: manual, rests: rests);
  }
}
