import 'package:flutter/material.dart';

import '../../domain/student_notice_repository.dart';

class ProfessionalResources extends StatelessWidget {
  const ProfessionalResources({
    super.key,
    required this.resources,
    required this.onOpen,
    this.unreadByKind = const {},
  });
  final StudentNoticeResources resources;
  final Future<void> Function(String) onOpen;
  final Map<StudentNoticeKind, int> unreadByKind;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (resources.hasAppointments)
        _link(
          context,
          Icons.event_available_outlined,
          'Citas',
          'Fechas, lugares y tus recordatorios',
          '/my-trainer/appointments',
          unread: unreadByKind[StudentNoticeKind.appointment] ?? 0,
        ),
      if (resources.hasAssignedWorkouts)
        _link(
          context,
          Icons.calendar_month_outlined,
          'Sesiones pautadas',
          'Consulta tus pautas en la agenda',
          '/plan/week',
          unread: resources.hasAssignedPrograms
              ? 0
              : unreadByKind[StudentNoticeKind.assignment] ?? 0,
        ),
      if (resources.hasAssignedPrograms)
        _link(
          context,
          Icons.view_timeline_outlined,
          'Programas pautados',
          'Consulta las fases y tu progreso',
          '/my-trainer/programs',
          unread: resources.hasAssignedWorkouts
              ? 0
              : unreadByKind[StudentNoticeKind.assignment] ?? 0,
        ),
      if (resources.hasForms)
        _link(
          context,
          Icons.assignment_outlined,
          'Formularios',
          'Revisiones recibidas y respuestas',
          '/my-trainer/forms',
          unread: unreadByKind[StudentNoticeKind.form] ?? 0,
        ),
      if (resources.hasAssessments)
        _link(
          context,
          Icons.timer_outlined,
          'Pruebas',
          'Protocolos y marcas de tu preparador',
          '/my-trainer/assessments',
          unread: unreadByKind[StudentNoticeKind.assessment] ?? 0,
        ),
      for (final conversation in resources.conversations)
        _link(
          context,
          Icons.chat_bubble_outline,
          'Conversación con ${conversation.trainerName}',
          'Mensajes privados con este preparador',
          '/my-trainer/conversations/${Uri.encodeComponent(conversation.relationId)}',
          unread:
              resources.unreadMessagesByConversation[conversation.relationId] ??
              0,
          messages: true,
        ),
      if (resources.hasConversations && resources.conversations.isEmpty)
        _link(
          context,
          Icons.chat_bubble_outline,
          'Conversación',
          'Mensajes con tu preparador',
          resources.conversationRelationId != null
              ? '/my-trainer/conversations/${Uri.encodeComponent(resources.conversationRelationId!)}'
              : '/profile/trainer',
          unread:
              resources.unreadMessagesByConversation[resources
                  .conversationRelationId] ??
              0,
          messages: true,
        ),
      if (resources.hasTechnique)
        _link(
          context,
          Icons.video_library_outlined,
          'Técnica de mis sesiones',
          'Envía vídeos y consulta las respuestas',
          '/my-trainer/technique',
          unread: unreadByKind[StudentNoticeKind.techniqueFeedback] ?? 0,
        ),
    ],
  );

  Widget _link(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    String route, {
    int unread = 0,
    bool messages = false,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      titleTextStyle: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
      subtitleTextStyle: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      horizontalTitleGap: 12,
      minVerticalPadding: 8,
      leading: unread > 0
          ? Semantics(
              label: messages
                  ? unread == 1
                        ? '1 mensaje sin leer'
                        : '$unread mensajes sin leer'
                  : unread == 1
                  ? '1 aviso sin leer'
                  : '$unread avisos sin leer',
              excludeSemantics: true,
              child: Badge.count(count: unread, child: Icon(icon)),
            )
          : Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => onOpen(route),
    ),
  );
}
