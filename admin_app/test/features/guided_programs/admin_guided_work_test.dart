import 'dart:async';
import 'dart:convert';

import 'package:entrenaop_admin/core/admin_router.dart';
import 'package:entrenaop_admin/features/exercises/data/admin_exercise_repository.dart';
import 'package:entrenaop_admin/features/guided_programs/domain/admin_guided_repository.dart';
import 'package:entrenaop_admin/features/guided_programs/domain/admin_guided_work.dart';
import 'package:entrenaop_admin/features/guided_programs/presentation/admin_guided_pages.dart';
import 'package:entrenaop_admin/features/programs/data/admin_program_repository.dart';
import 'package:entrenaop_admin/features/workouts/data/admin_workout_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_core/guided_program.dart';
import 'package:workout_core/workout_template.dart';
import 'package:workout_editor_ui/guided_program_work.dart' show GuidedWorkController;

class _Work extends Fake implements AdminGuidedWorkRepository {
  final rows = <String, GuidedWork>{};
  final requests = <Map<String, dynamic>>[];
  bool loseResponse = false, fail = false, loseFinal = false;
  Completer<void>? gate;
  int finalized = 0;
  GuidedProgram? finalProgram;
  final results = <String, String>{};
  @override
  Future<List<GuidedWork>> list() async =>
      rows.values.where((w) => !results.containsKey(w.id)).toList();
  @override
  Future<GuidedWork?> load(String id) async => rows[id];
  @override
  Future<GuidedWork> save(GuidedWork work, Map<String, dynamic> state) async {
    requests.add(state);
    await gate?.future;
    if (fail) throw StateError('Sin conexión');
    final previous = rows[work.id];
    if (previous != null &&
        jsonEncode(previous.state) == jsonEncode(state) &&
        previous.revision == work.revision + 1) {
      return previous;
    }
    if (previous != null && previous.revision != work.revision) {
      throw const GuidedWorkConflict();
    }
    final result = GuidedWork(
      id: work.id,
      state: state,
      revision: work.revision + 1,
      baseProgramId: work.baseProgramId,
      updatedAt: DateTime(2026, 10, 19),
    );
    rows[work.id] = result;
    if (loseResponse) {
      loseResponse = false;
      throw StateError('Respuesta perdida');
    }
    return result;
  }

  @override
  Future<String> finalize(GuidedWork work, GuidedProgram program) async {
    finalProgram = program;
    final result = results.putIfAbsent(work.id, () => 'program-${++finalized}');
    if (loseFinal) {
      loseFinal = false;
      throw StateError('Respuesta perdida');
    }
    return result;
  }
}

class _Programs extends Fake implements AdminProgramRepository {
  @override
  Future<bool> hasAccess() async => true;
}

class _Exercises extends Fake implements AdminExerciseRepository {}

class _Guided extends Fake implements AdminGuidedRepository {
  @override
  Future<List<GuidedProgram>> programs() async => [];
  @override
  Future<List<GuidedWarmup>> warmups() async => [];
  @override
  Future<List<GuidedProgramCategory>> categories() async => [];
}

class _Workouts extends Fake implements AdminWorkoutRepository {
  _Workouts({this.withReplacement = false});
  final bool withReplacement;
  @override
  Future<WorkoutTemplate?> getTemplateById(String id) async => WorkoutTemplate(
    id: id,
    name: 'Sesión publicada',
    description: null,
    estimatedDurationMinutes: null,
    version: 1,
    blocks: const [],
  );
  @override
  Future<List<AdminWorkoutSummary>> listGeneral() async => [
    if (withReplacement)
      const AdminWorkoutSummary(
        id: 'next',
        name: 'Sesión corregida',
        version: 2,
        status: 'draft',
        isRunning: false,
        catalogScope: 'general',
      ),
    const AdminWorkoutSummary(
      id: 's',
      name: 'Sesión publicada',
      version: 1,
      status: 'published',
      isRunning: false,
      supportsAdjustableRest: true,
      catalogScope: 'general',
    ),
  ];
}

