import 'package:entrenaop/features/workouts/domain/entities/workout_execution.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_rest_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  WorkoutExecutionSet step(
    int id,
    int item,
    int series, {
    int block = 0,
    int rest = 60,
    WorkoutBlockFormat format = WorkoutBlockFormat.straightSets,
  }) => WorkoutExecutionSet(
    id: 's$id',
    blockOrder: block,
    blockName: 'Bloque $block',
    blockFormat: format,
    itemOrder: item,
    exerciseId: 'e$item',
    exerciseName: 'Press $item',
    setOrder: series,
    restAfterSeconds: rest,
    status: WorkoutSetStatus.pending,
  );

  test(
    'el último descanso de cada ejercicio se sustituye y el final queda libre',
    () {
      final groups = workoutRestGroups([
        step(0, 0, 0),
        step(1, 0, 1, rest: 75),
        step(2, 0, 2),
        step(3, 1, 0),
        step(4, 1, 1),
        step(5, 0, 0, block: 1),
      ]);
      final changes = <String, int>{};
      final series = groups.first;
      expect(series.durations(changes), {60, 75});
      series.adjust(changes, 90);
      groups
          .singleWhere((g) => g.transition == RestTransition.exercise)
          .adjust(changes, 0);
      groups
          .singleWhere((g) => g.transition == RestTransition.block)
          .adjust(changes, 120);
      expect(changes, {'s0': 90, 's1': 90, 's2': 0, 's4': 120});
      series.adjust(changes, null);
      expect(series.durations(changes), {60, 75});
      expect(changes, {'s2': 0, 's4': 120});
      expect(() => series.adjust(changes, 3601), throwsRangeError);
    },
  );

  for (final format in [
    WorkoutBlockFormat.circuit,
    WorkoutBlockFormat.superset,
  ]) {
    test('separa descansos entre rondas y ejercicios en $format', () {
      final groups = workoutRestGroups([
        step(0, 0, 0, format: format),
        step(1, 1, 0, format: format),
        step(2, 0, 1, format: format),
        step(3, 1, 1, format: format),
      ]);
      final changes = <String, int>{};
      groups
          .singleWhere((g) => g.transition == RestTransition.round)
          .adjust(changes, 90);
      groups
          .singleWhere((g) => g.transition == RestTransition.exercise)
          .adjust(changes, 0);
      expect(changes, {'s0': 0, 's1': 90, 's2': 0});
    });
  }

  test(
    'los cambios de fuerza respetan los protocolos de reloj y de carrera',
    () {
      for (final format in [
        WorkoutBlockFormat.emom,
        WorkoutBlockFormat.tabata,
        WorkoutBlockFormat.intervals,
        WorkoutBlockFormat.running,
        WorkoutBlockFormat.amrap,
      ]) {
        final sets = [
          step(0, 0, 0, format: format),
          step(1, 0, 1, format: format),
          step(2, 0, 0, block: 1),
        ];
        expect(workoutRestGroups(sets), isEmpty);
        final execution = WorkoutExecution(
          id: 'id',
          templateId: 'template',
          templateName: 'Mixta',
          templateVersion: 1,
          status: WorkoutExecutionStatus.inProgress,
          startedAt: DateTime.utc(2026),
          sets: sets,
        );
        expect(
          withSessionRests(execution, {'s0': 45, 's1': 60, 's2': 75}),
          same(execution),
        );
      }
    },
  );
}
