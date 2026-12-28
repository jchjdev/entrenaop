import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/pending_workout_mutation.dart';
import '../../domain/entities/workout_execution.dart';
import '../../domain/services/local_workout_session.dart';
import '../models/workout_execution_model.dart';

/// Solo para el ejecutor. El historial y los permisos siguen siendo del servidor.
/// La cola es el diario de escrituras pendientes. Al recibir el acuse se
/// incorpora la operación a la copia antes de retirarla de la cola.
class ActiveWorkoutCache implements LocalWorkoutSession {
  final _synced = StreamController<void>.broadcast();
  @override
  Stream<void> get onSynced => _synced.stream;
  void synced(String owner) {
    if (!_synced.isClosed && owner == _account()) _synced.add(null);
  }

  Future<void> dispose() => _synced.close();

  ActiveWorkoutCache(this._preferences, this._account, this._retrySync);
  final String? Function() _account;
  final void Function() _retrySync;
  @override
  void retrySync() => _retrySync();

  String _mode(String owner, String id) => 'workout.mode.v1:$owner:$id';
  String _options(String owner, String id) => 'workout.options.v2:$owner:$id';

  @override
  WorkoutSessionOptions? options(String executionId) {
    final owner = _account();
    if (owner == null) return null;
    final value = _preferences.getString(_options(owner, executionId));
    if (value == null) {
      // Las sesiones previas solo guardaban los bloques de avance manual.
      final previous = _preferences.getStringList(_mode(owner, executionId));
      if (previous == null) return null;
      return (
        manualBlocks: previous.map(int.parse).toSet(),
        rests: const <String, int>{},
      );
    }
    final row = jsonDecode(value) as Map<String, dynamic>;
    return (
      manualBlocks: (row['manual'] as List).cast<int>().toSet(),
      rests: Map<String, int>.from(row['rests'] as Map),
    );
  }

  @override
  Future<void> prepare(
    String executionId,
    WorkoutSessionOptions options,
  ) async {
    final owner = _account();
    if (owner == null ||
        !_preferences.containsKey(_key(owner, executionId)) ||
        !await _preferences.setString(
          _options(owner, executionId),
          jsonEncode({
            'manual': options.manualBlocks.toList(),
            'rests': options.rests,
          }),
        )) {
      throw StateError('No se pudo guardar la preparación.');
    }
  }

  final SharedPreferences _preferences;

  String _key(String owner, String id) => 'workout.active.v1:$owner:$id';
  String _bookmark(String owner) => 'workout.resume.v1:$owner';
  @override
  String? latest(String owner) {
    final id = _preferences.getString(_bookmark(owner));
    return id != null && _preferences.containsKey(_key(owner, id)) ? id : null;
  }

  Future<void> start(String owner, String id, Map<String, dynamic> row) async {
    if (row['id'] != id) {
      throw const FormatException('La ejecución recibida es distinta.');
    }
    if (row['status'] != 'in_progress') {
      await forget(owner, id);
      return;
    }
    if (!await _preferences.setString(_key(owner, id), jsonEncode(row)) ||
        !await _preferences.setString(_bookmark(owner), id)) {
      throw StateError('No se pudo guardar la sesión en el dispositivo.');
    }
  }

  Future<void> forget(String owner, String id) async {
    await _preferences.remove(_key(owner, id));
    await _preferences.remove(_mode(owner, id));
    await _preferences.remove(_options(owner, id));
    if (_preferences.getString(_bookmark(owner)) == id) {
      await _preferences.remove(_bookmark(owner));
    }
  }

  Map<String, dynamic>? _read(String owner, String id) {
    final value = _preferences.getString(_key(owner, id));
    if (value == null) return null;
    final row = jsonDecode(value) as Map<String, dynamic>;
    if (row['id'] != id) throw const FormatException('Sesión incorrecta');
    return row;
  }

  WorkoutExecution? restore(
    String owner,
    String id,
    List<PendingWorkoutMutation> pending,
  ) {
    final row = _read(owner, id);
    if (row == null) return null;
    for (final op in pending) {
      if (op.userId == owner) _apply(row, op);
    }
    return WorkoutExecutionModel.fromJson(row);
  }

  Future<void> acknowledge(String owner, PendingWorkoutMutation op) async {
    final id = op.executionId;
    if (id == null) return;
    if (op.closesSession) return forget(owner, id);
    final row = _read(owner, id);
    if (row == null) return;
    _apply(row, op);
    if (!await _preferences.setString(_key(owner, id), jsonEncode(row))) {
      throw StateError('No se ha podido actualizar la copia de la sesión.');
    }
  }

  // Una misma operación puede estar en la copia y seguir aún en la cola si
  // se interrumpió la aplicación entre los dos pasos del acuse.
  void _apply(Map<String, dynamic> row, PendingWorkoutMutation op) {
    if (op.executionId != row['id']) return;
    final data = op.values;
    final sets = (row['workout_execution_sets'] as List)
        .cast<Map<String, dynamic>>();
    final at = op.createdAt.toUtc().toIso8601String();
    switch (op.type) {
      case WorkoutMutationType.completeSet:
      case WorkoutMutationType.correctSet:
      case WorkoutMutationType.skipSet:
        final set = sets.where((s) => s['id'] == op.resourceId).firstOrNull;
        if (set == null) return;
        set['status'] = op.type == WorkoutMutationType.skipSet
            ? 'skipped'
            : 'completed';
        set['completed_at'] ??= at;
        for (final e in data.entries) {
          if (e.key.startsWith('p_actual_') ||
              e.key == 'p_performance_result' ||
              e.key == 'p_result_source') {
            set[e.key.substring(2)] = e.value;
          }
        }
      case WorkoutMutationType.completeAmrap:
        final block = data['p_block_order'];
        for (final set in sets.where((s) => s['block_order'] == block)) {
          set['status'] = 'completed';
          set['completed_at'] ??= at;
        }
        final rounds = (row['workout_amrap_results'] ??= <dynamic>[]) as List;
        rounds.removeWhere((r) => r['block_order'] == block);
        rounds.add({
          'block_order': block,
          'completed_rounds': data['p_completed_rounds'],
          'partial_item_order': data['p_partial_item_order'],
          'partial_reps': data['p_partial_reps'],
          'completed_at': at,
        });
      case WorkoutMutationType.abandon:
      case WorkoutMutationType.finish:
      case WorkoutMutationType.finishWithoutFullRecording:
        row['status'] = op.type == WorkoutMutationType.abandon
            ? 'abandoned'
            : 'completed';
        row['completed_without_full_recording'] =
            op.type == WorkoutMutationType.finishWithoutFullRecording;
        row['completed_at'] = data['p_performed_at'] ?? at;
        row['final_rpe'] = data['p_final_rpe'];
        row['notes'] = data['p_notes'];
        row['abandonment_reason'] = data['p_reason'];
        row['average_heart_rate_bpm'] = data['p_average_heart_rate_bpm'];
        row['max_heart_rate_bpm'] = data['p_max_heart_rate_bpm'];
    }
  }
}
