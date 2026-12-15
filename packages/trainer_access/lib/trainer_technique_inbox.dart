import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';

class TrainerTechniquePending {
  const TrainerTechniquePending({
    required this.id,
    required this.assignmentId,
    required this.createdAt,
    required this.clientName,
    required this.name,
    this.clientId,
  });

  factory TrainerTechniquePending.fromJson(Map<String, dynamic> row) =>
      TrainerTechniquePending(
        id: row['id'] as String,
        assignmentId: row['assignment_id'] as String,
        clientId: row['client_id'] as String?,
        clientName: row['client_name'] as String,
        name: row['template_name'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static const pageSize = 50;
  final String id, assignmentId, clientName, name;
  final String? clientId;
  final DateTime createdAt;
}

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
