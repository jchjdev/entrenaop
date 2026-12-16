import 'dart:async';

import 'package:entrenaop_trainer/trainer_shell.dart';
import 'package:entrenaop_trainer/trainer_operations_repository.dart';
import 'package:entrenaop_trainer/trainer_client_navigation.dart';
import 'package:entrenaop_trainer/trainer_clients_page.dart';
import 'package:entrenaop_trainer/trainer_follow_up_page.dart';
import 'package:entrenaop_trainer/trainer_follow_up_repository.dart';
import 'package:entrenaop_trainer/trainer_home_page.dart';
import 'package:entrenaop_trainer/trainer_media_page.dart';
import 'package:entrenaop_trainer/trainer_technique_page.dart';
import 'package:entrenaop_trainer/trainer_workout_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/trainer_messages.dart';
import 'package:trainer_access/trainer_technique_inbox.dart';

import '../../packages/trainer_access/test_support/fake_trainer_repository.dart';
import 'trainer_agenda_edit_test.dart' show AgendaEditFixture;
import 'trainer_media_pages_test.dart' show MediaFixture;
import 'trainer_review_journey_test.dart'
    show ReviewOperations, ReviewWorkouts, pending;

void main() {
  testWidgets(
    'leer en la ficha o en Vídeos retira el aviso de todos los accesos',
    (t) async {
      t.view.physicalSize = const Size(1500, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final access = FakeTrainerRepository()
        ..active = [
          trainerRelation('Ana', personId: 'ana'),
          trainerRelation('Luis', personId: 'luis', id: 'other'),
        ];
      final agenda = AgendaEditFixture();
      final operations = ReviewOperations();
      final workouts = ReviewWorkouts(operations);
      final media = MediaFixture();
      final review = pending('first', 'ana');
      final video = TrainerTechniquePending(
        id: 'clip',
        assignmentId: 'first',
        createdAt: DateTime.utc(2026, 12, 15),
        clientId: 'ana',
        clientName: 'Ana',
        name: 'Entrenamiento con vídeo',
      );
      final readResults = <(String, int)>[];
      final readVideos = <String>[];
      Completer<TrainerFollowUpAlerts>? delayed;

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          ShellRoute(
            builder: (_, state, child) => TrainerShell(
              location: state.uri.path,
              loadFollowUp: () async {
                if (delayed case final poll?) {
                  delayed = null;
                  return poll.future;
                }
                return TrainerFollowUpAlerts(
                  reviews: readResults.isEmpty ? [review] : [],
                  videos: readVideos.isEmpty ? [video] : [],
                );
              },
              readResult: (id, revision) async =>
                  readResults.add((id, revision)),
              readVideo: (id) async => readVideos.add(id),
              child: TrainerClientNavigation.wrap(state.uri, child),
            ),
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) =>
                    TrainerHomePage(access: access, agenda: agenda),
              ),
              GoRoute(
                path: '/alerts',
                builder: (_, _) => const TrainerFollowUpPage(),
              ),
              GoRoute(
                path: '/media',
                builder: (_, _) =>
                    TrainerMediaPage(repository: media, onOpenTechnique: () {}),
              ),
              GoRoute(
                path: '/clients',
                builder: (context, _) => TrainerClientsPage(
                  repository: access,
                  onOpenClient: (id) => context.push('/clients/$id/workouts'),
                ),
              ),
              GoRoute(
                path: '/clients/:id/workouts',
                builder: (_, _) =>
                    const Scaffold(body: Text('Ficha de prueba')),
              ),
              GoRoute(
                path: '/clients/:id/workouts/:assignmentId/result',
                builder: (_, state) => TrainerWorkoutResultPage(
                  repository: workouts,
                  operations: operations,
                  assignmentId: state.pathParameters['assignmentId']!,
                  clientId: state.pathParameters['id'],
                ),
              ),
              GoRoute(
                path: '/assignments/:id/technique',
                builder: (_, state) => TrainerTechniquePage(
                  repository: media,
                  assignmentId: state.pathParameters['id']!,
                  initialVideoId: state.uri.queryParameters['video'],
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      const clientsNavKey = ValueKey('trainer-nav-/clients');
      const badgeKey = ValueKey('trainer-nav-alert-count');
      const reviewKey = ValueKey('trainer-alert-results-ana');
      const videoKey = ValueKey('trainer-alert-video-ana');
      Finder badgeText(String text) =>
          find.descendant(of: find.byKey(badgeKey), matching: find.text(text));

      await t.pumpWidget(MaterialApp.router(routerConfig: router));
      await t.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(clientsNavKey),
          matching: badgeText('2'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('trainer-nav-/alerts')), findsNothing);
      expect(
        find.byKey(const ValueKey('trainer-nav-alert-count-/media')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('trainer-nav-alert-count-/reviews')),
        findsOneWidget,
      );
      expect(find.text('1 resultado nuevo'), findsOneWidget);
      expect(find.text('1 vídeo de técnica nuevo'), findsOneWidget);
      await t.tap(find.text('Ver todos los avisos'));
      await t.pumpAndSettle();
      expect(find.text('Entrenamiento first'), findsOneWidget);
      expect(find.text('Entrenamiento con vídeo'), findsOneWidget);

      router.go('/clients');
      await t.pumpAndSettle();
      expect(find.byKey(reviewKey), findsOneWidget);
      expect(find.byKey(videoKey), findsOneWidget);
      expect(
        find.byKey(const ValueKey('trainer-alert-results-luis')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('trainer-client-list-alerts')),
        findsOneWidget,
      );
      router.push('/clients/ana/workouts');
      await t.pumpAndSettle();
      expect(find.text('Ficha de prueba'), findsOneWidget);
      expect(find.byKey(reviewKey), findsOneWidget);
      expect(find.byKey(videoKey), findsOneWidget);

      final stalePoll = Completer<TrainerFollowUpAlerts>();
      delayed = stalePoll;
      await t.pump(const Duration(seconds: 30));
      expect(delayed, isNull);
      await t.tap(find.byKey(reviewKey));
      await t.pumpAndSettle();
      expect(readResults, [('first', 2)]);
      expect(operations.calls, isEmpty);
      expect(find.text('Marcar revisado'), findsOneWidget);
      expect(badgeText('1'), findsOneWidget);
      stalePoll.complete(
        TrainerFollowUpAlerts(reviews: [review], videos: [video]),
      );
      await t.pumpAndSettle();
      expect(badgeText('1'), findsOneWidget);
      router.pop();
      await t.pumpAndSettle();
      expect(find.byKey(reviewKey), findsNothing);
      expect(find.byKey(videoKey), findsOneWidget);

      router.go('/home');
      await t.pumpAndSettle();
      expect(find.text('1 resultado nuevo'), findsNothing);
      expect(
        find.byKey(const ValueKey('trainer-nav-alert-count-/reviews')),
        findsNothing,
      );
      router.go('/media');
      await t.pumpAndSettle();
      expect(find.text('1 vídeo nuevo'), findsOneWidget);
      await t.tap(find.text('Entrenamiento con vídeo'));
      await t.pumpAndSettle();
      expect(readVideos, ['clip']);
      expect(media.feedbacks, isEmpty);
      expect(find.byKey(badgeKey), findsNothing);
      expect(
        find.byKey(const ValueKey('trainer-nav-alert-count-/media')),
        findsNothing,
      );
      router.go('/clients');
      await t.pumpAndSettle();
      expect(find.byKey(videoKey), findsNothing);
      expect(
        find.byKey(const ValueKey('trainer-client-list-alerts')),
        findsNothing,
      );
      router.go('/home');
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('trainer-follow-up-panel')),
        findsNothing,
      );
      router.go('/alerts');
      await t.pumpAndSettle();
      expect(find.text('No hay avisos nuevos.'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );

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
            loadFollowUp: () async => pending
                ? TrainerFollowUpAlerts(
                    reviews: [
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
                    ],
                    videos: [
                      TrainerTechniquePending(
                        id: 'clip',
                        assignmentId: 'assignment',
                        createdAt: now,
                        clientId: 'pupil',
                        clientName: 'Ana',
                        name: 'Dominadas de hoy',
                      ),
                    ],
                  )
                : const TrainerFollowUpAlerts(),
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
    expect(find.text('Resultados nuevos · 1'), findsOneWidget);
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
