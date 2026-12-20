import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
export 'trainer_message.dart';
import 'application/trainer_messages.dart';
export 'application/trainer_messages.dart';

class SupabaseTrainerMessageRepository
    implements TrainerInboxMessageRepository {
  const SupabaseTrainerMessageRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  void _identity() {
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  Future<dynamic> _rpc(String name, Map<String, dynamic> params) async {
    _identity();
    try {
      final result = await authenticatedTrainerRpc(
        client,
        userId,
        name,
        params: params,
      );
      _identity();
      return result;
    } catch (_) {
      _identity();
      rethrow;
    }
  }

  @override
  Future<TrainerMessageInbox> inbox() async => TrainerMessageInbox.fromJson(
    Map<String, dynamic>.from(
      await _rpc('get_trainer_message_inbox', {'p_expected_owner': userId})
          as Map,
    ),
  );

  @override
  Future<void> markRead(List<String> messageIds) async {
    if (messageIds.isEmpty) return;
    await _rpc('read_trainer_messages', {
      'p_expected_owner': userId,
      'p_message_ids': messageIds,
    });
  }

  @override
  Future<TrainerConversationContext> context(String relationId) async =>
      TrainerConversationContext.fromJson(
        Map<String, dynamic>.from(
          await _rpc('get_trainer_conversation', {'p_relation_id': relationId})
              as Map,
        ),
      );
  @override
  Future<List<TrainerMessage>> list(
    String relationId, {
    DateTime? beforeAt,
    String? beforeId,
  }) async =>
      (await _rpc('list_trainer_messages', {
            'p_relation_id': relationId,
            'p_before_at': beforeAt?.toUtc().toIso8601String(),
            'p_before_id': beforeId,
          }) as List)
          .map(
            (row) => TrainerMessage.fromJson(
              Map<String, dynamic>.from(row as Map),
              userId,
            ),
          )
          .toList();
  @override
  Future<void> send({
    required String operationId,
    required String relationId,
    required String body,
    String? assignmentId,
  }) async {
    if (body.trim().isEmpty || body.trim().length > 4000) {
      throw const FormatException(
        'Escribe un mensaje de hasta 4.000 caracteres.',
      );
    }
    await _rpc('send_trainer_message', {
      'p_id': operationId,
      'p_relation_id': relationId,
      'p_body': body.trim(),
      'p_assignment_id': assignmentId,
    });
  }
}
