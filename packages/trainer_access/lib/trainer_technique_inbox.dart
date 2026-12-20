import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'application/trainer_technique_inbox.dart';
export 'application/trainer_technique_inbox.dart';

class SupabaseTrainerTechniqueInbox {
  const SupabaseTrainerTechniqueInbox(this.client, this.owner);

  final SupabaseClient client;
  final String owner;

  Future<List<TrainerTechniquePending>> load({
    TrainerTechniquePending? before,
  }) async {
    final rows = await authenticatedTrainerRpc(
      client,
      owner,
      'list_trainer_technique_inbox',
      params: {
        'p_expected_owner': owner,
        'p_before_at': before?.createdAt.toUtc().toIso8601String(),
        'p_before_id': before?.id,
      },
    ) as List;
    return rows
        .map(
          (row) => TrainerTechniquePending.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }
}
