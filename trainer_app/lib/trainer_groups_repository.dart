import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/repository_rpc.dart';
import 'package:workout_core/workout_template.dart';

import 'domain/trainer_agenda_repository.dart';
import 'trainer_workout_repository.dart';
import 'application/trainer_groups_repository.dart';
export 'application/trainer_groups_repository.dart';

class SupabaseTrainerGroupsRepository implements TrainerGroupsRepository {
  const SupabaseTrainerGroupsRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  Future<dynamic> _rpc(String name, Map<String, dynamic> params) async {
    void identity() {
      if (client.auth.currentUser?.id != userId) {
        throw StateError('La cuenta ha cambiado.');
      }
    }

    identity();
    final result = await repositoryTrainerRpc(
      client,
      userId,
      name,
      params: params,
    );
    identity();
    return result;
  }

  @override
  Future<List<TrainerGroup>> groups({TrainerGroup? before}) async =>
      trainerBatchRows(
        await _rpc('list_trainer_groups', {
          'p_before_at': before?.updatedAt.toUtc().toIso8601String(),
          'p_before_id': before?.id,
        }),
      ).map(TrainerGroup.fromJson).toList();
  @override
  Future<void> saveGroup({
    required String operationId,
    required String id,
    required int expectedRevision,
    required String name,
    required List<String> clientIds,
  }) async {
    await _rpc('save_trainer_group', {
      'p_operation_id': operationId,
      'p_id': id,
      'p_expected_revision': expectedRevision,
      'p_name': name,
      'p_client_ids': clientIds,
    });
  }

  @override
  Future<TrainerBatchPreview> previewBatch(TrainerBatchRequest request) async =>
      TrainerBatchPreview.fromJson(
        trainerRowsJson(
          await _rpc('preview_trainer_batch', request.toParams()),
        ),
      );
  @override
  Future<TrainerBatchReceipt> deliverBatch(
    String operationId,
    TrainerBatchRequest request,
    String fingerprint,
  ) async => TrainerBatchReceipt.fromJson(
    trainerRowsJson(
      await _rpc('deliver_trainer_batch_reviewed', {
        'p_operation_id': operationId,
        'p_fingerprint': fingerprint,
        ...request.toParams(),
      }),
    ),
  );
  @override
  Future<TrainerWeekCopyPreview> previewWeek(
    DateTime weekStart,
    int offsetDays,
  ) async => TrainerWeekCopyPreview.fromJson(
    trainerRowsJson(
      await _rpc('preview_trainer_week', {
        'p_week_start': agendaDate(weekStart),
        'p_offset_days': offsetDays,
      }),
    ),
  );
  @override
  Future<TrainerWeekCopyReceipt> copyWeek(
    String operationId,
    DateTime weekStart,
    int offsetDays,
    String fingerprint,
  ) async => TrainerWeekCopyReceipt.fromJson(
    trainerRowsJson(
      await _rpc('copy_trainer_week', {
        'p_operation_id': operationId,
        'p_week_start': agendaDate(weekStart),
        'p_offset_days': offsetDays,
        'p_fingerprint': fingerprint,
      }),
    ),
  );
  @override
  Future<WorkoutTemplate?> template(String id) =>
      SupabaseTrainerWorkoutRepository(client, userId).template(id);
}
