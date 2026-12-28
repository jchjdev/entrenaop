import '../entities/workout_execution.dart';
import '../entities/workout_template.dart';
import '../entities/workout_session_set_draft.dart';
import 'workout_execution_rest_policy.dart';

/// Solo avanza cuando el cambio está determinado por el tiempo prescrito.
bool supportsTimedBlock(List<WorkoutExecutionSet> sets) {
  if (sets.isEmpty ||
      sets.any(
        (s) =>
            s.performancePrescription != null || s.targetDistanceMeters != null,
      )) {
    return false;
  }
  return switch (sets.first.blockFormat) {
    WorkoutBlockFormat.tabata || WorkoutBlockFormat.emom => true,
    WorkoutBlockFormat.intervals => sets.every(
      (s) => (s.targetDurationSeconds ?? 0) > 0,
    ),
    _ => false,
  };
}

class WorkoutInterval {
  const WorkoutInterval(this.start, this.workEnd, this.end);
  final int start, workEnd, end;
  int get work => workEnd - start;
  int get rest => end - workEnd;
}

String blockTimerId(String executionId, WorkoutExecutionSet first) =>
    '$executionId:${first.blockFormat == WorkoutBlockFormat.tabata ? 'tabata' : 'timed'}:${first.blockOrder}';

/// Todos los límites se miden desde el mismo origen, incluso tras el bloqueo.
class WorkoutBlockTimeline {
  WorkoutBlockTimeline(List<WorkoutExecutionSet> sets) {
    var start = preparation;
    for (final set in sets) {
      final (work, rest) = switch (set.blockFormat) {
        WorkoutBlockFormat.tabata => (20, 10),
        WorkoutBlockFormat.emom => (60, 0),
        WorkoutBlockFormat.intervals => (
          set.targetDurationSeconds!,
          workoutRestAfterSet(set),
        ),
        _ => throw ArgumentError('El bloque requiere registro manual'),
      };
      intervals.add(WorkoutInterval(start, start + work, start + work + rest));
      start += work + rest;
    }
  }
  static const preparation = 3;
  final intervals = <WorkoutInterval>[];
  int get total => intervals.last.end;
  int indexAt(int seconds) {
    final index = intervals.indexWhere((i) => seconds < i.end);
    return index < 0 ? intervals.length - 1 : index;
  }

  int remainingAt(int seconds) {
    if (seconds < preparation) return preparation - seconds;
    final interval = intervals[indexAt(seconds)];
    return (seconds < interval.workEnd ? interval.workEnd : interval.end) -
        seconds.clamp(0, total);
  }

  /// Al confirmar cada cambio, se espera al deportista en el límite del intervalo.
  int limit(int elapsed, {required bool manual, required int previous}) =>
      elapsed.clamp(0, manual ? intervals[indexAt(previous)].end : total);
}

/// El objetivo se ofrece para revisión y jamás acredita por sí solo un resultado.
WorkoutSessionSetDraft timedDraft(
  WorkoutExecutionSet set,
  DateTime endedAt,
  WorkoutSessionSetDraft? previous,
) {
  if (previous != null && previous.hasUnconfirmedData) {
    return previous.copyWith(endedAt: endedAt, confirmed: false);
  }
  final seconds = set.blockFormat == WorkoutBlockFormat.tabata
      ? 20
      : set.targetDurationSeconds;
  return WorkoutSessionSetDraft(
    endedAt: endedAt.toUtc(),
    result: WorkoutSetResultInput(
      resultId: set.id,
      actualReps: set.targetReps,
      actualDurationSeconds: seconds,
    ),
    fields: {
      if (set.targetReps != null) 'reps': set.targetReps.toString(),
      if (seconds != null)
        'duration':
            '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
    },
  );
}

List<WorkoutExecutionSet> reviewableIntervals(
  WorkoutExecution execution,
  int order,
  Map<String, WorkoutSessionSetDraft> drafts,
) {
  final block = execution.sets.where((set) => set.blockOrder == order).toList();
  if (!supportsTimedBlock(block)) return const [];
  return block.where((set) {
    final draft = drafts[set.id];
    return draft != null && draft.endedAt != null && !draft.confirmed;
  }).toList();
}
