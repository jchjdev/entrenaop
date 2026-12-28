import 'package:equatable/equatable.dart';
import 'package:workout_core/device_activity_summary.dart';
import 'package:workout_core/performance_set.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_session_type.dart';

export 'workout_session_type.dart';

enum WorkoutExecutionStatus { inProgress, completed, abandoned }

enum WorkoutSetStatus { pending, completed, skipped }

enum WorkoutAbandonmentReason { lackOfTime, tooDifficult, discomfort, other }

enum WorkoutResultSource { manual, device }

class WorkoutExecution extends Equatable {
  const WorkoutExecution({
    required this.id,
    required this.templateId,
    required this.templateName,
    required this.templateVersion,
    required this.status,
    required this.startedAt,
    required this.sets,
    this.sessionType = WorkoutSessionType.unclassified,
    this.sessionTypePolicy,
    this.amrapResults = const [],
    this.completedAt,
    this.finalRpe,
    this.notes,
    this.abandonmentReason,
    this.averageHeartRateBpm,
    this.maxHeartRateBpm,
    this.resultSource,
    this.observedTimerSeconds,
    this.observedElapsedSeconds,
    this.observedDistanceMeters,
    this.deviceResults = const [],
    this.deviceDetailsIncomplete = false,
    this.canFinishWithoutFullRecording = false,
    this.completedWithoutFullRecording = false,
  });

  final String id;
  final String templateId;
  final String templateName;
  final int templateVersion;
  final WorkoutSessionType sessionType;
  final String? sessionTypePolicy;
  final WorkoutExecutionStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int? finalRpe;
  final String? notes;
  final WorkoutAbandonmentReason? abandonmentReason;
  final int? averageHeartRateBpm;
  final int? maxHeartRateBpm;
  final WorkoutResultSource? resultSource;
  final double? observedTimerSeconds;
  final double? observedElapsedSeconds;
  final double? observedDistanceMeters;
  final List<DeviceActivitySummary> deviceResults;
  final bool deviceDetailsIncomplete;
  final bool canFinishWithoutFullRecording;
  final bool completedWithoutFullRecording;
  Duration? get measuredDuration => observedTimerSeconds == null
      ? null
      : Duration(microseconds: (observedTimerSeconds! * 1000000).round());
  final List<WorkoutExecutionSet> sets;
  final List<WorkoutAmrapResult> amrapResults;

  WorkoutAmrapResult? amrapResultFor(int blockOrder) {
    for (final result in amrapResults) {
      if (result.blockOrder == blockOrder) return result;
    }
    return null;
  }

  WorkoutExecutionSet? get currentSet {
    for (final set in sets) {
      if (set.status == WorkoutSetStatus.pending) return set;
    }
    return null;
  }

  int get completedSetCount =>
      sets.where((set) => set.status == WorkoutSetStatus.completed).length;

  int get skippedSetCount =>
      sets.where((set) => set.status == WorkoutSetStatus.skipped).length;

  /// Una serie queda resuelta tanto si se completa como si se omite.
  /// Usamos este dato para el progreso sin confundir ambos resultados.
  int get resolvedSetCount => completedSetCount + skippedSetCount;

