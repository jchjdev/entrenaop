import 'package:entrena_ui/conversation_view.dart';
import 'package:flutter/material.dart';
import 'package:trainer_access/trainer_access.dart' show trainerError;
import 'package:trainer_access/application/trainer_messages.dart';

class TrainerStudentConversationPage extends StatelessWidget {
  const TrainerStudentConversationPage({
    super.key,
    required this.repository,
    required this.relationId,
    this.readIncoming,
  });
  final TrainerMessageRepository repository;
  final String relationId;
  final Future<void> Function(List<String>)? readIncoming;
  @override
  Widget build(BuildContext context) => ConversationView(
    key: ValueKey('student-conversation-$relationId'),
    refreshInterval: const Duration(seconds: 15),
    onDisplayed: readIncoming == null
        ? null
        : (entries) async {
            final incoming = entries
                .where((entry) => !entry.mine)
                .map((entry) => entry.id)
                .toList();
            if (incoming.isEmpty) return;
            try {
              await readIncoming!(incoming);
            } catch (_) {
              // Volver a cargar el chat reintenta la lectura sin ocultar mensajes.
            }
          },
    header: () async {
      final detail = await repository.context(relationId);
      return ConversationHeader(title: detail.name, canSend: detail.canSend);
    },
    load: (before) async =>
        (await repository.list(
              relationId,
              beforeAt: before?.createdAt,
              beforeId: before?.id,
            ))
            .map(
              (m) => ConversationEntry(
                id: m.id,
                body: m.body,
                createdAt: m.createdAt,
                mine: m.mine,
                contextLabel: m.assignmentId == null
                    ? null
                    : 'Sobre una pauta de tu preparación',
              ),
            )
            .toList(),
    send: (id, body) =>
        repository.send(operationId: id, relationId: relationId, body: body),
    newOperationId: trainerMessageOperationId,
    errorLabel: trainerError,
  );
}
