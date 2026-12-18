import 'package:equatable/equatable.dart';

import 'performance_set.dart';
import 'running_step.dart';
export 'running_step.dart';

enum WorkoutBlockFormat {
  straightSets,
  circuit,
  superset,
  intervals,
  emom,
  amrap,
  tabata,
  running,
  warmUp,
  coolDown,
}

bool isHybridWorkout(Iterable<WorkoutBlockFormat> formats) =>
    formats.contains(WorkoutBlockFormat.running) &&
    formats.any(
      (format) => switch (format) {
        WorkoutBlockFormat.running ||
        WorkoutBlockFormat.warmUp ||
        WorkoutBlockFormat.coolDown => false,
        _ => true,
      },
    );

enum WorkoutTemplateOrigin { system, user, coach, algorithm }

enum WorkoutTargetType { repetitions, duration, distance, manual }

extension WorkoutTargetEffort on WorkoutTargetType {
  bool get supportsRir => switch (this) {
    WorkoutTargetType.repetitions => supportsRirForTask(measurement: 'REPS'),
    _ => false,
  };
}

enum RunningRecoveryType { passive, walking, jogging }

const runningExerciseId = '20000000-0000-4000-8000-000000000004';

/// Serie prescrita para una sesión, personal u oficial.
class WorkoutSetDraft extends Equatable {
  const WorkoutSetDraft({
    required this.targetType,
    required this.targetValue,
    required this.restAfterSeconds,
    this.targetLoadKg,
    this.targetRir,
    this.targetPaceMinSecondsPerKm,
    this.targetPaceMaxSecondsPerKm,
    this.recoveryType,
    this.recoveryDurationSeconds,
    this.recoveryDistanceMeters,
    this.runningStep,
  });

  final WorkoutTargetType targetType;

  /// Manual usa cero en el borrador; el codec omite cualquier medida prescrita.
  final double targetValue;
  final int restAfterSeconds;
  final double? targetLoadKg;
  final double? targetRir;

  /// Al publicar se descarta el RIR incompatible; el borrador original se conserva.
  double? get applicableTargetRir => targetType.supportsRir ? targetRir : null;
  final int? targetPaceMinSecondsPerKm;
  final int? targetPaceMaxSecondsPerKm;
  final RunningStepMetadata? runningStep;
  final RunningRecoveryType? recoveryType;
  final int? recoveryDurationSeconds;
  final double? recoveryDistanceMeters;

  @override
  List<Object?> get props => [
    targetType,
    targetValue,
    restAfterSeconds,
    targetLoadKg,
    targetRir,
    targetPaceMinSecondsPerKm,
    targetPaceMaxSecondsPerKm,
    recoveryType,
    recoveryDurationSeconds,
    recoveryDistanceMeters,
    runningStep,
  ];
}

class WorkoutExerciseDraft extends Equatable {
  const WorkoutExerciseDraft({required this.exerciseId, required this.sets});

  final String exerciseId;
  final List<WorkoutSetDraft> sets;

  @override
  List<Object?> get props => [exerciseId, sets];
}

/// Agrupación editable de ejercicios dentro de una sesión.
///
/// El formato determina la validación, el orden y, cuando corresponde, el
/// comportamiento temporal de la ejecución.
class WorkoutBlockDraft extends Equatable {
  const WorkoutBlockDraft({
    required this.name,
    required this.exercises,
    this.format = WorkoutBlockFormat.straightSets,
    this.rounds = 1,
    this.restAfterSeconds = 0,
    this.timeCapSeconds,
  });

  final String name;
  final WorkoutBlockFormat format;
  final int rounds;
  final int restAfterSeconds;
  final int? timeCapSeconds;
  final List<WorkoutExerciseDraft> exercises;

  @override
  List<Object?> get props => [
    name,
    format,
    rounds,
    restAfterSeconds,
    timeCapSeconds,
    exercises,
  ];
}

class CreatePersonalWorkoutInput extends Equatable {
  const CreatePersonalWorkoutInput({
    required this.name,
    required this.blocks,
    this.description,
    this.estimatedDurationMinutes,
    this.warmupTemplateId,
    this.warmupCanBeSkipped = true,
    this.isPrivateWarmup = false,
  });

  final String name;
  final String? description;
  final int? estimatedDurationMinutes;
  final List<WorkoutBlockDraft> blocks;
  final String? warmupTemplateId;
  final bool warmupCanBeSkipped;
  final bool isPrivateWarmup;

  @override
  List<Object?> get props => [
    name,
    description,
    estimatedDurationMinutes,
    blocks,
    warmupTemplateId,
    warmupCanBeSkipped,
    isPrivateWarmup,
  ];
}