  WorkoutExecution copyWith({
    WorkoutExecutionStatus? status,
    DateTime? completedAt,
    int? finalRpe,
    String? notes,
    WorkoutAbandonmentReason? abandonmentReason,
    int? averageHeartRateBpm,
    int? maxHeartRateBpm,
    WorkoutResultSource? resultSource,
    List<WorkoutExecutionSet>? sets,
    List<WorkoutAmrapResult>? amrapResults,
    bool? completedWithoutFullRecording,
  }) => WorkoutExecution(
    id: id,
    templateId: templateId,
    templateName: templateName,
    templateVersion: templateVersion,
    sessionType: sessionType,
    sessionTypePolicy: sessionTypePolicy,
    status: status ?? this.status,
    startedAt: startedAt,
    completedAt: completedAt ?? this.completedAt,
    finalRpe: finalRpe ?? this.finalRpe,
    notes: notes ?? this.notes,
    abandonmentReason: abandonmentReason ?? this.abandonmentReason,
    averageHeartRateBpm: averageHeartRateBpm ?? this.averageHeartRateBpm,
    maxHeartRateBpm: maxHeartRateBpm ?? this.maxHeartRateBpm,
    resultSource: resultSource ?? this.resultSource,
    observedTimerSeconds: observedTimerSeconds,
    observedElapsedSeconds: observedElapsedSeconds,
    observedDistanceMeters: observedDistanceMeters,
    deviceResults: deviceResults,
    deviceDetailsIncomplete: deviceDetailsIncomplete,
    canFinishWithoutFullRecording: canFinishWithoutFullRecording,
    completedWithoutFullRecording:
        completedWithoutFullRecording ?? this.completedWithoutFullRecording,
    sets: sets ?? this.sets,
    amrapResults: amrapResults ?? this.amrapResults,
  );

  @override
  List<Object?> get props => [
    id,
    templateId,
    templateName,
    templateVersion,
    sessionType,
    sessionTypePolicy,
    status,
    startedAt,
    completedAt,
    finalRpe,
    notes,
    abandonmentReason,
    averageHeartRateBpm,
    maxHeartRateBpm,
    resultSource,
    observedTimerSeconds,
    observedElapsedSeconds,
    observedDistanceMeters,
    deviceResults,
    deviceDetailsIncomplete,
    canFinishWithoutFullRecording,
    completedWithoutFullRecording,
    sets,
    amrapResults,
  ];
}

class WorkoutAmrapResult extends Equatable {
  const WorkoutAmrapResult({
    required this.blockOrder,
    required this.completedRounds,
    required this.completedAt,
    this.partialItemOrder,
    this.partialReps = 0,
  });

  final int blockOrder;
  final int completedRounds;
  final int? partialItemOrder;
  final int partialReps;
  final DateTime completedAt;

  @override
  List<Object?> get props => [
    blockOrder,
    completedRounds,
    partialItemOrder,
    partialReps,
    completedAt,
  ];
}

class WorkoutAmrapResultInput extends Equatable {
  const WorkoutAmrapResultInput({
    required this.executionId,
    required this.blockOrder,
    required this.completedRounds,
    this.partialItemOrder,
    this.partialReps = 0,
  });

  final String executionId;
  final int blockOrder;
  final int completedRounds;
  final int? partialItemOrder;
  final int partialReps;

  @override
  List<Object?> get props => [
    executionId,
    blockOrder,
    completedRounds,
    partialItemOrder,
    partialReps,
  ];
}

/// Resultado real introducido por el deportista al terminar una serie.
///
/// Se mantiene separado de [WorkoutExecutionSet] para no reutilizar por error
/// la prescripcion como si fuera el resultado ejecutado.
class WorkoutSetResultInput extends Equatable {
  const WorkoutSetResultInput({
    required this.resultId,
    this.performanceResult,
    this.actualReps,
    this.actualDurationSeconds,
    this.actualDistanceMeters,
    this.actualLoadKg,
    this.actualRpe,
    this.actualRir,
    this.actualRecoveryDurationSeconds,
    this.actualRecoveryDistanceMeters,
    this.resultSource = WorkoutResultSource.manual,
  });

  final String resultId;
  final PerformanceSetResult? performanceResult;
  final int? actualReps;
  final int? actualDurationSeconds;
  final double? actualDistanceMeters;
  final double? actualLoadKg;
  final double? actualRpe;
  final double? actualRir;
  final int? actualRecoveryDurationSeconds;
  final double? actualRecoveryDistanceMeters;
  final WorkoutResultSource resultSource;

  @override
  List<Object?> get props => [
    resultId,
    performanceResult,
    actualReps,
    actualDurationSeconds,
    actualDistanceMeters,
    actualLoadKg,
    actualRpe,
    actualRir,
    actualRecoveryDurationSeconds,
    actualRecoveryDistanceMeters,
    resultSource,
  ];
}

