import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';
import 'package:workout_core/guided_program.dart';
import 'package:workout_core/guided_program_codec.dart';

import 'application/trainer_program_repository.dart';
export 'application/trainer_program_repository.dart';

class SupabaseTrainerProgramRepository
    implements TrainerProgramRepository, TrainerProgramUpdates {
  const SupabaseTrainerProgramRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  Future<dynamic> _rpc(String name, Map<String, dynamic> params) async {
    void identity() {
      if (client.auth.currentUser?.id != userId) {
        throw StateError('La cuenta ha cambiado.');
      }
    }

    identity();
    final result = await authenticatedTrainerRpc(
      client,
      userId,
      name,
      params: params,
    );
    identity();
    return result;
  }

  @override
  Future<List<TrainerProgram>> programs({
    TrainerProgram? before,
    String query = '',
  }) async =>
      (await _rpc(
            query.trim().isEmpty
                ? 'list_trainer_programs'
                : 'search_trainer_programs',
            {
              if (query.trim().isNotEmpty) 'p_query': query.trim(),
              'p_before_at': before?.createdAt.toUtc().toIso8601String(),
              'p_before_id': before?.program.id,
            },
          ) as List)
          .map(
            (r) => TrainerProgram.fromJson(Map<String, dynamic>.from(r as Map)),
          )
          .toList();
  @override
  Future<GuidedProgram> program(String id) async => guidedProgramFromJson(
    Map<String, dynamic>.from(
      await _rpc('get_trainer_program', {'p_id': id}) as Map,
    ),
  );
  @override
  Future<String> save(
    String operationId,
    GuidedProgram program, {
    String? previousId,
  }) async {
    validateGuidedProgram(program);
    return await _rpc('save_trainer_program', {
      'p_operation_id': operationId,
      'p_payload': guidedProgramToJson(program),
      'p_previous_id': previousId,
    }) as String;
  }

  @override
  Future<void> assign({
    required String id,
    required String relationId,
    required String programId,
    required List<TrainerProgramEntry> entries,
    String? note,
  }) async {
    await _rpc('assign_trainer_program', {
      'p_id': id,
      'p_relation_id': relationId,
      'p_program_id': programId,
      'p_entries': entries.map((e) => e.toJson()).toList(),
      'p_note': note,
    });
  }

  @override
  Future<List<TrainerProgramUpdate>> previewUpdates(String programId) async =>
      (await _rpc('preview_trainer_program_updates', {
        'p_program_id': programId,
      }) as List).cast<Map>().map(TrainerProgramUpdate.fromJson).toList();

  @override
  Future<({int updated, int skipped})> applyUpdates(
    String operationId,
    String programId,
    List<TrainerProgramUpdate> sessions,
  ) async {
    final result = await _rpc('apply_trainer_program_updates', {
      'p_operation_id': operationId,
      'p_program_id': programId,
      'p_selection': sessions.map((session) => session.selection).toList(),
    }) as Map;
    return (
      updated: result['updated'] as int,
      skipped: result['skipped'] as int,
    );
  }
}
