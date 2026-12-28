import 'package:entrenaop/features/workouts/domain/services/workout_execution_rest_policy.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_session_draft_store.dart';

import '../../domain/services/workout_amrap_draft_store.dart';
import '../../domain/services/workout_rest_plan.dart';
import '../../domain/services/phone_run_plan.dart';
import '../../domain/entities/workout_amrap_save_failure.dart';

import 'package:entrenaop/features/exercises/domain/entities/exercise_entity.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercise_by_id_usecase.dart';

import 'dart:async';

import '../../domain/services/local_workout_session.dart';
import '../../domain/services/workout_start_plan.dart';
import '../../domain/services/workout_block_timeline.dart';

import 'package:bloc/bloc.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_execution.dart';
import 'package:entrenaop/features/workouts/domain/entities/pending_workout_mutation.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_timer_store.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/features/workouts/domain/usecases/workout_execution_usecases.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/active_workout_state.dart';

class ActiveWorkoutCubit extends Cubit<ActiveWorkoutState> {
  ActiveWorkoutCubit({
    required this.executionId,
    this.localSession,
    this.startPlan,
    this.remoteExecution,
    required WorkoutSessionDraftStore sessionDraftStore,
    required WorkoutAmrapDraftStore amrapDraftStore,
    CorrectWorkoutSetUseCase? correctSet,
    GetExerciseByIdUseCase? getExercise,
    required GetWorkoutExecutionUseCase getExecution,
    required CompleteWorkoutSetUseCase completeSet,
    required CompleteAmrapBlockUseCase completeAmrap,
    required SkipWorkoutSetUseCase skipSet,
    required FinishWorkoutExecutionUseCase finishExecution,
    required FinishWorkoutWithoutFullRecordingUseCase
    finishWithoutFullRecording,
    required AbandonWorkoutExecutionUseCase abandonExecution,
    required DiscardWorkoutExecutionUseCase discardExecution,
    required GetPendingWorkoutMutationCountUseCase getPendingMutationCount,
    required WorkoutTimerStore timerStore,
    required WorkoutCueService cueService,
    DateTime Function()? now,
  }) : _amrapDraftStore = amrapDraftStore,
       _draftStore = sessionDraftStore,
       _correctSet = correctSet,
       _getExercise = getExercise,
       _getExecution = getExecution,
       _completeSet = completeSet,
       _completeAmrap = completeAmrap,
       _skipSet = skipSet,
       _finishExecution = finishExecution,
       _finishWithoutFullRecording = finishWithoutFullRecording,
       _abandonExecution = abandonExecution,
       _discardExecution = discardExecution,
       _getPendingMutationCount = getPendingMutationCount,
       _timerStore = timerStore,
       _cueService = cueService,
       _now = now ?? DateTime.now,
       super(const ActiveWorkoutState());

  final String executionId;
  final LocalWorkoutSession? localSession;
  final WorkoutStartPlan? startPlan;
  StreamSubscription<void>? _syncSubscription;
  final GetWorkoutExecutionUseCase? remoteExecution;
  Set<int>? _manualBlocks;
  Map<String, int> _rests = const {};
  int? _resumeBlock;
  final GetWorkoutExecutionUseCase _getExecution;
  final CompleteWorkoutSetUseCase _completeSet;
  final CompleteAmrapBlockUseCase _completeAmrap;
  final SkipWorkoutSetUseCase _skipSet;
  final FinishWorkoutExecutionUseCase _finishExecution;
  final FinishWorkoutWithoutFullRecordingUseCase _finishWithoutFullRecording;
  final AbandonWorkoutExecutionUseCase _abandonExecution;
  final DiscardWorkoutExecutionUseCase _discardExecution;
  final GetPendingWorkoutMutationCountUseCase _getPendingMutationCount;
  final WorkoutTimerStore _timerStore;
  final WorkoutCueService _cueService;
  final DateTime Function() _now;
  Timer? _restTimer;
  DateTime? _restEndsAt;
  final WorkoutSessionDraftStore _draftStore;
  final WorkoutAmrapDraftStore _amrapDraftStore;
  final _amrapDrafts = <int, WorkoutAmrapDraft>{};
  final CorrectWorkoutSetUseCase? _correctSet;
  final GetExerciseByIdUseCase? _getExercise;
  final _drafts = <String, WorkoutSessionSetDraft>{};
  final _exercises = <String, ExerciseEntity>{};
  final _savedSetIds = <String>{};
  bool _draftBusy = false;
  bool _checkingDiscard = false;

  // La proyección local permite seguir entrenando; nunca se envía al motor
  // una serie sin confirmar ni se altera su prescripción histórica.
  WorkoutExecution _projectExecution(WorkoutExecution execution) {
    if (execution.status != WorkoutExecutionStatus.inProgress) return execution;
    var projected = withSessionRests(execution, _rests);
    for (final draft in _drafts.values.where((d) => d.endedAt != null)) {
      projected = _completeLocally(
        projected,
        draft.result.resultId,
        draft.result,
        completedAt: draft.endedAt,
      );
    }
    return projected;
  }

  Future<WorkoutExecution?> _readProjectedExecution() async {
    final execution = await _getExecution(executionId);
    return execution == null ? null : _projectExecution(execution);
  }

  void _publish(ActiveWorkoutState next) {
    if (isClosed) return;
    final execution = next.execution == null
        ? null
        : _projectExecution(next.execution!);
    emit(
      ActiveWorkoutState(
        status: next.status,
        execution: execution,
        restSecondsRemaining: next.restSecondsRemaining,
        restEndsAt: next.status == ActiveWorkoutStatus.resting
            ? _restEndsAt
            : null,
        restCanBeSkipped: next.restCanBeSkipped,
        pendingSyncCount: next.pendingSyncCount,
        errorMessage: next.errorMessage,
        drafts: Map.unmodifiable(_drafts),
        exercises: Map.unmodifiable(_exercises),
        draftBusy: _draftBusy,
        manualBlocks: _manualBlocks,
        resumeBlock: _resumeBlock,
        amrapDrafts: Map.unmodifiable(_amrapDrafts),
      ),
    );
  }

