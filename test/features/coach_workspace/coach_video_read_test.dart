import 'package:entrenaop/features/coach_workspace/domain/coach_workspace_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_access/trainer_notifications.dart';

import '../../support/coach_workspace_fixture.dart';

void main() {
  testWidgets('el vídeo visto sale de los avisos y sigue en la sesión', (
    tester,
  ) async {
    final service = _TechniqueFixture();
    final router = createRouter(
      service,
      FakeSecurity(),
      notifications: service,
      initial: '/coach',
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Vídeos nuevos de técnica'), findsOneWidget);

    router.go('/coach/technique/session?video=clip');
    await tester.pumpAndSettle();
    final markSeen = find.text('Marcar vídeo como visto');
    await tester.tap(markSeen);
    await tester.pumpAndSettle();
    expect(find.text('No se pudo confirmar. Reintenta.'), findsOneWidget);
    expect(markSeen, findsOneWidget);

    await tester.tap(markSeen);
    await tester.pumpAndSettle();
    expect(find.text('Visto'), findsOneWidget);
    expect(find.text('Reproducir vídeo'), findsOneWidget);
    expect(find.text('Añadir corrección'), findsOneWidget);
    router.go('/coach');
    await tester.pumpAndSettle();
    expect(find.text('Vídeos nuevos de técnica'), findsNothing);

    router.go('/coach/videos');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Técnica de carrera · 28-10-2026'));
    await tester.pumpAndSettle();
    expect(find.text('Visto'), findsOneWidget);
    expect(markSeen, findsNothing);
    expect(find.text('Reproducir vídeo'), findsOneWidget);
    expect(find.text('Añadir corrección'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

class _TechniqueFixture extends FakeCoach
    implements CoachNotificationRepository {
  bool _seen = false;
  bool _failRead = true;

  @override
  Future<CoachPushPreferences> preferences() async =>
      const CoachPushPreferences();

  @override
  Future<void> videoRead(String assetId) async {
    if (_failRead) {
      _failRead = false;
      throw StateError('Sin red');
    }
    if (assetId == 'clip') _seen = true;
  }

  @override
  Future<List<CoachTechniquePending>> pendingTechnique({
    CoachTechniquePending? before,
  }) async => before != null
      ? []
      : [
          CoachTechniquePending(
            id: 'clip',
            assignmentId: 'session',
            createdAt: DateTime(2026, 10, 28, 12),
            clientName: 'Isabel',
            name: 'Técnica de carrera',
          ),
        ];

  @override
  Future<({List<CoachAssignment> reviews, List<CoachTechniquePending> videos})>
  followUpAlerts() async => (
    reviews: <CoachAssignment>[],
    videos: _seen ? <CoachTechniquePending>[] : await pendingTechnique(),
  );

  @override
  Future<List<Map<String, dynamic>>> technique(String assignmentId) async => [
    {
      'id': 'clip',
      'created_at': '2026-10-28T12:00:00Z',
      'status': 'ready',
      'playback_url': 'https://fixture.b-cdn.net/clip/play_720p.mp4',
      'duration_seconds': 90,
      'can_feedback': true,
      'seen_by_coach': _seen,
    },
  ];
}
