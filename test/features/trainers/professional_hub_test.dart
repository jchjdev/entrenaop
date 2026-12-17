import 'dart:async';

import 'package:entrenaop/features/trainers/domain/student_notice_repository.dart';
import 'package:entrenaop/features/trainers/presentation/pages/professional_hub_page.dart';
import 'package:entrenaop/features/trainers/presentation/student_notice_routes.dart';
import 'package:entrenaop/features/trainers/presentation/widgets/home_professional_hub.dart';
import 'package:entrenaop/features/trainers/presentation/student_navigation.dart';
import 'package:entrenaop/features/notifications/push_notifications_scope.dart';
import 'package:entrenaop/features/notifications/notice_preferences.dart';
import 'package:entrenaop/features/notifications/push_notifications.dart';
import 'package:entrenaop/features/profile/presentation/pages/profile_notifications_page.dart';
import 'package:entrena_ui/entrena_ui.dart' show EntrenaTheme;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../notifications/push_notifications_test.dart' as push_fixtures;

const allResources = StudentNoticeResources(
  hasForms: true,
  hasAssessments: true,
  hasConversations: true,
  hasTechnique: true,
  hasAssignedWorkouts: true,
  conversationRelationId: 'relation',
);

StudentNotice notice(String id, {DateTime? readAt}) => StudentNotice(
  id: id,
  kind: StudentNoticeKind.form,
  title: 'Formulario recibido $id',
  createdAt: DateTime(2026, 10, 21),
  readAt: readAt,
);

StudentNoticeSnapshot snapshot({
  StudentNoticeResources resources = allResources,
  List<StudentNotice> items = const [],
  int unread = 120,
  bool more = false,
  Map<StudentNoticeKind, int> unreadByKind = const {},
}) => StudentNoticeSnapshot(
  items: items,
  hasMore: more,
  unreadCount: unread,
  unreadByKind: unreadByKind,
  resources: resources,
);

class NoticeFixture extends StudentNoticeRepository {
  StudentNoticeSnapshot data = const StudentNoticeSnapshot(
    items: [],
    hasMore: false,
    unreadCount: 120,
    resources: allResources,
  );
  bool fail = false;
  int loads = 0;
  final acknowledgements = <String>[];
  final cursors = <StudentNotice?>[];
  final kinds = <StudentNoticeKind?>[];
  final pendingOnly = <bool>[];
  Future<StudentNoticeSnapshot> Function()? pending;
  StudentNoticeTarget? target = const StudentNoticeTarget(
    kind: StudentNoticeTargetKind.form,
    targetId: 'form',
  );

  @override
  Future<StudentNoticeSnapshot> snapshot({
    StudentNotice? before,
    StudentNoticeKind? kind,
    bool unreadOnly = false,
  }) async {
    loads++;
    cursors.add(before);
    kinds.add(kind);
    pendingOnly.add(unreadOnly);
    if (fail) throw StateError('Sin conexión');
    return pending?.call() ?? data;
  }

  @override
  Future<void> ack(String noticeId, {int? generation}) async {
    acknowledgements.add(noticeId);
  }

  @override
  Future<StudentNoticeTarget?> resolve(
    String noticeId, {
    int? generation,
  }) async => target;
  @override
  Future<TechniqueTargetPage> listTechnique({TechniqueTarget? before}) async =>
      const TechniqueTargetPage(items: [], hasMore: false);
}

Future<void> press(WidgetTester tester, String label) async {
  await reveal(tester, find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 250, maxScrolls: 40);
  }
  await tester.ensureVisible(finder.last);
}

