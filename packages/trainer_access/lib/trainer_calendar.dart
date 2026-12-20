import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'application/trainer_calendar.dart';
export 'application/trainer_calendar.dart';

class SupabaseTrainerCalendarSharingRepository
    implements
        TrainerCalendarSharingRepository,
        TrainerResultSharingRepository {
  SupabaseTrainerCalendarSharingRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  Future<TrainerCalendarSharing> _call(
    String method,
    Map<String, dynamic> args,
  ) async => TrainerCalendarSharing.fromJson(
    Map<String, dynamic>.from(
      await authenticatedTrainerRpc(
        client,
        userId,
        method,
        params: {'p_expected_owner': userId, ...args},
      ) as Map,
    ),
  );
  @override
  Future<TrainerCalendarSharing> get() =>
      _call('get_my_trainer_calendar_sharing', {});
  @override
  Future<TrainerCalendarSharing> set(bool enabled, int expectedRevision) =>
      _call('set_my_trainer_calendar_sharing', {
        'p_enabled': enabled,
        'p_expected_revision': expectedRevision,
      });
  @override
  Future<TrainerCalendarSharing> setResults(
    bool enabled,
    int expectedRevision,
  ) => _call('set_my_trainer_result_sharing', {
    'p_enabled': enabled,
    'p_expected_revision': expectedRevision,
  });
}

class SupabaseTrainerSharedCalendarRepository
    implements
        TrainerSharedCalendarRepository,
        TrainerSharedWorkoutResultRepository {
  SupabaseTrainerSharedCalendarRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  String _day(DateTime value) => value.toIso8601String().substring(0, 10);
  Future<Map<String, dynamic>> _call(
    String method,
    Map<String, dynamic> args,
  ) async => Map<String, dynamic>.from(
    await authenticatedTrainerRpc(
      client,
      userId,
      method,
      params: {'p_expected_owner': userId, ...args},
    ) as Map,
  );
  @override
  Future<SharedCalendarPage> calendar(
    String clientId,
    DateTime from,
    DateTime to, {
    SharedCalendarEntry? after,
  }) async => SharedCalendarPage.fromJson(
    await _call('get_trainer_shared_calendar', {
      'p_client_id': clientId,
      'p_from': _day(from),
      'p_to': _day(to),
      if (after != null) ...{
        'p_after_date': _day(after.date),
        'p_after_id': after.id,
      },
    }),
  );
  @override
  Future<Map<String, dynamic>> workout(String clientId, String scheduledId) =>
      _call('get_trainer_shared_workout', {
        'p_client_id': clientId,
        'p_scheduled_id': scheduledId,
      });
  @override
  Future<Map<String, dynamic>?> result(
    String clientId,
    String scheduledId,
  ) async {
    final value = await authenticatedTrainerRpc(
      client,
      userId,
      'get_trainer_shared_workout_result',
      params: {
        'p_expected_owner': userId,
        'p_client_id': clientId,
        'p_scheduled_id': scheduledId,
      },
    );
    return value == null ? null : Map<String, dynamic>.from(value as Map);
  }
}
