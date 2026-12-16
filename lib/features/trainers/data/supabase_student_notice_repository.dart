import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';

import '../domain/student_notice_repository.dart';

class SupabaseStudentNoticeRepository implements StudentNoticeRepository {
  const SupabaseStudentNoticeRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;

  Future<dynamic> _rpc(String name, [Map<String, dynamic>? parameters]) =>
      authenticatedTrainerRpc(
        client,
        userId,
        name,
        params: {'p_expected_owner': userId, ...?parameters},
      );

  static Map<String, dynamic> _row(dynamic value) =>
      Map<String, dynamic>.from(value as Map);

  Future<bool> readConversationMessages(
    String relationId,
    List<String> messageIds,
  ) async =>
      await _rpc('read_my_trainer_conversation_messages', {
        'p_relation_id': relationId,
        'p_message_ids': messageIds,
      }) ==
      true;

  static StudentNoticeKind _kind(String value) =>
      StudentNoticeKind.values.firstWhere(
        (kind) => kind.name == value,
        orElse: () => throw const FormatException('Tipo de aviso desconocido.'),
      );

  static String _title(StudentNoticeKind kind, int revision) => switch (kind) {
    StudentNoticeKind.message => 'Mensaje de tu preparador',
    StudentNoticeKind.form => 'Formulario de tu preparador',
    StudentNoticeKind.assessment => 'Pruebas de tu preparador',
    StudentNoticeKind.techniqueFeedback => 'Revisión de tu técnica',
    StudentNoticeKind.appointment =>
      revision.isOdd
          ? 'Recordatorio de cita'
          : revision == 2
          ? 'Nueva cita de tu preparador'
          : 'Cita actualizada',
    StudentNoticeKind.assignment =>
      revision == 0
          ? 'Nueva pauta de tu preparador'
          : 'Tu preparador ha cambiado una pauta',
  };

  @override
  Future<StudentNoticeSnapshot> snapshot({
    StudentNotice? before,
    StudentNoticeKind? kind,
    bool unreadOnly = false,
  }) async {
    final parameters = {
      'p_before_at': before?.createdAt.toUtc().toIso8601String(),
      'p_before_id': before?.id,
      'p_kind': kind?.name,
    };
    dynamic response;
    var legacy = false;
    try {
      response = await _rpc('get_my_trainer_notice_groups_v3', {
        ...parameters,
        'p_unread_only': unreadOnly,
      });
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      try {
        response = await _rpc('get_my_trainer_notice_groups_v2', parameters);
      } on PostgrestException catch (error) {
        if (error.code != 'PGRST202') rethrow;
        // El cursor de la página antigua se conserva aunque se oculte su histórico.
        legacy = true;
        response = await _rpc('get_my_trainer_notice_groups', {
          ...parameters,
          'p_kind': kind == StudentNoticeKind.appointment ? null : kind?.name,
        });
      }
    }
    final data = _row(response);
    final resources = _row(data['resources']);
    return StudentNoticeSnapshot(
      items:
          (legacy && kind == StudentNoticeKind.appointment
                  ? const []
                  : data['items'] as List)
              .map((value) {
                final row = _row(value);
                final kind = _kind(row['kind'] as String);
                return StudentNotice(
                  id: row['id'] as String,
                  kind: kind,
                  title:
                      (row['event_count'] as int? ?? 1) > 1 &&
                          kind == StudentNoticeKind.assignment
                      ? 'Planificación actualizada'
                      : (row['event_count'] as int? ?? 1) > 1 &&
                            kind == StudentNoticeKind.message
                      ? 'Mensajes de tu preparador'
                      : _title(kind, row['source_revision'] as int),
                  groupGeneration: row['group_generation'] as int?,
                  eventCount: row['event_count'] as int? ?? 1,
                  newCount: row['new_count'] as int? ?? 1,
                  trainerName: row['trainer_name'] as String?,
                  createdAt: DateTime.parse(row['created_at'] as String),
                  readAt: row['read_at'] == null
                      ? null
                      : DateTime.parse(row['read_at'] as String),
                );
              })
              .toList(growable: false),
      hasMore: data['has_more'] as bool,
      unreadCount: data['unread_count'] as int,
      unreadByKind: {
        for (final kind in StudentNoticeKind.values)
          if ((data['unread_by_kind'] as Map?)?[kind.name] case final num total)
            kind: total.toInt(),
      },
      resources: StudentNoticeResources(
        hasForms: resources['has_forms'] as bool,
        hasAssessments: resources['has_assessments'] as bool,
        hasConversations: resources['has_conversations'] as bool,
        hasTechnique: resources['has_technique'] as bool,
        hasAssignedWorkouts: resources['has_assigned_workouts'] as bool,
        hasAssignedPrograms: resources['has_assigned_programs'] == true,
        hasAppointments: resources['has_appointments'] == true,
        conversationRelationId:
            resources['conversation_relation_id'] as String?,
        unreadMessagesByConversation: {
          for (final entry
              in (resources['unread_messages_by_conversation'] as Map? ??
                      const {})
                  .entries)
            entry.key as String: (entry.value as num).toInt(),
        },
        conversations: ((resources['conversations'] as List?) ?? const [])
            .map(
              (value) => StudentConversationLink(
                (value as Map)['relation_id'] as String,
                value['trainer_name'] as String,
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  @override
  Future<void> ack(String noticeId, {int? generation}) async {
    await _rpc(
      generation == null
          ? 'ack_my_trainer_notice'
          : 'ack_my_trainer_notice_group',
      generation == null
          ? {'p_notice_id': noticeId}
          : {'p_group_id': noticeId, 'p_generation': generation},
    );
  }

  @override
  Future<StudentNoticeTarget?> resolve(
    String noticeId, {
    int? generation,
  }) async {
    final value = await _rpc(
      generation == null
          ? 'resolve_my_trainer_notice'
          : 'resolve_my_trainer_notice_group',
      generation == null
          ? {'p_notice_id': noticeId}
          : {'p_group_id': noticeId, 'p_generation': generation},
    );
    if (value == null) return null;
    final row = _row(value);
    final kind = StudentNoticeTargetKind.values.firstWhere(
      (kind) => kind.name == row['kind'],
      orElse: () =>
          throw const FormatException('Destino de aviso desconocido.'),
    );
    final date = row['scheduled_date'] as String?;
    if ((kind == StudentNoticeTargetKind.workout ||
            kind == StudentNoticeTargetKind.planning) &&
        date == null) {
      throw const FormatException('La pauta no tiene fecha de agenda.');
    }
    return StudentNoticeTarget(
      kind: kind,
      targetId: row['target_id'] as String,
      scheduledDate: date == null ? null : DateTime.parse(date),
      programDeliveryId: row['program_delivery_id'] as String?,
    );
  }

  @override
  Future<TechniqueTargetPage> listTechnique({TechniqueTarget? before}) async {
    final data = _row(
      await _rpc('list_my_trainer_technique', {
        'p_before_at': before?.startedAt.toUtc().toIso8601String(),
        'p_before_id': before?.executionId,
      }),
    );
    return TechniqueTargetPage(
      items: (data['items'] as List)
          .map((value) {
            final row = _row(value);
            return TechniqueTarget(
              executionId: row['execution_id'] as String,
              sessionName: row['session_name'] as String,
              startedAt: DateTime.parse(row['started_at'] as String),
            );
          })
          .toList(growable: false),
      hasMore: data['has_more'] as bool,
    );
  }
}