/// Datos ligeros para descubrir una sesión sin cargar todos sus bloques.
class WorkoutTemplateSummary extends Equatable {
  const WorkoutTemplateSummary({
    required this.id,
    required this.name,
    required this.description,
    required this.estimatedDurationMinutes,
    required this.origin,
    required this.version,
    this.isRunning = false,
    this.isHybrid = false,
    this.exerciseNames = const [],
  });

  final String id;
  final String name;
  final String? description;
  final int? estimatedDurationMinutes;
  final WorkoutTemplateOrigin origin;
  final int version;
  final bool isRunning;
  final bool isHybrid;
  final List<String> exerciseNames;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    estimatedDurationMinutes,
    origin,
    version,
    isRunning,
    isHybrid,
    exerciseNames,
  ];
}

class WorkoutTemplate extends Equatable {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.estimatedDurationMinutes,
    required this.version,
    required this.blocks,
    this.warmupTemplateId,
    this.warmupName,
    this.warmupCanBeSkipped = true,
    this.isPrivateWarmup = false,
  });

  final String id;
  final String name;
  final String? description;
  final int? estimatedDurationMinutes;
  final int version;
  final List<WorkoutBlock> blocks;
  final String? warmupTemplateId;
  final String? warmupName;
  final bool warmupCanBeSkipped;
  final bool isPrivateWarmup;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    estimatedDurationMinutes,
    version,
    blocks,
    warmupTemplateId,
    warmupName,
    warmupCanBeSkipped,
    isPrivateWarmup,
  ];
}

class WorkoutBlock extends Equatable {
  const WorkoutBlock({
    required this.id,
    required this.name,
    required this.format,
    required this.rounds,
    required this.restAfterSeconds,
    required this.items,
    this.timeCapSeconds,
    this.attachedWarmup = false,
  });

  final String id;
  final String name;
  final WorkoutBlockFormat format;
  final int rounds;
  final int? timeCapSeconds;
  final int restAfterSeconds;
  final List<WorkoutItem> items;
  final bool attachedWarmup;

  @override
  List<Object?> get props => [
    id,
    name,
    format,
    rounds,
    timeCapSeconds,
    restAfterSeconds,
    items,
    attachedWarmup,
  ];
}

class WorkoutItem extends Equatable {
  const WorkoutItem({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    this.exerciseDescription,
    this.notes,
  });

  final String id;
  final String exerciseId;
  final String exerciseName;
  final String? exerciseDescription;
  final String? notes;
  final List<WorkoutSet> sets;

  @override
  List<Object?> get props => [
    id,
    exerciseId,
    exerciseName,
    exerciseDescription,
    notes,
    sets,
  ];
}

class WorkoutSet extends Equatable {
  const WorkoutSet({
    required this.id,
    required this.order,
    required this.restAfterSeconds,
    this.performancePrescription,
    this.targetReps,
    this.targetDurationSeconds,
    this.targetDistanceMeters,
    this.targetLoadKg,
    this.targetRpe,
    this.targetRir,
    this.targetPaceMinSecondsPerKm,
    this.targetPaceMaxSecondsPerKm,
    this.recoveryType,
    this.recoveryDurationSeconds,
    this.recoveryDistanceMeters,
    this.runningStep,
  });

  final String id;
  final PerformanceSetPrescription? performancePrescription;
  bool get usesRir =>
      performancePrescription?.usesRir ??
      supportsRirForTask(
        measurement:
            targetReps != null &&
                targetDurationSeconds == null &&
                targetDistanceMeters == null
            ? 'REPS'
            : 'DURATION',
      );

  final int order;
  final int? targetReps;
  final int? targetDurationSeconds;
  final double? targetDistanceMeters;
  final double? targetLoadKg;
  final double? targetRpe;
  final double? targetRir;
  final int? targetPaceMinSecondsPerKm;
  final int? targetPaceMaxSecondsPerKm;
  final RunningStepMetadata? runningStep;
  final RunningRecoveryType? recoveryType;
  final int? recoveryDurationSeconds;
  final double? recoveryDistanceMeters;
  final int restAfterSeconds;

  @override
  List<Object?> get props => [
    id,
    performancePrescription,
    order,
    targetReps,
    targetDurationSeconds,
    targetDistanceMeters,
    targetLoadKg,
    targetRpe,
    targetRir,
    targetPaceMinSecondsPerKm,
    targetPaceMaxSecondsPerKm,
    recoveryType,
    recoveryDurationSeconds,
    recoveryDistanceMeters,
    runningStep,
    restAfterSeconds,
  ];
}
