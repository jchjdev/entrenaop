import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';

import 'trainer_calendar_date.dart';
import 'trainer_workout_repository.dart';
import 'application/trainer_client_planning_repository.dart';
export 'application/trainer_client_planning_repository.dart';

class SupabaseTrainerClientPlanningRepository
    implements TrainerClientPlanningRepository {
  const SupabaseTrainerClientPlanningRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  @override
  Future<TrainerClientAgendaPage> week(
    String clientId,
    DateTime from,
    DateTime to, {
    TrainerClientAgendaItem? after,
    TrainerAssignmentVisibility visibility =
        TrainerAssignmentVisibility.current,
  }) async {
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
    final result = await authenticatedTrainerRpc(
      client,
      userId,
      'list_trainer_client_agenda_filtered',
      params: {
        'p_visibility': visibility.name,
        'p_expected_owner': userId,
        'p_client_id': clientId,
        'p_from': trainerCalendarDate(from),
        'p_to': trainerCalendarDate(to),
        'p_after_date': after == null
            ? null
            : trainerCalendarDate(after.assignment.date),
        'p_after_id': after?.assignment.id,
      },
    );
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
    return TrainerClientAgendaPage.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }
}
