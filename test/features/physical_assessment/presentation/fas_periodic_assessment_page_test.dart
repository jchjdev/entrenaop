import 'package:entrenaop/features/physical_assessment/data/fas_periodic_reference_asset.dart';
import 'package:entrenaop/features/physical_assessment/data/repositories/fas_periodic_assessment_repository.dart';
import 'package:entrenaop/features/physical_assessment/domain/catalogs/fas_periodic_2027_reference.dart';
import 'package:entrenaop/features/physical_assessment/presentation/pages/fas_periodic_assessment_page.dart';
import 'package:entrenaop/features/profile/data/profile_birth_date_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FasPeriodic2027Reference reference;
  setUpAll(() async => reference = await loadFasPeriodicReferenceAsset());

  testWidgets('agilidad se edita en segundos y se guarda en milisegundos', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: FasPeriodicAssessmentPage(
          loadLegacyReference: loadFasPeriodicReferenceAsset,
          goalId: 'goal-fas',
          repository: repository,
          birthDateRepository: _FakeBirthDateRepository(DateTime(2001, 1, 1)),
          reference: reference,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    for (final entry in [(0, '14'), (1, '40'), (2, '1146'), (3, '15,250')]) {
      await tester.ensureVisible(fields.at(entry.$1));
      await tester.enterText(fields.at(entry.$1), entry.$2);
    }
    expect(
      tester.widget<TextFormField>(fields.last).controller!.text,
      '15,250',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.text('Guardar resultado del test');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(repository.savedMarks!['agility_speed_circuit'], 15250);
    expect(repository.savedMarks!['run_2000_m'], 706000);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pide nacimiento antes de mostrar el baremo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FasPeriodicAssessmentPage(
          loadLegacyReference: loadFasPeriodicReferenceAsset,
          goalId: 'goal-fas',
          repository: _FakeRepository(),
          birthDateRepository: _FakeBirthDateRepository(null),
          reference: reference,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Indica tu fecha de nacimiento'), findsOneWidget);
    expect(find.text('Guardar resultado del test'), findsNothing);
  });

  testWidgets('la agilidad desaparece desde los 45 años sin derivar a Tropa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeRepository();
    final today = DateTime.now();
    final profile = _FakeBirthDateRepository(
      DateTime(today.year - 44, today.month, today.day),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: FasPeriodicAssessmentPage(
          loadLegacyReference: loadFasPeriodicReferenceAsset,
          goalId: 'goal-fas',
          repository: repository,
          birthDateRepository: profile,
          reference: reference,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Marcas para Mejora FAS'), findsOneWidget);
    expect(find.text('44 años · baremo según tu edad actual'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Circuito de agilidad'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Circuito de agilidad'), findsOneWidget);
    expect(
      find.text('El circuito de agilidad no es obligatorio desde los 45 años.'),
      findsNothing,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FasPeriodicAssessmentPage(
          loadLegacyReference: loadFasPeriodicReferenceAsset,
          key: const ValueKey('age-45'),
          goalId: 'goal-fas',
          repository: repository,
          birthDateRepository: _FakeBirthDateRepository(
            DateTime(today.year - 45, today.month, today.day),
          ),
          reference: reference,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('El circuito de agilidad no es obligatorio desde los 45 años.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Flexo-extensiones en 2 min'),
      '10',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Plancha'), '33');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Carrera 2.000 m'),
      '12:18',
    );
    final button = find.text('Guardar resultado del test');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(repository.savedGoalId, 'goal-fas');
    expect(repository.savedAge, 45);
    expect(repository.savedMarks, {
      'upper_body_push_ups_2_min': 10,
      'abdominal_plank': 33000,
      'run_2000_m': 738000,
    });
  });

  testWidgets('un test del perfil FAS solo se vincula tras elegirlo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeRepository()
      ..entries.add(
        FasPeriodicAssessmentEntry(
          id: 'test-libre',
          goalId: null,
          scoringVersion: FasPeriodic2027Reference.version,
          completedAt: DateTime.now().subtract(const Duration(days: 4)),
          category: 'men',
          age: 30,
          isPreEffectiveReference: true,
          marks: const [],
        ),
      );
    await tester.pumpWidget(
      MaterialApp(
        home: FasPeriodicAssessmentPage(
          loadLegacyReference: loadFasPeriodicReferenceAsset,
          goalId: 'goal-fas',
          repository: repository,
          birthDateRepository: _FakeBirthDateRepository(null),
          reference: reference,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(repository.linkedAssessmentId, isNull);
    await tester.scrollUntilVisible(
      find.byType(ExpansionTile),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Usar este test en Mejora FAS'));
    await tester.tap(find.text('Usar este test en Mejora FAS'));
    await tester.pumpAndSettle();
    expect(repository.linkedAssessmentId, 'test-libre');
    expect(repository.linkedGoalId, 'goal-fas');
    expect(find.text('Test asociado a esta preparación FAS.'), findsOneWidget);
  });
}

class _FakeBirthDateRepository implements ProfileBirthDateRepository {
  _FakeBirthDateRepository(this.value);

  DateTime? value;

  @override
  Future<DateTime?> get() async => value;

  @override
  Future<void> save(DateTime birthDate) async => value = birthDate;
}

class _FakeRepository implements FasPeriodicAssessmentRepository {
  String? savedGoalId;
  int? savedAge;
  Map<String, int>? savedMarks;
  String? linkedAssessmentId;
  String? linkedGoalId;
  final entries = <FasPeriodicAssessmentEntry>[];

  @override
  Future<List<FasPeriodicAssessmentEntry>> history({String? goalId}) async =>
      entries;

  @override
  Future<bool> deleteIndependent(String assessmentId) =>
      throw UnsupportedError('La preparación no elimina tests.');

  @override
  Future<String> save({
    String? goalId,
    required String category,
    required int age,
    required Map<String, int> marks,
    DateTime? completedAt,
  }) async {
    savedGoalId = goalId;
    savedAge = age;
    savedMarks = marks;
    return 'saved';
  }

  @override
  Future<void> linkRecentToGoal({
    required String assessmentId,
    required String goalId,
  }) async {
    linkedAssessmentId = assessmentId;
    linkedGoalId = goalId;
  }
}
