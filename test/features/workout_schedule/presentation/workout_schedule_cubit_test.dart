import 'dart:async';

import 'scheduled_preparation_fixture.dart';

import 'package:entrenaop/features/workout_schedule/domain/entities/scheduled_workout.dart';
import 'package:entrenaop/features/workout_schedule/domain/repositories/workout_schedule_repository.dart';
import 'package:entrenaop/features/workout_schedule/domain/usecases/workout_schedule_usecases.dart';
import 'package:entrenaop/features/workout_schedule/presentation/bloc/workout_schedule_cubit.dart';
import 'package:entrenaop/features/workout_schedule/presentation/bloc/workout_schedule_state.dart';
import 'package:entrenaop/features/workout_schedule/presentation/pages/workout_schedule_page.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/repositories/workout_repository.dart';
import 'package:entrenaop/features/workouts/domain/usecases/get_starter_workout_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/adaptive_program_progress.dart';
import 'package:entrenaop/features/preparation_goal/domain/repositories/preparation_training_repository.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/workout_schedule/presentation/widgets/week_swipe_region.dart';

import '../../../helpers/performance_visual_review.dart';

void main() {
  setUpAll(loadReviewFont);
  testWidgets('agenda conserva ambas pautas y limita el aviso a su fecha', (
    tester,
  ) async {
    final day = DateTime(2026, 9, 23);
    final items = [
      for (final source in [
        ScheduledWorkoutSource.coach,
        ScheduledWorkoutSource.algorithm,
      ])
        ScheduledWorkout(
          id: source.name,
          templateId: 'template-${source.name}',
          templateName: 'Pauta ${source.name}',
          templateVersion: 1,
          scheduledDate: day,
          source: source,
          preparationGoalId: source == ScheduledWorkoutSource.algorithm
              ? 'goal'
              : null,
          status: ScheduledWorkoutStatus.planned,
          coachNote: source == ScheduledWorkoutSource.coach
              ? 'Cuida la técnica'
              : null,
        ),
    ];
    final repository = _FakeScheduleRepository(items: items);
    final cubit = _cubit(repository, _FakeWorkoutRepository());
    addTearDown(cubit.close);
    await cubit.load();
    final router = GoRouter(
      initialLocation: '/plan/week',
      routes: [
        GoRoute(
          path: '/plan/week',
          builder: (_, _) => BlocProvider.value(
            value: cubit,
            child: const WorkoutSchedulePage(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dos planificaciones el mismo día'), findsOneWidget);
    expect(cubit.state.selectedItems.map((w) => w.id), ['coach', 'algorithm']);
    await tester.ensureVisible(
      find.text('Indicaciones del preparador: Cuida la técnica'),
    );
    expect(
      find.text('Indicaciones del preparador: Cuida la técnica'),
      findsOneWidget,
    );
    // Ninguna de estas pautas se gestiona como una cita personal del alumno.
    expect(find.byTooltip('Opciones'), findsNothing);
    cubit.selectDay(day.add(const Duration(days: 1)));
    await tester.pumpAndSettle();
    expect(find.text('Dos planificaciones el mismo día'), findsNothing);
    expect(repository.items, items);
  });
  testWidgets(
    'deslizar cambia semanas y conserva flechas, selección y scroll vertical',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = _cubit(_FakeScheduleRepository(), _FakeWorkoutRepository());
      addTearDown(cubit.close);
      await cubit.load();
      final originalWeek = cubit.state.weekStart;
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => RepaintBoundary(
              key: const ValueKey('review-boundary'),
              child: BlocProvider.value(
                value: cubit,
                child: const WorkoutSchedulePage(),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: EntrenaTheme.dark,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.2)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final region = find.byType(WeekSwipeRegion);
      await tester.drag(region, const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(cubit.state.weekStart, originalWeek.add(const Duration(days: 7)));
      await capturePerformanceWidget(tester, 'semana-tras-deslizar');
      await tester.drag(region, const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(cubit.state.weekStart, originalWeek);
      expect(find.text('DOM').hitTestable(), findsOneWidget);
      await tester.tap(find.text('DOM'));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedDay, cubit.state.weekEnd);
      await tester.drag(region, const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(cubit.state.weekStart, originalWeek);
      await tester.dragFrom(const Offset(4, 220), const Offset(140, 0));
      await tester.pumpAndSettle();
      expect(cubit.state.weekStart, originalWeek);
      await tester.ensureVisible(find.byTooltip('Semana siguiente'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Semana siguiente'));
      await tester.pumpAndSettle();
      expect(cubit.state.weekStart, originalWeek.add(const Duration(days: 7)));
      expect(tester.takeException(), isNull);
    },
  );
  for (final hasProgram in [false, true]) {
    testWidgets(
      'añadir usa la card vacía y después el flotante, con programa $hasProgram',
      (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final stored = <ScheduledWorkout>[];
        final repository = _FakeScheduleRepository();
        repository.onRange = (_, _) async => List.of(stored);
        repository.onSchedule = (id, date) => stored.add(
          ScheduledWorkout(
            id: 'added-${stored.length}',
            templateId: id,
            templateName: 'Mi sesión de dominadas',
            templateVersion: 2,
            scheduledDate: date,
            source: ScheduledWorkoutSource.user,
            status: ScheduledWorkoutStatus.planned,
          ),
        );
        final programs = _Programs()
          ..results = hasProgram
              ? [_program('tropa', 'Ingreso · Tropa', 'training')]
              : [];
        final cubit = _cubit(
          repository,
          _FakeWorkoutRepository(),
          programs: programs,
        );
        addTearDown(cubit.close);
        await cubit.load();
        final router = GoRouter(
          initialLocation: '/plan/week',
          routes: [
            GoRoute(
              path: '/plan/week',
              builder: (_, _) => RepaintBoundary(
                key: const ValueKey('review-boundary'),
                child: BlocProvider.value(
                  value: cubit,
                  child: const WorkoutSchedulePage(),
                ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: EntrenaTheme.dark,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();
        final inCard = find.widgetWithText(
          OutlinedButton,
          'Añadir entrenamiento al día',
        );
        expect(inCard, findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
        await tester.ensureVisible(inCard);
        if (!hasProgram) {
          await capturePerformanceWidget(tester, 'semana-vacia-un-acceso');
        }
        await tester.tap(inCard);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mi sesión de dominadas'));
        await tester.pumpAndSettle();
        expect(stored.single.scheduledDate, DateTime(2026, 9, 23));
        expect(cubit.state.selectedItems, hasLength(1));
        expect(inCard, findsNothing);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        if (!hasProgram) {
          await tester.pump(const Duration(seconds: 5));
          await tester.pumpAndSettle();
          await capturePerformanceWidget(tester, 'semana-con-sesion-un-acceso');
        }
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        // La sesión ya programada sigue en el fondo; elegir la del modal.
        await tester.tap(
          find.widgetWithText(ListTile, 'Mi sesión de dominadas'),
        );
        await tester.pumpAndSettle();
        expect(cubit.state.selectedItems, hasLength(2));
        cubit.selectDay(DateTime(2026, 9, 24));
        await tester.pumpAndSettle();
        expect(inCard, findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
        await tester.ensureVisible(inCard);
        await tester.tap(inCard);
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(ListTile, 'Mi sesión de dominadas'),
        );
        await tester.pumpAndSettle();
        expect(stored.last.scheduledDate, DateTime(2026, 9, 24));
        expect(cubit.state.selectedItems, hasLength(1));
        expect(find.byType(FloatingActionButton), findsOneWidget);
        cubit.selectDay(DateTime(2026, 9, 23));
        await tester.pumpAndSettle();
        expect(cubit.state.selectedItems, hasLength(2));
        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(inCard, findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final width in [390.0, 800.0, 1200.0]) {
    testWidgets('los siete días ocupan el ancho de Mi semana a $width px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cubit = _cubit(_FakeScheduleRepository(), _FakeWorkoutRepository());
      addTearDown(cubit.close);
      await cubit.load();
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => RepaintBoundary(
              key: const ValueKey('review-boundary'),
              child: BlocProvider.value(
                value: cubit,
                child: const WorkoutSchedulePage(),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
      );
      await tester.pumpAndSettle();
      Finder day(String label) => find
          .ancestor(of: find.text(label), matching: find.byType(InkWell))
          .first;
      final monday = tester.getRect(day('LUN'));
      final sunday = tester.getRect(day('DOM'));
      final contentWidth = (width - 32).clamp(0.0, 920.0);
      expect(sunday.right - monday.left, closeTo(contentWidth, .1));
      expect(monday.width, closeTo(sunday.width, .1));
      await capturePerformanceWidget(tester, 'semana-ancho-${width.toInt()}');
      await tester.tap(day('DOM'));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedDay, cubit.state.weekEnd);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'los días siguen accesibles con texto ampliado en pantalla estrecha',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cubit = _cubit(_FakeScheduleRepository(), _FakeWorkoutRepository());
      addTearDown(cubit.close);
      await cubit.load();
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => BlocProvider.value(
              value: cubit,
              child: const WorkoutSchedulePage(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: EntrenaTheme.dark,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final strip = find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      );
      expect(strip, findsNothing);
      await tester.ensureVisible(find.text('DOM'));
      await tester.tap(find.text('DOM'));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedDay, cubit.state.weekEnd);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'una semana antigua no reemplaza la nueva al terminar fuera de orden',
    () async {
      final pending = Completer<List<ScheduledWorkout>>();
      final repository = _FakeScheduleRepository();
      repository.onRange = (start, end) =>
          start == DateTime(2026, 9, 21) ? pending.future : Future.value([]);
      final cubit = _cubit(repository, _FakeWorkoutRepository());
      final oldLoad = cubit.load();
      await Future<void>.delayed(Duration.zero);
      await cubit.changeWeek(1);
      expect(cubit.state.weekStart, DateTime(2026, 9, 28));
      expect(cubit.state.selectedDay, DateTime(2026, 9, 28));
      pending.complete([_scheduled()]);
      await oldLoad;
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.status, WorkoutScheduleStatus.ready);
      cubit.selectDay(DateTime(2026, 10, 1));
      await cubit.load();
      expect(cubit.state.selectedDay, DateTime(2026, 10, 1));
      await cubit.close();
      await cubit.load();
    },
  );
  testWidgets(
    'Mi semana muestra solo el programa en curso y sigue el cambio al retomar',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final programs = _Programs()
        ..results = [
          _program('tropa', 'Ingreso · Tropa', 'draft'),
          _program('paused', 'Preparación pausada', 'paused'),
          _program('finished', 'Preparación terminada', 'complete'),
          _program('fas', 'Evaluación FAS', 'training'),
        ];
      final cubit = _cubit(
        _FakeScheduleRepository(items: [_scheduled()]),
        _FakeWorkoutRepository(),
        programs: programs,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => RepaintBoundary(
              key: const ValueKey('review-boundary'),
              child: BlocProvider.value(
                value: cubit,
                child: const WorkoutSchedulePage(),
              ),
            ),
          ),
          GoRoute(
            path: '/plan/goal/:id/training',
            builder: (_, state) =>
                Scaffold(body: Text('Programa ${state.pathParameters['id']}')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
      );
      await tester.pumpAndSettle();
      expect(find.text('Evaluación FAS'), findsOneWidget);
      expect(find.text('Ingreso · Tropa'), findsNothing);
      expect(find.text('Preparación pausada'), findsNothing);
      expect(find.text('Preparación terminada'), findsNothing);
      expect(find.text('Empezar mi programa'), findsNothing);
      expect(find.text('Retomar mi programa'), findsNothing);
      // Los entrenamientos extra siguen en la agenda del programa en curso.
      expect(cubit.state.selectedItems.single.id, 'scheduled-1');
      await capturePerformanceWidget(tester, 'agenda-solo-programa-en-curso');

      programs.results = [
        _program('fas', 'Evaluación FAS', 'paused'),
        _program('tropa', 'Ingreso · Tropa', 'needs_review'),
      ];
      await cubit.load();
      await tester.pumpAndSettle();
      expect(find.text('Evaluación FAS'), findsNothing);
      expect(find.text('Ingreso · Tropa'), findsOneWidget);
      await tester.tap(find.text('Revisar lo pendiente'));
      await tester.pumpAndSettle();
      expect(find.text('Programa tropa'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'un día vacío no deduce el estado de las preparaciones guardadas',
    (tester) async {
      final programs = _Programs()
        ..results = [
          _program('tropa', 'Ingreso · Tropa', 'draft'),
          _program('fas', 'Evaluación FAS', 'paused'),
          _program('finished', 'Preparación terminada', 'complete'),
        ];
      final cubit = _cubit(
        _FakeScheduleRepository(items: []),
        _FakeWorkoutRepository(),
        programs: programs,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => BlocProvider.value(
              value: cubit,
              child: const WorkoutSchedulePage(),
            ),
          ),
          GoRoute(
            path: '/plan/goal',
            builder: (_, _) => const Scaffold(body: Text('Mis preparaciones')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('Ingreso · Tropa'), findsNothing);
      expect(find.text('Evaluación FAS'), findsNothing);
      expect(find.text('Preparación terminada'), findsNothing);
      expect(
        find.textContaining('Sigue las sesiones de tu programa'),
        findsNothing,
      );
      expect(
        find.textContaining('No tienes un programa en curso'),
        findsNothing,
      );
      expect(
        find.text('No hay sesiones pautadas para este día'),
        findsOneWidget,
      );
      expect(find.text('Ver preparaciones'), findsNothing);
      expect(find.text('Añadir entrenamiento al día'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'agenda futura muestra continuidad, recupera estado y no ofrece fabricar semanas',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final programs = _Programs()
        ..results = [
          AdaptiveProgramProgress(
            goalId: 'g',
            name: 'Mi preparación',
            status: 'training',
            message: 'La siguiente semana se preparará automáticamente a partir del 05/10.',
            currentWeek: DateTime(2026, 10, 5),
            nextGenerationOn: DateTime(2026, 10, 5),
          ),
        ];
      final cubit = WorkoutScheduleCubit(
        programs: programs,
        getSchedule: GetWorkoutScheduleUseCase(
          _FakeScheduleRepository(items: []),
        ),
        scheduleWorkout: ScheduleWorkoutUseCase(_FakeScheduleRepository()),
        rescheduleWorkout: RescheduleWorkoutUseCase(_FakeScheduleRepository()),
        cancelWorkout: CancelScheduledWorkoutUseCase(_FakeScheduleRepository()),
        startWorkout: StartScheduledWorkoutUseCase(_FakeScheduleRepository()),
        repeatWorkout: RepeatScheduledWorkoutUseCase(_FakeScheduleRepository()),
        getPublicWorkouts: GetPublicWorkoutsUseCase(_FakeWorkoutRepository()),
        getPersonalWorkouts: GetPersonalWorkoutsUseCase(
          _FakeWorkoutRepository(),
        ),
        initialDate: DateTime(2026, 10, 12),
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(programs.refreshes, 1);
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          home: RepaintBoundary(
            key: const ValueKey('review-boundary'),
            child: BlocProvider.value(
              value: cubit,
              child: const WorkoutSchedulePage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('no tienes que crearla'), findsOneWidget);
      expect(find.text('Preparar esta semana'), findsNothing);
      expect(find.text('Elegir una preparación'), findsNothing);
      expect(tester.takeException(), isNull);
      await capturePerformanceWidget(tester, 'agenda-programa-activo');
      await cubit.changeWeek(1);
      expect(programs.refreshes, 2);
      expect(cubit.state.programs.single.goalId, 'g');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ir a mis entrenamientos'));
      await tester.tap(find.text('Ir a mis entrenamientos'));
      await tester.pumpAndSettle();
      expect(cubit.state.weekStart, DateTime(2026, 10, 5));
      expect(programs.refreshes, 3);
    },
  );
  testWidgets('sin programa el día vacío mantiene añadir sin ofrecer un alta', (
    tester,
  ) async {
    final cubit = _cubit(
      _FakeScheduleRepository(items: []),
      _FakeWorkoutRepository(),
    );
    await cubit.load();
    final router = GoRouter(
      initialLocation: '/plan/week',
      routes: [
        GoRoute(
          path: '/plan/week',
          builder: (_, _) => BlocProvider.value(
            value: cubit,
            child: const WorkoutSchedulePage(),
          ),
        ),
        GoRoute(
          path: '/plan/goal',
          builder: (_, state) => Scaffold(
            body: Text('Preparación ${state.uri.queryParameters['week']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(cubit.close);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('No hay sesiones pautadas para este día'), findsOneWidget);
    expect(find.text('Elegir una preparación'), findsNothing);
    expect(find.text('Preparar esta semana'), findsNothing);
    expect(find.text('Añadir entrenamiento al día'), findsOneWidget);
    expect(router.state.uri.path, '/plan/week');
    expect(tester.takeException(), isNull);
  });
  for (final status in [
    ScheduledWorkoutStatus.planned,
    ScheduledWorkoutStatus.inProgress,
  ]) {
    testWidgets(
      'la pauta $status solo comienza con su botón y una ejecución activa se retoma',
      (tester) async {
        final day = DateTime(2026, 9, 23);
        final item = ScheduledWorkout(
          id: 'coach-session',
          templateId: 'private-template',
          templateName: 'Pauta de Ervi',
          templateVersion: 3,
          scheduledDate: day,
          source: ScheduledWorkoutSource.coach,
          status: status,
          executionId: status == ScheduledWorkoutStatus.inProgress
              ? 'execution-1'
              : null,
        );
        final repository = _FakeScheduleRepository(items: [item]);
        final cubit = _cubit(repository, _FakeWorkoutRepository());
        addTearDown(cubit.close);
        await cubit.load();
        final router = GoRouter(
          initialLocation: '/plan/week',
          routes: [
            GoRoute(
              path: '/plan/week',
              builder: (_, _) => BlocProvider.value(
                value: cubit,
                child: WorkoutSchedulePage(
                  getPreview: (_) async => assignedPreview(item),
                ),
              ),
            ),
            GoRoute(
              path: '/plan/week/session/:id',
              builder: (_, state) =>
                  const Scaffold(body: Text('Entrenamiento pautado')),
            ),
            GoRoute(
              path: '/plan/week/active/:id',
              builder: (_, state) => Scaffold(
                body: Text('Ejecución ${state.pathParameters['id']}'),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Pauta de Ervi'));
        await tester.tap(find.text('Pauta de Ervi'));
        await tester.pumpAndSettle();
        if (status == ScheduledWorkoutStatus.planned) {
          expect(repository.startedIds, isEmpty);
          expect(router.state.uri.path, '/plan/week/session/coach-session');
          expect(router.state.uri.queryParameters['date'], '2026-09-23');
          expect(find.text('Entrenamiento pautado'), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Ver entrenamiento'));
          await tester.tap(find.text('Ver entrenamiento'));
          await tester.pumpAndSettle();
          expect(router.state.uri.path, '/plan/week/session/coach-session');
          expect(repository.startedIds, isEmpty);
          router.pop();
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Comenzar sesión'));
          await tester.tap(find.text('Comenzar sesión'));
          await tester.pumpAndSettle();
          expect(repository.startedIds, isEmpty);
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          expect(repository.startedIds, isEmpty);
          await tester.ensureVisible(find.text('Comenzar sesión'));
          await tester.tap(find.text('Comenzar sesión'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Empezar entrenamiento'));
          await tester.pumpAndSettle();
        }
        expect(repository.startedIds, ['coach-session']);
        expect(router.state.uri.path, '/plan/week/active/execution-1');
        expect(find.text('Ejecución execution-1'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/plan/week');
        expect(cubit.state.selectedDay, day);
        expect(repository.startedIds, ['coach-session']);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'una pauta cerrada conserva su resultado y permite iniciar otra ejecución',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      ScheduledWorkout closedWorkout({String? repeatId}) => ScheduledWorkout(
        id: 'scheduled-completed',
        templateId: 'algorithm-template',
        templateName: 'Carrera · fácil',
        templateVersion: 1,
        scheduledDate: DateTime(2026, 9, 23),
        source: ScheduledWorkoutSource.algorithm,
        status: ScheduledWorkoutStatus.completed,
        preparationGoalId: 'goal-1',
        executionId: 'execution-1',
        repeatAvailable: true,
        repeatExecutionId: repeatId,
      );
      final item = closedWorkout();
      final repository = _FakeScheduleRepository(items: [item]);
      final cubit = _cubit(repository, _FakeWorkoutRepository());
      await cubit.load();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: Text('Inicio')),
          ),
          GoRoute(
            path: '/plan/week',
            builder: (context, state) => BlocProvider.value(
              value: cubit,
              child: WorkoutSchedulePage(
                getPreview: (_) async => assignedPreview(item),
              ),
            ),
          ),
          GoRoute(
            path: '/assessment/history/workouts/:id',
            builder: (context, state) =>
                Scaffold(body: Text('Resultado ${state.pathParameters['id']}')),
          ),
          GoRoute(
            path: '/plan/week/active/:id',
            builder: (context, state) =>
                Scaffold(body: Text('Ejecución ${state.pathParameters['id']}')),
          ),
        ],
        initialLocation: '/plan/week',
      );
      addTearDown(router.dispose);
      addTearDown(cubit.close);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('DOM')).right, lessThan(360));
      await tester.ensureVisible(find.text('Repetir entrenamiento'));
      expect(
        tester.getTopLeft(find.text('Repetir entrenamiento')).dy,
        greaterThan(tester.getTopLeft(find.text('Ver resultado')).dy),
      );
      expect(
        find.widgetWithText(FilledButton, 'Repetir entrenamiento'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Ver resultado'));
      await tester.tap(find.text('Ver resultado'));
      await tester.pumpAndSettle();
      expect(find.text('Resultado execution-1'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Repetir entrenamiento'));
      await tester.tap(find.text('Repetir entrenamiento'));
      await tester.pumpAndSettle();
      expect(repository.repeatedIds, isEmpty);
      await tester.tap(find.text('Empezar entrenamiento'));
      await tester.pumpAndSettle();
      expect(find.text('Ejecución execution-repeat'), findsOneWidget);
      expect(repository.repeatedIds, [item.id]);
      expect(repository.startedIds, isEmpty);
      expect(cubit.state.selectedItems.single.executionId, 'execution-1');
      repository.onRange = (_, _) async => [
        closedWorkout(repeatId: 'execution-repeat'),
      ];
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Continuar repetición'), findsOneWidget);
      expect(find.text('Ver resultado'), findsOneWidget);
    },
  );
  test('carga la semana sin consultar catálogos y los carga al pedir la biblioteca', () async {
    final scheduleRepository = _FakeScheduleRepository(items: [_scheduled()]);
    final workoutRepository = _FakeWorkoutRepository();
    final cubit = _cubit(scheduleRepository, workoutRepository);

    await cubit.load();

    expect(scheduleRepository.lastStart, DateTime(2026, 9, 21));
    expect(scheduleRepository.lastEnd, DateTime(2026, 9, 27));
    expect(cubit.state.status, WorkoutScheduleStatus.ready);
    expect(cubit.state.selectedItems, [_scheduled()]);
    expect(workoutRepository.publicLoads, 0);
    expect(workoutRepository.personalLoads, 0);
    expect(cubit.state.libraryStatus, ScheduleLibraryStatus.initial);

    await cubit.loadLibrary();

    expect(cubit.state.libraryStatus, ScheduleLibraryStatus.ready);
    expect(cubit.state.publicTemplates.single.id, 'public-1');
    expect(cubit.state.personalTemplates.single.id, 'personal-1');
    await cubit.close();
  });

  for (final failingCatalog in ['público', 'personal']) {
    test(
      'el fallo del catálogo $failingCatalog no bloquea la agenda',
      () async {
        final repository = _FakeWorkoutRepository();
        Future<List<WorkoutTemplateSummary>> fail() async =>
            throw StateError('catálogo no disponible');
        if (failingCatalog == 'público') {
          repository.onPublic = fail;
        } else {
          repository.onPersonal = fail;
        }
        final cubit = _cubit(
          _FakeScheduleRepository(items: [_scheduled()]),
          repository,
        );
        addTearDown(cubit.close);

        await cubit.load();
        await cubit.loadLibrary();

        expect(cubit.state.status, WorkoutScheduleStatus.ready);
        expect(cubit.state.hasLoaded, isTrue);
        expect(cubit.state.selectedItems, [_scheduled()]);
        expect(cubit.state.errorMessage, isNull);
        expect(cubit.state.libraryStatus, ScheduleLibraryStatus.failure);
        expect(await cubit.start('scheduled-1'), 'execution-1');
        expect(cubit.state.status, WorkoutScheduleStatus.ready);
      },
    );
  }

  test(
    'una biblioteca lenta no retrasa ni revierte el cambio de semana',
    () async {
      final pending = Completer<List<WorkoutTemplateSummary>>();
      final workouts = _FakeWorkoutRepository()
        ..onPublic = () => pending.future;
      final schedule = _FakeScheduleRepository(items: [_scheduled()])
        ..onRange = (start, _) async =>
            start == DateTime(2026, 9, 21) ? [_scheduled()] : [];
      final cubit = _cubit(schedule, workouts);
      addTearDown(cubit.close);
      await cubit.load();
      final library = cubit.loadLibrary();
      final sameRequest = cubit.loadLibrary();
      expect(workouts.publicLoads, 1);
      expect(workouts.personalLoads, 1);
      expect(cubit.state.libraryStatus, ScheduleLibraryStatus.loading);
      expect(cubit.state.selectedItems, [_scheduled()]);

      await cubit.changeWeek(1);
      expect(cubit.state.status, WorkoutScheduleStatus.ready);
      expect(cubit.state.items, isEmpty);

      pending.complete(workouts.public);
      await Future.wait([library, sameRequest]);
      expect(cubit.state.weekStart, DateTime(2026, 9, 28));
      expect(cubit.state.selectedDay, DateTime(2026, 9, 28));
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.libraryStatus, ScheduleLibraryStatus.ready);
    },
  );

  test(
    'cerrar la agenda durante la carga de biblioteca descarta la respuesta',
    () async {
      final pending = Completer<List<WorkoutTemplateSummary>>();
      final workouts = _FakeWorkoutRepository()
        ..onPublic = () => pending.future;
      final cubit = _cubit(_FakeScheduleRepository(), workouts);
      final request = cubit.loadLibrary();
      await cubit.close();
      pending.completeError(StateError('respuesta después de salir'));
      await request;
      await cubit.loadLibrary();
      expect(workouts.publicLoads, 1);
    },
  );

  testWidgets(
    'añadir reutiliza búsqueda, tipo y duración y pauta la versión elegida en su fecha',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final workouts = _FakeWorkoutRepository();
      workouts.onPublic = () async => const [
        WorkoutTemplateSummary(
          id: 'running',
          name: 'Carrera técnica',
          description: null,
          estimatedDurationMinutes: 40,
          origin: WorkoutTemplateOrigin.system,
          version: 2,
          isRunning: true,
        ),
        WorkoutTemplateSummary(
          id: 'strength',
          name: 'Fuerza base',
          description: null,
          estimatedDurationMinutes: 35,
          origin: WorkoutTemplateOrigin.system,
          version: 1,
          exerciseNames: ['Técnica de dominadas'],
        ),
      ];
      workouts.onPersonal = () async => const [
        WorkoutTemplateSummary(
          id: 'long-run',
          name: 'Mi carrera larga',
          description: 'Técnica',
          estimatedDurationMinutes: 60,
          origin: WorkoutTemplateOrigin.user,
          version: 3,
          isRunning: true,
        ),
        WorkoutTemplateSummary(
          id: 'mine',
          name: 'Mi sesión de dominadas',
          description: null,
          estimatedDurationMinutes: 25,
          origin: WorkoutTemplateOrigin.user,
          version: 1,
        ),
      ];
      final repository = _FakeScheduleRepository(items: []);
      final cubit = _cubit(repository, workouts);
      addTearDown(cubit.close);
      await cubit.load();
      final date = DateTime(2026, 9, 24);
      cubit.selectDay(date);
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => BlocProvider.value(
              value: cubit,
              child: const WorkoutSchedulePage(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir entrenamiento al día'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'TECNICA');
      await tester.pumpAndSettle();
      expect(find.text('3 de 4 sesiones'), findsOneWidget);
      await _showPickerItem(tester, find.text('Filtros'));
      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carrera').last);
      await tester.pumpAndSettle();
      expect(find.text('2 de 4 sesiones'), findsOneWidget);
      await tester.ensureVisible(
        find.byType(DropdownButtonFormField<String>).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Más de 45 min').last);
      await tester.pumpAndSettle();
      expect(find.text('1 de 4 sesiones'), findsOneWidget);
      expect(find.text('Fuerza base'), findsNothing);
      expect(find.text('Carrera técnica'), findsNothing);
      expect(repository.scheduledTemplateId, isNull);
      await _showPickerItem(tester, find.text('Mi carrera larga'));
      await tester.tap(find.text('Mi carrera larga'));
      await tester.pumpAndSettle();
      expect(repository.scheduledTemplateId, 'long-run');
      expect(repository.scheduledDate, date);
      expect(cubit.state.selectedDay, date);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'el filtro del selector se limpia y cabe con teclado y texto doble a 320 px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _FakeScheduleRepository(items: []);
      final cubit = _cubit(repository, _FakeWorkoutRepository());
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: BlocProvider.value(
            value: cubit,
            child: const WorkoutSchedulePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Añadir entrenamiento al día'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir entrenamiento al día'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'inexistente');
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      await _showPickerItem(tester, find.byType(TextField));
      expect(
        tester.getBottomLeft(find.byType(TextField)).dy,
        lessThanOrEqualTo(400),
      );
      await _showPickerItem(
        tester,
        find.text('No hay sesiones que coincidan con tu búsqueda.'),
      );
      expect(
        find
            .text('No hay sesiones que coincidan con tu búsqueda.')
            .hitTestable(),
        findsOneWidget,
      );
      await _showPickerItem(
        tester,
        find.text('Limpiar búsqueda y filtros'),
        -120,
      );
      await tester.tap(find.text('Limpiar búsqueda y filtros'));
      await tester.pumpAndSettle();
      await _showPickerItem(tester, find.byType(TextField), -120);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(find.text('2 de 2 sesiones'), findsOneWidget);
      expect(cubit.state.personalTemplates, hasLength(1));
      expect(cubit.state.publicTemplates, hasLength(1));
      expect(repository.scheduledTemplateId, isNull);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'el selector reintenta su error sin ocultar ni vaciar la agenda',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final workouts = _FakeWorkoutRepository()
        ..onPublic = () async => throw StateError('catálogo no disponible');
      final schedule = _FakeScheduleRepository(items: [_scheduled()]);
      final cubit = _cubit(schedule, workouts);
      addTearDown(cubit.close);
      await cubit.load();
      cubit.selectDay(DateTime(2026, 9, 24));
      final router = GoRouter(
        initialLocation: '/plan/week',
        routes: [
          GoRoute(
            path: '/plan/week',
            builder: (_, _) => BlocProvider.value(
              value: cubit,
              child: const WorkoutSchedulePage(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final add = find.widgetWithText(
        OutlinedButton,
        'Añadir entrenamiento al día',
      );
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(
        find.text('No hemos podido cargar las sesiones para añadir.'),
        findsOneWidget,
      );
      expect(find.text('No hay sesiones disponibles.'), findsNothing);
      expect(cubit.state.status, WorkoutScheduleStatus.ready);
      expect(cubit.state.items, [_scheduled()]);
      expect(cubit.state.errorMessage, isNull);
      expect(tester.takeException(), isNull);

      workouts.onPublic = null;
      await tester.ensureVisible(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      await _showPickerItem(tester, find.text('Mi sesión de dominadas'));
      expect(find.text('Mi sesión de dominadas'), findsOneWidget);
      await tester.tap(find.text('Mi sesión de dominadas'));
      await tester.pumpAndSettle();
      expect(schedule.scheduledTemplateId, 'personal-1');
      expect(schedule.scheduledDate, DateTime(2026, 9, 24));
      expect(cubit.state.selectedDay, DateTime(2026, 9, 24));
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'al programar recarga la agenda sin perder el día seleccionado',
    () async {
      final scheduleRepository = _FakeScheduleRepository();
      final workoutRepository = _FakeWorkoutRepository();
      final cubit = _cubit(scheduleRepository, workoutRepository);
      await cubit.load();
      cubit.selectDay(DateTime(2026, 9, 24));

      final success = await cubit.schedule(workoutRepository.personal.single);

      expect(success, isTrue);
      expect(scheduleRepository.scheduledTemplateId, 'personal-1');
      expect(scheduleRepository.scheduledDate, DateTime(2026, 9, 24));
      expect(cubit.state.selectedDay, DateTime(2026, 9, 24));
      await cubit.close();
    },
  );

  test('abre la semana y el día solicitados desde Inicio', () {
    final cubit = WorkoutScheduleCubit(
      programs: _Programs(),
      getSchedule: GetWorkoutScheduleUseCase(_FakeScheduleRepository()),
      scheduleWorkout: ScheduleWorkoutUseCase(_FakeScheduleRepository()),
      rescheduleWorkout: RescheduleWorkoutUseCase(_FakeScheduleRepository()),
      cancelWorkout: CancelScheduledWorkoutUseCase(_FakeScheduleRepository()),
      startWorkout: StartScheduledWorkoutUseCase(_FakeScheduleRepository()),
      repeatWorkout: RepeatScheduledWorkoutUseCase(_FakeScheduleRepository()),
      getPublicWorkouts: GetPublicWorkoutsUseCase(_FakeWorkoutRepository()),
      getPersonalWorkouts: GetPersonalWorkoutsUseCase(_FakeWorkoutRepository()),
      initialDate: DateTime(2026, 10, 4),
      now: () => DateTime(2026, 9, 23),
    );
    addTearDown(cubit.close);

    expect(cubit.state.weekStart, DateTime(2026, 9, 28));
    expect(cubit.state.selectedDay, DateTime(2026, 10, 4));
  });
}

Future<void> _showPickerItem(
  WidgetTester tester,
  Finder target, [
  double step = 120,
]) async {
  if (target.evaluate().isNotEmpty) {
    await tester.ensureVisible(target);
  } else {
    await tester.scrollUntilVisible(
      target,
      step,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('schedule-template-picker-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.pumpAndSettle();
}

WorkoutScheduleCubit _cubit(
  WorkoutScheduleRepository scheduleRepository,
  WorkoutRepository workoutRepository, {
  _Programs? programs,
}) => WorkoutScheduleCubit(
  programs: programs ?? _Programs(),
  getSchedule: GetWorkoutScheduleUseCase(scheduleRepository),
  scheduleWorkout: ScheduleWorkoutUseCase(scheduleRepository),
  rescheduleWorkout: RescheduleWorkoutUseCase(scheduleRepository),
  cancelWorkout: CancelScheduledWorkoutUseCase(scheduleRepository),
  startWorkout: StartScheduledWorkoutUseCase(scheduleRepository),
  repeatWorkout: RepeatScheduledWorkoutUseCase(scheduleRepository),
  getPublicWorkouts: GetPublicWorkoutsUseCase(workoutRepository),
  getPersonalWorkouts: GetPersonalWorkoutsUseCase(workoutRepository),
  now: () => DateTime(2026, 9, 23, 18),
);

AdaptiveProgramProgress _program(String id, String name, String status) =>
    AdaptiveProgramProgress(
      goalId: id,
      name: name,
      status: status,
      message: 'Estado de $name',
      currentWeek: DateTime(2026, 9, 21),
    );

class _Programs implements PreparationTrainingRepository {
  @override
  Future<String?> getInProgressExecutionId() async => null;

  int refreshes = 0;
  List<AdaptiveProgramProgress> results = [];
  @override
  Future<List<AdaptiveProgramProgress>> refreshPrograms() async {
    refreshes++;
    return results;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ScheduledWorkout _scheduled() => ScheduledWorkout(
  id: 'scheduled-1',
  templateId: 'public-1',
  templateName: 'Fuerza de tren superior',
  templateVersion: 1,
  scheduledDate: DateTime(2026, 9, 23),
  source: ScheduledWorkoutSource.library,
  status: ScheduledWorkoutStatus.planned,
);

class _FakeScheduleRepository implements WorkoutScheduleRepository {
  _FakeScheduleRepository({this.items = const []});

  final List<ScheduledWorkout> items;
  final startedIds = <String>[];
  final repeatedIds = <String>[];
  DateTime? lastStart;
  DateTime? lastEnd;
  String? scheduledTemplateId;
  DateTime? scheduledDate;
  Future<List<ScheduledWorkout>> Function(DateTime, DateTime)? onRange;
  void Function(String, DateTime)? onSchedule;

  @override
  Future<List<ScheduledWorkout>> getRange(DateTime start, DateTime end) async {
    lastStart = start;
    lastEnd = end;
    return onRange == null ? items : await onRange!(start, end);
  }

  @override
  Future<ScheduledWorkout?> getByResult(String executionId) async => null;

  @override
  Future<String> schedule(
    String templateId,
    DateTime date, {
    String? time,
  }) async {
    scheduledTemplateId = templateId;
    scheduledDate = date;
    onSchedule?.call(templateId, date);
    return 'scheduled-2';
  }

  @override
  Future<void> cancel(String scheduledId) async {}

  @override
  Future<void> reschedule(
    String scheduledId,
    DateTime date, {
    String? time,
  }) async {}

  @override
  Future<String> start(String scheduledId) async {
    startedIds.add(scheduledId);
    return 'execution-1';
  }

  @override
  Future<String> repeat(String scheduledId) async {
    repeatedIds.add(scheduledId);
    return 'execution-repeat';
  }
}

class _FakeWorkoutRepository implements WorkoutRepository {
  int publicLoads = 0;
  int personalLoads = 0;
  Future<List<WorkoutTemplateSummary>> Function()? onPublic;
  Future<List<WorkoutTemplateSummary>> Function()? onPersonal;
  final public = const [
    WorkoutTemplateSummary(
      id: 'public-1',
      name: 'Fuerza de tren superior',
      description: null,
      estimatedDurationMinutes: 35,
      origin: WorkoutTemplateOrigin.system,
      version: 1,
    ),
  ];
  final personal = const [
    WorkoutTemplateSummary(
      id: 'personal-1',
      name: 'Mi sesión de dominadas',
      description: null,
      estimatedDurationMinutes: 25,
      origin: WorkoutTemplateOrigin.user,
      version: 2,
    ),
  ];

  @override
  Future<List<WorkoutTemplateSummary>> getPublicTemplates() async {
    publicLoads++;
    return onPublic == null ? public : await onPublic!();
  }

  @override
  Future<List<WorkoutTemplateSummary>> getPersonalTemplates() async {
    personalLoads++;
    return onPersonal == null ? personal : await onPersonal!();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
