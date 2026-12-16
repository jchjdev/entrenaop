import 'dart:async';

import 'package:entrenaop/features/trainers/domain/student_notice_repository.dart';
import 'package:entrenaop/features/trainers/presentation/student_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

StudentNoticeSnapshot data(int unread) => StudentNoticeSnapshot(
  items: const [],
  hasMore: false,
  unreadCount: unread,
  resources: const StudentNoticeResources(),
);

void main() {
  testWidgets('el globo sigue activo con router y se limpia al leer', (
    tester,
  ) async {
    final reads = StreamController<void>.broadcast();
    addTearDown(reads.close);
    final counts = <int>[];
    var pending = 3;
    final visible = ValueNotifier<bool?>(null);
    addTearDown(visible.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => StudentNavigationEntry(
            loadSnapshot: () async => data(pending),
            loadHasRelationship: () async => true,
            noticeReads: reads.stream,
            iconBadgePreference: visible,
            canShowIconBadge: () => visible.value,
            updateIconBadge: (count) async => counts.add(count),
            child: const SizedBox(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(counts, isEmpty);
    visible.value = true;
    expect(counts, [3]);
    visible.value = null;
    expect(counts, [3]);
    visible.value = true;
    pending = 2;
    reads.add(null);
    await tester.pumpAndSettle();
    expect(counts.last, 2);
    pending = 0;
    reads.add(null);
    await tester.pumpAndSettle();
    expect(counts.last, 0);
    await tester.pumpWidget(const SizedBox());
    final updates = counts.length;
    visible.value = false;
    expect(counts, hasLength(updates));
  });

  test(
    'push durante una lectura fuerza un snapshot posterior sin perder el aviso',
    () async {
      final pending = Completer<StudentNoticeSnapshot>();
      var calls = 0;
      final controller = StudentNavigationController(
        loadSnapshot: () {
          calls++;
          return calls == 1 ? pending.future : Future.value(data(1));
        },
        loadHasRelationship: () async => true,
      );
      addTearDown(controller.dispose);
      final first = controller.refresh();
      final notification = controller.refreshAfterNotice();
      pending.complete(data(0));
      await Future.wait([first, notification]);
      expect(calls, 2);
      expect(controller.unreadCount, 1);
    },
  );

  test(
    'un vínculo anterior mantiene Preparador sin contenido ni avisos',
    () async {
      final controller = StudentNavigationController(
        loadSnapshot: () async => data(0),
        loadHasRelationship: () async => true,
      );
      addTearDown(controller.dispose);
      await controller.refresh();
      expect(controller.hasTrainer, isTrue);
      expect(controller.unreadCount, 0);
    },
  );

  test(
    'refrescos simultáneos comparten consulta y un fallo conserva lo conocido',
    () async {
      final pending = Completer<StudentNoticeSnapshot>();
      var reads = 0;
      var fail = false;
      final controller = StudentNavigationController(
        loadSnapshot: () {
          reads++;
          if (fail) throw StateError('offline');
          return pending.future;
        },
        loadHasRelationship: () async {
          if (fail) throw StateError('offline');
          return true;
        },
      );
      addTearDown(controller.dispose);
      final a = controller.refresh();
      final b = controller.refresh();
      pending.complete(data(3));
      await Future.wait([a, b]);
      expect(reads, 1);
      fail = true;
      await controller.refresh();
      expect(controller.unreadCount, 3);
      expect(controller.hasTrainer, isTrue);
    },
  );

  test(
    'marcar avisos prevalece sobre lectura antigua sin perder el vínculo',
    () async {
      final pending = Completer<StudentNoticeSnapshot>();
      final controller = StudentNavigationController(
        loadSnapshot: () => pending.future,
        loadHasRelationship: () async => true,
      );
      addTearDown(controller.dispose);
      final load = controller.refresh();
      controller.acceptSnapshot(data(0));
      pending.complete(data(8));
      await load;
      expect(controller.unreadCount, 0);
      expect(controller.hasTrainer, isTrue);
    },
  );

  testWidgets('cambio de cuenta descarta vínculo y respuesta tardíos', (
    tester,
  ) async {
    final oldNotices = Completer<StudentNoticeSnapshot>();
    final oldRelation = Completer<bool>();
    Widget app(String owner) => MaterialApp(
      home: StudentNavigationEntry(
        key: ValueKey(owner),
        loadSnapshot: () =>
            owner == 'old' ? oldNotices.future : Future.value(data(0)),
        loadHasRelationship: () =>
            owner == 'old' ? oldRelation.future : Future.value(false),
        child: Builder(
          builder: (context) => Text(
            StudentNavigationScope.maybeOf(context)!.hasTrainer
                ? 'Preparador presente'
                : 'Sin preparador',
          ),
        ),
      ),
    );
    await tester.pumpWidget(app('old'));
    await tester.pumpWidget(app('new'));
    oldNotices.complete(data(6));
    oldRelation.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Sin preparador'), findsOneWidget);
    expect(find.text('Preparador presente'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('el contador conserva el total del servidor al paginar o filtrar', () async {
    final message = StudentNotice(
      id: 'message',
      kind: StudentNoticeKind.message,
      title: 'Mensaje de tu preparador',
      createdAt: DateTime(2026, 11, 1),
    );
    final controller = StudentNavigationController(
      loadSnapshot: () async => StudentNoticeSnapshot(
        items: [message],
        hasMore: true,
        unreadCount: 18,
        resources: const StudentNoticeResources(),
      ),
      loadHasRelationship: () async => false,
    );
    addTearDown(controller.dispose);
    await controller.refresh();
    expect(controller.unreadCount, 18);
    expect(controller.hasTrainer, isTrue);

    // Un filtro puede devolver cero filas aunque queden mensajes sin leer.
    controller.acceptSnapshot(
      const StudentNoticeSnapshot(
        items: [],
        hasMore: false,
        unreadCount: 18,
        resources: StudentNoticeResources(),
      ),
    );
    expect(controller.unreadCount, 18);
    expect(controller.hasTrainer, isTrue);

    // Solo una nueva instantánea autoritativa cambia el total de la navegación.
    controller.acceptSnapshot(data(17));
    expect(controller.unreadCount, 17);
    controller.acceptSnapshot(data(0));
    expect(controller.unreadCount, 0);
    expect(controller.hasTrainer, isFalse);
  });
}
