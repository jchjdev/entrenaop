import 'package:entrenaop_admin/core/admin_router.dart';
import 'package:entrenaop_admin/features/exercises/data/admin_exercise_repository.dart';
import 'package:entrenaop_admin/features/workouts/data/admin_workout_repository.dart';
import 'package:entrenaop_admin/features/programs/data/admin_program_repository.dart';
import 'package:entrenaop_admin/features/pro_access/data/admin_pro_access_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_access/trainer_access.dart';

import '../../../../packages/trainer_access/test_support/fake_trainer_repository.dart';

class Programs extends Fake implements AdminProgramRepository {
  @override
  Future<bool> hasAccess() async => true;
}

class Workouts extends Fake implements AdminWorkoutRepository {}

class Exercises extends Fake implements AdminExerciseRepository {}

class Accounts extends Fake implements AdminProAccessRepository {
  Accounts(this.allowed);
  final bool allowed;
  @override
  Future<bool> canManageAccounts() async => allowed;
  @override
  Future<AdminAccountDirectory> list({
    String search = '',
    String? afterId,
  }) async => const AdminAccountDirectory([]);
}

class Trainers extends FakeTrainerRepository {
  Trainers([this.rows = const []]);
  final List<ManagedTrainer> rows;
  int reads = 0;
  @override
  Future<List<ManagedTrainer>> managedTrainers({String? afterId}) async {
    reads++;
    return rows;
  }
}

void main() {
  testWidgets('escritorio muestra las plazas y abre el acceso del entrenador', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final trainers = Trainers([
      ManagedTrainer.fromJson({
        'trainer_id': 'trainer-a',
        'name': 'Preparador de prueba',
        'email': 'trainer@example.test',
        'enabled': true,
        'client_limit': 20,
        'active_clients': 4,
      }),
    ]);
    final router = createAdminRouter(
      programs: Programs(),
      workouts: Workouts(),
      exercises: Exercises(),
      proAccess: Accounts(true),
      trainers: trainers,
      isAuthenticated: () => true,
      onSignOut: () {},
      needsSecurity: () async => false,
      initialLocation: '/trainers',
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Plazas ocupadas'), findsOneWidget);
    expect(find.text('4 / 20'), findsOneWidget);
    await tester.tap(find.text('Preparador de prueba'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Suspensión profesional')).dx,
      greaterThan(tester.getTopRight(find.text('Acceso regalado')).dx),
    );
    await tester.tap(find.text('Volver a los entrenadores'));
    await tester.pumpAndSettle();
    expect(find.text('4 / 20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (allowed, mfa) in [(true, false), (false, false), (true, true)]) {
    testWidgets(
      'ruta profesional dentro de Cuentas: gestor $allowed reto MFA $mfa',
      (tester) async {
        final trainers = Trainers();
        final router = createAdminRouter(
          programs: Programs(),
          workouts: Workouts(),
          exercises: Exercises(),
          proAccess: Accounts(allowed),
          trainers: trainers,
          isAuthenticated: () => true,
          onSignOut: () {},
          needsSecurity: () async => mfa,
          securityBuilder: (_) =>
              const Scaffold(body: Text('Segundo factor pendiente')),
          initialLocation: '/trainers',
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (mfa) {
          expect(router.state.uri.path, '/security');
          expect(trainers.reads, 0);
        } else if (!allowed) {
          expect(
            find.text(
              'Solo el responsable de cuentas puede gestionar entrenadores.',
            ),
            findsOneWidget,
          );
          expect(trainers.reads, 0);
        } else {
          expect(find.text('Accesos profesionales'), findsOneWidget);
          expect(trainers.reads, 1);
          await tester.ensureVisible(find.text('Cuentas registradas'));
          await tester.tap(find.text('Cuentas registradas'));
          await tester.pumpAndSettle();
          expect(router.state.uri.path, '/accounts');
          expect(find.text('Gestionar entrenadores'), findsOneWidget);
          await tester.ensureVisible(find.text('Gestionar entrenadores'));
          await tester.tap(find.text('Gestionar entrenadores'));
          await tester.pumpAndSettle();
          expect(router.state.uri.path, '/trainers');
          expect(trainers.reads, 2);
        }
      },
    );
  }
}