/// Corrección explícita de una serie ya guardada.
///
/// El motivo acompaña al cambio para que el servidor pueda conservar una
/// auditoría y limitar las correcciones sin confiar en la interfaz.
class WorkoutSetCorrectionInput extends Equatable {
  const WorkoutSetCorrectionInput({
    required this.resultId,
    required this.reason,
    this.performanceResult,
    this.actualReps,
    this.actualDurationSeconds,
    this.actualDistanceMeters,
    this.actualLoadKg,
    this.actualRpe,
    this.actualRir,
    this.actualRecoveryDurationSeconds,
    this.actualRecoveryDistanceMeters,
    this.resultSource = WorkoutResultSource.manual,
  });

  final String resultId;
  final String reason;
  final PerformanceSetResult? performanceResult;
  final int? actualReps;
  final int? actualDurationSeconds;
  final double? actualDistanceMeters;
  final double? actualLoadKg;
  final double? actualRpe;
  final double? actualRir;
  final int? actualRecoveryDurationSeconds;
  final double? actualRecoveryDistanceMeters;
  final WorkoutResultSource resultSource;

  @override
  List<Object?> get props => [
    resultId,
    reason,
    performanceResult,
    actualReps,
    actualDurationSeconds,
    actualDistanceMeters,
    actualLoadKg,
    actualRpe,
    actualRir,
    actualRecoveryDurationSeconds,
    actualRecoveryDistanceMeters,
    resultSource,
  ];
}

class WorkoutExecutionSet extends Equatable {
  const WorkoutExecutionSet({
    required this.id,
    required this.blockOrder,
    required this.blockName,
    this.blockFormat = WorkoutBlockFormat.straightSets,
    this.blockTimeCapSeconds,
    this.warmupCanBeSkipped = true,
    required this.itemOrder,
    required this.exerciseId,
    required this.exerciseName,
    required this.setOrder,
    required this.restAfterSeconds,
    required this.status,
    this.performancePrescription,
    this.performanceResult,
    this.targetReps,
    this.exerciseDescription,
    this.itemInstructions,
    this.exerciseVideoUrl,
    this.exerciseMediaFrozen = false,
    this.exerciseImageUrl,
    this.targetDurationSeconds,
    this.targetDistanceMeters,
    this.targetLoadKg,
    this.targetRpe,
    this.targetRir,
    this.targetPaceMinSecondsPerKm,
    this.targetPaceMaxSecondsPerKm,
    this.runningStep,
    this.manualDistanceOptional = false,
    this.recoveryType,
    this.recoveryDurationSeconds,
    this.recoveryDistanceMeters,
    this.actualReps,
    this.actualDurationSeconds,
    this.actualDistanceMeters,
    this.actualLoadKg,
    this.actualRpe,
    this.actualRir,
    this.actualRecoveryDurationSeconds,
    this.actualRecoveryDistanceMeters,
    this.resultSource,
    this.completedAt,
    this.observedDurationSeconds,
    this.observedRecoveryDurationSeconds,
  });

  final String id;
  final int blockOrder;
  final String blockName;
  final WorkoutBlockFormat blockFormat;
  final int? blockTimeCapSeconds;
  final bool warmupCanBeSkipped;
  final int itemOrder;
  final String exerciseId;
  final String exerciseName;
  final String? exerciseDescription;

  /// Instrucciones de esta sesión, conservadas al iniciar la ejecución.
  final String? itemInstructions;
  final String? exerciseVideoUrl;
  final bool exerciseMediaFrozen;
  final String? exerciseImageUrl;

