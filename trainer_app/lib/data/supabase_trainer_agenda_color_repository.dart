import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';

import '../domain/trainer_agenda_color_repository.dart';

class SupabaseTrainerAgendaColorRepository
    implements TrainerAgendaColorRepository {
  const SupabaseTrainerAgendaColorRepository(this.client, this.owner);

  final SupabaseClient client;
  final String owner;

  @override
  Future<Map<String, String>> load() async {
    final response = await authenticatedTrainerRpc(
      client,
      owner,
      'list_trainer_agenda_colors',
    ) as Map;
    return {
      for (final entry in response.entries)
        if (entry.value is String) entry.key as String: entry.value as String,
    };
  }

  @override
  Future<void> save(String clientId, String? color) async {
    await authenticatedTrainerRpc(
      client,
      owner,
      'set_trainer_agenda_color',
      params: {'p_client_id': clientId, 'p_color': color},
    );
  }
}
