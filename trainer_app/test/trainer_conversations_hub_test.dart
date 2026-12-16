import 'package:entrena_ui/conversation_view.dart';
import 'package:entrena_ui/entrena_ui.dart';
import 'package:entrenaop_trainer/trainer_conversations_hub.dart';
import 'package:entrenaop_trainer/trainer_message_inbox_scope.dart';
import 'package:entrenaop_trainer/trainer_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/contact/domain.dart';
import 'package:trainer_access/trainer_messages.dart';

import '../../packages/trainer_access/test_support/fake_trainer_repository.dart';

class _Contacts extends Fake implements ContactRepository {
  @override
  Future<ContactInbox> inbox({ContactConversation? before}) async =>
      const ContactInbox([
        ContactConversation(
          id: 'request',
          name: 'Contacto de prueba',
          state: ContactState.pending,
          isTrainer: true,
        ),
      ]);
}

void main() {
  testWidgets(
    'el escritorio mantiene lista e hilo y protege el borrador al cambiar',
    (tester) async {
      tester.view.physicalSize = const Size(1580, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final students = FakeTrainerRepository()
        ..active = [
          trainerRelation('Ana de prueba', personId: 'ana'),
          trainerRelation(
            'Luis de prueba',
            personId: 'luis',
            id: 'luis-service',
          ),
        ];
      Widget thread(String id) => ConversationView(
        key: ValueKey(id),
        header: () async =>
            ConversationHeader(title: 'Hilo $id', canSend: true),
        load: (_) async => [
          ConversationEntry(
            id: 'reply-$id',
            body: 'Mensaje en $id',
            createdAt: DateTime(2026, 12, 16, 10),
            mine: false,
          ),
        ],
        send: (_, _) async => fail('La navegación no debe enviar el borrador'),
        newOperationId: () => 'operation',
        errorLabel: (error) => error.toString(),
      );
      final router = GoRouter(
        initialLocation: '/messages',
        routes: [
          ShellRoute(
            builder: (_, state, child) =>
                TrainerShell(location: state.uri.path, child: child),
            routes: [
              trainerConversationInboxRoutes(
                identity: 'trainer',
                students: students,
                contacts: _Contacts(),
                exits: WorkflowExitRegistry(),
                studentThread: thread,
                serviceThread: thread,
                contactThread: thread,
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      final ana = find.byKey(const ValueKey('trainer-inbox-student-ana'));
      final luis = find.byKey(const ValueKey('trainer-inbox-student-luis'));
      expect(find.text('Selecciona una conversación'), findsOneWidget);
      await tester.tap(ana);
      await tester.pumpAndSettle();
      expect(find.text('Mensaje en ana'), findsOneWidget);
      expect(
        tester.getTopRight(ana).dx,
        lessThan(tester.getTopLeft(find.text('Mensaje en ana')).dx),
      );
      expect(
        tester.getSize(find.byType(ConversationView)).width,
        lessThan(1100),
      );
      final field = find.widgetWithText(
        TextField,
        'Mensaje para la preparación',
      );
      await tester.enterText(field, 'Borrador de prueba');
      await tester.tap(luis);
      await tester.pumpAndSettle();
      expect(find.text('¿Salir de la conversación?'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Borrador de prueba'), findsOneWidget);
      await tester.tap(luis);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(find.text('Mensaje en luis'), findsOneWidget);
      expect(find.text('Borrador de prueba'), findsNothing);
      await tester.tap(find.text('Contactos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Contacto de prueba'));
      await tester.pumpAndSettle();
      expect(find.text('Mensaje en request'), findsOneWidget);
      expect(find.text('Contacto de prueba'), findsOneWidget);

      tester.view.physicalSize = const Size(390, 900);
      await tester.pumpAndSettle();
      expect(find.text('Volver a conversaciones'), findsOneWidget);
      expect(find.text('Contacto de prueba').hitTestable(), findsNothing);
      await tester.tap(find.text('Volver a conversaciones'));
      await tester.pumpAndSettle();
      expect(find.text('Contacto de prueba').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('separa contadores y abre contactos desde su aviso a 320 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final unread = ValueNotifier<int>(1);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: ValueListenableBuilder<int>(
          valueListenable: unread,
          builder: (_, count, _) => TrainerMessageInboxScope(
            inbox: TrainerMessageInbox(
              totalUnread: 0,
              conversations: const [],
              contactUnread: count,
            ),
            child: const TrainerConversationsHub(
              initialContacts: true,
              students: Scaffold(body: Text('Chat de alumno')),
              contacts: Scaffold(body: Text('Chat de Isabel')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chat de Isabel').hitTestable(), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(Tab, 'Contactos'),
        matching: find.byType(Badge),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(Tab, 'Alumnos'),
        matching: find.byType(Badge),
      ),
      findsNothing,
    );
    unread.value = 0;
    await tester.pumpAndSettle();
    expect(find.byType(Badge), findsNothing);
    expect(find.text('Chat de Isabel').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    unread.dispose();
  });
}
