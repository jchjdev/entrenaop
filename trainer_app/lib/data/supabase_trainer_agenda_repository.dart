import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';

import '../domain/trainer_agenda_repository.dart';
import '../domain/trainer_assignment.dart';

class SupabaseTrainerAgendaRepository implements TrainerAgendaRepository {
  const SupabaseTrainerAgendaRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  void _identity() {
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  @override
  Future<List<TrainerAgendaItem>> range(
    DateTime from,
    DateTime to, {
    TrainerAgendaItem? after,
    TrainerAssignmentVisibility visibility =
        TrainerAssignmentVisibility.current,
  }) async {
    _identity();
    final rows = await authenticatedTrainerRpc(
      client,
      userId,
      'list_trainer_agenda_filtered',
      params: {
        'p_visibility': visibility.name,
        'p_expected_owner': userId,
        'p_from': agendaDate(from),
        'p_to': agendaDate(to),
        'p_after_date': after == null
            ? null
            : agendaDate(after.assignment.date),
        'p_after_id': after?.assignment.id,
      },
    );
    _identity();
    return (rows as List)
        .map(
          (row) =>
              TrainerAgendaItem.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }
}
