import 'package:entrenaop_trainer/trainer_shell.dart';
import 'package:entrenaop_trainer/trainer_operations_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/trainer_messages.dart';
import 'package:trainer_access/trainer_technique_inbox.dart';

void main() {
  testWidgets('avisa de vídeos y resultados aunque no haya mensajes', (
    t,
  ) async {
    t.view.physicalSize = const Size(1500, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var pending = false;
    final now = DateTime(2026, 12, 14);
    final router = GoRouter(
      routes: [
        ShellRoute(
          builder: (_, state, child) => TrainerShell(
            location: state.uri.path,
            loadInbox: () async =>
                const TrainerMessageInbox(totalUnread: 0, conversations: []),
            loadReviews: () async => pending
                ? [
                    TrainerReviewItem.fromJson({
                      'id': 'assignment',
                      'template_id': 'template',
                      'template_name': 'Serie completada',
                      'template_version': 1,
                      'scheduled_date': now.toIso8601String(),
                      'created_at': now.toIso8601String(),
                      'result_changed_at': now.toIso8601String(),
                      'status': 'completed',
                      'client_id': 'pupil',
                      'client_name': 'Ana',
                    }),
                  ]
                : [],
            loadTechnique: () async => pending
                ? [
                    TrainerTechniquePending(
                      id: 'clip',
                      assignmentId: 'assignment',
                      createdAt: now,
                      clientName: 'Ana',
                      name: 'Dominadas de hoy',
                    ),
                  ]
                : [],
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(body: Text('Inicio de prueba')),
            ),
            GoRoute(
              path: '/assignments/:id/technique',
              builder: (_, state) => Scaffold(
                body: Text('Vídeo ${state.uri.queryParameters['video']}'),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(routerConfig: router));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('trainer-message-notices')), findsNothing);
    pending = true;
    await t.pump(const Duration(seconds: 30));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Avisos de alumnos · 2 pendientes'));
    await t.pumpAndSettle();
    expect(find.text('Resultados por revisar · 1'), findsOneWidget);
    expect(find.text('Serie completada'), findsOneWidget);
    await t.tap(find.text('Dominadas de hoy'));
    await t.pumpAndSettle();
    expect(find.text('Vídeo clip'), findsOneWidget);
    router.pop();
    await t.pumpAndSettle();
    expect(find.text('Inicio de prueba'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  for (final width in [360.0, 1500.0]) {
    testWidgets(
      'avisa, abre la etapa exacta y oculta la campana al leer a $width',
      (t) async {
        t.view.physicalSize = Size(width, 1000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        var count = 2;
        var calls = 0;
        final changes = ValueNotifier<int>(0);
        final router = GoRouter(
          routes: [
            ShellRoute(
              builder: (_, state, child) => TrainerShell(
                location: state.uri.path,
                messageChanges: changes,
                loadInbox: () async {
                  calls++;
                  return TrainerMessageInbox(
                    totalUnread: count,
                    conversations: count == 0
                        ? []
                        : [
                            TrainerUnreadConversation.fromJson({
                              'relation_id': 'service-a',
                              'client_name': 'Ana Soria',
                              'unread_count': count,
                            }),
                          ],
                  );
                },
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) =>
                      const Scaffold(body: Text('Inicio de prueba')),
                ),
                GoRoute(
                  path: '/conversations/:id',
                  builder: (_, s) =>
                      Scaffold(body: Text('Etapa ${s.pathParameters['id']}')),
                ),
              ],
            ),
          ],
        );
        await t.pumpWidget(MaterialApp.router(routerConfig: router));
        await t.pumpAndSettle();
        expect(find.byTooltip('2 mensajes sin leer'), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('trainer-message-notices')));
        await t.pumpAndSettle();
        expect(find.text('Ana Soria'), findsOneWidget);
        await t.tap(find.text('Ana Soria'));
        await t.pumpAndSettle();
        expect(find.text('Etapa service-a'), findsOneWidget);
        count = 0;
        changes.value++;
        await t.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('trainer-message-notices')),
          findsNothing,
        );
        final previous = calls;
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        await t.pump(const Duration(seconds: 60));
        expect(calls, previous);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pumpAndSettle();
        expect(calls, previous + 1);
        await t.pumpWidget(const SizedBox());
        router.dispose();
        changes.dispose();
      },
    );
  }
}
