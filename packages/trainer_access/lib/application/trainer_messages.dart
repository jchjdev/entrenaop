import 'dart:math';

import '../trainer_message.dart';
export '../trainer_message.dart';

String trainerMessageOperationId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class TrainerConversationContext {
  TrainerConversationContext.fromJson(Map<String, dynamic> row)
    : name = row['name'] as String,
      canSend = row['can_send'] == true;
  final String name;
  final bool canSend;
}

abstract class TrainerMessageRepository {
  Future<TrainerConversationContext> context(String relationId);
  Future<List<TrainerMessage>> list(
    String relationId, {
    DateTime? beforeAt,
    String? beforeId,
  });
  Future<void> send({
    required String operationId,
    required String relationId,
    required String body,
    String? assignmentId,
  });
}

abstract class TrainerInboxMessageRepository
    implements TrainerMessageRepository {
  Future<TrainerMessageInbox> inbox();
  Future<void> markRead(List<String> messageIds);
}

/// Resumen sin cuerpos privados; la conversación conserva su autorización propia.
class TrainerMessageInbox {
  const TrainerMessageInbox({
    required this.totalUnread,
    required this.conversations,
    this.clients = const {},
    this.contactPending = 0,
    this.contactUnread = 0,
  });
  factory TrainerMessageInbox.fromJson(Map<String, dynamic> json) =>
      TrainerMessageInbox(
        totalUnread: (json['total_unread'] as num).toInt(),
        contactPending: (json['contact_pending_count'] as num?)?.toInt() ?? 0,
        contactUnread: (json['contact_unread_count'] as num?)?.toInt() ?? 0,
        clients: {
          for (final entry in (json['clients'] as Map? ?? const {}).entries)
            entry.key as String: TrainerClientMessageSummary.fromJson(
              Map<String, dynamic>.from(entry.value as Map),
            ),
        },
        conversations: (json['conversations'] as List)
            .map(
              (row) => TrainerUnreadConversation.fromJson(
                Map<String, dynamic>.from(row as Map),
              ),
            )
            .toList(),
      );
  final int totalUnread;
  final int contactPending, contactUnread;
  final List<TrainerUnreadConversation> conversations;
  final Map<String, TrainerClientMessageSummary> clients;
}

class TrainerClientMessageSummary {
  const TrainerClientMessageSummary({
    required this.unreadCount,
    required this.relationId,
  });
  factory TrainerClientMessageSummary.fromJson(Map<String, dynamic> json) =>
      TrainerClientMessageSummary(
        unreadCount: (json['unread_count'] as num).toInt(),
        relationId: json['relation_id'] as String,
      );
  final int unreadCount;
  final String relationId;
}

class TrainerUnreadConversation {
  TrainerUnreadConversation.fromJson(Map<String, dynamic> json)
    : relationId = json['relation_id'] as String,
      clientName = json['client_name'] as String,
      unreadCount = (json['unread_count'] as num).toInt();
  final String relationId, clientName;
  final int unreadCount;
}
