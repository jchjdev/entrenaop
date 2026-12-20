import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/repository_rpc.dart';

import 'trainer_calendar_date.dart';
import 'trainer_groups_repository.dart';
import 'application/trainer_recurrence_repository.dart';
export 'application/trainer_recurrence_repository.dart';

class SupabaseTrainerRecurrenceRepository
    implements TrainerRecurrenceRepository {
  const SupabaseTrainerRecurrenceRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  Future<dynamic> _rpc(String name, Map<String, dynamic> params) async {
    void identity() {
      if (client.auth.currentUser?.id != userId) {
        throw StateError('La cuenta ha cambiado.');
      }
    }

    identity();
    final value = await repositoryTrainerRpc(
      client,
      userId,
      name,
      params: params,
    );
    identity();
    return value;
  }

  @override
  Future<List<TrainerRecurrence>> series({TrainerRecurrence? before}) async =>
      (await _rpc('list_trainer_recurrences', {
            'p_before_at': before?.createdAt.toUtc().toIso8601String(),
            'p_before_id': before?.id,
          }) as List)
          .map((v) => TrainerRecurrence.fromJson(trainerRowsJson(v)))
          .toList();
  @override
  Future<TrainerRecurrencePreview> preview(
    TrainerRecurrenceRequest request,
  ) async => TrainerRecurrencePreview.fromJson(
    trainerRowsJson(
      await _rpc('preview_trainer_recurrence', request.toParams()),
    ),
  );
  @override
  Future<TrainerRecurrenceReceipt> create(
    String operationId,
    TrainerRecurrenceRequest request,
    String fingerprint,
  ) async => TrainerRecurrenceReceipt.fromJson(
    trainerRowsJson(
      await _rpc('create_trainer_recurrence', {
        'p_operation_id': operationId,
        ...request.toParams(),
        'p_fingerprint': fingerprint,
      }),
    ),
  );
  @override
  Future<TrainerRecurrenceWithdrawal> previewWithdrawal(
    String seriesId,
    DateTime fromDate,
  ) async => TrainerRecurrenceWithdrawal.fromJson(
    trainerRowsJson(
      await _rpc('preview_trainer_recurrence_withdrawal', {
        'p_series_id': seriesId,
        'p_from_date': trainerCalendarDate(fromDate),
      }),
    ),
  );
  @override
  Future<int> withdraw(
    String operationId,
    String seriesId,
    DateTime fromDate,
    String fingerprint,
  ) async =>
      (trainerRowsJson(
                await _rpc('withdraw_trainer_recurrence', {
                  'p_operation_id': operationId,
                  'p_series_id': seriesId,
                  'p_from_date': trainerCalendarDate(fromDate),
                  'p_fingerprint': fingerprint,
                }),
              )['cancelled_count']
              as num)
          .toInt();
}