void main() {
  test('un grupo de planificación abre la agenda y conserva la fecha sin seleccionar una receta', () {
    expect(
      studentNoticeTargetRoute(
        StudentNoticeTarget(
          kind: StudentNoticeTargetKind.planning,
          targetId: 'group',
          scheduledDate: DateTime(2026, 11, 1),
        ),
      ),
      '/plan/week?date=2026-11-01',
    );
    expect(
      studentNoticeTargetRoute(
        const StudentNoticeTarget(
          kind: StudentNoticeTargetKind.planning,
          targetId: 'group',
        ),
      ),
      isNull,
    );
  });

  testWidgets('volver de Resumen permite abrir Avisos otra vez por su URL', (
    tester,
  ) async {
    final repository = NoticeFixture()..data = snapshot(items: [notice('a')]);
    final router = GoRouter(
      initialLocation: '/my-trainer?view=notices',
      routes: [
        GoRoute(
          path: '/my-trainer',
          builder: (_, state) => ProfessionalHubPage(
            repository: repository,
            userId: 'owner',
            focusNotices: state.uri.queryParameters['view'] == 'notices',
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await press(tester, 'Resumen');
    expect(router.state.uri.queryParameters['view'], isNull);
    expect(find.text('Formulario recibido a'), findsNothing);
    router.go('/my-trainer?view=notices');
    await tester.pumpAndSettle();
    expect(find.text('Formulario recibido a'), findsOneWidget);
  });

  testWidgets('el enlace a Mensajes admite cambiar a Todos', (tester) async {
    final repository = NoticeFixture();
    final router = GoRouter(
      initialLocation: '/my-trainer?view=notices&kind=message',
      routes: [
        GoRoute(
          path: '/my-trainer',
          builder: (_, state) => ProfessionalHubPage(
            repository: repository,
            userId: 'owner',
            focusNotices: state.uri.queryParameters['view'] == 'notices',
            initialNoticeKind: StudentNoticeKind.values
                .asNameMap()[state.uri.queryParameters['kind']],
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(repository.kinds.last, StudentNoticeKind.message);

    await press(tester, 'Todos');

    expect(router.state.uri.queryParameters, {'view': 'notices'});
    expect(repository.kinds.last, isNull);
  });

  testWidgets(
    'Resumen conserva entrada al vínculo e historial aunque no queden recursos',
    (tester) async {
      final repository = NoticeFixture()
        ..data = snapshot(resources: const StudentNoticeResources(), unread: 0);
      final opened = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ProfessionalHubPage(
            repository: repository,
            userId: 'owner',
            onOpen: (route) async {
              opened.add(route);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Vínculo e historial'), findsOneWidget);
      expect(find.text('No hay avisos en esta categoría.'), findsNothing);
      await press(tester, 'Vínculo e historial');
      expect(opened, ['/profile/trainer']);
      await press(tester, 'Avisos');
      expect(find.text('Estás al día.'), findsOneWidget);
    },
  );

  testWidgets('la campana abre los horarios y Avisos abre la bandeja', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final push = push_fixtures.Fixture();
    addTearDown(push.coordinator.dispose);
    push.backend.config = const PushConfiguration(
      true,
      'push-fixture',
      preferences: NoticePreferences(
        reminderMode: 'previousDay',
        reminderMinute: 1080,
      ),
    );
    await push.coordinator.setAccount(push_fixtures.a);
    final repository = NoticeFixture()
      ..data = snapshot(items: [notice('a')], unread: 1);
    final router = GoRouter(
      initialLocation: '/my-trainer',
      routes: [
        GoRoute(
          path: '/my-trainer',
          builder: (_, state) => ProfessionalHubPage(
            repository: repository,
            userId: 'owner',
            focusNotices: state.uri.queryParameters['view'] == 'notices',
          ),
          routes: [
            GoRoute(
              path: 'notice-settings',
              builder: (_, _) =>
                  const ProfileNotificationsPage(fromTrainer: true),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      PushNotificationsScope(
        coordinator: push.coordinator,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StudentPushSettings), findsNothing);
    expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Ajustes de avisos del preparador'));
    await tester.pumpAndSettle();
    expect(find.text('Avisos y horarios'), findsOneWidget);
    expect(find.text('Formulario recibido a'), findsNothing);
    expect(find.text('Cuándo recordarme el entrenamiento'), findsOneWidget);
    expect(find.text('Hora del recordatorio'), findsOneWidget);
    expect(find.text('Desde 22:00'), findsOneWidget);
    expect(find.text('Hasta 08:00'), findsOneWidget);
    final toggle = find.widgetWithText(SwitchListTile, 'Avisos del preparador');
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await press(tester, 'Hora del recordatorio');
    expect(find.byType(TimePickerDialog), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);
    await press(tester, 'Avisos · 1');
    expect(find.text('Formulario recibido a'), findsOneWidget);
    expect(find.text('1 sin leer'), findsOneWidget);
    expect(repository.acknowledgements, isEmpty);
  });

  testWidgets(
    'sin recursos ofrece búsqueda y conserva invitaciones e historial',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = NoticeFixture()
        ..data = snapshot(resources: const StudentNoticeResources(), unread: 0);
      final opened = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: ProfessionalHubPage(
            repository: repository,
            userId: 'owner',
            onOpen: (route) async => opened.add(route),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tu espacio con el preparador'), findsOneWidget);
      await press(tester, 'Buscar preparador');
      expect(opened, ['/directory']);
      await press(tester, 'Vínculo e historial');
      expect(opened.last, '/profile/trainer');
      expect(repository.acknowledgements, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('conserva conversaciones disponibles sin exigir otros recursos', (
    tester,
  ) async {
    final repository = NoticeFixture()
      ..data = snapshot(
        resources: const StudentNoticeResources(
          hasConversations: true,
          conversations: [StudentConversationLink('relation', 'Isabel')],
        ),
        unread: 1,
      );
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ProfessionalHubPage(
          repository: repository,
          userId: 'owner',
          onOpen: (route) async => opened.add(route),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tu espacio con el preparador'), findsNothing);
    await press(tester, 'Conversación con Isabel');
    expect(opened, ['/my-trainer/conversations/relation']);
    expect(find.text('Avisos · 1'), findsOneWidget);
    expect(repository.acknowledgements, isEmpty);
  });

  testWidgets(
    'un fallo de carga permite buscar y reintentar sin fingir vacío',
    (tester) async {
      final repository = NoticeFixture()..fail = true;
      await tester.pumpWidget(
        MaterialApp(
          home: ProfessionalHubPage(
            repository: repository,
            userId: 'owner',
            onOpen: (_) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tu espacio con el preparador'), findsNothing);
      expect(find.text('Buscar preparador'), findsOneWidget);
      expect(find.textContaining('No se pudo actualizar'), findsOneWidget);
      repository
        ..fail = false
        ..data = snapshot(resources: const StudentNoticeResources(), unread: 0);
      await press(tester, 'Reintentar seguimiento');
      expect(find.text('Tu espacio con el preparador'), findsOneWidget);
      expect(repository.acknowledgements, isEmpty);
    },
  );

  Future<void> home(
    WidgetTester tester,
    NoticeFixture repository, {
    String owner = 'owner',
    int refresh = 0,
    List<String>? opened,
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: StudentNavigationEntry(
          key: ValueKey(owner),
          loadSnapshot: repository.snapshot,
          loadHasRelationship: () async => false,
          child: Scaffold(
            body: SingleChildScrollView(
              child: HomeProfessionalHub(
                onOpen: (route) async {
                  opened?.add(route);
                },
              ),
            ),
          ),
        ),
      ),
    );
    if (refresh > 0) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  }

  testWidgets(
    'Inicio oculta todo profesional sin recursos, incluido contador vacío',
    (tester) async {
      final repository = NoticeFixture()
        ..data = snapshot(resources: const StudentNoticeResources(), unread: 0);
      await home(tester, repository);
      await tester.pumpAndSettle();
      expect(find.text('Con mi preparador'), findsNothing);
      expect(find.byType(Card), findsNothing);
      expect(find.textContaining('sin leer'), findsNothing);
    },
  );

  testWidgets('Inicio usa total servidor sin duplicar módulos profesionales', (
    tester,
  ) async {
    final repository = NoticeFixture()
      ..data = snapshot(
        resources: const StudentNoticeResources(hasForms: true),
        items: [notice('one')],
      );
    final opened = <String>[];
    await home(tester, repository, opened: opened);
    await tester.pumpAndSettle();
    expect(find.text('120 novedades de tu preparador'), findsOneWidget);
    expect(find.text('Formularios'), findsNothing);
    expect(find.text('Técnica de mis sesiones'), findsNothing);
    expect(find.text('Conversación'), findsNothing);
    await press(tester, 'Consultar avisos');
    expect(opened, ['/my-trainer?view=notices']);
  });

  for (final confirmedEmpty in [false, true]) {
    testWidgets(
      'fallo sin recursos profesionales confirmados no muestra panel: vacío conocido=$confirmedEmpty',
      (tester) async {
        final repository = NoticeFixture()
          ..data = snapshot(
            resources: const StudentNoticeResources(),
            unread: 0,
          )
          ..fail = !confirmedEmpty;
        await home(tester, repository);
        await tester.pumpAndSettle();
        if (confirmedEmpty) {
          repository.fail = true;
          await home(tester, repository, refresh: 1);
          await tester.pumpAndSettle();
        }
        expect(find.text('Con mi preparador'), findsNothing);
        expect(
          find.text('No se pudieron actualizar tus novedades.'),
          findsNothing,
        );
        expect(find.text('Reintentar novedades'), findsNothing);
        expect(find.byType(Card), findsNothing);
      },
    );
  }

  testWidgets('fallo del resumen conserva el contador conocido y se recupera', (
    tester,
  ) async {
    final repository = NoticeFixture();
    await home(tester, repository);
    await tester.pumpAndSettle();
    repository.fail = true;
    await home(tester, repository, refresh: 1);
    await tester.pumpAndSettle();
    expect(find.text('120 novedades de tu preparador'), findsOneWidget);
    repository.fail = false;
    repository.data = snapshot(unread: 0);
    await home(tester, repository, refresh: 2);
    await tester.pumpAndSettle();
    expect(find.textContaining('novedades de tu preparador'), findsNothing);
  });

  testWidgets('cambiar identidad descarta respuesta tardía de Inicio', (
    tester,
  ) async {
    final delayed = Completer<StudentNoticeSnapshot>();
    final old = NoticeFixture()..pending = () => delayed.future;
    await home(tester, old);
    final next = NoticeFixture()
      ..data = snapshot(resources: const StudentNoticeResources(), unread: 0);
    await home(tester, next, owner: 'new-owner');
    await tester.pumpAndSettle();
    delayed.complete(snapshot());
    await tester.pumpAndSettle();
    expect(find.text('Con mi preparador'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Inicio refresca al reanudar y cabe a 320px con texto doble', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = NoticeFixture();
    await home(tester, repository, scale: 2);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('120 novedades de tu preparador'));
    expect(tester.takeException(), isNull);
    final before = repository.loads;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repository.loads, greaterThan(before));
  });

  Future<void> hub(
    WidgetTester tester,
    NoticeFixture repository, {
    List<String>? opened,
    String owner = 'owner',
    double scale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: EntrenaTheme.dark,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: ProfessionalHubPage(
        repository: repository,
        userId: owner,
        focusNotices: true,
        onOpen: (route) async {
          opened?.add(route);
        },
      ),
    ),
  );

  testWidgets('abrir un aviso resuelve el destino sin confirmarlo como leído', (
    tester,
  ) async {
    final repository = NoticeFixture()..data = snapshot(items: [notice('a')]);
    final opened = <String>[];
    await hub(tester, repository, opened: opened);
    await tester.pumpAndSettle();
    expect(find.textContaining('21-10-2026'), findsOneWidget);
    expect(find.textContaining('2026-10-21'), findsNothing);
    await press(tester, 'Abrir contenido');
    expect(opened, ['/my-trainer/forms/form']);
    expect(repository.acknowledgements, isEmpty);
    await press(tester, 'Marcar como leído');
    expect(repository.acknowledgements, ['a']);
  });

  testWidgets('una cita pendiente se distingue sin buscar entre los filtros', (
    tester,
  ) async {
    final oldForm = notice('anterior', readAt: DateTime(2026, 12, 16));
    final appointment = StudentNotice(
      id: 'cita-antigua',
      kind: StudentNoticeKind.appointment,
      title: 'Cita actualizada',
      createdAt: DateTime(2026, 10, 28),
    );
    final repository = NoticeFixture()
      ..data = snapshot(
        unread: 1,
        unreadByKind: {StudentNoticeKind.appointment: 1},
        items: [oldForm, appointment],
      );
    await hub(tester, repository);
    await tester.pumpAndSettle();
    expect(repository.pendingOnly.last, isTrue);
    final appointmentFilter = find.ancestor(
      of: find.text('Citas'),
      matching: find.byType(ChoiceChip),
    );
    expect(
      find.descendant(of: appointmentFilter, matching: find.byType(Badge)),
      findsOneWidget,
    );
    expect(find.text(oldForm.title), findsNothing);
    await reveal(tester, find.text('Marcar como leído'));
    expect(find.text(appointment.title), findsOneWidget);

    repository.data = snapshot(items: [oldForm], unread: 0);
    await press(tester, 'Marcar como leído');
    expect(repository.acknowledgements, [appointment.id]);
    expect(
      find.descendant(of: appointmentFilter, matching: find.byType(Badge)),
      findsNothing,
    );
    expect(find.text('Estás al día.'), findsOneWidget);
    await press(tester, 'Ver historial');
    expect(repository.pendingOnly.last, isFalse);
    expect(find.text(oldForm.title), findsOneWidget);
  });

  testWidgets('destino retirado conserva aviso y no marca leído', (
    tester,
  ) async {
    final repository = NoticeFixture()
      ..data = snapshot(items: [notice('a')])
      ..target = null;
    final opened = <String>[];
    await hub(tester, repository, opened: opened);
    await tester.pumpAndSettle();
    await press(tester, 'Abrir contenido');
    expect(opened, isEmpty);
    expect(repository.acknowledgements, isEmpty);
    await tester.scrollUntilVisible(
      find.textContaining('ya no está disponible'),
      -200,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ya no está disponible'), findsOneWidget);
    await reveal(tester, find.text('Formulario recibido a'));
    expect(find.text('Formulario recibido a'), findsOneWidget);
  });

  testWidgets('paginación y filtro conservan contrato sin inferir totales', (
    tester,
  ) async {
    final repository = NoticeFixture()
      ..data = snapshot(items: [notice('a')], more: true);
    await hub(tester, repository);
    await tester.pumpAndSettle();
    repository.data = snapshot(items: [notice('b')]);
    await press(tester, 'Cargar avisos anteriores');
    expect(repository.cursors.last?.id, 'a');
    expect(find.text('Formulario recibido a'), findsOneWidget);
    expect(find.text('Formulario recibido b'), findsOneWidget);
    expect(find.text('120 sin leer'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    await press(tester, 'Técnica');
    expect(repository.kinds.last, StudentNoticeKind.techniqueFeedback);
    expect(repository.cursors.last, isNull);
  });

  testWidgets('hub cabe en 320px con texto doble y recursos existentes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await hub(
      tester,
      NoticeFixture()..data = snapshot(items: [notice('a')]),
      scale: 2,
    );
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Marcar como leído'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Resumen'), -250);
    await press(tester, 'Resumen');
    await press(tester, 'Vínculo e historial');
    expect(tester.takeException(), isNull);
  });

  testWidgets('cambiar de vista o filtro mantiene sus controles en sitio', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = NoticeFixture()
      ..data = snapshot(
        unread: 2,
        unreadByKind: {StudentNoticeKind.message: 2},
      );
    await hub(tester, repository);
    await tester.pumpAndSettle();

    final selector = find.byType(SegmentedButton<bool>);
    final selectorRect = tester.getRect(selector);
    Rect filterRect(String label) =>
        tester.getRect(find.widgetWithText(ChoiceChip, label));
    final categories = ['Todos', 'Mensajes', 'Formularios', 'Pruebas', 'Citas'];
    final positions = categories.map(filterRect).toList();

    final loading = Completer<StudentNoticeSnapshot>();
    repository.pending = () => loading.future;
    await tester.tap(find.text('Pruebas'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(categories.map(filterRect).toList(), positions);
    loading.complete(repository.data);
    repository.pending = null;
    await tester.pumpAndSettle();
    expect(repository.kinds.last, StudentNoticeKind.assessment);
    expect(categories.map(filterRect).toList(), positions);

    await press(tester, 'Resumen');
    expect(tester.getRect(selector), selectorRect);
    expect(find.text('Buscar preparador'), findsOneWidget);
    await press(tester, 'Avisos · 2');
    expect(tester.getRect(selector), selectorRect);
    expect(categories.map(filterRect).toList(), positions);
  });

  test(
    'destinos de pautas conservan fecha y cita sin arrancar otra plantilla',
    () {
      expect(
        studentNoticeTargetRoute(
          StudentNoticeTarget(
            kind: StudentNoticeTargetKind.workout,
            targetId: 'schedule',
            scheduledDate: DateTime(2026, 10, 21),
          ),
        ),
        '/plan/week/session/schedule?date=2026-10-21',
      );
      expect(
        studentNoticeTargetRoute(
          const StudentNoticeTarget(
            kind: StudentNoticeTargetKind.workout,
            targetId: 'schedule',
          ),
        ),
        isNull,
      );
    },
  );
}
