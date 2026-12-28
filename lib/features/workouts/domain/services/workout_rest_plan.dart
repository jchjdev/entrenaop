import '../entities/workout_execution.dart';
import '../entities/workout_template.dart';

enum RestTransition { series, exercise, round, block }

class WorkoutRestGroup {
  const WorkoutRestGroup(this.transition, this.sets);
  final RestTransition transition;
  final List<WorkoutExecutionSet> sets;

  Set<int> durations(Map<String, int> overrides) => {
    for (final set in sets) overrides[set.id] ?? set.restAfterSeconds,
  };

  void adjust(Map<String, int> overrides, int? seconds) {
    if (seconds != null && (seconds < 0 || seconds > 3600)) {
      throw RangeError.range(seconds, 0, 3600);
    }
    for (final set in sets) {
      if (seconds == null || seconds == set.restAfterSeconds) {
        overrides.remove(set.id);
      } else {
        overrides[set.id] = seconds;
      }
    }
  }
}

RestTransition? _transition(WorkoutExecutionSet set, WorkoutExecutionSet next) {
  if (set.performancePrescription != null) return null;
  final straight = set.blockFormat == WorkoutBlockFormat.straightSets;
  if (!straight &&
      set.blockFormat != WorkoutBlockFormat.circuit &&
      set.blockFormat != WorkoutBlockFormat.superset) {
    return null;
  }
  if (set.blockOrder != next.blockOrder) return RestTransition.block;
  if (straight) {
    return set.itemOrder == next.itemOrder && set.exerciseId == next.exerciseId
        ? RestTransition.series
        : RestTransition.exercise;
  }
  return set.setOrder == next.setOrder
      ? RestTransition.exercise
      : RestTransition.round;
}

/// Cada pausa pertenece a la serie que acaba. Al cambiar de ejercicio o
/// bloque la pausa sustituye a la de serie, nunca se suman dos descansos.
List<WorkoutRestGroup> workoutRestGroups(List<WorkoutExecutionSet> sets) {
  final groups = <(RestTransition, int, int), List<WorkoutExecutionSet>>{};
  for (var i = 0; i + 1 < sets.length; i++) {
    final set = sets[i], next = sets[i + 1];
    final transition = _transition(set, next);
    if (transition == null) continue;
    final key = transition == RestTransition.series
        ? (transition, set.blockOrder, set.itemOrder)
        : (transition, -1, -1);
    (groups[key] ??= []).add(set);
  }
  return [
    for (final entry in groups.entries)
      WorkoutRestGroup(entry.key.$1, List.unmodifiable(entry.value)),
  ];
}

/// Solo proyecta los descansos editables de esta ejecución. Las prescripciones
/// de la plantilla y las duraciones de los bloques cronometrados son independientes.
WorkoutExecution withSessionRests(
  WorkoutExecution execution,
  Map<String, int> overrides,
) {
  if (overrides.isEmpty) return execution;
  final adjusted = <String, int>{};
  final sets = execution.sets;
  for (var i = 0; i + 1 < sets.length; i++) {
    final set = sets[i];
    final seconds = overrides[set.id];
    if (seconds == null ||
        seconds == set.restAfterSeconds ||
        seconds < 0 ||
        seconds > 3600 ||
        _transition(set, sets[i + 1]) == null) {
      continue;
    }
    adjusted[set.id] = seconds;
  }
  if (adjusted.isEmpty) return execution;
  return execution.copyWith(
    sets: [
      for (final set in execution.sets)
        if (adjusted[set.id] case final seconds?)
          set.copyWith(restAfterSeconds: seconds)
        else
          set,
    ],
  );
}
