import 'dart:convert';

import 'package:entrenaop/features/workouts/domain/entities/pending_workout_mutation.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_mutation_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesWorkoutMutationQueue implements WorkoutMutationQueue {
  SharedPreferencesWorkoutMutationQueue(
    this._preferences, {
    required this.currentUserId,
    this.ownsLegacyMutation,
  });

  static const _legacyKey = 'workout.pending_mutations.v1';
  static const _prefix = 'workout.pending_mutations.v2:';
  final SharedPreferences _preferences;
  final String? Function() currentUserId;
  final Future<bool> Function(PendingWorkoutMutation mutation, String userId)?
  ownsLegacyMutation;
  Future<void> _tail = Future.value();

  // Serializa lectura y escritura para no perder series registradas a la vez.
  Future<T> _serial<T>(Future<T> Function() action) {
    final next = _tail.then((_) => action());
    _tail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  // El propietario de un registro antiguo se verifica por red. El ejecutor
  // solo necesita la cola actual y nunca espera a esa migración.
  List<PendingWorkoutMutation> localFor(String owner) =>
      currentUserId() == owner ? _read(owner) : const [];

  @override
  Future<List<PendingWorkoutMutation>> readAll() async {
    final userId = currentUserId();
    if (userId == null) return const [];
    await _migrateLegacy(userId);
    return _serial(() async {
      final current = _read(userId);

      // Una consulta antigua no debe entregar datos de A tras entrar B.
      if (currentUserId() != userId) return const [];
      // El orden de alta es el orden causal. Ordenar por hora puede adelantar
      // el cierre si el usuario cambia el reloj o coinciden dos marcas de tiempo.
      return current;
    });
  }

  @override
  Future<void> enqueue(PendingWorkoutMutation mutation) => _serial(() async {
    final current = _read(mutation.userId);
    if (current.any((item) => item.operationId == mutation.operationId)) return;
    // El móvil puede cerrarse justo después de encolar y antes de marcar
    // el borrador como enviado. El primer alta de la serie ya tiene su UUID.
    if (mutation.executionId != null &&
        mutation.type == WorkoutMutationType.completeSet) {
      final first = current
          .where(
            (row) =>
                row.executionId == mutation.executionId &&
                row.type == mutation.type &&
                row.resourceId == mutation.resourceId,
          )
          .firstOrNull;
      if (first != null) {
        if (jsonEncode(first.values) != jsonEncode(mutation.values)) {
          throw StateError(
            'La serie ya tiene un resultado pendiente de corrección.',
          );
        }
        return;
      }
    }
    await _write(mutation.userId, [...current, mutation]);
  });

  @override
  Future<void> remove(String operationId, {required String userId}) =>
      _serial(() async {
        await _write(
          userId,
          _read(userId)
              .where((mutation) => mutation.operationId != operationId)
              .toList(),
        );
      });

  List<PendingWorkoutMutation> _read(String userId) {
    final encoded = _preferences.getString('$_prefix$userId');
    if (encoded == null) return [];
    final mutations = _decode(encoded, userId);
    if (mutations.any((item) => item.userId != userId)) {
      throw const FormatException('La cola contiene otra cuenta.');
    }
    // Un contenido ilegible se conserva y no se sobrescribe con una cola vacía.
    return mutations;
  }

  Future<void> _migrateLegacy(String userId) async {
    final verifier = ownsLegacyMutation;
    final encoded = _preferences.getString(_legacyKey);
    if (verifier == null || encoded == null) return;
    final List<PendingWorkoutMutation> legacy;
    try {
      legacy = _decode(encoded, userId, legacy: true);
    } on Object {
      return;
    }
    final markerKey = '$_prefix$userId:migrated-v1';
    final migrated = (_preferences.getStringList(markerKey) ?? []).toSet();
    for (final mutation in legacy) {
      if (mutation.userId != userId) continue;
      if (migrated.contains(mutation.operationId)) continue;
      if (currentUserId() != userId) return;
      final bool owned;
      try {
        owned = await verifier(mutation, userId);
      } on Object {
        // Sin conexión se reintenta después, conservando el original intacto.
        continue;
      }
      if (currentUserId() != userId) return;
      if (!owned) continue;
      // Nunca mantener el bloqueo de la cola local mientras se consulta la red.
      await _serial(() async {
        if (currentUserId() != userId) return;
        final markers = (_preferences.getStringList(markerKey) ?? []).toSet();
        if (!markers.add(mutation.operationId)) return;
        final current = _read(userId);
        if (!current.any((item) => item.operationId == mutation.operationId)) {
          await _write(userId, [...current, mutation]);
        }
        await _preferences.setStringList(markerKey, markers.toList());
      });
    }
    // v1 se conserva como copia recuperable: no tenía propietario registrado.
  }

  Future<void> _write(
    String userId,
    List<PendingWorkoutMutation> mutations,
  ) async {
    final key = '$_prefix$userId';
    final saved = mutations.isEmpty
        ? await _preferences.remove(key)
        : await _preferences.setString(
            key,
            jsonEncode(mutations.map(_toJson).toList(growable: false)),
          );
    if (!saved) throw StateError('No se ha podido guardar la cola local.');
  }

  Map<String, dynamic> _toJson(PendingWorkoutMutation mutation) => {
    'user_id': mutation.userId,
    if (mutation.executionId != null) 'execution_id': mutation.executionId,
    'operation_id': mutation.operationId,
    'type': mutation.type.name,
    'resource_id': mutation.resourceId,
    'values': mutation.values,
    'created_at': mutation.createdAt.toUtc().toIso8601String(),
  };

  List<PendingWorkoutMutation> _decode(
    String encoded,
    String userId, {
    bool legacy = false,
  }) => (jsonDecode(encoded) as List)
      .map((row) => Map<String, dynamic>.from(row as Map))
      .map(
        (json) => PendingWorkoutMutation(
          userId: legacy ? userId : json['user_id'] as String,
          executionId: json['execution_id'] as String?,
          operationId: json['operation_id'] as String,
          type: WorkoutMutationType.values.byName(json['type'] as String),
          resourceId: json['resource_id'] as String,
          values: Map<String, dynamic>.from(json['values'] as Map),
          createdAt: DateTime.parse(json['created_at'] as String),
        ),
      )
      .toList();
}
