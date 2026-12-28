import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/workout_schedule/domain/entities/scheduled_workout.dart';
import 'package:entrenaop/features/workout_schedule/domain/repositories/workout_schedule_repository.dart';
import 'package:entrenaop/features/workout_schedule/domain/usecases/workout_schedule_usecases.dart';
import 'package:entrenaop/features/workout_schedule/presentation/widgets/scheduled_workout_result_repeat_action.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_execution.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_history_query.dart';
import 'package:entrenaop/features/workouts/domain/entities/pending_workout_mutation.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/repositories/workout_repository.dart';
import 'package:entrenaop/features/workouts/domain/usecases/workout_execution_usecases.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_history_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/pages/workout_history_detail_page.dart';
import 'package:entrenaop/features/workouts/presentation/pages/workout_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_editor_ui/running_pace_chart.dart';

import '../../../helpers/performance_visual_review.dart';
import '../../workout_schedule/presentation/scheduled_preparation_fixture.dart';

void main() {
  setUpAll(loadReviewFont);
  testWidgets(
    'el resultado vigente abre la repetición y se actualiza al volver',
    (tester) async {
      final schedule = _ResultSchedule();
      await _pumpResultWithRepeat(tester, schedule);

      final repeat = find.widgetWithText(FilledButton, 'Repetir entrenamiento');
      expect(schedule.lookedUpResults, ['execution-1']);
      expect(schedule.repeatedItems, isEmpty);
      expect(repeat.hitTestable(), findsOneWidget);
      await tester.tap(repeat);
      await tester.pumpAndSettle();
      expect(schedule.repeatedItems, isEmpty);
      await tester.tap(find.text('Empezar entrenamiento'));
      await tester.pumpAndSettle();

      expect(schedule.repeatedItems, ['scheduled-1']);
      expect(find.text('Ejecutor repeat-1'), findsOneWidget);
      await tester.tap(find.text('Volver al resultado'));
      await tester.pumpAndSettle();

      final resume = find.widgetWithText(FilledButton, 'Continuar repetición');
      expect(resume.hitTestable(), findsOneWidget);
      await tester.tap(resume);
      await tester.pumpAndSettle();
      expect(schedule.repeatedItems, ['scheduled-1', 'scheduled-1']);
      expect(find.text('Ejecutor repeat-1'), findsOneWidget);

      schedule.currentResult = 'repeat-1';
      await tester.tap(find.text('Volver al resultado'));
      await tester.pumpAndSettle();
      expect(find.text('Flexiones'), findsOneWidget);
      expect(repeat, findsNothing);
      expect(resume, findsNothing);
    },
  );

  for (final (width, height, scale) in [
    (390.0, 640.0, 1.0),
    (320.0, 700.0, 2.0),
    (1200.0, 600.0, 1.0),
  ]) {
    testWidgets(
      'repetir queda visible sin tapar el resultado a $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(bottom: 34);
        addTearDown(tester.view.reset);
        final schedule = _ResultSchedule();
        await _pumpResultWithRepeat(tester, schedule, textScale: scale);
        final repeat = find.widgetWithText(
          FilledButton,
          'Repetir entrenamiento',
        );
        final before = tester.getRect(repeat);
        expect(repeat.hitTestable(), findsOneWidget);
        expect(before.bottom, lessThanOrEqualTo(height - 34));
        final content = find.byType(ListView).first;
        expect(tester.getRect(content).bottom, lessThan(before.top));
        await capturePerformanceWidget(
          tester,
          'resultado-repetir-${width.toInt()}-$scale',
        );
        await tester.drag(content, const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(tester.getRect(repeat), before);
        expect(repeat.hitTestable(), findsOneWidget);
        await tester.ensureVisible(find.text('Flexiones'));
        await tester.pumpAndSettle();
        expect(find.text('Flexiones').hitTestable(), findsOneWidget);
        expect(
          tester.getRect(find.text('Flexiones')).bottom,
          lessThanOrEqualTo(tester.getRect(content).bottom),
        );
        await tester.tap(repeat);
        await tester.pumpAndSettle();
        expect(schedule.repeatedItems, isEmpty);
        await tester.tap(find.text('Empezar entrenamiento'));
        await tester.pumpAndSettle();
        expect(schedule.repeatedItems, ['scheduled-1']);
        expect(find.text('Ejecutor repeat-1'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('un resultado sin pauta vigente se sigue viendo sin repetir', (
    tester,
  ) async {
    final schedule = _ResultSchedule()..currentResult = null;
    await _pumpResultWithRepeat(tester, schedule);

    expect(schedule.lookedUpResults, ['execution-1']);
    expect(find.text('Flexiones'), findsOneWidget);
    expect(find.text('Repetir entrenamiento'), findsNothing);
    expect(find.text('Continuar repetición'), findsNothing);
  });

  testWidgets('el cierre declarado distingue sin registrar de no realizada', (
    tester,
  ) async {
    await _pumpGroups(tester, [
      _historySet(0, reps: 6),
      _historySet(1, status: WorkoutSetStatus.pending),
    ], completedWithoutFullRecording: true);
    expect(find.text('Entrenamiento terminado'), findsOneWidget);
    await _toggleAll(tester, 'Desplegar todo');
    expect(find.text('Sin registrar'), findsOneWidget);
    expect(find.text('No realizada'), findsNothing);
    expect(find.textContaining('1 sin registrar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'el historial usa el gráfico compartido y abre el resultado medido de la serie',
    (tester) async {
      await _pumpGroups(tester, [
        for (var i = 0; i < 2; i++)
          WorkoutExecutionSet(
            id: 'running-$i',
            blockOrder: 0,
            blockName: 'Series',
            blockFormat: WorkoutBlockFormat.running,
            itemOrder: 0,
            exerciseId: 'run',
            exerciseName: 'Carrera',
            setOrder: i,
            restAfterSeconds: 0,
            status: WorkoutSetStatus.completed,
            runningStep: const RunningStepMetadata(
              kind: RunningStepKind.run,
              completion: RunningStepCompletion.distance,
            ),
            targetDistanceMeters: 400,
            targetPaceMinSecondsPerKm: 215,
            targetPaceMaxSecondsPerKm: 220,
            recoveryDurationSeconds: 50,
            recoveryType: RunningRecoveryType.passive,
            actualDistanceMeters: 400,
            actualDurationSeconds: 90,
            observedDurationSeconds: 87.32,
            resultSource: WorkoutResultSource.device,
          ),
      ]);
      expect(find.byType(RunningPaceChart), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('pace-point-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pace-point-0')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tiempo realizado: 1:27.32'), findsOneWidget);
      expect(find.textContaining('Ritmo realizado: 3:38/km'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'filtro opcional conserva numeración y recupera todas las series',
    (tester) async {
      await _pumpGroups(tester, [
        _historySet(0),
        _historySet(1, reps: 4),
        _historySet(2, status: WorkoutSetStatus.skipped),
      ]);
      final toggle = find.text('Solo diferencias con la pauta');
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await _toggleAll(tester, 'Desplegar todo');
      expect(find.textContaining('Objetivo ·'), findsNWidgets(2));
      expect(find.text('Serie omitida'), findsOneWidget);
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.textContaining('Objetivo ·'), findsNWidgets(3));
    },
  );

  testWidgets(
    'diez series del mismo ejercicio quedan plegadas con sus tiempos originales',
    (tester) async {
      await _pumpGroups(tester, List.generate(10, (i) => _historySet(i)));
      expect(find.text('Press banca'), findsOneWidget);
      expect(find.text('10/10 completadas'), findsOneWidget);
      expect(find.text('Realizado · 10 × 5 rep · 20 kg'), findsOneWidget);
      expect(find.textContaining('Objetivo ·'), findsNothing);
      await tester.ensureVisible(find.text('Press banca'));
      await tester.tap(find.text('Press banca'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Realizado · 5 rep · 0:04.67 · 20 kg'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Objetivo · 5 rep · 20 kg'),
        findsNWidgets(10),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'repetir un ejercicio en otra posición o bloque no mezcla sus series',
    (tester) async {
      await _pumpGroups(tester, [
        _historySet(0),
        _historySet(1),
        _historySet(0, item: 1),
        _historySet(0, block: 1),
      ]);
      expect(find.text('Press banca'), findsNWidgets(3));
      expect(find.text('2/2 completadas'), findsOneWidget);
      expect(find.text('1/1 completadas'), findsNWidgets(2));
      await _toggleAll(tester, 'Desplegar todo');
      expect(find.textContaining('Objetivo ·'), findsNWidgets(4));
      await _toggleAll(tester, 'Plegar todo');
      expect(find.textContaining('Objetivo ·'), findsNothing);
      expect(find.text('Press banca'), findsNWidgets(3));
    },
  );

  testWidgets(
    'la tarjeta resume omisiones y pendientes sin inventar kilos o uniformidad',
    (tester) async {
      await _pumpGroups(tester, [
        _historySet(0, reps: 4),
        _historySet(1, reps: 3, load: null),
        _historySet(2, status: WorkoutSetStatus.skipped),
        _historySet(3, status: WorkoutSetStatus.pending),
      ]);
      expect(
        find.text('2/4 completadas · 1 omitida · 1 pendiente'),
        findsOneWidget,
      );
      expect(find.text('Resultados variables · ver series'), findsOneWidget);
      await _toggleAll(tester, 'Desplegar todo');
      expect(
        find.textContaining('Realizado · 4 rep · 0:04.67 · 20 kg'),
        findsOneWidget,
      );
      expect(find.text('Realizado · 3 rep · 0:05.67'), findsOneWidget);
      expect(find.text('Serie omitida'), findsOneWidget);
      expect(find.text('No realizada'), findsOneWidget);
    },
  );

  testWidgets(
    'carrera conserva sus tramos y no ofrece plegado de series de fuerza',
    (tester) async {
      await _pumpGroups(tester, [
        _historySet(0, format: WorkoutBlockFormat.running),
        _historySet(1, format: WorkoutBlockFormat.running),
      ]);
      expect(find.textContaining('Objetivo ·'), findsNWidgets(2));
      expect(find.text('Desplegar todo'), findsNothing);
    },
  );

  for (final format in [
    WorkoutBlockFormat.superset,
    WorkoutBlockFormat.tabata,
  ]) {
    testWidgets(
      'historial $format a 320 px y texto doble mantiene acceso a todas las series',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await _pumpGroups(tester, [
          for (var item = 0; item < 2; item++)
            for (var i = 0; i < 3; i++)
              _historySet(i, item: item, format: format),
        ], scale: 2);
        await _toggleAll(tester, 'Desplegar todo');
        await tester.scrollUntilVisible(
          find.textContaining('Objetivo ·').last,
          200,
        );
        expect(tester.takeException(), isNull);
        await _toggleAll(tester, 'Plegar todo');
        expect(find.textContaining('Objetivo ·'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'objetivo, resultado y total conservan minutos y segundos legibles',
    (tester) async {
      final cubit = WorkoutHistoryDetailCubit(
        executionId: 'execution-1',
        getExecution: GetWorkoutExecutionUseCase(_ClockRepository()),
        correctSet: CorrectWorkoutSetUseCase(_ClockRepository()),
      );
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const WorkoutHistoryDetailPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('13:23'), findsWidgets);
      await _toggleAll(tester, 'Desplegar todo');
      await tester.scrollUntilVisible(
        find.textContaining('Realizado ·').last,
        200,
      );
      expect(find.text('Realizado · 01:29'), findsNWidgets(2));
      expect(find.textContaining('Objetivo · 01:30'), findsOneWidget);
      expect(find.textContaining('803 s'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('el historial de sesiones cabe en una pantalla móvil', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _Repository();
    final cubit = WorkoutHistoryCubit(
      getHistory: GetWorkoutHistoryUseCase(repository),
    );
    await cubit.load();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider.value(
          value: cubit,
          child: const WorkoutHistoryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Evolución'), findsOneWidget);
    expect(find.text('Evaluaciones y controles'), findsOneWidget);
    expect(find.text('Historial de entrenamientos'), findsOneWidget);
    expect(find.text('Sesión inicial'), findsOneWidget);
    expect(find.text('1 completadas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el detalle distingue objetivo y resultado real', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _Repository();
    final cubit = WorkoutHistoryDetailCubit(
      executionId: 'execution-1',
      getExecution: GetWorkoutExecutionUseCase(repository),
      correctSet: CorrectWorkoutSetUseCase(repository),
    );
    await cubit.load();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider.value(
          value: cubit,
          child: const WorkoutHistoryDetailPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _toggleAll(tester, 'Desplegar todo');
    expect(find.text('Objetivo · 10 rep'), findsOneWidget);
    expect(find.text('Realizado · 8 rep · RIR 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'el historial de Farmer carry muestra y corrige metros a 320 px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _CorrectionRepository(false, distance: true);
      final cubit = WorkoutHistoryDetailCubit(
        executionId: 'execution-1',
        getExecution: GetWorkoutExecutionUseCase(repository),
        correctSet: CorrectWorkoutSetUseCase(repository),
      );
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: RepaintBoundary(
              key: const ValueKey('review-boundary'),
              child: child!,
            ),
          ),
          home: BlocProvider.value(
            value: cubit,
            child: const WorkoutHistoryDetailPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _toggleAll(tester, 'Desplegar todo');
      expect(find.text('Objetivo · 30 m · 24 kg'), findsOneWidget);
      expect(find.text('Realizado · 27 m · 22.5 kg'), findsNWidgets(2));
      final edit = find.byTooltip('Corregir resultado');
      await tester.ensureVisible(edit);
      await tester.pumpAndSettle();
      await capturePerformanceWidget(tester, 'farmer-carry-historial-320');
      await tester.tap(edit);
      await tester.pumpAndSettle();
      final metres = find.widgetWithText(TextFormField, 'Metros realizados');
      final load = find.widgetWithText(TextFormField, 'Carga (kg)');
      expect(tester.widget<TextFormField>(metres).controller!.text, '27');
      expect(tester.widget<TextFormField>(load).controller!.text, '22.5');
      await tester.ensureVisible(metres);
      await tester.enterText(metres, '28,5');
      await tester.ensureVisible(load);
      await tester.pumpAndSettle();
      await capturePerformanceWidget(tester, 'farmer-carry-correccion-320');
      final reason = find.widgetWithText(TextFormField, 'Motivo');
      await tester.ensureVisible(reason);
      await tester.enterText(reason, 'Corregir distancia');
      final save = find.text('Guardar corrección');
      expect(save.hitTestable(), findsOneWidget);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(repository.lastCorrection?.actualDistanceMeters, 28.5);
      expect(repository.lastCorrection?.actualLoadKg, 22.5);
      expect(tester.takeException(), isNull);
    },
  );

  for (final duration in [false, true]) {
    testWidgets(
      'corregir otro dato conserva RIR 2.5 antiguo: duración=$duration',
      (tester) async {
        final repository = _CorrectionRepository(duration);
        final cubit = WorkoutHistoryDetailCubit(
          executionId: 'execution-1',
          getExecution: GetWorkoutExecutionUseCase(repository),
          correctSet: CorrectWorkoutSetUseCase(repository),
        );
        await cubit.load();
        addTearDown(cubit.close);
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: const WorkoutHistoryDetailPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _toggleAll(tester, 'Desplegar todo');
        await tester.ensureVisible(find.byTooltip('Corregir resultado'));
        await tester.tap(find.byTooltip('Corregir resultado'));
        await tester.pumpAndSettle();
        expect(find.text('RIR real'), duration ? findsNothing : findsOneWidget);
        if (!duration) {
          final load = find.widgetWithText(TextFormField, 'Carga (kg)');
          await tester.ensureVisible(load);
          await tester.enterText(load, '42,5');
        }
        final reason = find.widgetWithText(TextFormField, 'Motivo');
        await tester.ensureVisible(reason);
        await tester.enterText(reason, 'Corregir anotación');
        await tester.tap(find.text('Guardar corrección'));
        await tester.pumpAndSettle();
        expect(repository.lastCorrection?.actualRir, 2.5);
        expect(repository.lastCorrection?.actualLoadKg, duration ? null : 42.5);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final partialReps in [0, 3]) {
    testWidgets(
      'el detalle conserva el agregado AMRAP con $partialReps repeticiones parciales',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final repository = _AmrapRepository(partialReps: partialReps);
        final cubit = WorkoutHistoryDetailCubit(
          executionId: 'execution-amrap',
          getExecution: GetWorkoutExecutionUseCase(repository),
          correctSet: CorrectWorkoutSetUseCase(repository),
        );
        await cubit.load();
        addTearDown(cubit.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(useMaterial3: true),
            home: BlocProvider.value(
              value: cubit,
              child: const WorkoutHistoryDetailPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('5 vueltas completas'), findsOneWidget);
        expect(
          find.text(
            'En la siguiente vuelta: completaste Dominadas; $partialReps repeticiones de Flexiones.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Realizado ·'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _toggleAll(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _pumpGroups(
  WidgetTester tester,
  List<WorkoutExecutionSet> sets, {
  double scale = 1,
  bool completedWithoutFullRecording = false,
}) async {
  final repository = _GroupedHistoryRepository(
    sets,
    completedWithoutFullRecording: completedWithoutFullRecording,
  );
  final cubit = WorkoutHistoryDetailCubit(
    executionId: 'history-groups',
    getExecution: GetWorkoutExecutionUseCase(repository),
    correctSet: CorrectWorkoutSetUseCase(repository),
  );
  addTearDown(cubit.close);
  await cubit.load();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData.dark(useMaterial3: true),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: BlocProvider.value(
        value: cubit,
        child: const WorkoutHistoryDetailPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

WorkoutExecutionSet _historySet(
  int order, {
  int block = 0,
  int item = 0,
  int reps = 5,
  double? load = 20,
  WorkoutSetStatus status = WorkoutSetStatus.completed,
  WorkoutBlockFormat format = WorkoutBlockFormat.straightSets,
}) => WorkoutExecutionSet(
  id: 'set-$block-$item-$order',
  blockOrder: block,
  blockName: 'Bloque ${block + 1}',
  blockFormat: format,
  itemOrder: item,
  exerciseId: 'bench',
  exerciseName: 'Press banca',
  setOrder: order,
  targetReps: 5,
  targetLoadKg: 20,
  restAfterSeconds: 60,
  status: status,
  actualReps: status == WorkoutSetStatus.completed ? reps : null,
  actualLoadKg: status == WorkoutSetStatus.completed ? load : null,
  actualDurationSeconds: status == WorkoutSetStatus.completed
      ? 5 + order
      : null,
  observedDurationSeconds: status == WorkoutSetStatus.completed
      ? 4.665 + order
      : null,
  resultSource: WorkoutResultSource.device,
);

class _GroupedHistoryRepository extends _Repository {
  _GroupedHistoryRepository(
    this.sets, {
    this.completedWithoutFullRecording = false,
  });
  final List<WorkoutExecutionSet> sets;
  final bool completedWithoutFullRecording;
  @override
  Future<WorkoutExecution?> getExecution(String executionId) async =>
      execution.copyWith(
        sets: sets,
        completedWithoutFullRecording: completedWithoutFullRecording,
      );
}

class _AmrapRepository extends _Repository {
  _AmrapRepository({int partialReps = 3})
    : amrapExecution = WorkoutExecution(
        id: 'execution-amrap',
        templateId: 'template-amrap',
        templateName: 'AMRAP de fuerza',
        templateVersion: 1,
        status: WorkoutExecutionStatus.completed,
        startedAt: DateTime(2026, 9, 21, 17),
        completedAt: DateTime(2026, 9, 21, 17, 10),
        sets: const [
          WorkoutExecutionSet(
            id: 'amrap-1',
            blockOrder: 0,
            blockName: 'Trabajo principal',
            blockFormat: WorkoutBlockFormat.amrap,
            blockTimeCapSeconds: 600,
            itemOrder: 0,
            exerciseId: 'pull-ups',
            exerciseName: 'Dominadas',
            setOrder: 0,
            targetReps: 8,
            restAfterSeconds: 0,
            status: WorkoutSetStatus.completed,
          ),
          WorkoutExecutionSet(
            id: 'amrap-2',
            blockOrder: 0,
            blockName: 'Trabajo principal',
            blockFormat: WorkoutBlockFormat.amrap,
            blockTimeCapSeconds: 600,
            itemOrder: 1,
            exerciseId: 'push-ups',
            exerciseName: 'Flexiones',
            setOrder: 0,
            targetReps: 12,
            restAfterSeconds: 0,
            status: WorkoutSetStatus.completed,
          ),
        ],
        amrapResults: [
          WorkoutAmrapResult(
            blockOrder: 0,
            completedRounds: 5,
            partialItemOrder: 1,
            partialReps: partialReps,
            completedAt: DateTime(2026, 9, 21, 17, 10),
          ),
        ],
      );

  final WorkoutExecution amrapExecution;

  @override
  Future<WorkoutExecution?> getExecution(String executionId) async =>
      amrapExecution;
}

Future<void> _pumpResultWithRepeat(
  WidgetTester tester,
  _ResultSchedule schedule, {
  double textScale = 1,
}) async {
  final history = _Repository();
  final cubit = WorkoutHistoryDetailCubit(
    executionId: history.execution.id,
    getExecution: GetWorkoutExecutionUseCase(history),
    correctSet: CorrectWorkoutSetUseCase(history),
  );
  final router = GoRouter(
    initialLocation: '/assessment/history/workouts/${history.execution.id}',
    routes: [
      GoRoute(
        path: '/assessment/history/workouts/:id',
        builder: (_, state) => BlocProvider.value(
          value: cubit,
          child: WorkoutHistoryDetailPage(
            resultAction: ScheduledWorkoutResultRepeatAction(
              executionId: state.pathParameters['id']!,
              getScheduledWorkout: GetRepeatableScheduledWorkoutUseCase(
                schedule,
              ),
              repeatWorkout: RepeatScheduledWorkoutUseCase(schedule),
              getPreview: (_) async =>
                  assignedPreview((await schedule.getByResult('execution-1'))!),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/plan/week/active/:id',
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: context.pop,
            child: const Text('Volver al resultado'),
          ),
          appBar: AppBar(title: Text('Ejecutor ${state.pathParameters['id']}')),
        ),
      ),
    ],
  );
  addTearDown(cubit.close);
  addTearDown(router.dispose);
  await cubit.load();
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('review-boundary'),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: EntrenaTheme.dark,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _ResultSchedule implements WorkoutScheduleRepository {
  String? currentResult = 'execution-1';
  String? openRepeat;
  final lookedUpResults = <String>[];
  final repeatedItems = <String>[];

  @override
  Future<ScheduledWorkout?> getByResult(String executionId) async {
    lookedUpResults.add(executionId);
    if (executionId != currentResult) return null;
    return ScheduledWorkout(
      id: 'scheduled-1',
      templateId: 'template-1',
      templateName: 'Sesión inicial',
      templateVersion: 1,
      scheduledDate: DateTime(2026, 9, 20),
      source: ScheduledWorkoutSource.user,
      status: ScheduledWorkoutStatus.completed,
      executionId: currentResult,
      repeatExecutionId: openRepeat,
      repeatAvailable: true,
    );
  }

  @override
  Future<String> repeat(String scheduledId) async {
    repeatedItems.add(scheduledId);
    return openRepeat ??= 'repeat-1';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Repository implements WorkoutRepository {
  @override
  Future<WorkoutMutationDisposition> finishWithoutFullRecording(
    String executionId,
  ) async => throw UnimplementedError();
  @override
  Future<void> discardExecution(String executionId) async =>
      throw UnimplementedError();
  final execution = WorkoutExecution(
    id: 'execution-1',
    templateId: 'template-1',
    templateName: 'Sesión inicial',
    templateVersion: 1,
    status: WorkoutExecutionStatus.completed,
    startedAt: DateTime(2026, 9, 20, 17),
    completedAt: DateTime(2026, 9, 20, 17, 30),
    finalRpe: 7,
    sets: const [
      WorkoutExecutionSet(
        id: 'set-1',
        blockOrder: 0,
        blockName: 'Fuerza',
        itemOrder: 0,
        exerciseId: 'push-ups',
        exerciseName: 'Flexiones',
        setOrder: 0,
        targetReps: 10,
        restAfterSeconds: 60,
        status: WorkoutSetStatus.completed,
        actualReps: 8,
        actualRir: 2,
      ),
    ],
  );

  @override
  Future<WorkoutExecution?> getExecution(String executionId) async => execution;

  @override
  Future<List<WorkoutExecution>> getExecutionHistory({
    WorkoutHistoryQuery query = const WorkoutHistoryQuery(),
  }) async => [execution];

  @override
  Future<WorkoutMutationDisposition> abandonExecution(
    String executionId,
    WorkoutAbandonmentReason reason,
  ) async => WorkoutMutationDisposition.synced;

  @override
  Future<WorkoutMutationDisposition> completeSet(
    WorkoutSetResultInput result,
  ) async => WorkoutMutationDisposition.synced;

  @override
  Future<WorkoutMutationDisposition> completeAmrap(
    WorkoutAmrapResultInput result,
  ) async => WorkoutMutationDisposition.synced;

  @override
  Future<void> correctSet(WorkoutSetCorrectionInput correction) async {}

  @override
  Future<WorkoutMutationDisposition> finishExecution(
    String executionId, {
    required int finalRpe,
    String? notes,
    int? averageHeartRateBpm,
    int? maxHeartRateBpm,
    WorkoutResultSource resultSource = WorkoutResultSource.manual,
  }) async => WorkoutMutationDisposition.synced;

  @override
  Future<int> getPendingMutationCount() async => 0;

  @override
  Future<WorkoutTemplate?> getTemplateById(String id) async => null;

  @override
  Future<List<WorkoutTemplateSummary>> getPublicTemplates() async => const [];

  @override
  Future<List<WorkoutTemplateSummary>> getPersonalTemplates() async => const [];

  @override
  Future<String> createPersonalTemplate(CreatePersonalWorkoutInput input) =>
      throw UnimplementedError();

  @override
  Future<String> duplicatePersonalTemplate(String templateId) =>
      throw UnimplementedError();

  @override
  Future<String> revisePersonalTemplate(
    String templateId,
    CreatePersonalWorkoutInput input,
  ) => throw UnimplementedError();

  @override
  Future<void> archivePersonalTemplate(String templateId) =>
      throw UnimplementedError();

  @override
  Future<WorkoutMutationDisposition> skipSet(String resultId) async =>
      WorkoutMutationDisposition.synced;

  @override
  Future<void> syncPendingMutations() async {}

  @override
  Future<String> startExecution(String templateId) async => 'execution-1';
}

class _ClockRepository extends _Repository {
  @override
  Future<WorkoutExecution?> getExecution(String executionId) async =>
      WorkoutExecution(
        id: 'execution-1',
        templateId: 'template-clock',
        templateName: 'Reloj',
        templateVersion: 1,
        status: WorkoutExecutionStatus.completed,
        startedAt: DateTime.utc(2026, 10, 20),
        observedTimerSeconds: 803,
        observedElapsedSeconds: 810,
        observedDistanceMeters: 2000,
        sets: [
          const WorkoutExecutionSet(
            id: 'set-clock',
            blockOrder: 0,
            blockName: 'Principal',
            itemOrder: 0,
            exerciseId: 'exercise-clock',
            exerciseName: 'Ejercicio',
            setOrder: 0,
            targetDurationSeconds: 90,
            actualDurationSeconds: 89,
            restAfterSeconds: 0,
            status: WorkoutSetStatus.completed,
          ),
        ],
      );
}

class _CorrectionRepository extends _Repository {
  _CorrectionRepository(this.duration, {this.distance = false});
  final bool duration;
  final bool distance;
  WorkoutSetCorrectionInput? lastCorrection;
  @override
  Future<WorkoutExecution?> getExecution(String executionId) async =>
      execution.copyWith(
        sets: [
          WorkoutExecutionSet(
            id: 'set-1',
            blockOrder: 0,
            blockName: 'Principal',
            itemOrder: 0,
            exerciseId: 'exercise-1',
            exerciseName: distance ? 'Farmer carry' : 'Ejercicio',
            setOrder: 0,
            targetReps: duration || distance ? null : 10,
            targetDurationSeconds: duration ? 30 : null,
            targetDistanceMeters: distance ? 30 : null,
            targetLoadKg: distance ? 24 : null,
            targetRir: distance ? null : 3,
            actualReps: duration || distance ? null : 8,
            actualDurationSeconds: duration ? 30 : null,
            actualDistanceMeters: distance ? 27 : null,
            actualLoadKg: distance ? 22.5 : null,
            actualRir: distance ? null : 2.5,
            restAfterSeconds: 0,
            status: WorkoutSetStatus.completed,
            completedAt: DateTime.now(),
          ),
        ],
      );
  @override
  Future<void> correctSet(WorkoutSetCorrectionInput correction) async =>
      lastCorrection = correction;
}