  String? imageForExecution(String? currentImageUrl) =>
      exerciseMediaFrozen ? exerciseImageUrl : currentImageUrl;
  final int setOrder;
  final int? targetReps;
  final int? targetDurationSeconds;
  final double? targetDistanceMeters;
  final double? targetLoadKg;
  final double? targetRpe;
  final double? targetRir;
  final int? targetPaceMinSecondsPerKm;
  final int? targetPaceMaxSecondsPerKm;
  final RunningStepMetadata? runningStep;
  final bool manualDistanceOptional;
  final RunningRecoveryType? recoveryType;
  final int? recoveryDurationSeconds;
  final double? recoveryDistanceMeters;
  final int restAfterSeconds;
  final WorkoutSetStatus status;
  final PerformanceSetPrescription? performancePrescription;
  final PerformanceSetResult? performanceResult;
  final int? actualReps;
  final int? actualDurationSeconds;
  final double? actualDistanceMeters;
  final double? actualLoadKg;
  final double? actualRpe;
  final double? actualRir;
  final int? actualRecoveryDurationSeconds;
  final double? actualRecoveryDistanceMeters;
  final WorkoutResultSource? resultSource;
  final DateTime? completedAt;
  final double? observedDurationSeconds, observedRecoveryDurationSeconds;
  double? get measuredDurationSeconds =>
      resultSource == WorkoutResultSource.device
      ? observedDurationSeconds ?? actualDurationSeconds?.toDouble()
      : actualDurationSeconds?.toDouble();
  double? get measuredRecoverySeconds =>
      resultSource == WorkoutResultSource.device
      ? observedRecoveryDurationSeconds ??
            actualRecoveryDurationSeconds?.toDouble()
      : actualRecoveryDurationSeconds?.toDouble();

  bool get supportsLoadRecording =>
      targetLoadKg != null ||
      actualLoadKg != null ||
      switch (blockFormat) {
        WorkoutBlockFormat.running ||
        WorkoutBlockFormat.warmUp ||
        WorkoutBlockFormat.coolDown => false,
        _ => true,
      };

  /// Los objetivos heredados de duración no habilitan nuevos registros de RIR.
  bool get usesRir =>
      performancePrescription?.usesRir ??
      supportsRirForTask(
        measurement:
            targetReps != null &&
                targetDurationSeconds == null &&
                targetDistanceMeters == null
            ? 'REPS'
            : 'DURATION',
        intent: blockFormat == WorkoutBlockFormat.running ? 'practice' : 'work',
      );

  bool get isGrouped =>
      blockFormat == WorkoutBlockFormat.superset ||
      blockFormat == WorkoutBlockFormat.circuit ||
      blockFormat == WorkoutBlockFormat.intervals ||
      blockFormat == WorkoutBlockFormat.tabata ||
      blockFormat == WorkoutBlockFormat.emom ||
      blockFormat == WorkoutBlockFormat.amrap;

  int get roundNumber => setOrder + 1;

  bool canBeCorrectedAt(DateTime now) {
    final savedAt = completedAt;
    return status == WorkoutSetStatus.completed &&
        savedAt != null &&
        !now.isAfter(savedAt.add(const Duration(hours: 24)));
  }