Map<String, dynamic> _state() => {
  'schema': 1,
  'name': 'Glúteos en construcción',
  'description': '',
  'audience': '',
  'equipment': '',
  'mode': 'phased',
  'categories': <String>[],
  'primary': null,
  'phases': [
    {
      'name': 'Base',
      'weeks': 'sin terminar',
      'instructions': '',
      'pending': ['pendiente'],
      'sessions': [
        {
          'id': 's',
          'name': 'Sesión publicada',
          'warmup': null,
          'adjustable': true,
          'minimum': '-',
          'maximum': '180',
        },
      ],
    },
  ],
};

void main() {
  testWidgets(
    'recuperar una revisión pendiente reemplaza su posición sin duplicarla',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 1500));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final state = _state();
      final phase = (state['phases'] as List).single as Map;
      phase['pending'] = ['next'];
      phase['replacements'] = {'next': 's'};
      final repo = _Work();
      await tester.pumpWidget(
        MaterialApp(
          home: AdminGuidedEditorPage(
            repository: _Guided(),
            workouts: _Workouts(withReplacement: true),
            workRepository: repo,
            work: GuidedWork(id: 'recover', state: state),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final resume = find.text('Retomar sesión');
      await tester.scrollUntilVisible(
        resume,
        250,
        scrollable: editorScrollable(),
      );
      await tester.ensureVisible(resume);
      await tester.pumpAndSettle();
      await tester.tap(resume);
      await tester.pumpAndSettle();
      final saved =
          (repo.rows['recover']!.state['phases'] as List).single as Map;
      expect((saved['sessions'] as List).single['id'], 'next');
      expect(saved['pending'], isEmpty);
      expect(saved['replacements'], isEmpty);
      expect(find.text('1 sesión en esta fase'), findsOneWidget);
    },
  );
  testWidgets(
    'el estado de trabajo y los reintentos caben a 320 px con texto ampliado',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _Work()..fail = true;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: AdminGuidedEditorPage(
            repository: _Guided(),
            workouts: _Workouts(),
            workRepository: repo,
            work: const GuidedWork(id: 'narrow', state: {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('program-field-Nombre del programa')),
        200,
        scrollable: editorScrollable(),
      );
      await tester.enterText(
        find.byKey(const ValueKey('program-field-Nombre del programa')),
        'Trabajo sin conexión',
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      tester.state<ScrollableState>(editorScrollable()).position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No se ha guardado el último cambio'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('program-field-Nombre del programa')),
        200,
        scrollable: editorScrollable(),
      );
      expect(find.text('Trabajo sin conexión'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  test('serializa cambios durante una petición y reintenta primero su respuesta incierta', () async {
    final repo = _Work()
      ..loseResponse = true
      ..gate = Completer<void>();
    final c = GuidedWorkController(repo, const GuidedWork(id: 'a', state: {}), {
      'schema': 1,
      'name': 'A',
    });
    addTearDown(c.dispose);
    final first = c.flush();
    final expectation = expectLater(first, throwsStateError);
    c.update({'schema': 1, 'name': 'B'});
    repo.gate!.complete();
    await expectation;
    expect(c.dirty, isTrue);
    expect(c.work.revision, 0);
    await c.flush();
    expect(repo.requests.map((r) => r['name']).toList(), ['A', 'A', 'B']);
    expect(repo.rows['a']!.revision, 2);
    expect(c.dirty, isFalse);
  });
  test(
    'una pestaña obsoleta conserva sus campos y deja de intentar sobrescribir',
    () async {
      final repo = _Work();
      final c = GuidedWorkController(
        repo,
        const GuidedWork(id: 'a', state: {}),
        {'schema': 1},
      );
      addTearDown(c.dispose);
      await c.flush();
      await repo.save(c.work, {'schema': 1, 'name': 'Otra pestaña'});
      c.update({'schema': 1, 'name': 'Mi texto'});
      await expectLater(c.flush(), throwsA(isA<GuidedWorkConflict>()));
      final count = repo.requests.length;
      await expectLater(c.flush(), throwsA(isA<GuidedWorkConflict>()));
      expect(repo.requests.length, count);
      expect(c.dirty, isTrue);
      expect(repo.rows['a']!.state['name'], 'Otra pestaña');
    },
  );
  testWidgets(
    'recarga desde URL estable con semanas y descansos inválidos y sesiones pendientes',
    (tester) async {
      final repo = _Work()
        ..rows['w'] = GuidedWork(id: 'w', state: _state(), revision: 3);
      await tester.binding.setSurfaceSize(const Size(1300, 1700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = createAdminRouter(
        programs: _Programs(),
        workouts: _Workouts(),
        exercises: _Exercises(),
        guided: _Guided(),
        guidedWork: repo,
        onSignOut: () {},
        initialLocation: '/guided-programs/work/w',
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.byType(AdminGuidedEditorPage), findsOneWidget);
      expect(find.text('Glúteos en construcción'), findsOneWidget);
      expect(find.text('sin terminar'), findsOneWidget);
      final settings = find.text('Calentamiento y ajustes');
      await tester.ensureVisible(settings);
      await tester.pumpAndSettle();
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(find.text('-'), findsOneWidget);
      expect(find.textContaining('pendiente'), findsWidgets);
      tester.state<ScrollableState>(editorScrollable()).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('program-field-Nombre del programa')),
        'Glúteos recuperado',
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(repo.rows['w']!.state['name'], 'Glúteos recuperado');
      final phase = (repo.rows['w']!.state['phases'] as List).single as Map;
      expect(phase['weeks'], 'sin terminar');
      expect(phase['pending'], ['pendiente']);
      expect((phase['sessions'] as List).single['minimum'], '-');
      router.go('/guided-programs');
      await tester.pumpAndSettle();
      expect(find.text('Continuar trabajando'), findsOneWidget);
      expect(find.text('Glúteos recuperado'), findsOneWidget);
      expect(find.text('¿Salir sin guardar?'), findsNothing);
    },
  );
  for (final narrow in [false, true]) {
    testWidgets(
      'crear usa URL estable y reintenta sin duplicar · ${narrow ? '320 px y texto doble' : 'escritorio'}',
      (tester) async {
        final state = _state()..['mode'] = 'guide';
        (state['phases'] as List).single['pending'] = <String>[];
        (state['phases'] as List).single['sessions'][0]['adjustable'] = false;
        final repo = _Work()..loseFinal = true;
        final router = createAdminRouter(
          programs: _Programs(),
          workouts: _Workouts(),
          exercises: _Exercises(),
          guided: _Guided(),
          guidedWork: repo,
          onSignOut: () {},
          initialLocation: '/guided-programs/new',
        );
        addTearDown(router.dispose);
        await tester.binding.setSurfaceSize(
          narrow ? const Size(320, 900) : const Size(1300, 1700),
        );
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(narrow ? 2 : 1)),
              child: child!,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final location = router.routeInformationProvider.value.uri;
        expect(location.path, startsWith('/guided-programs/work/'));
        final id = location.pathSegments.last;
        // Simula recarga en el mismo identificador, ahora con contenido válido.
        repo.rows[id] = GuidedWork(id: id, state: state, revision: 1);
        router.go('/guided-programs');
        await tester.pumpAndSettle();
        router.go(location.toString());
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Guardar borrador y salir'),
          250,
          scrollable: editorScrollable(),
        );
        await tester.pumpAndSettle();
        expect(find.text('Guardar y revisar'), findsOneWidget);
        await tester.tap(find.text('Guardar borrador y salir'));
        await tester.pumpAndSettle();
        expect(find.text('Comprobar y reintentar guardado'), findsOneWidget);
        await tester.ensureVisible(
          find.text('Comprobar y reintentar guardado'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Comprobar y reintentar guardado'));
        await tester.pumpAndSettle();
        expect(repo.finalized, 1);
        expect(repo.finalProgram?.status, 'draft');
        expect(find.text('Comprobar y reintentar guardado'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

// La biblioteca lateral tiene su propio scroll; estas acciones pertenecen al editor activo.
Finder editorScrollable() {
  final editors = find.byKey(const ValueKey('professional-editor-scroll'));
  return editors.evaluate().isEmpty
      ? find.byType(Scrollable).first
      : find
            .descendant(of: editors.last, matching: find.byType(Scrollable))
            .first;
}
