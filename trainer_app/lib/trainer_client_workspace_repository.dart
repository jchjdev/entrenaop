import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';

import 'application/trainer_client_workspace_repository.dart';
export 'application/trainer_client_workspace_repository.dart';

class SupabaseTrainerClientWorkspaceRepository
    implements TrainerClientWorkspaceRepository {
  const SupabaseTrainerClientWorkspaceRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  void _identity() {
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  Future<dynamic> _rpc(String name, Map<String, dynamic> parameters) async {
    _identity();
    final value = await authenticatedTrainerRpc(
      client,
      userId,
      name,
      params: parameters,
    );
    _identity();
    return value;
  }

  @override
  Future<TrainerClientWorkspace> get(String clientId) async =>
      TrainerClientWorkspace.fromJson(
        ClientWorkspaceJson.from(
          await _rpc('get_trainer_client_workspace', {'p_client_id': clientId})
              as Map,
        ),
      );
  @override
  Future<int> saveNotes(
    String operationId,
    String clientId,
    int expectedRevision, {
    required String notes,
    required String goal,
  }) async {
    if (notes.trim().length > 2000 || goal.trim().length > 500) {
      throw const FormatException(
        'Las notas admiten 2.000 caracteres y el objetivo 500.',
      );
    }
    return await _rpc('save_trainer_client_notes', {
      'p_operation_id': operationId,
      'p_client_id': clientId,
      'p_expected_revision': expectedRevision,
      'p_notes': notes.trim(),
      'p_goal': goal.trim(),
    }) as int;
  }

  @override
  Future<TrainerClientProgressReport> progress(
    String clientId,
    DateTime start,
    DateTime endExclusive,
  ) async {
    if (endExclusive.difference(start).inDays > 366 ||
        !endExclusive.isAfter(start)) {
      throw const FormatException(
        'Selecciona un periodo de entre 1 y 366 días.',
      );
    }
    String? fingerprint;
    Future<List<ClientWorkspaceJson>> all(String kind) async {
      final rows = <ClientWorkspaceJson>[];
      String? beforeDate, beforeId;
      int? total;
      while (true) {
        final response = ClientWorkspaceJson.from(
          await _rpc('get_trainer_client_progress', {
            'p_client_id': clientId,
            'p_start': workspaceDate(start),
            'p_end_exclusive': workspaceDate(endExclusive),
            'p_kind': kind,
            'p_before_date': beforeDate,
            'p_before_id': beforeId,
          }) as Map,
        );
        final expectedBasis = kind == 'assignments'
            ? 'scheduled_civil_date'
            : 'execution_started_at_utc';
        if (response['date_basis'] != expectedBasis ||
            response['fingerprint'] is! String ||
            (fingerprint != null && fingerprint != response['fingerprint']) ||
            (total != null && total != response['total'])) {
          throw StateError(
            'Los resultados cambiaron durante la carga. Actualiza el informe.',
          );
        }
        fingerprint ??= response['fingerprint'] as String;
        total = response['total'] as int;
        final page = (response['items'] as List)
            .map((r) => ClientWorkspaceJson.from(r as Map))
            .toList();
        rows.addAll(page);
        if (response['has_more'] != true) {
          if (rows.length != total) {
            throw StateError(
              'El informe está incompleto. Actualiza para volver a cargarlo.',
            );
          }
          return rows;
        }
        if (page.isEmpty ||
            (page.last['record_date'] == beforeDate &&
                page.last['id'] == beforeId)) {
          throw StateError('La paginación no avanza. Actualiza el informe.');
        }
        beforeDate = page.last['record_date'] as String;
        beforeId = page.last['id'] as String;
      }
    }

    // Solo se calcula el resumen cuando se han cargado todas las páginas de
    // cada clase de dato; un error nunca convierte el primer lote en un total.
    final data = await Future.wait([
      all('assignments'),
      all('sets'),
      all('amrap'),
    ]);
    return TrainerClientProgressReport(
      start: start,
      endExclusive: endExclusive,
      asOfDate: DateTime.now().toUtc(),
      assignments: data[0],
      sets: data[1],
      amrap: data[2],
    );
  }
}