  void _refresh({String? error}) => _publish(
    ActiveWorkoutState(
      status: state.status,
      execution: state.execution,
      restSecondsRemaining: state.restSecondsRemaining,
      restCanBeSkipped: state.restCanBeSkipped,
      pendingSyncCount: state.pendingSyncCount,
      errorMessage: error,
    ),
  );

  Future<void> _onSync() async {
    if (isClosed || state.pendingSyncCount == 0) return;
    try {
      final count = await _getPendingMutationCount();
      if (isClosed ||
          count == state.pendingSyncCount ||
          state.status == ActiveWorkoutStatus.saving) {
        return;
      }
      _publish(
        ActiveWorkoutState(
          status: state.status,
          execution: state.execution,
          restSecondsRemaining: state.restSecondsRemaining,
          restCanBeSkipped: state.restCanBeSkipped,
          pendingSyncCount: count,
          errorMessage: state.errorMessage,
        ),
      );
    } catch (_) {
      // Si cambió la cuenta no se consulta ni publica la cola del nuevo perfil.
    }
  }

  Future<void> _loadExercises(WorkoutExecution execution) async {
    final getExercise = _getExercise;
    if (getExercise == null) return;
    final ids = execution.sets.map((s) => s.exerciseId).toSet().toList();
    for (var offset = 0; offset < ids.length; offset += 4) {
      if (isClosed) return;
      await Future.wait(
        ids.skip(offset).take(4).map((id) async {
          try {
            final exercise = await getExercise(id);
            if (!isClosed && exercise != null) _exercises[id] = exercise;
          } catch (_) {
            /* Una foto fallida no bloquea el entrenamiento. */
          }
        }),
      );
      if (!isClosed) _refresh(error: state.errorMessage);
    }
  }

