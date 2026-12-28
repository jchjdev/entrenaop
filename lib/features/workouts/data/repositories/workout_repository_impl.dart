import 'package:entrenaop/features/workouts/data/datasources/workout_remote_datasource.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_history_query.dart';
import 'package:entrenaop/features/workouts/data/models/workout_execution_model.dart';
import 'package:entrenaop/features/workouts/data/models/workout_template_model.dart';
import 'package:entrenaop/features/workouts/domain/entities/pending_workout_mutation.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_execution.dart';
import 'package:workout_core/performance_set_codec.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/repositories/workout_repository.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_mutation_queue.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:workout_core/workout_draft_codec.dart';

import 'dart:async';
import 'dart:developer' as developer;

import '../services/active_workout_cache.dart';
import '../services/shared_preferences_workout_mutation_queue.dart';

import '../../domain/entities/workout_amrap_save_failure.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  WorkoutRepositoryImpl({
    required this.remoteDataSource,
    required this.mutationQueue,
    required this.currentUserId,
    this.uuid = const Uuid(),
    this.sessionCache,
    WorkoutRepositoryImpl? coordinator,
    this.activeId,
    this.activeOwner,
  }) : _coordinator = coordinator;

  /// Misma cuenta, misma cola y un único emisor, también si se abre el historial
  /// mientras se está enviando el cierre de una sesión anterior.
  WorkoutRepositoryImpl forSession(String id) => WorkoutRepositoryImpl(
    remoteDataSource: remoteDataSource,
    mutationQueue: mutationQueue,
    currentUserId: currentUserId,
    sessionCache: sessionCache,
    activeId: id,
    activeOwner: currentUserId(),
    coordinator: this,
    uuid: uuid,
  );

  final ActiveWorkoutCache? sessionCache;
  final WorkoutRepositoryImpl? _coordinator;
  final String? activeId, activeOwner;
  Future<void>? _sending;
  Timer? _retry;
  bool _requested = false;
  bool _disposed = false;

  void dispose() {
    _disposed = true;
    _retry?.cancel();
  }

  void scheduleSync() {
    final parent = _coordinator;
    if (parent != null) {
      parent.scheduleSync();
      return;
    }
    if (_disposed || currentUserId() == null) return;
    _requested = true;
    _retry?.cancel();
    _retry = Timer(const Duration(milliseconds: 450), _sendInBackground);
  }

  Future<void> _sendInBackground() async {
    if (_disposed || currentUserId() == null) return;
    try {
      await syncPendingMutations();
    } catch (_) {
      if (_disposed || currentUserId() == null) return;
      _retry?.cancel();
      _retry = Timer(const Duration(seconds: 25), _sendInBackground);
    }
  }

  List<PendingWorkoutMutation>? _local(String owner) {
    final queue = mutationQueue;
    return queue is SharedPreferencesWorkoutMutationQueue
        ? queue.localFor(owner)
        : null;
  }

  Future<WorkoutExecution?> _openSession(
    String id,
    ActiveWorkoutCache cache,
  ) async {
    final owner = activeOwner;
    if (owner == null) throw const AuthException('Inicia sesión para retomar.');
    _requireAccount(owner);
    final pending = _local(owner) ?? await mutationQueue.readAll();
    _requireAccount(owner);
    final copy = cache.restore(owner, id, pending);
    if (pending.isNotEmpty) scheduleSync();
    if (copy != null) return copy;
    final row = await remoteDataSource.getExecution(id);
    _requireAccount(owner);
    if (row == null) return null;
    final execution = WorkoutExecutionModel.fromJson(row);
    await cache.start(owner, id, row);
    _requireAccount(owner);
    return execution;
  }

  void _guardOwner() {
    if (activeId != null && activeOwner != currentUserId()) {
      throw const AuthException('La cuenta ha cambiado.');
    }
  }

  final WorkoutRemoteDataSource remoteDataSource;
  final WorkoutMutationQueue mutationQueue;
  final Uuid uuid;
  final String? Function() currentUserId;

  @override
  Future<WorkoutTemplate?> getTemplateById(String id) async {
    final json = await remoteDataSource.getTemplateById(id);
    return json == null ? null : WorkoutTemplateModel.fromJson(json);
  }

  @override
  Future<List<WorkoutTemplateSummary>> getPublicTemplates() async {
    final rows = await remoteDataSource.getPublicTemplates();
    return rows
        .map(WorkoutTemplateSummaryModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<WorkoutTemplateSummary>> getPersonalTemplates() async {
    final rows = await remoteDataSource.getPersonalTemplates();
    return rows
        .map(WorkoutTemplateSummaryModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<String> createPersonalTemplate(CreatePersonalWorkoutInput input) {
    return remoteDataSource.createPersonalTemplate(workoutDraftToJson(input));
  }

  @override
  Future<String> duplicatePersonalTemplate(String templateId) =>
      remoteDataSource.duplicatePersonalTemplate(templateId);

  @override
  Future<String> revisePersonalTemplate(
    String templateId,
    CreatePersonalWorkoutInput input,
  ) => remoteDataSource.revisePersonalTemplate(
    templateId,
    workoutDraftToJson(input),
  );

  @override
  Future<void> archivePersonalTemplate(String templateId) =>
      remoteDataSource.archivePersonalTemplate(templateId);

  @override
  Future<String> startExecution(String templateId) async {
    final userId = currentUserId();
    if (userId == null) throw const AuthException('No hay sesión activa.');
    // El servidor retoma ejecuciones abiertas: enviar primero un cierre en cola
    // evita recuperar como activa la sesión que acabamos de finalizar.
    await syncPendingMutations();
    _requireAccount(userId);
    return remoteDataSource.startExecution(templateId);
  }

  @override
  Future<WorkoutExecution?> getExecution(String executionId) async {
    _guardOwner();
    if (activeId == executionId && sessionCache != null) {
      return _openSession(executionId, sessionCache!);
    }
    await _trySyncPending();
    final json = await remoteDataSource.getExecution(executionId);
    return json == null ? null : WorkoutExecutionModel.fromJson(json);
  }

  @override
  Future<List<WorkoutExecution>> getExecutionHistory({
    WorkoutHistoryQuery query = const WorkoutHistoryQuery(),
  }) async {
    await _trySyncPending();
    final rows = await remoteDataSource.getExecutionHistory(query: query);
    return rows.map(WorkoutExecutionModel.fromJson).toList(growable: false);
  }

  @override
  Future<WorkoutMutationDisposition> completeSet(WorkoutSetResultInput result) {
    final values = <String, dynamic>{
      'p_result_id': result.resultId,
      if (result.performanceResult != null)
        'p_performance_result': PerformanceSetCodec.encodeResult(
          result.performanceResult!,
        ),
      'p_actual_reps': result.actualReps,
      'p_actual_duration_seconds': result.actualDurationSeconds,
      'p_actual_distance_meters': result.actualDistanceMeters,
      'p_actual_load_kg': result.actualLoadKg,
      'p_actual_rpe': result.actualRpe,
      'p_actual_rir': result.actualRir,
      'p_actual_recovery_duration_seconds':
          result.actualRecoveryDurationSeconds,
      'p_actual_recovery_distance_meters': result.actualRecoveryDistanceMeters,
      'p_result_source': result.resultSource.name,
    };
    final mutation = _mutation(
      WorkoutMutationType.completeSet,
      result.resultId,
      values,
    );
    return _performOrQueue(
      mutation,
      () => remoteDataSource.completeSet(mutation.operationId, values),
    );
  }

  @override
  Future<WorkoutMutationDisposition> completeAmrap(
    WorkoutAmrapResultInput result,
  ) async {
    final values = <String, dynamic>{
      'p_execution_id': result.executionId,
      'p_block_order': result.blockOrder,
      'p_completed_rounds': result.completedRounds,
      'p_partial_item_order': result.partialItemOrder,
      'p_partial_reps': result.partialReps,
    };
    final mutation = _mutation(
      WorkoutMutationType.completeAmrap,
      result.executionId,
      values,
    );
    try {
      return await _performOrQueue(
        mutation,
        () => remoteDataSource.completeAmrap(mutation.operationId, values),
      );
    } on PostgrestException catch (error) {
      developer.log(
        'Guardado AMRAP: ${error.code} · ${error.message}',
        name: 'EntrenaOP.AMRAP',
      );
      final message = switch (error.message) {
        'AMRAP block already has a different result' => 'Este bloque ya tiene otro resultado guardado. Vuelve a abrir la sesión para consultarlo.',
        'Partial repetitions must be below the exercise target' =>
          'Revisa el ejercicio y las repeticiones de la vuelta incompleta.',
        'AMRAP block is not current' => 'Este bloque ya no es el actual. Vuelve a abrir la sesión para actualizarla.',
        _ =>
          'No hemos podido confirmar el guardado AMRAP'
              '${error.code == null ? '' : ' (referencia ${error.code})'}.',
      };
      throw WorkoutAmrapSaveFailure(message, code: error.code);
    }
  }

  @override
  Future<void> correctSet(WorkoutSetCorrectionInput correction) async {
    final values = <String, dynamic>{
      'p_result_id': correction.resultId,
      'p_reason': correction.reason,
      if (correction.performanceResult != null)
        'p_performance_result': PerformanceSetCodec.encodeResult(
          correction.performanceResult!,
        ),
      'p_actual_reps': correction.actualReps,
      'p_actual_duration_seconds': correction.actualDurationSeconds,
      'p_actual_distance_meters': correction.actualDistanceMeters,
      'p_actual_load_kg': correction.actualLoadKg,
      'p_actual_rpe': correction.actualRpe,
      'p_actual_rir': correction.actualRir,
      'p_actual_recovery_duration_seconds':
          correction.actualRecoveryDurationSeconds,
      'p_actual_recovery_distance_meters':
          correction.actualRecoveryDistanceMeters,
      'p_result_source': correction.resultSource.name,
    };
    if (activeId == null) return remoteDataSource.correctSet(values);
    await _queueSession(
      _mutation(WorkoutMutationType.correctSet, correction.resultId, values),
    );
  }

  @override
  Future<WorkoutMutationDisposition> skipSet(String resultId) {
    final mutation = _mutation(WorkoutMutationType.skipSet, resultId, const {});
    return _performOrQueue(
      mutation,
      () => remoteDataSource.skipSet(mutation.operationId, resultId),
    );
  }

  @override
  Future<WorkoutMutationDisposition> finishExecution(
    String executionId, {
    required int finalRpe,
    String? notes,
    int? averageHeartRateBpm,
    int? maxHeartRateBpm,
    WorkoutResultSource resultSource = WorkoutResultSource.manual,
  }) {
    // Se captura al pulsar finalizar, antes del envío y de cualquier reintento.
    final performedAt = DateTime.now();
    final values = <String, dynamic>{
      'p_final_rpe': finalRpe,
      'p_performed_at': performedAt.toUtc().toIso8601String(),
      'p_utc_offset_minutes': performedAt.timeZoneOffset.inMinutes,
      'p_notes': notes,
      'p_average_heart_rate_bpm': averageHeartRateBpm,
      'p_max_heart_rate_bpm': maxHeartRateBpm,
      'p_result_source': resultSource.name,
    };
    final mutation = _mutation(WorkoutMutationType.finish, executionId, values);
    return _performOrQueue(
      mutation,
      () => remoteDataSource.finishExecution(
        mutation.operationId,
        executionId,
        finalRpe: finalRpe,
        notes: notes,
        averageHeartRateBpm: averageHeartRateBpm,
        maxHeartRateBpm: maxHeartRateBpm,
        resultSource: resultSource,
        performedAt: performedAt,
        utcOffsetMinutes: performedAt.timeZoneOffset.inMinutes,
      ),
    );
  }

  @override
  Future<WorkoutMutationDisposition> abandonExecution(
    String executionId,
    WorkoutAbandonmentReason reason,
  ) {
    final reasonValue = _reasonValue(reason);
    final performedAt = DateTime.now();
    final mutation = _mutation(WorkoutMutationType.abandon, executionId, {
      'p_reason': reasonValue,
      'p_performed_at': performedAt.toUtc().toIso8601String(),
      'p_utc_offset_minutes': performedAt.timeZoneOffset.inMinutes,
    });
    return _performOrQueue(
      mutation,
      () => remoteDataSource.abandonExecution(
        mutation.operationId,
        executionId,
        reasonValue,
        performedAt: performedAt,
        utcOffsetMinutes: performedAt.timeZoneOffset.inMinutes,
      ),
    );
  }

  @override
  Future<WorkoutMutationDisposition> finishWithoutFullRecording(
    String executionId,
  ) {
    final performedAt = DateTime.now();
    final mutation = _mutation(
      WorkoutMutationType.finishWithoutFullRecording,
      executionId,
      {
        'p_performed_at': performedAt.toUtc().toIso8601String(),
        'p_utc_offset_minutes': performedAt.timeZoneOffset.inMinutes,
      },
    );
    return _performOrQueue(mutation, () async {
      // Un resultado confirmado offline debe llegar antes que su cierre;
      // de otro modo quedaría una serie real atrapada tras la sesión terminada.
      await syncPendingMutations();
      _requireAccount(mutation.userId);
      await _sendPending(mutation);
      _requireAccount(mutation.userId);
    });
  }

  @override
  Future<int> getPendingMutationCount() async {
    if (activeId != null && activeOwner != null) {
      _guardOwner();
      final local = _local(activeOwner!);
      if (local != null) return local.length;
    }
    return (await mutationQueue.readAll()).length;
  }

  @override
  Future<void> discardExecution(String executionId) async {
    _guardOwner();
    final userId = currentUserId();
    if (userId == null) throw const AuthException('No hay sesión activa.');
    // No sincronizar primero: las series locales también se quieren descartar.
    // Sin confirmación del servidor la cola y la pantalla se conservan.
    // Si se pierde la respuesta, repetir es seguro: el servidor reconoce el ID.
    final resources =
        (await remoteDataSource
                .discardExecution(executionId)
                .timeout(const Duration(seconds: 20)))
            .toSet();
    _requireAccount(userId);
    await sessionCache?.forget(userId, executionId);
    for (final mutation in await mutationQueue.readAll()) {
      _requireAccount(userId);
      if (mutation.userId == userId &&
          resources.contains(mutation.resourceId)) {
        await mutationQueue.remove(mutation.operationId, userId: userId);
      }
    }
  }

  @override
  Future<void> syncPendingMutations() {
    if (_coordinator != null) return _coordinator.syncPendingMutations();
    return _sending ??= _drain().whenComplete(() {
      _sending = null;
      if (_requested && !_disposed) scheduleSync();
    });
  }

  Future<void> _drain() async {
    do {
      _requested = false;
      await _sendBatch();
    } while (_requested && !_disposed);
  }

  Future<void> _sendBatch() async {
    final pending = await mutationQueue.readAll();
    for (final mutation in pending) {
      _requireAccount(mutation.userId);
      try {
        await _sendPending(mutation);
      } on PostgrestException {
        // Otro dispositivo pudo descartar la ejecución. Solo retirar la cola
        // cuando el servidor acredita el descarte de este recurso y propietario.
        final discarded = await remoteDataSource.getDiscardedResourceIds([
          mutation.resourceId,
        ]);
        _requireAccount(mutation.userId);
        if (!discarded.contains(mutation.resourceId)) rethrow;
        if (mutation.executionId case final id?) {
          await sessionCache?.forget(mutation.userId, id);
        }
      }
      // El servidor ya confirmó esta operación. Aplicar su acuse únicamente a
      // su cuenta, aunque la sesión haya cambiado durante el envío. El control
      // al principio del bucle impedirá enviar la siguiente con otra identidad.
      await sessionCache?.acknowledge(mutation.userId, mutation);
      await mutationQueue.remove(mutation.operationId, userId: mutation.userId);
      sessionCache?.synced(mutation.userId);
    }
  }

  PendingWorkoutMutation _mutation(
    WorkoutMutationType type,
    String resourceId,
    Map<String, dynamic> values,
  ) => PendingWorkoutMutation(
    userId:
        currentUserId() ?? (throw const AuthException('No hay sesión activa.')),
    executionId: activeId,
    operationId: uuid.v4(),
    type: type,
    resourceId: resourceId,
    values: values,
    createdAt: DateTime.now().toUtc(),
  );

  Future<void> _queueSession(PendingWorkoutMutation mutation) async {
    _guardOwner();
    _requireAccount(mutation.userId);
    await mutationQueue.enqueue(mutation);
    if (mutation.closesSession) {
      // La escritura persistida del cierre ya impide restaurar la sesión viva.
      try {
        await sessionCache?.forget(mutation.userId, mutation.resourceId);
      } catch (_) {}
    }
    scheduleSync();
  }

  Future<WorkoutMutationDisposition> _performOrQueue(
    PendingWorkoutMutation mutation,
    Future<void> Function() send,
  ) async {
    _requireAccount(mutation.userId);
    if (activeId != null) {
      await _queueSession(mutation);
      return WorkoutMutationDisposition.queued;
    }
    try {
      await send();
      return WorkoutMutationDisposition.synced;
    } on PostgrestException {
      rethrow;
    } on AuthException {
      rethrow;
    } catch (_) {
      await mutationQueue.enqueue(mutation);
      return WorkoutMutationDisposition.queued;
    }
  }

  void _requireAccount(String userId) {
    if (currentUserId() != userId) {
      throw const AuthException(
        'La cuenta ha cambiado. Vuelve a abrir la sesión.',
      );
    }
  }

  Future<void> _trySyncPending() async {
    try {
      await syncPendingMutations();
    } catch (_) {
      // La lectura todavía puede ser útil aunque la conexión siga inestable.
    }
  }

  Future<void> _sendPending(PendingWorkoutMutation mutation) =>
      switch (mutation.type) {
        WorkoutMutationType.correctSet => remoteDataSource.correctSet(
          mutation.values,
        ),
        WorkoutMutationType.completeSet => remoteDataSource.completeSet(
          mutation.operationId,
          mutation.values,
        ),
        WorkoutMutationType.completeAmrap => remoteDataSource.completeAmrap(
          mutation.operationId,
          mutation.values,
        ),
        WorkoutMutationType.skipSet => remoteDataSource.skipSet(
          mutation.operationId,
          mutation.resourceId,
        ),
        WorkoutMutationType.finish => remoteDataSource.finishExecution(
          mutation.operationId,
          mutation.resourceId,
          finalRpe: mutation.values['p_final_rpe'] as int,
          // Los cierres antiguos ya encolados no conocían este reloj. No se
          // fabrica una fecha local ni se sustituye por la del reintento.
          performedAt: DateTime.tryParse(
            mutation.values['p_performed_at'] as String? ?? '',
          ),
          utcOffsetMinutes: mutation.values['p_utc_offset_minutes'] as int?,
          notes: mutation.values['p_notes'] as String?,
          averageHeartRateBpm:
              mutation.values['p_average_heart_rate_bpm'] as int?,
          maxHeartRateBpm: mutation.values['p_max_heart_rate_bpm'] as int?,
          resultSource: WorkoutResultSource.values.byName(
            mutation.values['p_result_source'] as String? ?? 'manual',
          ),
        ),
        WorkoutMutationType.finishWithoutFullRecording =>
          remoteDataSource.finishWithoutFullRecording(
            mutation.operationId,
            mutation.resourceId,
            performedAt: DateTime.parse(
              mutation.values['p_performed_at'] as String,
            ),
            utcOffsetMinutes: mutation.values['p_utc_offset_minutes'] as int,
          ),
        WorkoutMutationType.abandon => remoteDataSource.abandonExecution(
          mutation.operationId,
          mutation.resourceId,
          mutation.values['p_reason'] as String,
          performedAt: DateTime.tryParse(
            mutation.values['p_performed_at'] as String? ?? '',
          ),
          utcOffsetMinutes: mutation.values['p_utc_offset_minutes'] as int?,
        ),
      };
}

String _reasonValue(WorkoutAbandonmentReason reason) => switch (reason) {
  WorkoutAbandonmentReason.lackOfTime => 'lack_of_time',
  WorkoutAbandonmentReason.tooDifficult => 'too_difficult',
  WorkoutAbandonmentReason.discomfort => 'discomfort',
  WorkoutAbandonmentReason.other => 'other',
};
