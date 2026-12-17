import 'dart:async';

import 'package:entrena_ui/conversation_view.dart';
import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la acción de cabecera conserva el borrador al reconstruir', (
    t,
  ) async {
    var taps = 0;
    Widget page() => MaterialApp(
      home: ConversationView(
        header: () async =>
            const ConversationHeader(title: 'Alumno', canSend: true),
        load: (_) async => [],
        send: (_, _) async {},
        newOperationId: () => 'operation',
        errorLabel: (_) => 'Error',
        appBarActions: [
          IconButton(
            tooltip: 'Acción del espacio',
            onPressed: () => taps++,
            icon: const Icon(Icons.directions_run),
          ),
        ],
      ),
    );
    await t.pumpWidget(page());
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Borrador conservado');
    final action = find.byTooltip('Acción del espacio');
    expect(
      find.ancestor(of: action, matching: find.byType(AppBar)),
      findsOneWidget,
    );
    await t.tap(action);
    await t.pumpWidget(page());
    await t.pumpAndSettle();
    expect(taps, 1);
    expect(find.text('Borrador conservado'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('relevo de conversación conserva la guarda del nuevo borrador', (
    t,
  ) async {
    final exit = WorkflowExitController();
    Widget page(String relation) => MaterialApp(
      home: WorkflowExitScope(
        controller: exit,
        child: ConversationView(
          key: ValueKey(relation),
          header: () async =>
              ConversationHeader(title: relation, canSend: true),
          load: (_) async => [],
          send: (_, _) async {},
          newOperationId: () => 'operation',
          errorLabel: (_) => 'Error',
        ),
      ),
    );
    await t.pumpWidget(page('Relación anterior'));
    await t.pumpAndSettle();
    await t.pumpWidget(page('Relación nueva'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Nuevo borrador');
    expect(exit.onExit, isNotNull);
    final leaving = exit.onExit!();
    await t.pumpAndSettle();
    expect(find.text('¿Salir de la conversación?'), findsOneWidget);
    await t.tap(find.text('Continuar'));
    await t.pumpAndSettle();
    expect(await leaving, isFalse);
    expect(find.text('Nuevo borrador'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    expect(exit.onExit, isNull);
  });

  testWidgets('móvil lee del antiguo al reciente con editor fijo abajo', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        home: ConversationView(
          header: () async =>
              const ConversationHeader(title: 'Alumno', canSend: true),
          load: (_) async => [
            ConversationEntry(
              id: '2',
              body: 'Último mensaje',
              createdAt: DateTime(2026, 10, 31, 12),
              mine: true,
            ),
            ConversationEntry(
              id: '1',
              body: 'Mensaje anterior',
              createdAt: DateTime(2026, 10, 31, 11),
              mine: false,
            ),
          ],
          send: (_, _) async {},
          newOperationId: () => 'operation',
          errorLabel: (_) => 'Error',
        ),
      ),
    );
    await t.pumpAndSettle();
    final context = t.element(find.byType(ConversationView));
    expect(
      find.text(const TimeOfDay(hour: 11, minute: 0).format(context)),
      findsOneWidget,
    );
    expect(
      find.text(const TimeOfDay(hour: 12, minute: 0).format(context)),
      findsOneWidget,
    );
    final sent = find.byKey(const ValueKey('2'));
    final received = find.byKey(const ValueKey('1'));
    expect(t.getTopLeft(received).dx, lessThan(t.getTopLeft(sent).dx));
    expect(
      (t.widget<Container>(sent).decoration! as BoxDecoration).color,
      Theme.of(context).colorScheme.primaryContainer,
    );
    expect(
      (t.widget<Container>(received).decoration! as BoxDecoration).color,
      Theme.of(context).colorScheme.surfaceContainerHigh,
    );
    expect(
      t.getTopLeft(find.text('Mensaje anterior')).dy,
      lessThan(t.getTopLeft(find.text('Último mensaje')).dy),
    );
    expect(
      t.getTopLeft(find.text('Último mensaje')).dy,
      lessThan(t.getTopLeft(find.byType(TextField)).dy),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'una respuesta no desplaza la lectura anterior ni borra el borrador',
    (t) async {
      var calls = 0;
      ConversationEntry entry(int n) => ConversationEntry(
        id: '$n',
        body: 'Contenido $n',
        createdAt: DateTime(2026, 10, 31, 0, n),
        mine: false,
      );
      await t.pumpWidget(
        MaterialApp(
          home: ConversationView(
            refreshInterval: const Duration(seconds: 15),
            header: () async =>
                const ConversationHeader(title: 'Alumno', canSend: true),
            load: (_) async {
              calls++;
              return List.generate(
                50,
                (i) => entry((calls == 1 ? 50 : 51) - i),
              );
            },
            send: (_, _) async {},
            newOperationId: () => 'operation',
            errorLabel: (_) => 'Error',
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Conservar borrador');
      final list = t.widget<ListView>(find.byType(ListView));
      list.controller!.jumpTo(0);
      await t.pumpAndSettle();
      final before = list.controller!.position.pixels;
      await t.pump(const Duration(seconds: 15));
      await t.pumpAndSettle();
      expect(list.controller!.position.pixels, closeTo(before, 1));
      expect(find.text('Ver mensajes nuevos'), findsOneWidget);
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        'Conservar borrador',
      );
      await t.tap(find.text('Ver mensajes nuevos'));
      await t.pumpAndSettle();
      expect(find.text('Contenido 51'), findsOneWidget);
      expect(find.text('Ver mensajes nuevos'), findsNothing);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'consulta lenta no se solapa y no acredita lectura bajo otra pantalla',
    (t) async {
      var calls = 0;
      final pending = Completer<List<ConversationEntry>>();
      final displayed = <String>[];
      ConversationEntry entry(String id) => ConversationEntry(
        id: id,
        body: id,
        createdAt: DateTime(2026, 10, 27),
        mine: false,
      );
      await t.pumpWidget(
        MaterialApp(
          home: ConversationView(
            refreshInterval: const Duration(seconds: 15),
            header: () async =>
                const ConversationHeader(title: 'Alumno', canSend: true),
            load: (_) async {
              calls++;
              return calls == 2 ? pending.future : [entry('$calls')];
            },
            onDisplayed: (rows) async =>
                displayed.addAll(rows.map((r) => r.id)),
            send: (_, _) async {},
            newOperationId: () => 'id',
            errorLabel: (_) => 'Error',
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 15));
      await t.pump(const Duration(seconds: 45));
      expect(calls, 2);
      final navigator = t.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Otra pantalla')),
          ),
        ),
      );
      await t.pumpAndSettle();
      pending.complete([entry('oculto')]);
      await t.pumpAndSettle();
      expect(displayed, ['1']);
      await t.pump(const Duration(seconds: 30));
      expect(calls, 2);
      navigator.pop();
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 15));
      await t.pumpAndSettle();
      expect(calls, 3);
      expect(displayed, ['1', '3']);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'refresco automático conserva borrador, pausa oculta y recupera al volver',
    (t) async {
      var calls = 0;
      final shown = <List<String>>[];
      await t.pumpWidget(
        MaterialApp(
          home: ConversationView(
            refreshInterval: const Duration(seconds: 15),
            header: () async =>
                const ConversationHeader(title: 'Alumno', canSend: true),
            load: (_) async {
              calls++;
              return [
                ConversationEntry(
                  id: '$calls',
                  body: 'Respuesta $calls',
                  createdAt: DateTime(2026, 10, 27, 10, calls),
                  mine: false,
                ),
              ];
            },
            onDisplayed: (rows) async =>
                shown.add(rows.map((r) => r.id).toList()),
            send: (_, _) async {},
            newOperationId: () => 'id',
            errorLabel: (_) => 'Error',
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'No perder mi borrador');
      await t.pump(const Duration(seconds: 15));
      await t.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('Respuesta 2'), findsOneWidget);
      expect(find.text('Respuesta 1'), findsOneWidget);
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        'No perder mi borrador',
      );
      expect(shown.last, ['2']);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await t.pump(const Duration(seconds: 45));
      expect(calls, 2);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(calls, 3);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
      expect(calls, 3);
    },
  );

  testWidgets('refresco conserva las páginas anteriores cargadas', (t) async {
    var pages = 0;
    var newestCalls = 0;
    ConversationEntry entry(int n) => ConversationEntry(
      id: '$n',
      body: 'Mensaje $n',
      createdAt: DateTime(2026, 10, 27, 0, n),
      mine: true,
    );
    await t.pumpWidget(
      MaterialApp(
        home: ConversationView(
          refreshInterval: const Duration(seconds: 15),
          header: () async =>
              const ConversationHeader(title: 'Alumno', canSend: false),
          load: (before) async {
            if (before != null) {
              pages++;
              return [entry(0)];
            }
            newestCalls++;
            return [for (var i = 50; i > 0; i--) entry(i)];
          },
          send: (_, _) async {},
          newOperationId: () => 'id',
          errorLabel: (_) => 'Error',
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Cargar mensajes anteriores'),
      -500,
      maxScrolls: 40,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Cargar mensajes anteriores'));
    await t.pumpAndSettle();
    expect(pages, 1);
    await t.pump(const Duration(seconds: 15));
    await t.pumpAndSettle();
    expect(newestCalls, 2);
    expect(find.text('Cargar mensajes anteriores'), findsNothing);
    await t.scrollUntilVisible(
      find.text('Mensaje 0'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Mensaje 0'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'envío incierto conserva texto e identidad y permite recuperar recibo tras baja',
    (tester) async {
      var enabled = true;
      var fail = true;
      var sequence = 0;
      final sent = <(String, String)>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          home: ConversationView(
            header: () async =>
                ConversationHeader(title: 'Alumno', canSend: enabled),
            load: (_) async => [],
            send: (id, body) async {
              sent.add((id, body));
              if (fail) throw StateError('Sin confirmar');
            },
            newOperationId: () => 'op-${++sequence}',
            errorLabel: (_) => 'Sin confirmar',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Técnica revisada  ');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enviar mensaje'));
      await tester.pumpAndSettle();
      expect(sent, [('op-1', 'Técnica revisada')]);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      enabled = false;
      await tester.tap(find.byTooltip('Actualizar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('conservada en consulta'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Reintentar el mismo envío'));
      await tester.pumpAndSettle();
      expect(sent, [
        ('op-1', 'Técnica revisada'),
        ('op-1', 'Técnica revisada'),
      ]);
      expect(sequence, 1);
      expect(find.byType(TextField), findsNothing);
    },
  );

  for (final width in [320.0, 1200.0]) {
    testWidgets('consulta histórica legible a $width con texto ampliado', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: ConversationView(
            header: () async => const ConversationHeader(
              title: 'Servicio anterior',
              canSend: false,
            ),
            load: (_) async => [
              ConversationEntry(
                id: 'old',
                body: 'Mensaje conservado de la preparación.',
                createdAt: DateTime.utc(2026, 10, 21, 10),
                mine: true,
              ),
            ],
            send: (_, _) async => fail('Histórico no debe enviar'),
            newOperationId: () => 'op',
            errorLabel: (_) => 'Error',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Mensaje conservado de la preparación.'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('borrador activa guard de salida y conserva texto al continuar', (
    tester,
  ) async {
    final exit = WorkflowExitController();
    await tester.pumpWidget(
      MaterialApp(
        theme: EntrenaTheme.dark,
        home: WorkflowExitScope(
          controller: exit,
          child: ConversationView(
            header: () async =>
                const ConversationHeader(title: 'Preparador', canSend: true),
            load: (_) async => [],
            send: (_, _) async {},
            newOperationId: () => 'op',
            errorLabel: (_) => 'Error',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mi borrador');
    final leaving = exit.onExit!();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(await leaving, isFalse);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Mi borrador',
    );
  });
  testWidgets('en escritorio coloca cada interlocutor a un lado del hilo', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.reset);
    final date = DateTime(2026, 12, 16, 10);
    await tester.pumpWidget(
      MaterialApp(
        theme: EntrenaTheme.dark,
        home: ProfessionalWorkspaceScope(
          desktop: true,
          child: ConversationView(
            header: () async =>
                const ConversationHeader(title: 'Alumno', canSend: true),
            load: (_) async => [
              ConversationEntry(
                id: 'sent',
                body: 'Perfecto, gracias.',
                createdAt: date.add(const Duration(minutes: 2)),
                mine: true,
              ),
              ConversationEntry(
                id: 'received',
                body: 'Sesión terminada.',
                createdAt: date,
                mine: false,
              ),
            ],
            send: (_, _) async {},
            newOperationId: () => 'op',
            errorLabel: (_) => 'Error',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final incoming = find.text('Sesión terminada.');
    final outgoing = find.text('Perfecto, gracias.');
    for (final width in [1400.0, 480.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpAndSettle();
      final threadCenter = tester.getCenter(find.byType(ListView));
      expect(tester.getCenter(incoming).dx, lessThan(threadCenter.dx));
      expect(tester.getCenter(outgoing).dx, greaterThan(threadCenter.dx));
      expect(
        tester.getTopLeft(incoming).dy,
        lessThan(tester.getTopLeft(outgoing).dy),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'escritorio mantiene el mensaje y el envío visibles al recorrer el historial',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1400, 900);
      addTearDown(t.view.reset);
      final attempts = <(String, String)>[];
      await t.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          home: ProfessionalWorkspaceScope(
            desktop: true,
            child: ConversationView(
              header: () async =>
                  const ConversationHeader(title: 'Alumno', canSend: true),
              load: (_) async => List.generate(
                25,
                (i) => ConversationEntry(
                  id: '$i',
                  body: 'Mensaje $i',
                  createdAt: DateTime(2026, 10, 25),
                  mine: i.isEven,
                ),
              ),
              send: (id, text) async {
                attempts.add((id, text));
                throw StateError('Sin confirmar');
              },
              newOperationId: () => 'única',
              errorLabel: (_) => 'Sin confirmar',
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Revisión pendiente');
      final position = t.getTopLeft(find.byType(TextField));
      await t.drag(find.byType(ListView), const Offset(0, -1800));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.byType(TextField)), position);
      expect(find.text('Enviar mensaje').hitTestable(), findsOneWidget);
      await t.tap(find.text('Enviar mensaje'));
      await t.pumpAndSettle();
      expect(t.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      await t.tap(find.text('Reintentar el mismo envío'));
      await t.pumpAndSettle();
      expect(attempts, [
        ('única', 'Revisión pendiente'),
        ('única', 'Revisión pendiente'),
      ]);
      expect(t.takeException(), isNull);
    },
  );
}
