import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'trainer_technique_inbox.dart';

/// Ambos espacios consultan los mismos avisos sin leer del preparador.
Future<
  ({List<Map<String, dynamic>> reviews, List<TrainerTechniquePending> videos})
>
loadTrainerFollowUpAlerts(SupabaseClient client, String owner) async {
  final response = await authenticatedTrainerRpc(
    client,
    owner,
    'get_trainer_follow_up_alerts',
    params: {'p_expected_owner': owner},
  ) as Map;
  return (
    reviews: [
      for (final row in response['reviews'] as List)
        Map<String, dynamic>.from(row as Map),
    ],
    videos: [
      for (final row in response['videos'] as List)
        TrainerTechniquePending.fromJson(Map<String, dynamic>.from(row as Map)),
    ],
  );
}
