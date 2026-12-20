import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/contact/domain.dart';
import 'package:trainer_access/contact/presentation.dart';
import 'package:trainer_access/application/trainer_access.dart';

import 'trainer_client_directories.dart';
import 'trainer_message_inbox_scope.dart';

/// Una entrada de navegación; cada pestaña conserva su lector y permisos.
class TrainerConversationsHub extends StatelessWidget {
  const TrainerConversationsHub({
    super.key,
    required this.students,
    required this.contacts,
    this.initialContacts = false,
    this.thread,
    this.onBack,
  });
  final Widget students, contacts;
  final bool initialContacts;
  final Widget? thread;
  final VoidCallback? onBack;

  Widget _tab(String label, int unread) => Tab(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (unread > 0) ...[
          const SizedBox(width: 8),
          Badge.count(count: unread),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final inbox = TrainerMessageInboxScope.of(context);
    final desktop = ProfessionalWorkspaceScope.isDesktop(context);
    if (!desktop && thread != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver a conversaciones'),
            ),
          ),
          Expanded(child: thread!),
        ],
      );
    }
    final directory = DefaultTabController(
      key: ValueKey(initialContacts),
      length: 2,
      initialIndex: initialContacts ? 1 : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Conversaciones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Material(
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                _tab('Alumnos', inbox?.totalUnread ?? 0),
                _tab('Contactos', inbox?.contactUnread ?? 0),
              ],
            ),
          ),
          Expanded(child: TabBarView(children: [students, contacts])),
        ],
      ),
    );
    if (!desktop) return directory;
    return Row(
      // El Navigator del hilo pinta su semántica antes del directorio.
      textDirection: TextDirection.rtl,
      children: [
        Expanded(
          child:
              thread ??
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 32),
                    SizedBox(height: 12),
                    Text('Selecciona una conversación'),
                  ],
                ),
              ),
        ),
        const VerticalDivider(width: 1),
        SizedBox(width: 326, child: directory),
      ],
    );
  }
}

String trainerInboxThreadPath(String kind, String id, {String? clientId}) =>
    Uri(
      pathSegments: ['', 'messages', kind, id],
      queryParameters: clientId == null ? null : {'client': clientId},
    ).toString();

/// Cada hilo tiene su propia ruta y su propia guarda de salida.
ShellRoute trainerConversationInboxRoutes({
  required String identity,
  required TrainerRepository students,
  required ContactRepository contacts,
  required WorkflowExitRegistry exits,
  required Widget Function(String) studentThread,
  required Widget Function(String) serviceThread,
  required Widget Function(String) contactThread,
  Listenable? contactChanges,
}) {
  ValueKey<String> threadKey(GoRouterState state) => ValueKey(state.uri.path);
  return ShellRoute(
    builder: (context, state, navigator) {
      final segments = state.uri.pathSegments;
      final kind = segments.length == 3 ? segments[1] : null;
      final id = kind == null ? null : segments.last;
      final initialContacts =
          kind == 'contacts' || state.uri.queryParameters['tab'] == 'contacts';
      return TrainerConversationsHub(
        key: ValueKey('messages-$identity'),
        initialContacts: initialContacts,
        thread: kind == null ? null : navigator,
        onBack: () => context.go(
          initialContacts ? '/messages?tab=contacts' : '/messages',
        ),
        students: TrainerClientDirectoryPage(
          repository: students,
          reports: false,
          embedded: true,
          selectedClientId: kind == 'students'
              ? id
              : state.uri.queryParameters['client'],
          onOpenThread: (client, relation) => context.go(
            relation == null
                ? trainerInboxThreadPath('students', client.personId)
                : trainerInboxThreadPath(
                    'service',
                    relation,
                    clientId: client.personId,
                  ),
          ),
        ),
        contacts: ContactInboxPage(
          repository: contacts,
          asTrainer: true,
          hideLinked: true,
          embedded: true,
          selectedId: kind == 'contacts' ? id : null,
          refreshChanges: contactChanges,
          onOpen: (contact) {
            if (contact.relationId case final relation?) {
              context.go(trainerInboxThreadPath('service', relation));
            } else if (contact.id case final id?) {
              context.go(trainerInboxThreadPath('contacts', id));
            }
          },
        ),
      );
    },
    routes: [
      GoRoute(path: '/messages', builder: (_, _) => const SizedBox.shrink()),
      for (final (kind, buildThread) in [
        ('students', studentThread),
        ('service', serviceThread),
        ('contacts', contactThread),
      ])
        GoRoute(
          path: '/messages/$kind/:id',
          onExit: (_, state) => exits.requestExit(threadKey(state)),
          pageBuilder: (_, state) => NoTransitionPage(
            key: threadKey(state),
            child: WorkflowExitScope(
              controller: exits.controller(threadKey(state)),
              child: buildThread(state.pathParameters['id']!),
            ),
          ),
        ),
    ],
  );
}