  Future<void> updateDraft(
    WorkoutSetResultInput result,
    Map<String, String> fields, {
    bool hasMeasuredResult = false,
  }) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return;
    final execution = state.execution;
    if (execution == null ||
        execution.status != WorkoutExecutionStatus.inProgress) {
      return;
    }
    final matches = execution.sets.where((s) => s.id == result.resultId);
    if (matches.isEmpty || matches.first.performancePrescription != null) {
      return;
    }
    final set = matches.first;
    final old = _drafts[result.resultId];
    final draft = WorkoutSessionSetDraft(
      result: result,
      fields: Map.unmodifiable(fields),
      endedAt:
          old?.endedAt ??
          (set.status == WorkoutSetStatus.completed
              ? set.completedAt ?? DateTime.now().toUtc()
              : null),
      saved: old?.saved ?? _savedSetIds.contains(set.id),
      needsCorrection: (old?.saved ?? _savedSetIds.contains(set.id)),
      hasMeasuredResult: hasMeasuredResult,
    );
    _drafts[result.resultId] = draft.copyWith(
      confirmed: draft.endedAt != null && draft.canRecordAutomatically(set),
    );
    try {
      await _draftStore.write(executionId, Map.of(_drafts));
      _refresh();
    } catch (_) {
      _refresh(
        error: 'No se ha podido guardar el borrador en este dispositivo. Reintenta antes de salir.',
      );
    }
  }

  /// Traslada las mediciones al registro editable de la ejecución actual.
  Future<bool> importPhoneRunDrafts(
    Map<String, WorkoutSessionSetDraft> drafts,
  ) async {
    final execution = state.execution;
    if (isClosed ||
        _draftBusy ||
        state.status == ActiveWorkoutStatus.saving ||
        execution == null ||
        execution.status != WorkoutExecutionStatus.inProgress) {
      return false;
    }
    final pending = execution.sets
        .where(
          (set) =>
              set.status == WorkoutSetStatus.pending &&
              supportsPhoneRunSet(set),
        )
        .map((set) => set.id)
        .toSet();
    if (drafts.entries.any(
      (entry) =>
          !pending.contains(entry.key) ||
          entry.value.result.resultId != entry.key,
    )) {
      return false;
    }
    if (drafts.isEmpty) return true;
    _draftBusy = true;
    _refresh();
    final merged = {..._drafts, ...drafts};
    try {
      await _draftStore.write(executionId, merged);
      if (isClosed) return false;
      _drafts.addAll(drafts);
      _draftBusy = false;
      _refresh();
      return true;
    } catch (_) {
      _draftBusy = false;
      _refresh(error: 'No se han podido conservar los parciales del móvil.');
      return false;
    }
  }

  /// Si el sistema suspendió el proceso, se recuperan todos los intervalos
  /// vencidos en una sola escritura. La sesión solo avanza tras guardarlos.
  Future<bool> endTimedIntervals(Map<String, DateTime> ends) async {
    if (isClosed || ends.isEmpty || state.status != ActiveWorkoutStatus.ready) {
      return false;
    }
    final execution = state.execution!;
    final first = execution.currentSet;
    if (first == null) return false;
    final block = execution.sets
        .where((set) => set.blockOrder == first.blockOrder)
        .toList();
    if (!supportsTimedBlock(block)) return false;
    final changes = <String, WorkoutSessionSetDraft>{};
    for (final set in block.where(
      (s) => s.status == WorkoutSetStatus.pending,
    )) {
      final end = ends[set.id];
      if (end == null) break;
      changes[set.id] = timedDraft(set, end, _drafts[set.id]);
    }
    if (changes.length != ends.length) return false;
    return _saveIntervals(changes);
  }

  Future<bool> confirmBlock(int order) async {
    final execution = state.execution;
    if (execution == null || state.status != ActiveWorkoutStatus.ready) {
      return false;
    }
    final sets = reviewableIntervals(execution, order, _drafts);
    if (sets.isEmpty || sets.any((s) => !_drafts[s.id]!.canConfirm(s))) {
      return false;
    }
    return _saveIntervals({
      for (final s in sets) s.id: _drafts[s.id]!.copyWith(confirmed: true),
    });
  }

  Future<bool> _saveIntervals(
    Map<String, WorkoutSessionSetDraft> changes,
  ) async {
    if (_draftBusy) return false;
    _draftBusy = true;
    try {
      await _draftStore.write(executionId, {..._drafts, ...changes});
      if (isClosed) return true;
      _drafts.addAll(changes);
      _draftBusy = false;
      _refresh();
      return true;
    } catch (_) {
      _draftBusy = false;
      _refresh(error: 'No se han podido guardar los intervalos en el móvil.');
      return false;
    }
  }

  Future<void> endCurrentSet({
    int? elapsedSeconds,
    bool startRest = true,
  }) async {
    if (_draftBusy ||
        state.status == ActiveWorkoutStatus.saving ||
        state.status == ActiveWorkoutStatus.resting) {
      return;
    }
    final execution = state.execution;
    final set = execution?.currentSet;
    if (execution == null ||
        set == null ||
        set.performancePrescription != null ||
        set.blockFormat == WorkoutBlockFormat.amrap) {
      return;
    }
    _draftBusy = true;
    _refresh();
    final old = _drafts[set.id];
    final draft =
        old ??
        WorkoutSessionSetDraft(result: WorkoutSetResultInput(resultId: set.id));
    _drafts[set.id] = draft.copyWith(
      endedAt: DateTime.now().toUtc(),
      confirmed: draft.canRecordAutomatically(set),
    );
    try {
      await _draftStore.write(executionId, Map.of(_drafts));
      await _timerStore.clear(_timerId(set.id)).catchError((Object _) {});
      var updated = _completeLocally(
        execution,
        set.id,
        _drafts[set.id]!.result,
      );
      _draftBusy = false;
      final rest = workoutRestAfterSet(set, elapsedSeconds: elapsedSeconds);
      if (startRest && updated.currentSet != null && rest > 0) {
        _startRest(
          updated,
          rest,
          state.pendingSyncCount,
          canBeSkipped: set.blockFormat != WorkoutBlockFormat.emom,
        );
      } else {
        _publish(
          ActiveWorkoutState(
            status: ActiveWorkoutStatus.ready,
            execution: updated,
            pendingSyncCount: state.pendingSyncCount,
          ),
        );
      }
    } catch (_) {
      if (old == null) {
        _drafts.remove(set.id);
      } else {
        _drafts[set.id] = old;
      }
      _draftBusy = false;
      _refresh(
        error:
            'No se ha podido conservar la serie. Reintenta antes de continuar.',
      );
    }
  }

  /// Confirma una serie pendiente sin reiniciar ni detener su descanso.
  /// Los retoques de una serie ya enviada se consolidan una vez al cerrar.
  Future<bool> confirmDraft(
    WorkoutSetResultInput result,
    Map<String, String> fields,
  ) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return false;
    final set = state.execution?.sets
        .where((s) => s.id == result.resultId)
        .firstOrNull;
    if (set == null ||
        !WorkoutSessionSetDraft(result: result).canConfirm(set)) {
      _refresh(
        error:
            'Revisa los datos: faltan valores válidos para confirmar la serie.',
      );
      return false;
    }
    final old =
        _drafts[result.resultId] ??
        (set.status == WorkoutSetStatus.completed
            ? WorkoutSessionSetDraft(
                result: result,
                endedAt: set.completedAt ?? DateTime.now().toUtc(),
                saved: true,
                needsCorrection: true,
              )
            : null);
    if (old?.endedAt == null) return false;
    _draftBusy = true;
    _refresh();
    try {
      var draft = old!.copyWith(
        result: result,
        fields: Map.unmodifiable(fields),
        confirmed: true,
      );
      _drafts[result.resultId] = draft;
      await _draftStore.write(executionId, Map.of(_drafts));
      if (!draft.saved) {
        await _completeSet(result);
        _savedSetIds.add(result.resultId);
        draft = draft.copyWith(saved: true, needsCorrection: false);
        _drafts[result.resultId] = draft;
        await _draftStore.write(executionId, Map.of(_drafts));
      }
      _draftBusy = false;
      _publish(
        ActiveWorkoutState(
          status: state.status,
          execution: state.execution,
          restSecondsRemaining: state.restSecondsRemaining,
          restCanBeSkipped: state.restCanBeSkipped,
          pendingSyncCount: await _getPendingMutationCount(),
        ),
      );
      return true;
    } catch (_) {
      // La respuesta remota puede ser incierta: se conserva el dato y se
      // reintenta mediante el registro idempotente existente.
      _drafts[result.resultId] = _drafts[result.resultId]!.copyWith(
        confirmed: false,
      );
      await _draftStore
          .write(executionId, Map.of(_drafts))
          .catchError((Object _) {});
      _draftBusy = false;
      _refresh(
        error: 'No se han podido confirmar los datos. Se conserva el borrador para reintentar.',
      );
      return false;
    }
  }

  Future<void> _flushSessionEdits({bool keepUnconfirmed = false}) async {
    for (final draft in _drafts.values.toList()) {
      if (draft.endedAt == null) continue;
      if (!draft.confirmed) {
        if (keepUnconfirmed) continue;
        throw StateError('Hay series con datos pendientes de confirmar.');
      }
      if (!draft.saved) {
        await _completeSet(draft.result);
        _drafts[draft.result.resultId] = draft.copyWith(saved: true);
      } else if (draft.needsCorrection) {
        final correct = _correctSet;
        if (correct == null) {
          throw StateError('La corrección no está disponible.');
        }
        // El ejecutor local conserva en la cola el orden de registro y rectificación.
        await _getExecution(executionId);
        final r = draft.result;
        await correct(
          WorkoutSetCorrectionInput(
            resultId: r.resultId,
            reason: 'Revisión de datos durante el entrenamiento',
            actualReps: r.actualReps,
            actualDurationSeconds: r.actualDurationSeconds,
            actualDistanceMeters: r.actualDistanceMeters,
            actualLoadKg: r.actualLoadKg,
            actualRpe: r.actualRpe,
            actualRir: r.actualRir,
            actualRecoveryDurationSeconds: r.actualRecoveryDurationSeconds,
            actualRecoveryDistanceMeters: r.actualRecoveryDistanceMeters,
            performanceResult: r.performanceResult,
          ),
        );
        _drafts[r.resultId] = draft.copyWith(needsCorrection: false);
      }
      await _draftStore.write(executionId, Map.of(_drafts));
    }
  }

  Future<void> load() async {
    _syncSubscription ??= localSession?.onSynced.listen(
      (_) => unawaited(_onSync()),
    );
    _publish(const ActiveWorkoutState(status: ActiveWorkoutStatus.loading));
    try {
      var execution = await _getExecution(executionId);
      if (execution != null) {
        _savedSetIds.addAll(
          execution.sets
              .where((s) => s.status == WorkoutSetStatus.completed)
              .map((s) => s.id),
        );
        final loaded = await _draftStore.read(executionId);
        final amrapLoaded = await _amrapDraftStore.read(executionId);
        final pendingAmrap = execution.sets
            .where(
              (s) =>
                  s.blockFormat == WorkoutBlockFormat.amrap &&
                  s.status == WorkoutSetStatus.pending,
            )
            .map((s) => s.blockOrder)
            .toSet();
        _amrapDrafts.addAll(
          Map.fromEntries(
            amrapLoaded.entries.where(
              (entry) => pendingAmrap.contains(entry.key),
            ),
          ),
        );
        final ids = execution.sets.map((s) => s.id).toSet();
        _drafts.addAll(
          Map.fromEntries(loaded.entries.where((e) => ids.contains(e.key))),
        );
        for (final entry in _drafts.entries.toList()) {
          if (_savedSetIds.contains(entry.key) && !entry.value.saved) {
            _drafts[entry.key] = entry.value.copyWith(
              saved: true,
              needsCorrection: true,
            );
          }
        }
        unawaited(_loadExercises(execution));
      }
      final pendingSyncCount = await _getPendingMutationCount();
      if (execution == null) {
        _publish(
          const ActiveWorkoutState(
            status: ActiveWorkoutStatus.failure,
            errorMessage: 'No encontramos esta ejecución.',
          ),
        );
        return;
      }
      if (execution.status == WorkoutExecutionStatus.inProgress) {
        for (final draft in _drafts.values.where((d) => d.endedAt != null)) {
          execution = _completeLocally(
            execution!,
            draft.result.resultId,
            draft.result,
          );
        }
      } else {
        _drafts.clear();
        _amrapDrafts.clear();
        if (!execution.completedWithoutFullRecording) {
          await _draftStore.clear(executionId).catchError((Object _) {});
          await _amrapDraftStore.clear(executionId).catchError((Object _) {});
        }
      }
      final activeExecution = execution!;
      final local = localSession;
      if (activeExecution.status == WorkoutExecutionStatus.inProgress) {
        var choice = local?.options(executionId);
        // Una reanudación nunca debe reescribir los ajustes de la cuenta.
        if (local != null &&
            choice == null &&
            startPlan != null &&
            _drafts.isEmpty &&
            _amrapDrafts.isEmpty &&
            activeExecution.sets.every(
              (set) => set.status == WorkoutSetStatus.pending,
            )) {
          choice = startPlan!.bind(activeExecution.sets);
          await local.prepare(executionId, choice);
        }
        _rests = choice?.rests ?? const {};
        // Las sesiones iniciadas con el ejecutor anterior conservan su avance
        // por serie. El Tabata ya utilizaba antes un reloj de bloque.
        _manualBlocks = choice?.manualBlocks;
      }
      // Al pulsar Hecho en la última serie aún puede quedar recuperación,
      // incluso si la proyección ya apunta al siguiente bloque de fuerza.
      if (activeExecution.status == WorkoutExecutionStatus.inProgress) {
        final last = activeExecution.sets
            .where((set) => set.status != WorkoutSetStatus.pending)
            .lastOrNull;
        if (last != null &&
            last.blockOrder != activeExecution.currentSet?.blockOrder &&
            supportsTimedBlock([last]) &&
            await _timerStore.read(blockTimerId(executionId, last)) != null) {
          _resumeBlock = last.blockOrder;
        }
      }
      final restSnapshot = await _timerStore.read(_restTimerId);
      if (activeExecution.status == WorkoutExecutionStatus.inProgress &&
          activeExecution.currentSet != null &&
          restSnapshot?.phase == WorkoutTimerPhase.running) {
        final endsAt = restSnapshot!.phaseStartedAt
            .add(Duration(seconds: restSnapshot.targetSeconds))
            .subtract(restSnapshot.elapsedBeforeRun);
        final remaining = _secondsUntil(endsAt)
            .clamp(0, restSnapshot.targetSeconds);
        if (remaining > 0) {
          _startRest(
            activeExecution,
            remaining,
            pendingSyncCount,
            canBeSkipped: restSnapshot.restCanBeSkipped,
            totalSeconds: restSnapshot.targetSeconds,
            endsAt: endsAt,
          );
          return;
        }
      }
      if (restSnapshot != null) await _timerStore.clear(_restTimerId);
      _publish(
        ActiveWorkoutState(
          status: switch (activeExecution.status) {
            WorkoutExecutionStatus.completed => ActiveWorkoutStatus.completed,
            WorkoutExecutionStatus.abandoned => ActiveWorkoutStatus.abandoned,
            WorkoutExecutionStatus.inProgress => ActiveWorkoutStatus.ready,
          },
          execution: activeExecution,
          pendingSyncCount: pendingSyncCount,
        ),
      );
    } catch (_) {
      _publish(
        const ActiveWorkoutState(
          status: ActiveWorkoutStatus.failure,
          errorMessage: 'No hemos podido recuperar la sesión.',
        ),
      );
    }
  }

  Future<void> completeCurrentSet(
    WorkoutSetResultInput result, {
    int? restSecondsOverride,
  }) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return;
    final execution = state.execution;
    final currentSet = execution?.currentSet;
    if (execution == null || currentSet == null) return;

    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.saving,
        execution: execution,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
    try {
      final disposition = await _completeSet(result);
      _savedSetIds.add(result.resultId);
      await _timerStore.clear(_timerId(currentSet.id));
      final updated = disposition == WorkoutMutationDisposition.queued
          ? _completeLocally(execution, currentSet.id, result)
          : await _readProjectedExecution();
      if (updated == null) throw StateError('Execution disappeared');
      final pendingSyncCount = await _getPendingMutationCount();
      final restSeconds = (restSecondsOverride ?? currentSet.restAfterSeconds)
          .clamp(0, 3600)
          .toInt();
      if (updated.currentSet == null || restSeconds == 0) {
        await _timerStore.clear(_restTimerId);
        _publish(
          ActiveWorkoutState(
            status: ActiveWorkoutStatus.ready,
            execution: updated,
            pendingSyncCount: pendingSyncCount,
          ),
        );
        return;
      }
      _startRest(
        updated,
        restSeconds,
        pendingSyncCount,
        canBeSkipped: currentSet.blockFormat != WorkoutBlockFormat.emom,
      );
    } catch (_) {
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.failure,
          execution: execution,
          pendingSyncCount: state.pendingSyncCount,
          errorMessage: 'No hemos podido guardar la serie.',
        ),
      );
      await _timerStore.clear(_restTimerId);
    }
  }

  Future<void> changeAmrapRounds(int blockOrder, int delta) => updateAmrapDraft(
    blockOrder,
    (_amrapDrafts[blockOrder] ?? const WorkoutAmrapDraft()).changeRounds(delta),
  );

  Future<void> updateAmrapDraft(int blockOrder, WorkoutAmrapDraft draft) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return;
    final current = state.execution?.currentSet;
    if (current?.blockFormat != WorkoutBlockFormat.amrap ||
        current?.blockOrder != blockOrder) {
      return;
    }
    _amrapDrafts[blockOrder] = draft;
    _refresh();
    try {
      await _amrapDraftStore.write(executionId, Map.of(_amrapDrafts));
    } catch (_) {
      _refresh(
        error: 'No se ha podido guardar la cuenta en este dispositivo. Conservamos los datos abiertos; reintenta antes de salir.',
      );
    }
  }

  Future<bool> completeCurrentAmrap(WorkoutAmrapResultInput result) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return false;
    final execution = state.execution;
    final current = execution?.currentSet;
    if (execution == null ||
        result.executionId != executionId ||
        current == null ||
        current.blockFormat != WorkoutBlockFormat.amrap ||
        current.blockOrder != result.blockOrder) {
      return false;
    }
    final sequence = execution.sets
        .where((s) => s.blockOrder == result.blockOrder)
        .toList();
    final draft = WorkoutAmrapDraft(
      rounds: '${result.completedRounds}',
      hasPartial: result.partialItemOrder != null,
      partialItemOrder: result.partialItemOrder,
      partialReps: '${result.partialReps}',
    );
    final error = draft.validate(sequence);
    if (error != null ||
        (result.partialItemOrder == null && result.partialReps != 0)) {
      _refresh(error: error ?? 'Selecciona el ejercicio del parcial.');
      return false;
    }
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.saving,
        execution: execution,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
    var disposition = WorkoutMutationDisposition.synced;
    try {
      disposition = await _completeAmrap(result);
    } catch (error) {
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.failure,
          execution: execution,
          pendingSyncCount: state.pendingSyncCount,
          errorMessage: error is WorkoutAmrapSaveFailure
              ? '${error.message} Tus datos se conservan.'
              : 'No hemos podido guardar el resultado AMRAP. Tus datos se conservan; comprueba la conexión y reintenta.',
        ),
      );
      return false;
    }
    // Una escritura aceptada o encolada no depende de otra lectura para tener
    // éxito. Tampoco se vuelve a enviar si falla la limpieza del reloj/disco.
    final updated = _completeAmrapLocally(execution, result);
    _amrapDrafts.remove(result.blockOrder);
    String? warning;
    try {
      await _timerStore.clear(_amrapTimerId(result.blockOrder));
      await _amrapDraftStore.write(executionId, Map.of(_amrapDrafts));
    } catch (_) {
      warning =
          'Resultado registrado. No se ha podido limpiar el borrador local.';
    }
    var pending =
        state.pendingSyncCount +
        (disposition == WorkoutMutationDisposition.queued ? 1 : 0);
    try {
      pending = await _getPendingMutationCount();
    } catch (_) {
      warning = 'Resultado registrado. No hemos podido actualizar el estado de sincronización.';
    }
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.ready,
        execution: updated,
        pendingSyncCount: pending,
        errorMessage: warning,
      ),
    );
    return true;
  }

  /// Omitir el guiado no escribe resultados de capacidad ni omite trabajo.
  Future<void> skipWarmUp() async {
    final current = state.execution?.currentSet;
    if (current == null ||
        current.blockFormat != WorkoutBlockFormat.warmUp ||
        !current.warmupCanBeSkipped ||
        _draftBusy ||
        state.status == ActiveWorkoutStatus.saving) {
      return;
    }
    while (!isClosed) {
      final next = state.execution?.currentSet;
      if (next == null ||
          next.blockFormat != WorkoutBlockFormat.warmUp ||
          !next.warmupCanBeSkipped) {
        return;
      }
      await skipCurrentSet();
      if (state.execution?.currentSet?.id == next.id) return;
    }
  }

  Future<void> skipCurrentSet({int? restSecondsOverride}) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return;
    final execution = state.execution;
    final currentSet = execution?.currentSet;
    if (execution == null ||
        currentSet == null ||
        (currentSet.blockFormat == WorkoutBlockFormat.warmUp &&
            !currentSet.warmupCanBeSkipped)) {
      return;
    }

    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.saving,
        execution: execution,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
    try {
      final disposition = await _skipSet(currentSet.id);
      await _timerStore.clear(_timerId(currentSet.id));
      final updated = disposition == WorkoutMutationDisposition.queued
          ? _skipLocally(execution, currentSet.id)
          : await _readProjectedExecution();
      if (updated == null) throw StateError('Execution disappeared');
      final pendingSyncCount = await _getPendingMutationCount();
      final restSeconds = (restSecondsOverride ?? 0).clamp(0, 3600).toInt();
      if (updated.currentSet != null && restSeconds > 0) {
        _startRest(
          updated,
          restSeconds,
          pendingSyncCount,
          canBeSkipped: currentSet.blockFormat != WorkoutBlockFormat.emom,
        );
        return;
      }
      await _timerStore.clear(_restTimerId);
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.ready,
          execution: updated,
          pendingSyncCount: pendingSyncCount,
        ),
      );
    } catch (_) {
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.failure,
          execution: execution,
          pendingSyncCount: state.pendingSyncCount,
          errorMessage: 'No hemos podido saltar la serie.',
        ),
      );
    }
  }

  void _startRest(
    WorkoutExecution execution,
    int seconds,
    int pendingSyncCount, {
    bool canBeSkipped = true,
    int? totalSeconds,
    DateTime? endsAt,
  }) {
    final total = totalSeconds ?? seconds;
    _restTotalSeconds = total;
    _restTimer?.cancel();
    final deadline = endsAt ?? _now().toUtc().add(Duration(seconds: seconds));
    _restEndsAt = deadline;
    unawaited(
      _timerStore.write(
        _restTimerId,
        WorkoutTimerSnapshot(
          phase: WorkoutTimerPhase.running,
          targetSeconds: total,
          preparationSeconds: 0,
          phaseStartedAt: deadline.subtract(Duration(seconds: seconds)),
          elapsedBeforeRun: Duration(seconds: total - seconds),
          restCanBeSkipped: canBeSkipped,
        ),
      ),
    );
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.resting,
        execution: execution,
        restSecondsRemaining: seconds,
        restCanBeSkipped: canBeSkipped,
        pendingSyncCount: pendingSyncCount,
      ),
    );
    _restTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateRest(),
    );
  }

  int _secondsUntil(DateTime deadline) =>
      (deadline.difference(_now()).inMicroseconds /
              Duration.microsecondsPerSecond)
          .ceil();

  void refreshRestOnResume() => _updateRest(playCue: false);

  void _updateRest({bool playCue = true}) {
    final deadline = state.restEndsAt;
    if (state.status != ActiveWorkoutStatus.resting || deadline == null) return;
    // El pulso solo refresca la interfaz. La fecha límite también sirve al
    // sistema cuando suspende Dart y para retomar el descanso en otro montaje.
    final remaining = _secondsUntil(deadline)
        .clamp(0, state.restSecondsRemaining);
    if (remaining == state.restSecondsRemaining) return;
    if (remaining == 0) {
      _endRest(playCue: playCue && state.restSecondsRemaining == 1);
      return;
    }
    if (playCue && state.restSecondsRemaining - remaining == 1) {
      if (_restTotalSeconds > 10 && remaining == 10) {
        unawaited(_cueService.signal(WorkoutCue.tenSecondsRemaining));
      } else if (_restTotalSeconds >= 20 &&
          remaining == _restTotalSeconds ~/ 2) {
        unawaited(_cueService.signal(WorkoutCue.halfway));
      }
    }
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.resting,
        execution: state.execution,
        restSecondsRemaining: remaining,
        restCanBeSkipped: state.restCanBeSkipped,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
  }

  void skipRest() {
    if (state.status != ActiveWorkoutStatus.resting ||
        !state.restCanBeSkipped) {
      return;
    }
    _endRest();
  }

  void adjustRest(Duration adjustment) {
    final rest = state;
    final endsAt = rest.restEndsAt;
    final execution = rest.execution;
    if (rest.status != ActiveWorkoutStatus.resting ||
        !rest.restCanBeSkipped ||
        endsAt == null ||
        execution == null) {
      return;
    }
    if (_secondsUntil(endsAt) <= 0) {
      _endRest();
      return;
    }
    final adjustedEnd = endsAt.add(adjustment);
    final remaining = _secondsUntil(adjustedEnd);
    if (remaining <= 0) {
      _endRest(playCue: true);
      return;
    }
    _startRest(
      execution,
      remaining,
      rest.pendingSyncCount,
      totalSeconds: _restTotalSeconds + adjustment.inSeconds,
      endsAt: adjustedEnd,
    );
  }

  void _endRest({bool playCue = false}) {
    _restTimer?.cancel();
    _restEndsAt = null;
    unawaited(_timerStore.clear(_restTimerId));
    if (playCue) unawaited(_cueService.signal(WorkoutCue.restFinished));
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.ready,
        execution: state.execution,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
  }

  Future<void> finish({
    required int finalRpe,
    String? notes,
    int? averageHeartRateBpm,
    int? maxHeartRateBpm,
  }) => _finish(
    finalRpe: finalRpe,
    notes: notes,
    averageHeartRateBpm: averageHeartRateBpm,
    maxHeartRateBpm: maxHeartRateBpm,
  );

  Future<void> finishWithoutFullRecording() =>
      _finish(withoutFullRecording: true);

  Future<void> _finish({
    bool withoutFullRecording = false,
    int? finalRpe,
    String? notes,
    int? averageHeartRateBpm,
    int? maxHeartRateBpm,
  }) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return;
    final execution = state.execution;
    if (execution == null ||
        execution.status != WorkoutExecutionStatus.inProgress ||
        (!withoutFullRecording && execution.currentSet != null) ||
        (withoutFullRecording && !state.canFinishWithPartialRecords)) {
      return;
    }
    if (!withoutFullRecording && state.unconfirmedDraftCount > 0) {
      _refresh(
        error: 'Revisa las series con datos pendientes antes de finalizar.',
      );
      return;
    }
    // Este cierre también se ofrece durante el descanso. Su temporizador no
    // debe volver a publicar ready/resting mientras se espera al servidor.
    _restTimer?.cancel();
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.saving,
        execution: execution,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
    var disposition = WorkoutMutationDisposition.synced;
    try {
      await _flushSessionEdits(keepUnconfirmed: withoutFullRecording);
      disposition = withoutFullRecording
          ? await _finishWithoutFullRecording(executionId)
          : await _finishExecution(
              executionId,
              finalRpe: finalRpe!,
              notes: notes,
              averageHeartRateBpm: averageHeartRateBpm,
              maxHeartRateBpm: maxHeartRateBpm,
            );
    } catch (_) {
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.failure,
          execution: execution,
          pendingSyncCount: state.pendingSyncCount,
          errorMessage: 'No hemos podido finalizar la sesión. Si hay correcciones pendientes, comprueba la conexión y reintenta; tus datos se conservan.',
        ),
      );
      return;
    }
    // El cierre aceptado o encolado no depende de otra consulta ni de limpiar
    // el disco. Un fallo posterior no puede volver a abrir el formulario.
    final updated = execution.copyWith(
      status: WorkoutExecutionStatus.completed,
      completedAt: DateTime.now().toUtc(),
      finalRpe: finalRpe,
      notes: notes?.trim(),
      averageHeartRateBpm: averageHeartRateBpm,
      maxHeartRateBpm: maxHeartRateBpm,
      resultSource: WorkoutResultSource.manual,
      completedWithoutFullRecording: withoutFullRecording,
      sets: withoutFullRecording
          ? execution.sets.map((set) {
              final draft = _drafts[set.id];
              return draft?.hasUnconfirmedData == true && !draft!.saved
                  ? set.copyWith(
                      status: WorkoutSetStatus.pending,
                      replaceResult: true,
                    )
                  : set;
            }).toList()
          : null,
    );
    _drafts.clear();
    _amrapDrafts.clear();
    String? warning;
    try {
      _restTimer?.cancel();
      await _timerStore.clear(_restTimerId);
      if (execution.currentSet case final current?) {
        await _timerStore.clear(_timerId(current.id));
        await _timerStore.clear(blockTimerId(executionId, current));
      }
      if (!withoutFullRecording) {
        await _draftStore.clear(executionId);
        await _amrapDraftStore.clear(executionId);
      }
    } catch (_) {
      warning = 'Sesión finalizada. No se ha podido limpiar el borrador local.';
    }
    var pending =
        state.pendingSyncCount +
        (disposition == WorkoutMutationDisposition.queued ? 1 : 0);
    try {
      pending = await _getPendingMutationCount();
    } catch (_) {
      warning = 'Sesión finalizada. No hemos podido actualizar el estado de sincronización.';
    }
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.completed,
        execution: updated,
        pendingSyncCount: pending,
        errorMessage: warning,
      ),
    );
  }

  Future<void> abandon(WorkoutAbandonmentReason reason) async {
    if (_draftBusy || state.status == ActiveWorkoutStatus.saving) return;
    final execution = state.execution;
    if (execution == null ||
        execution.status != WorkoutExecutionStatus.inProgress) {
      return;
    }
    if (_amrapDrafts.values.any(
      (draft) => draft.rounds != '0' || draft.hasPartial,
    )) {
      _refresh(
        error: 'Revisa el resultado AMRAP antes de cerrar conservando lo realizado. Puedes salir y retomar después.',
      );
      return;
    }
    if (state.unconfirmedDraftCount > 0) {
      _refresh(
        error: 'Confirma los datos pendientes antes de cerrar conservando lo realizado. Puedes salir y retomar después.',
      );
      return;
    }
    _restTimer?.cancel();
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.saving,
        execution: execution,
        pendingSyncCount: state.pendingSyncCount,
      ),
    );
    try {
      await _timerStore.clear(_restTimerId);
      await _flushSessionEdits();
      final disposition = await _abandonExecution(executionId, reason);
      final currentSet = execution.currentSet;
      if (currentSet != null) {
        await _timerStore.clear(_timerId(currentSet.id));
        await _timerStore.clear(blockTimerId(executionId, currentSet));
      }
      final updated = disposition == WorkoutMutationDisposition.queued
          ? execution.copyWith(
              status: WorkoutExecutionStatus.abandoned,
              completedAt: DateTime.now().toUtc(),
              abandonmentReason: reason,
            )
          : await _readProjectedExecution();
      _drafts.clear();
      await _draftStore.clear(executionId).catchError((Object _) {});
      _amrapDrafts.clear();
      await _amrapDraftStore.clear(executionId).catchError((Object _) {});
      final pendingSyncCount = await _getPendingMutationCount();
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.abandoned,
          execution: updated ?? execution,
          pendingSyncCount: pendingSyncCount,
        ),
      );
    } catch (_) {
      _publish(
        ActiveWorkoutState(
          status: ActiveWorkoutStatus.failure,
          execution: execution,
          pendingSyncCount: state.pendingSyncCount,
          errorMessage: 'No hemos podido abandonar la sesión.',
        ),
      );
    }
  }

  String _timerId(String resultId) => '$executionId:$resultId';

  Future<void> checkDiscardOnResume() async {
    localSession?.retrySync();
    final execution = state.execution;
    if (_checkingDiscard ||
        _draftBusy ||
        state.status == ActiveWorkoutStatus.saving ||
        execution == null ||
        execution.status != WorkoutExecutionStatus.inProgress ||
        DateTime.now().toUtc().difference(execution.startedAt) <
            const Duration(hours: 24)) {
      return;
    }
    _checkingDiscard = true;
    try {
      final saved = await (remoteExecution ?? _getExecution)(executionId);
      if (saved != null ||
          isClosed ||
          _draftBusy ||
          state.status == ActiveWorkoutStatus.saving ||
          state.execution?.status != WorkoutExecutionStatus.inProgress) {
        return;
      }
      // Solo una respuesta del servidor confirma el descarte. Sin conexión
      // el dispositivo conserva sus borradores.
      await _clearDiscardedExecution(execution);
    } catch (_) {
      // El entrenamiento sigue visible si no se puede consultar al servidor.
    } finally {
      _checkingDiscard = false;
    }
  }

  Future<bool> discard() async {
    final previous = state;
    final execution = previous.execution;
    if (execution == null ||
        execution.status != WorkoutExecutionStatus.inProgress ||
        previous.status == ActiveWorkoutStatus.saving ||
        _draftBusy) {
      return false;
    }
    _restTimer?.cancel();
    _publish(
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.saving,
        execution: execution,
        pendingSyncCount: previous.pendingSyncCount,
      ),
    );
    try {
      await _discardExecution(executionId);
    } catch (_) {
      if (isClosed) return false;
      final deadline = previous.restEndsAt;
      final remaining = deadline == null
          ? 0
          : _secondsUntil(deadline).clamp(0, previous.restSecondsRemaining);
      final resumeRest =
          previous.status == ActiveWorkoutStatus.resting && remaining > 0;
      if (resumeRest) {
        _startRest(
          execution,
          remaining,
          previous.pendingSyncCount,
          canBeSkipped: previous.restCanBeSkipped,
          totalSeconds: _restTotalSeconds,
          endsAt: deadline,
        );
      }
      _publish(
        ActiveWorkoutState(
          status: previous.status == ActiveWorkoutStatus.resting
              ? (resumeRest
                    ? ActiveWorkoutStatus.resting
                    : ActiveWorkoutStatus.ready)
              : previous.status,
          execution: execution,
          restSecondsRemaining: resumeRest ? remaining : 0,
          restCanBeSkipped: previous.restCanBeSkipped,
          pendingSyncCount: previous.pendingSyncCount,
          errorMessage: 'No se ha podido confirmar el descarte. Comprueba la conexión y vuelve a intentarlo.',
        ),
      );
      return false;
    }
    await _clearDiscardedExecution(execution);
    return true;
  }

  Future<void> _clearDiscardedExecution(WorkoutExecution execution) async {
    _restTimer?.cancel();
    _drafts.clear();
    _amrapDrafts.clear();
    _publish(const ActiveWorkoutState(status: ActiveWorkoutStatus.discarded));
    // Una limpieza local fallida no puede deshacer un descarte remoto confirmado.
    try {
      await _timerStore.clear(_restTimerId);
      for (final set in execution.sets) {
        await _timerStore.clear(_timerId(set.id));
        await _timerStore.clear(_amrapTimerId(set.blockOrder));
        await _timerStore.clear(blockTimerId(executionId, set));
      }
    } catch (_) {}
    await _draftStore.clear(executionId).catchError((Object _) {});
    await _amrapDraftStore.clear(executionId).catchError((Object _) {});
  }

  String get _restTimerId => '$executionId:rest';

  int _restTotalSeconds = 0;

  String _amrapTimerId(int blockOrder) => '$executionId:amrap:$blockOrder';

  WorkoutExecution _completeLocally(
    WorkoutExecution execution,
    String resultId,
    WorkoutSetResultInput result, {
    DateTime? completedAt,
  }) => execution.copyWith(
    sets: execution.sets
        .map(
          (set) => set.id == resultId
              ? set.copyWith(
                  status: WorkoutSetStatus.completed,
                  replaceResult: true,
                  actualReps: result.actualReps,
                  actualDurationSeconds: result.actualDurationSeconds,
                  actualDistanceMeters: result.actualDistanceMeters,
                  actualLoadKg: result.actualLoadKg,
                  actualRpe: result.actualRpe,
                  actualRir: result.actualRir,
                  performanceResult: result.performanceResult,
                  actualRecoveryDurationSeconds:
                      result.actualRecoveryDurationSeconds,
                  actualRecoveryDistanceMeters:
                      result.actualRecoveryDistanceMeters,
                  resultSource: result.resultSource,
                  completedAt:
                      completedAt ?? set.completedAt ?? DateTime.now().toUtc(),
                )
              : set,
        )
        .toList(growable: false),
  );

  WorkoutExecution _skipLocally(WorkoutExecution execution, String resultId) =>
      execution.copyWith(
        sets: execution.sets
            .map(
              (set) => set.id == resultId
                  ? set.copyWith(status: WorkoutSetStatus.skipped)
                  : set,
            )
            .toList(growable: false),
      );

  WorkoutExecution _completeAmrapLocally(
    WorkoutExecution execution,
    WorkoutAmrapResultInput result,
  ) => execution.copyWith(
    sets: execution.sets
        .map(
          (set) => set.blockOrder == result.blockOrder
              ? set.copyWith(
                  status: WorkoutSetStatus.completed,
                  completedAt: DateTime.now().toUtc(),
                )
              : set,
        )
        .toList(growable: false),
    amrapResults: [
      ...execution.amrapResults,
      WorkoutAmrapResult(
        blockOrder: result.blockOrder,
        completedRounds: result.completedRounds,
        partialItemOrder: result.partialItemOrder,
        partialReps: result.partialReps,
        completedAt: DateTime.now().toUtc(),
      ),
    ],
  );

  @override
  Future<void> close() async {
    _restTimer?.cancel();
    await _syncSubscription?.cancel();
    await super.close();
  }
}
