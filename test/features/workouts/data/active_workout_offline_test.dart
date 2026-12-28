import 'dart:async';
import 'dart:io';

import 'package:entrenaop/features/workouts/domain/services/workout_timer_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:entrenaop/features/workouts/presentation/pages/active_workout_page.dart';
import 'package:entrenaop/features/workouts/data/datasources/workout_remote_datasource.dart';
import 'package:entrenaop/features/workouts/data/repositories/workout_repository_impl.dart';
import 'package:entrenaop/features/workouts/data/services/active_workout_cache.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_amrap_draft_store.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_mutation_queue.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_session_draft_store.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_timer_store.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_execution.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_start_plan.dart';
import 'package:entrenaop/features/workouts/presentation/pages/workout_preparation_page.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/features/workouts/domain/usecases/workout_execution_usecases.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/active_workout_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/active_workout_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late SharedPreferencesWorkoutMutationQueue queue;
  late ActiveWorkoutCache cache;
  late WorkoutRepositoryImpl repo;
  late _Server remote;
  var account = 'A';
  void boot() {
    queue = SharedPreferencesWorkoutMutationQueue(
      prefs,
      currentUserId: () => account,
    );
    cache = ActiveWorkoutCache(prefs, () => account, () => repo.scheduleSync());
    repo = WorkoutRepositoryImpl(
      remoteDataSource: remote,
      mutationQueue: queue,
      currentUserId: () => account,
      sessionCache: cache,
    );
    addTearDown(repo.dispose);
    addTearDown(cache.dispose);
  }

  ActiveWorkoutCubit open([WorkoutStartPlan? plan]) {
    final scoped = repo.forSession('session');
    final cubit = ActiveWorkoutCubit(
      startPlan: plan,
      executionId: 'session',
      localSession: cache,
      getExecution: GetWorkoutExecutionUseCase(scoped),
      completeSet: CompleteWorkoutSetUseCase(scoped),
      completeAmrap: CompleteAmrapBlockUseCase(scoped),
      skipSet: SkipWorkoutSetUseCase(scoped),
      finishExecution: FinishWorkoutExecutionUseCase(scoped),
      finishWithoutFullRecording: FinishWorkoutWithoutFullRecordingUseCase(
        scoped,
      ),
      abandonExecution: AbandonWorkoutExecutionUseCase(scoped),
      discardExecution: DiscardWorkoutExecutionUseCase(scoped),
      getPendingMutationCount: GetPendingWorkoutMutationCountUseCase(scoped),
      sessionDraftStore: SharedPreferencesWorkoutSessionDraftStore(
        prefs,
        userId: account,
      ),
      amrapDraftStore: SharedPreferencesWorkoutAmrapDraftStore(
        prefs,
        userId: account,
      ),
      timerStore: SharedPreferencesWorkoutTimerStore(prefs),
      cueService: _Silent(),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    account = 'A';
    remote = _Server();
    boot();
  });

  test(
    'el mismo cierre de serie se conserva una vez si se repite antes del acuse',
    () async {
      final scoped = repo.forSession('session');
      await scoped.getExecution('session');
      const result = WorkoutSetResultInput(resultId: 'set-0', actualReps: 15);
      await scoped.completeSet(result);
      final key = queue.localFor('A').single.operationId;
      await prefs.reload();
      await scoped.completeSet(result);
      expect(queue.localFor('A').single.operationId, key);
      await repo.syncPendingMutations();
      expect(remote.accepted, ['set-0']);
      expect((await scoped.getExecution('session'))!.sets.first.actualReps, 15);
    },
  );

  // La plantilla se lee antes de que exista la copia, con IDs distintos de los
  // que devuelve la ejecución del servidor al confirmar.
  WorkoutTemplate preview() => WorkoutTemplate(
    id: 'template',
    name: 'EMOM',
    description: null,
    estimatedDurationMinutes: 12,
    version: 1,
    blocks: [
      WorkoutBlock(
        id: 'block',
        name: 'EMOM',
        format: remote.strength
            ? WorkoutBlockFormat.straightSets
            : WorkoutBlockFormat.emom,
        rounds: 1,
        restAfterSeconds: 0,
        items: [
          for (var i = 0; i < (remote.strength ? 4 : 12); i++)
            WorkoutItem(
              id: 'item-$i',
              exerciseId: 'exercise-$i',
              exerciseName: 'Ejercicio $i',
              sets: [
                for (var j = 0; j < (remote.strength ? 3 : 1); j++)
                  WorkoutSet(
                    id: 'target-$i-$j',
                    order: j,
                    restAfterSeconds: remote.strength ? 90 : 0,
                    targetReps: 20,
                    targetRir: remote.strength && i == 0 ? 3.0 - j : null,
                  ),
              ],
            ),
        ],
      ),
    ],
  );
  Future<Future<WorkoutStartPlan?> Function()> prepare(
    WidgetTester tester,
  ) async {
    late BuildContext previewContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            previewContext = context;
            return const Scaffold(body: Text('Vista de la sesión'));
          },
        ),
      ),
    );
    final selection = prepareWorkout(
      previewContext,
      preview(),
      cues: _Silent(),
    );
    await tester.pumpAndSettle();
    expect(remote.loads, 0);
    expect(cache.latest('A'), isNull);
    return () => selection;
  }

  testWidgets(
    'volver y cerrar la preparación no crea sesión, reloj ni ajustes pendientes',
    (tester) async {
      final leave = await prepare(tester);
      await tester.ensureVisible(find.text('Confirmar cada cambio'));
      await tester.tap(find.text('Confirmar cada cambio'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(await leave(), isNull);
      expect(find.text('Vista de la sesión'), findsOneWidget);
      expect(find.text('¿Salir de la sesión?'), findsNothing);
      await prepare(tester);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Continuo'))
            .selected,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
      expect(remote.loads, 0);
      expect(remote.accepted, isEmpty);
      expect(queue.localFor('A'), isEmpty);
      expect(cache.latest('A'), isNull);
      expect(cache.options('session'), isNull);
      expect(
        await SharedPreferencesWorkoutTimerStore(prefs).read('session:timed:0'),
        isNull,
      );
    },
  );

  testWidgets('personaliza y restaura descansos de fuerza a 390 px', (
    tester,
  ) async {
    remote.strength = true;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final selection = await prepare(tester);
    expect(find.byTooltip('Opciones de sesión'), findsNothing);
    expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
    expect(find.text('4 ejercicios · 12 series'), findsOneWidget);
    expect(find.text('3 × 20 repeticiones'), findsNWidgets(3));
    expect(find.textContaining('RIR por serie · 3 → 2 → 1'), findsOneWidget);
    Future<void> tapLabel(String label) async {
      final item = find.text(label);
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await tapLabel('Entre series de Ejercicio 0');
    await tapLabel('02:00');
    await tapLabel('Aplicar');
    await tapLabel('Entre series de Ejercicio 0');
    await tapLabel('Restaurar original');
    expect(find.text('02:00'), findsNothing);
    await tapLabel('Entre series de Ejercicio 0');
    await tester.enterText(find.byType(TextField), '0179');
    await tapLabel('Aplicar');
    expect(find.textContaining('Usa un tiempo'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0115');
    await tapLabel('Aplicar');
    await tapLabel('Entre ejercicios');
    await tester.enterText(find.byType(TextField), '0000');
    await tapLabel('Aplicar');
    expect(find.text('Sin descanso'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Empezar entrenamiento'));
    await tester.pump();
    await tester.pump();
    final plan = await selection();
    expect(plan, isNotNull);
    final app = open(plan);
    await app.load();
    remote.offline = true;
    expect(app.state.execution!.currentSet!.restAfterSeconds, 75);
    await tester.pumpWidget(const SizedBox());
    expect(cache.options('session')!.rests, {
      'set-0': 75,
      'set-1': 75,
      'set-2': 0,
      'set-5': 0,
      'set-8': 0,
    });
    expect(remote.loads, 1);
    repo.dispose();
  });

  test('el descanso elegido se aplica al reloj al reabrir sin red', () async {
    remote.strength = true;
    final sets = preparationSets(preview());
    final app = open(
      WorkoutStartPlan(
        sets: sets,
        manualBlocks: {},
        rests: {
          for (final i in [0, 1]) sets[i].id: 75,
          for (final i in [2, 5, 8]) sets[i].id: 0,
          sets.last.id: 100,
        },
      ),
    );
    await app.load();
    remote.offline = true;
    await app.close();
    final resumed = open(
      WorkoutStartPlan(
        sets: sets,
        manualBlocks: {0},
        rests: {sets.first.id: 25},
      ),
    );
    await resumed.load();
    expect(resumed.state.status, ActiveWorkoutStatus.ready);
    expect(resumed.state.manualBlocks, isEmpty);
    expect(
      resumed.state.execution!.sets.take(6).map((s) => s.restAfterSeconds),
      [75, 75, 0, 90, 90, 0],
    );
    expect(resumed.state.execution!.sets.last.restAfterSeconds, 90);
    await resumed.endCurrentSet();
    expect(resumed.state.restSecondsRemaining, inInclusiveRange(74, 75));
    expect(resumed.state.execution!.currentSet!.id, 'set-1');
    expect(
      (await repo.forSession('session').getExecution('session'))!
          .sets
          .first
          .restAfterSeconds,
      90,
    );
    expect(remote.loads, 1);
  });

  testWidgets('desde preparación hasta revisar los 12 objetivos sin conexión', (
    tester,
  ) async {
    final selection = await prepare(tester);
    expect(find.text('Antes de empezar'), findsOneWidget);
    expect(find.textContaining('Sesión guardada en el móvil'), findsNothing);
    expect(find.text('Descansos'), findsNothing);
    expect(find.text('Continuo'), findsOneWidget);
    expect(find.text('Confirmar cada cambio'), findsOneWidget);
    expect(find.text('Pausar'), findsNothing);
    final screen = find.text('Mantener pantalla encendida');
    await tester.ensureVisible(screen);
    await tester.pumpAndSettle();
    await tester.tap(screen);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, 'Mantener pantalla encendida'),
          )
          .value,
      isTrue,
    );
    final options = find.byTooltip('Opciones de sesión');
    expect(options, findsNothing);
    expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
    expect(find.text('Entrenamiento en curso'), findsNothing);
    expect(find.text('Sonido y vibración'), findsOneWidget);
    await tester.tap(find.text('Empezar entrenamiento'));
    await tester.pumpAndSettle();
    final plan = (await selection())!;
    final app = open(plan);
    await app.load();
    remote.offline = true;
    final frame = BlocProvider.value(
      value: app,
      child: MaterialApp(
        home: ActiveWorkoutPage(
          timerStore: SharedPreferencesWorkoutTimerStore(prefs),
          cueService: _Silent(),
          keepScreenAwake: plan.screenAwake,
        ),
      ),
    );
    await tester.pumpWidget(frame);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Pausar'), findsOneWidget);
    expect(find.text('Entrenamiento en curso'), findsOneWidget);
    expect(find.text('Antes de empezar'), findsNothing);
    expect(options, findsOneWidget);
    await tester.tap(options);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final sheet = find.byType(BottomSheet);
    expect(find.text('Descartar sesión'), findsOneWidget);
    expect(find.text('Finalizar y conservar lo realizado'), findsOneWidget);
    final activeSwitch = find.descendant(
      of: sheet,
      matching: find.byType(SwitchListTile),
    );
    expect(tester.widget<SwitchListTile>(activeSwitch).value, isTrue);
    await tester.tap(find.byTooltip('Cerrar opciones'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(sheet, findsNothing);
    Future<void> reopenAfter(int minutes) async {
      await tester.pumpWidget(const SizedBox());
      final timers = SharedPreferencesWorkoutTimerStore(prefs);
      const id = 'session:timed:0';
      final snapshot = (await timers.read(id))!;
      expect(snapshot.phase, WorkoutTimerPhase.running);
      await timers.write(
        id,
        WorkoutTimerSnapshot(
          phase: snapshot.phase,
          targetSeconds: snapshot.targetSeconds,
          preparationSeconds: 0,
          phaseStartedAt: DateTime.now().toUtc().subtract(
            Duration(minutes: minutes, seconds: 3),
          ),
          elapsedBeforeRun: Duration.zero,
        ),
      );
      await tester.pumpWidget(frame);
      await tester.pump();
      await tester.pump();
    }

    await reopenAfter(7);
    await tester.pump();
    expect(app.state.unconfirmedDraftCount, 7);
    expect(find.text('Intervalo 8 de 12'), findsOneWidget);
    final info = find.byTooltip('Ver técnica de Ejercicio 8');
    await tester.ensureVisible(info);
    await tester.tap(info);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ejercicio 8'), findsOneWidget);
    expect(app.state.execution!.currentSet!.id, 'set-7');
    final close = find.byTooltip('Cerrar detalle');
    await tester.ensureVisible(close);
    await tester.pumpAndSettle();
    await tester.tap(close);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await reopenAfter(12);
    await tester.pump();
    expect(app.state.unconfirmedDraftCount, 12);
    final check = find.text('He cumplido los objetivos (12)');
    expect(check, findsOneWidget);
    // Al volver sin serie activa se muestra el cierre de sesión.
    await tester.pumpWidget(const SizedBox());
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(frame);
    await tester.pump();
    expect(find.text('Trabajo terminado'), findsOneWidget);
    final confirm = tester.getRect(
      find.widgetWithText(FilledButton, 'He cumplido los objetivos (12)'),
    );
    final review = tester.getRect(
      find.widgetWithText(OutlinedButton, 'Revisar series'),
    );
    expect(review.top - confirm.bottom, greaterThanOrEqualTo(10));
    expect(review.width, confirm.width);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pump();
    await tester.pump();
    expect(app.state.unconfirmedDraftCount, 0);
    expect(remote.loads, 1);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });

  test(
    'EMOM 12 min sin red, restauración, revisión, cierre y reintento ordenado',
    () async {
      final app = open();
      await app.load();
      expect(app.state.status, ActiveWorkoutStatus.ready);
      remote.offline = true;
      final start = DateTime.utc(2026, 1, 1);
      Map<String, DateTime> elapsed(int from, int to) => {
        for (int i = from; i < to; i++)
          'set-$i': start.add(Duration(minutes: i + 1)),
      };
      for (var i = 0; i < 7; i++) {
        expect(await app.endTimedIntervals(elapsed(i, i + 1)), isTrue);
        expect(app.state.execution!.currentSet!.id, 'set-${i + 1}');
      }
      expect(app.state.unconfirmedDraftCount, 7);
      expect(cache.latest('A'), 'session');
      expect(cache.latest('B'), isNull);
      await app.close();
      repo.dispose();
      await prefs.reload();
      boot();
      final resumed = open();
      await resumed.load().timeout(const Duration(seconds: 2));
      expect(resumed.state.status, ActiveWorkoutStatus.ready);
      expect(resumed.state.execution!.currentSet!.id, 'set-7');
      expect(await resumed.endTimedIntervals(elapsed(7, 12)), isTrue);
      expect(resumed.state.unconfirmedDraftCount, 12);
      expect(queue.localFor('A'), isEmpty);
      expect(
        await resumed.confirmDraft(
          const WorkoutSetResultInput(resultId: 'set-7', actualReps: 13),
          {'reps': '13'},
        ),
        isTrue,
      );
      expect(await resumed.confirmBlock(0), isTrue);
      expect(resumed.state.unconfirmedDraftCount, 0);
      expect(resumed.state.drafts['set-7']!.result.actualReps, 13);
      await resumed.finish(finalRpe: 7).timeout(const Duration(seconds: 2));
      expect(resumed.state.status, ActiveWorkoutStatus.completed);
      expect(cache.latest('A'), isNull);
      expect(queue.localFor('A'), hasLength(13));
      expect(remote.loads, 1);
      await expectLater(
        repo.syncPendingMutations(),
        throwsA(isA<SocketException>()),
      );
      final original = queue.localFor('A').first.operationId;
      expect(remote.operations.last, original);
      remote.offline = false;
      await Future.wait([
        repo.syncPendingMutations(),
        repo.syncPendingMutations(),
      ]);
      expect(remote.operations.where((id) => id == original), hasLength(2));
      await Future<void>.delayed(Duration.zero);
      expect(resumed.state.pendingSyncCount, 0);
      expect(remote.accepted, hasLength(13));
      expect(remote.accepted.last, 'finish');
      expect(remote.reps['set-7'], 13);
      expect(remote.reps['set-0'], 20);
      expect(await queue.readAll(), isEmpty);
      await repo.syncPendingMutations();
      expect(remote.operations, hasLength(14));
    },
  );

  test('petición sin respuesta no retiene el siguiente guardado, ni al volver a abrir', () async {
    final active = repo.forSession('session');
    await active.getExecution('session');
    await prefs.setStringList('workout.mode.v1:A:session', ['0']);
    expect(cache.options('session')!.manualBlocks, {0});
    expect(cache.options('session')!.rests, isEmpty);
    await cache.prepare('session', (manualBlocks: {0}, rests: {'set-0': 75}));
    final hanging = Completer<void>();
    remote.block = hanging.future;
    await active.completeSet(
      const WorkoutSetResultInput(resultId: 'set-0', actualReps: 16),
    );
    final send = repo.syncPendingMutations();
    await remote.entered.future;
    await active.skipSet('set-1').timeout(const Duration(seconds: 1));
    final copy = await active
        .getExecution('session')
        .timeout(const Duration(seconds: 1));
    expect(copy!.currentSet!.id, 'set-2');
    expect(copy.sets.first.actualReps, 16);
    expect(copy.sets[1].status, WorkoutSetStatus.skipped);
    expect(cache.options('session')?.manualBlocks, {0});
    expect(cache.options('session')?.rests, {'set-0': 75});
    account = 'B';
    expect(cache.options('session'), isNull);
    await expectLater(active.skipSet('set-2'), throwsA(isA<Exception>()));
    expect(queue.localFor('B'), isEmpty);
    account = 'A';
    hanging.complete();
    await send;
    expect(queue.localFor('A'), isEmpty);
    remote.offline = true;
    expect((await active.getExecution('session'))!.currentSet!.id, 'set-2');
    expect(remote.loads, 1);
  });
}

class _Silent implements WorkoutCueService {
  @override
  Future<bool> shouldOfferHapticsPermission() async => false;
  @override
  Future<void> prepare() async {}
  @override
  WorkoutCuePreferences get preferences =>
      const WorkoutCuePreferences(soundEnabled: false, hapticsEnabled: false);
  @override
  Future<void> signal(WorkoutCue cue) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Server implements WorkoutRemoteDataSource {
  bool offline = false;
  bool strength = false;
  int loads = 0;
  final entered = Completer<void>();
  Future<void>? block;
  final accepted = <String>[], operations = <String>[];
  final reps = <String, int>{};
  @override
  Future<Map<String, dynamic>?> getExecution(String executionId) async {
    loads++;
    if (offline) throw const SocketException('sin cobertura');
    return {
      'id': executionId,
      'template_id': 'template',
      'template_name': 'EMOM',
      'template_version': 1,
      'started_at': '2026-01-01T00:00:00Z',
      'status': 'in_progress',
      'workout_execution_sets': [
        for (var i = 0; i < 12; i++)
          {
            'id': 'set-$i',
            'block_order': 0,
            'block_name': 'EMOM',
            'block_format': strength ? 'straight_sets' : 'emom',
            'item_order': strength ? i ~/ 3 : i,
            'exercise_id': 'exercise-${strength ? i ~/ 3 : i}',
            'exercise_name': 'Ejercicio ${strength ? i ~/ 3 : i}',
            'set_order': strength ? i % 3 : 0,
            'target_reps': 20,
            if (strength && i < 3) 'target_rir': 3 - i,
            'rest_after_seconds': strength ? 90 : 0,
            'status': 'pending',
          },
      ],
    };
  }

  @override
  Future<void> completeSet(
    String operationId,
    Map<String, dynamic> values,
  ) async {
    if (!entered.isCompleted) entered.complete();
    await block;
    operations.add(operationId);
    if (offline) throw const SocketException('sin cobertura');
    final id = values['p_result_id'] as String;
    accepted.add(id);
    reps[id] = values['p_actual_reps'] as int;
  }

  @override
  Future<void> skipSet(String operationId, String resultId) async {
    accepted.add(resultId);
  }

  @override
  Future<void> finishExecution(
    String operationId,
    String executionId, {
    required int finalRpe,
    String? notes,
    int? averageHeartRateBpm,
    int? maxHeartRateBpm,
    WorkoutResultSource resultSource = WorkoutResultSource.manual,
    DateTime? performedAt,
    int? utcOffsetMinutes,
  }) async {
    operations.add(operationId);
    accepted.add('finish');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
