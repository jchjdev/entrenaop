import 'package:flutter/material.dart';

import '../../domain/student_notice_repository.dart';

class ProfessionalResources extends StatelessWidget {
  const ProfessionalResources({
    super.key,
    required this.resources,
    required this.onOpen,
  });
  final StudentNoticeResources resources;
  final Future<void> Function(String) onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (resources.hasAppointments)
        _link(
          Icons.event_available_outlined,
          'Citas',
          'Fechas, lugares y tus recordatorios',
          '/my-trainer/appointments',
        ),
      if (resources.hasAssignedWorkouts)
        _link(
          Icons.calendar_month_outlined,
          'Sesiones pautadas',
          'Consulta tus pautas en la agenda',
          '/plan/week',
        ),
      if (resources.hasAssignedPrograms)
        _link(
          Icons.view_timeline_outlined,
          'Programas pautados',
          'Consulta las fases y tu progreso',
          '/my-trainer/programs',
        ),
      if (resources.hasForms)
        _link(
          Icons.assignment_outlined,
          'Formularios',
          'Revisiones recibidas y respuestas',
          '/my-trainer/forms',
        ),
      if (resources.hasAssessments)
        _link(
          Icons.timer_outlined,
          'Pruebas',
          'Protocolos y marcas de tu preparador',
          '/my-trainer/assessments',
        ),
      for (final conversation in resources.conversations)
        _link(
          Icons.chat_bubble_outline,
          'Conversación con ${conversation.trainerName}',
          'Mensajes privados con este preparador',
          '/my-trainer/conversations/${Uri.encodeComponent(conversation.relationId)}',
          unread:
              resources.unreadMessagesByConversation[conversation.relationId] ??
              0,
        ),
      if (resources.hasConversations && resources.conversations.isEmpty)
        _link(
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
        ),
      if (resources.hasTechnique)
        _link(
          Icons.video_library_outlined,
          'Técnica de mis sesiones',
          'Envía vídeos y consulta las respuestas',
          '/my-trainer/technique',
        ),
    ],
  );

  Widget _link(
    IconData icon,
    String title,
    String subtitle,
    String route, {
    int unread = 0,
  }) => Card(
    child: ListTile(
      leading: unread > 0
          ? Semantics(
              label: unread == 1
                  ? '1 mensaje sin leer'
                  : '$unread mensajes sin leer',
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