  WorkoutExecutionSet copyWith({
    int? restAfterSeconds,
    bool replaceResult = false,
    PerformanceSetResult? performanceResult,
    WorkoutSetStatus? status,
    int? actualReps,
    int? actualDurationSeconds,
    double? actualDistanceMeters,
    double? actualLoadKg,
    double? actualRpe,
    double? actualRir,
    int? actualRecoveryDurationSeconds,
    double? actualRecoveryDistanceMeters,
    WorkoutResultSource? resultSource,
    DateTime? completedAt,
  }) => WorkoutExecutionSet(
    id: id,
    blockOrder: blockOrder,
    blockName: blockName,
    blockFormat: blockFormat,
    blockTimeCapSeconds: blockTimeCapSeconds,
    warmupCanBeSkipped: warmupCanBeSkipped,
    itemOrder: itemOrder,
    exerciseId: exerciseId,
    exerciseName: exerciseName,
    exerciseDescription: exerciseDescription,
    itemInstructions: itemInstructions,
    exerciseVideoUrl: exerciseVideoUrl,
    exerciseMediaFrozen: exerciseMediaFrozen,
    exerciseImageUrl: exerciseImageUrl,
    setOrder: setOrder,
    targetReps: targetReps,
    targetDurationSeconds: targetDurationSeconds,
    targetDistanceMeters: targetDistanceMeters,
    targetLoadKg: targetLoadKg,
    targetRpe: targetRpe,
    targetRir: targetRir,
    targetPaceMinSecondsPerKm: targetPaceMinSecondsPerKm,
    targetPaceMaxSecondsPerKm: targetPaceMaxSecondsPerKm,
    runningStep: runningStep,
    manualDistanceOptional: manualDistanceOptional,
    recoveryType: recoveryType,
    recoveryDurationSeconds: recoveryDurationSeconds,
    recoveryDistanceMeters: recoveryDistanceMeters,
    restAfterSeconds: restAfterSeconds ?? this.restAfterSeconds,
    status: status ?? this.status,
    performancePrescription: performancePrescription,
    performanceResult: replaceResult
        ? performanceResult
        : performanceResult ?? this.performanceResult,
    actualReps: replaceResult ? actualReps : actualReps ?? this.actualReps,
    actualDurationSeconds: replaceResult
        ? actualDurationSeconds
        : actualDurationSeconds ?? this.actualDurationSeconds,
    actualDistanceMeters: replaceResult
        ? actualDistanceMeters
        : actualDistanceMeters ?? this.actualDistanceMeters,
    actualLoadKg: replaceResult
        ? actualLoadKg
        : actualLoadKg ?? this.actualLoadKg,
    actualRpe: replaceResult ? actualRpe : actualRpe ?? this.actualRpe,
    actualRir: replaceResult ? actualRir : actualRir ?? this.actualRir,
    actualRecoveryDurationSeconds: replaceResult
        ? actualRecoveryDurationSeconds
        : actualRecoveryDurationSeconds ?? this.actualRecoveryDurationSeconds,
    actualRecoveryDistanceMeters: replaceResult
        ? actualRecoveryDistanceMeters
        : actualRecoveryDistanceMeters ?? this.actualRecoveryDistanceMeters,
    resultSource: resultSource ?? this.resultSource,
    completedAt: completedAt ?? this.completedAt,
    observedDurationSeconds:
        replaceResult ||
            resultSource == WorkoutResultSource.manual ||
            actualDurationSeconds != null &&
                actualDurationSeconds != this.actualDurationSeconds
        ? null
        : observedDurationSeconds,
    observedRecoveryDurationSeconds:
        replaceResult ||
            resultSource == WorkoutResultSource.manual ||
            actualRecoveryDurationSeconds != null &&
                actualRecoveryDurationSeconds !=
                    this.actualRecoveryDurationSeconds
        ? null
        : observedRecoveryDurationSeconds,
  );

  @override
  List<Object?> get props => [
    id,
    blockOrder,
    blockName,
    blockFormat,
    blockTimeCapSeconds,
    warmupCanBeSkipped,
    itemOrder,
    exerciseId,
    exerciseName,
    exerciseDescription,
    itemInstructions,
    exerciseVideoUrl,
    exerciseMediaFrozen,
    exerciseImageUrl,
    setOrder,
    targetReps,
    targetDurationSeconds,
    targetDistanceMeters,
    targetLoadKg,
    targetRpe,
    targetRir,
    targetPaceMinSecondsPerKm,
    targetPaceMaxSecondsPerKm,
    runningStep,
    manualDistanceOptional,
    recoveryType,
    recoveryDurationSeconds,
    recoveryDistanceMeters,
    restAfterSeconds,
    status,
    performancePrescription,
    performanceResult,
    actualReps,
    actualDurationSeconds,
    actualDistanceMeters,
    actualLoadKg,
    actualRpe,
    actualRir,
    actualRecoveryDurationSeconds,
    actualRecoveryDistanceMeters,
    resultSource,
    completedAt,
    observedDurationSeconds,
    observedRecoveryDurationSeconds,
  ];
}
