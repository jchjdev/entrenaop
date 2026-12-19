import 'dart:convert';

import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/dashboard/presentation/pages/tool_clock_page.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_cue_service.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const screen = MethodChannel('es.entrenaop/clock_screen');
  const nativeClock = MethodChannel('es.entrenaop/tool_clock');
  late Duration now;
  late List<bool> screenChanges;
  late List<String> screenMethods;
  late List<WorkoutCue> cues;
  late List<MethodCall> clockChanges;

  setUp(() {
    now = Duration.zero;
    screenChanges = [];
    screenMethods = [];
    cues = [];
    clockChanges = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(screen, (call) async {
          screenMethods.add(call.method);
          screenChanges.add(call.arguments as bool);
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeClock, (call) async {
          clockChanges.add(call);
          return null;
        });
  });

  tearDown(() {
    expect(screenMethods, everyElement('setEnabled'));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(screen, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeClock, null);
  });

  Future<void> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'workout_cues.sound_enabled': false,
    });
    final service = SharedPreferencesWorkoutCueService(
      await SharedPreferences.getInstance(),
      haptic: (cue) async => cues.add(cue),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: EntrenaTheme.dark,
        home: ToolClockPage(cueService: service, clock: () => now),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pump();
  }

  Future<void> advance(WidgetTester tester, int seconds) async {
    now += Duration(seconds: seconds);
    await tester.pump(const Duration(milliseconds: 100));
  }

  for (final rounds in [4, 10]) {
    testWidgets(
      'encadena $rounds rondas editadas y termina con el último trabajo',
      (tester) async {
        await open(tester);
        await tap(tester, 'Intervalos');
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Rondas'),
          '$rounds',
        );
        await tap(tester, 'Iniciar');

        for (var round = 1; round <= rounds; round++) {
          expect(
            find.text('Trabajo · ronda $round de $rounds'),
            findsOneWidget,
          );
          await advance(tester, 10);
          await advance(tester, 10);
          if (round == rounds) break;
          expect(
            find.text('Descanso · ronda $round de $rounds'),
            findsOneWidget,
          );
          await advance(tester, 10);
        }
        expect(find.text('Terminado'), findsOneWidget);
        expect(screenChanges, [true, false]);
        expect(
          cues.where((cue) => cue == WorkoutCue.workStarted),
          hasLength(rounds),
        );
        expect(cues.last, WorkoutCue.workFinished);
        expect(
          cues.where((cue) => cue == WorkoutCue.halfway),
          hasLength(rounds),
        );
      },
    );
  }

  testWidgets('la cuenta atrás solo precede a la primera ronda de cada tanda', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Intervalos');
    await tap(tester, 'Preparación · 3 s');
    await tester.enterText(find.widgetWithText(TextFormField, 'Rondas'), '2');
    await tester.pump();
    expect(find.text('Total de la tanda · 00:53'), findsOneWidget);
    await tap(tester, 'Iniciar');
    expect(find.text('Prepárate'), findsOneWidget);
    expect(find.text('00:03'), findsOneWidget);
    expect(find.text('Total restante · 00:53'), findsOneWidget);
    await advance(tester, 1);
    await tap(tester, 'Pausar');
    await advance(tester, 10);
    expect(find.text('Preparación en pausa'), findsOneWidget);
    expect(find.text('00:02'), findsOneWidget);
    expect(find.text('Total restante · 00:52'), findsOneWidget);
    await tap(tester, 'Reanudar');
    await advance(tester, 2);
    expect(find.text('Trabajo · ronda 1 de 2'), findsOneWidget);
    expect(find.text('00:20'), findsOneWidget);
    expect(find.text('Total restante · 00:50'), findsOneWidget);

    await advance(tester, 9);
    expect(cues.last, WorkoutCue.workStarted);
    await advance(tester, 1);
    expect(cues.last, WorkoutCue.halfway);
    await advance(tester, 10);
    expect(find.text('Descanso · ronda 1 de 2'), findsOneWidget);
    expect(find.text('Total restante · 00:30'), findsOneWidget);
    await advance(tester, 10);
    expect(find.text('Trabajo · ronda 2 de 2'), findsOneWidget);
    expect(find.text('00:20'), findsOneWidget);
    expect(find.text('Total restante · 00:20'), findsOneWidget);
    await advance(tester, 10);
    await advance(tester, 10);
    expect(find.text('Terminado'), findsOneWidget);
    expect(find.text('Total restante · 00:00'), findsOneWidget);
    expect(cues, [
      WorkoutCue.preparationTick,
      WorkoutCue.preparationTick,
      WorkoutCue.workStarted,
      WorkoutCue.halfway,
      WorkoutCue.workFinished,
      WorkoutCue.workStarted,
      WorkoutCue.halfway,
      WorkoutCue.workFinished,
    ]);

    await tap(tester, 'Repetir');
    expect(find.text('Prepárate'), findsOneWidget);
    expect(find.text('00:03'), findsOneWidget);
    expect(find.text('Total restante · 00:53'), findsOneWidget);
  });

  testWidgets(
    'el temporizador rápido mantiene el restante al pausar y reanudar',
    (tester) async {
      await open(tester);
      await tap(tester, 'Temporizador');
      await tap(tester, '30 s');
      await tap(tester, 'Iniciar');
      await advance(tester, 12);
      await tap(tester, 'Pausar');
      await advance(tester, 60);
      expect(find.text('00:18'), findsOneWidget);

      await tap(tester, 'Reanudar');
      await advance(tester, 3);
      expect(cues, [WorkoutCue.halfway]);
      await advance(tester, 15);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('Terminado'), findsOneWidget);
      expect(screenChanges, [true, false, true, false]);
      expect(cues, [WorkoutCue.halfway, WorkoutCue.workFinished]);
    },
  );

  testWidgets(
    'el cronómetro sigue al ocultarse y libera la pantalla al salir',
    (tester) async {
      await open(tester);
      await tap(tester, 'Iniciar');
      await advance(tester, 3);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await advance(tester, 25);
      expect(screenChanges, [true]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(find.text('00:28.00'), findsOneWidget);
      expect(find.text('En marcha'), findsOneWidget);
      await advance(tester, 2);
      expect(find.text('00:30.00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(screenChanges, [true, false]);
      expect(clockChanges.map((call) => call.method), [
        'start',
        'background',
        'foreground',
        'clear',
      ]);
    },
  );

  testWidgets(
    'los intervalos recuperan la ronda y no repiten avisos del bloqueo',
    (tester) async {
      await open(tester);
      await tap(tester, 'Intervalos');
      await tester.enterText(find.widgetWithText(TextFormField, 'Rondas'), '3');
      await tap(tester, 'Iniciar');
      await advance(tester, 5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await advance(tester, 32);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(find.text('Trabajo · ronda 2 de 3'), findsOneWidget);
      expect(find.text('00:13'), findsOneWidget);
      expect(find.text('Total restante · 00:43'), findsOneWidget);
      expect(cues, [WorkoutCue.workStarted]);
      await advance(tester, 3);
      expect(cues.last, WorkoutCue.halfway);
      final data = jsonDecode(
        clockChanges.first.arguments as String,
      ) as Map<String, dynamic>;
      final events = (data['events'] as List).cast<Map<String, dynamic>>();
      expect(data['total'], 80000);
      expect(data['intervals'], {
        'preparation': 0,
        'work': 20,
        'rest': 10,
        'rounds': 3,
      });
      expect(
        events
            .where((event) => event['phase'] != null)
            .map((event) => event['at']),
        [0, 20000, 30000, 50000, 60000, 80000],
      );
      expect(events.last['phase'], 'Terminado');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    },
  );

  testWidgets(
    'un temporizador que termina bloqueado vuelve terminado sin repetir el aviso',
    (tester) async {
      await open(tester);
      await tap(tester, 'Temporizador');
      await tap(tester, '30 s');
      await tap(tester, 'Iniciar');
      await advance(tester, 8);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await advance(tester, 35);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(find.text('Terminado'), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);
      expect(cues, isEmpty);
      await tester.pump();
      expect(screenChanges, [true, false]);
    },
  );

  testWidgets('volver a bloquear durante la reanudación conserva el reloj', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Temporizador');
    await tap(tester, '30 s');
    await tap(tester, 'Iniciar');
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await advance(tester, 5);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await advance(tester, 20);
    expect(cues, isEmpty);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(find.text('00:05'), findsOneWidget);
    await advance(tester, 5);
    expect(find.text('Terminado'), findsOneWidget);
    expect(cues, [WorkoutCue.workFinished]);
    expect(screenChanges, [true, false]);
  });

  testWidgets('la preparación se puede pausar y precede al tiempo elegido', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Temporizador');
    await tap(tester, '30 s');
    await tap(tester, 'Preparación · 3 s');
    await tap(tester, 'Iniciar');
    expect(find.text('Prepárate'), findsOneWidget);
    expect(find.text('00:03'), findsOneWidget);
    await advance(tester, 1);
    await tap(tester, 'Pausar');
    await advance(tester, 10);
    expect(find.text('Preparación en pausa'), findsOneWidget);
    expect(find.text('00:02'), findsOneWidget);

    await tap(tester, 'Reanudar');
    await advance(tester, 2);
    expect(find.text('00:30'), findsOneWidget);
    expect(cues, [
      WorkoutCue.preparationTick,
      WorkoutCue.preparationTick,
      WorkoutCue.workStarted,
    ]);
    await advance(tester, 14);
    expect(cues.last, WorkoutCue.workStarted);
    await advance(tester, 1);
    expect(cues.last, WorkoutCue.halfway);
    await advance(tester, 15);
    expect(find.text('Terminado'), findsOneWidget);
    expect(cues.last, WorkoutCue.workFinished);
  });

  testWidgets(
    'muestra dos decimales y mantiene controles al girar el iPhone 12',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await open(tester);
      await tap(tester, 'Iniciar');
      Rect buttonRect(String label) => tester.getRect(
        find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (widget) => widget is ButtonStyleButton,
          ),
        ),
      );
      void expectSpacedActions() {
        final pause = buttonRect('Pausar');
        final lap = buttonRect('Vuelta');
        final reset = buttonRect('Reiniciar');
        expect(lap.top - pause.bottom, greaterThanOrEqualTo(12));
        expect(
          reset.top >= lap.bottom
              ? reset.top - lap.bottom
              : reset.left - lap.right,
          greaterThanOrEqualTo(12),
        );
      }

      expectSpacedActions();
      now = const Duration(milliseconds: 1234);
      await tap(tester, 'Vuelta');

      const landscapePadding = FakeViewPadding(left: 47, right: 47, bottom: 21);
      tester.view.physicalSize = const Size(844, 390);
      tester.view.padding = landscapePadding;
      tester.view.viewPadding = landscapePadding;
      now = const Duration(milliseconds: 3421);
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('00:03.42').hitTestable(), findsOneWidget);
      expect(find.text('Vuelta 1').hitTestable(), findsOneWidget);
      expect(find.text('Pausar').hitTestable(), findsOneWidget);
      expectSpacedActions();
      final lap = find.text('Vuelta').hitTestable();
      expect(lap, findsOneWidget);
      now = const Duration(milliseconds: 3456);
      await tester.tap(lap);
      await tester.pump();
      expect(find.text('00:02.22'), findsOneWidget);
      expect(find.text('Vuelta 2'), findsOneWidget);
      await tap(tester, 'Pausar');
      expect(find.text('00:03.45').hitTestable(), findsOneWidget);
      await tap(tester, 'Reiniciar');
      expect(find.text('Vuelta 1'), findsNothing);
      expect(find.text('00:00.00').hitTestable(), findsOneWidget);

      await tap(tester, 'Intervalos');
      expect(find.text('00:20').hitTestable(), findsOneWidget);
      expect(
        find.text('Total de la tanda · 03:50').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Preparación · 3 s').hitTestable(), findsOneWidget);
      expect(find.text('Iniciar').hitTestable(), findsOneWidget);
      await tap(tester, 'Temporizador');
      expect(find.text('01:00').hitTestable(), findsOneWidget);
      expect(find.text('Preparación · 3 s').hitTestable(), findsOneWidget);
      expect(find.text('Iniciar').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets('las vueltas ocupan el hueco y se pueden recorrer en marcha', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    const padding = FakeViewPadding(top: 47, bottom: 34);
    tester.view.padding = padding;
    tester.view.viewPadding = padding;
    addTearDown(tester.view.reset);
    await open(tester);
    await tap(tester, 'Iniciar');
    for (var lap = 1; lap <= 40; lap++) {
      now += const Duration(milliseconds: 1378);
      await tap(tester, 'Vuelta');
      if (lap == 10) {
        expect(find.text('Vuelta 5').hitTestable(), findsOneWidget);
      }
    }

    expect(find.text('Vuelta 40').hitTestable(), findsOneWidget);
    final scrollable = find.byType(Scrollable);
    expect(scrollable, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Vuelta 1'),
      250,
      scrollable: scrollable,
    );
    await tester.pump();
    expect(find.text('Vuelta 1').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('el temporizador manual usa la máscara de minutos y segundos', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Temporizador');
    await tap(tester, 'Otro');
    final field = find.byType(EditableText);
    await tester.enterText(field, '200');
    await tester.pump();
    expect(tester.widget<EditableText>(field).controller.text, '02:00');
    await tap(tester, 'Iniciar');
    await advance(tester, 1);
    expect(find.text('01:59'), findsOneWidget);
  });
}
