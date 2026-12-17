import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_access/directory/domain.dart';
import 'package:entrenaop_trainer/trainer_directory_editor.dart';
import 'package:entrena_ui/entrena_ui.dart';

import '../../test/helpers/performance_visual_review.dart';

class DraftRepository implements DirectoryRepository {
  int writes = 0;
  bool? published;
  bool failSave = false;
  DirectoryProfile? submitted;
  DirectoryOwnerProfile value = const DirectoryOwnerProfile(
    profile: DirectoryProfile(
      id: 'draft',
      name: 'Preparador de prueba',
      description: 'Carrera para oposiciones',
      specialties: ['Carrera'],
      specialtyIds: ['running'],
      services: ['Seguimiento'],
      mode: DirectoryMode.online,
      city: '',
      visibility: DirectoryVisibility.app,
      email: 'coach@example.test',
    ),
    revision: 1,
    eligible: false,
    published: false,
    blocked: false,
    consent: false,
    enabled: false,
  );
  @override
  Future<DirectoryOwnerProfile> own() async => value;
  @override
  Future<List<DirectorySpecialty>> specialtyCatalog() async => const [
    DirectorySpecialty('running', 'Carrera'),
    DirectorySpecialty('hyrox', 'HYROX'),
    DirectorySpecialty('swimming', 'Natación'),
  ];
  @override
  Future<DirectoryOwnerProfile> save(
    DirectoryProfile profile, {
    required int revision,
    required bool published,
    required bool consent,
  }) async {
    writes++;
    this.published = published;
    submitted = profile;
    if (failSave) throw const DirectoryFailure('Fallo de guardado de prueba.');
    value = DirectoryOwnerProfile(
      profile: profile,
      revision: revision + 1,
      eligible: value.eligible,
      published: published,
      blocked: value.blocked,
      consent: consent,
      enabled: value.enabled,
      pilotUntil: value.pilotUntil,
      webAllowed: value.webAllowed,
      appGuestAllowed: value.appGuestAllowed,
    );
    return value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => loadReviewFont(always: true));
  Widget editor(
    DraftRepository repository, {
    ThemeData? theme,
    double scale = 1,
    bool desktop = false,
  }) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: ProfessionalWorkspaceScope(
      desktop: desktop,
      child: TrainerDirectoryEditor(
        repository: repository,
        photo: (_) async => Uint8List(0),
        uploadPhoto: (_, _) async => 'unused',
        discardPhoto: (_) async {},
        cleanupPhotoDrafts: () async {},
      ),
    ),
  );

  Future<void> pressSave(WidgetTester tester) async {
    final save = find.text('Guardar ficha').hitTestable();
    expect(save, findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
  }

  testWidgets('guarda varias especialidades con sus identificadores', (
    tester,
  ) async {
    final repo = DraftRepository();
    await tester.pumpWidget(editor(repo));
    await tester.pumpAndSettle();
    final edit = find.text('Editar especialidades (1)').hitTestable();
    await tester.scrollUntilVisible(
      edit,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'HYROX'));
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    await pressSave(tester);
    expect(repo.submitted?.specialtyIds, ['running', 'hyrox']);
    expect(repo.submitted?.specialties, ['Carrera', 'HYROX']);
  });

  for (final (width, scale, desktop) in [
    (390.0, 1.0, false),
    (320.0, 2.0, false),
    (1200.0, 1.0, true),
    (1200.0, 2.0, true),
  ]) {
    testWidgets(
      'ficha separa localidad, ayuda y desplegables a $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = DraftRepository();
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('review-boundary'),
            child: editor(
              repository,
              theme: desktop
                  ? ProfessionalAppearance.desktop(EntrenaTheme.dark)
                  : EntrenaTheme.dark,
              scale: scale,
              desktop: desktop && scale <= 1.5,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final specialty = tester.getRect(find.widgetWithText(Chip, 'Carrera'));
        final edit = tester.getRect(
          find.widgetWithText(OutlinedButton, 'Editar especialidades (1)'),
        );
        expect(edit.top, greaterThanOrEqualTo(specialty.bottom + 8));
        if (desktop && scale <= 1.5) {
          expect(
            tester.getTopLeft(find.text('Especialidades')).dx,
            greaterThan(tester.getTopRight(find.text('Nombre profesional')).dx),
          );
          await capturePerformanceWidget(tester, 'directorio-ficha-escritorio');
        }
        final location = find.widgetWithText(TextField, 'Localidad (opcional)');
        await tester.scrollUntilVisible(
          location,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(location, 'León');
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        for (final label in ['Modalidad', 'Dónde quieres aparecer']) {
          await tester.scrollUntilVisible(
            find.text(label),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await Scrollable.ensureVisible(
            tester.element(find.text(label)),
            alignment: 1,
          );
          await tester.pumpAndSettle();
          final previous = label == 'Modalidad'
              ? 'Si la dejas vacía, aparecerá tu provincia y la isla que indiques.'
              : 'online';
          expect(
            tester.getRect(find.text(label)).top,
            greaterThanOrEqualTo(
              tester.getRect(find.text(previous)).bottom + 8,
            ),
            reason: '$previous → $label',
          );
          if (label == 'Modalidad') {
            expect(
              tester.getRect(find.text(label)).top,
              greaterThanOrEqualTo(
                tester.getRect(find.text('4/80')).bottom + 8,
              ),
            );
          }
        }
        await capturePerformanceWidget(
          tester,
          'directorio-ficha-${width.toInt()}-$scale',
        );
        await tester.tap(find.text('online'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ambas').last);
        await tester.pumpAndSettle();
        await pressSave(tester);
        expect(repository.submitted!.city, 'León');
        expect(repository.submitted!.mode, DirectoryMode.ambas);
        expect(repository.published, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'guarda provincia sin localidad y limpia isla al cambiar provincia',
    (tester) async {
      final repository = DraftRepository();
      await tester.pumpWidget(editor(repository));
      await tester.pumpAndSettle();
      Future<void> select(String key, String label) async {
        final field = find.byKey(ValueKey(key));
        await tester.scrollUntilVisible(
          field,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await Scrollable.ensureVisible(tester.element(field), alignment: .5);
        await tester.pumpAndSettle();
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(label).hitTestable(),
          250,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text(label).hitTestable());
        await tester.pumpAndSettle();
      }

      await select('province-', 'Las Palmas');
      await select('island-35-', 'Gran Canaria');
      await pressSave(tester);
      expect(repository.submitted!.provinceCode, '35');
      expect(repository.submitted!.island, 'Gran Canaria');
      expect(repository.submitted!.city, isEmpty);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('province-35')),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await select('province-35', 'Madrid');
      await pressSave(tester);
      expect(repository.submitted!.provinceCode, '28');
      expect(repository.submitted!.island, isEmpty);
    },
  );

  testWidgets('piloto ofrece publicación solo app sin aceptar por el titular', (
    tester,
  ) async {
    final repository = DraftRepository();
    repository.value = DirectoryOwnerProfile(
      profile: repository.value.profile,
      revision: 1,
      eligible: true,
      published: false,
      blocked: false,
      consent: false,
      enabled: true,
      webAllowed: false,
      pilotUntil: DateTime.utc(2026, 11, 28),
    );
    await tester.pumpWidget(editor(repository));
    await tester.pumpAndSettle();
    expect(find.textContaining('Piloto Dev habilitado hasta'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dónde quieres aparecer'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    final visibility = tester.widget<DropdownButton<DirectoryVisibility>>(
      find.byType(DropdownButton<DirectoryVisibility>),
    );
    expect(visibility.items!.map((item) => item.value), [
      DirectoryVisibility.app,
    ]);
    await tester.scrollUntilVisible(
      find.text('Publicar ficha'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      false,
    );
    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, 'Publicar ficha'),
          )
          .onChanged,
      isNotNull,
    );
    expect(repository.writes, 0);
  });

  testWidgets('el regalo con ficha ofrece invitados y exige nueva aceptación', (
    tester,
  ) async {
    final repository = DraftRepository()
      ..value = const DirectoryOwnerProfile(
        profile: DirectoryProfile(
          id: 'published',
          name: 'Preparador de prueba',
          description: 'Carrera para oposiciones',
          specialties: ['Carrera'],
          specialtyIds: ['running'],
          services: ['Seguimiento'],
          mode: DirectoryMode.online,
          city: '',
          visibility: DirectoryVisibility.app,
          photoPath: 'fixture.jpg',
          email: 'coach@example.test',
        ),
        revision: 1,
        eligible: true,
        published: true,
        blocked: false,
        consent: true,
        enabled: true,
        webAllowed: false,
        appGuestAllowed: true,
      );
    await tester.pumpWidget(editor(repository));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dónde quieres aparecer'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final visibility = find.byType(DropdownButton<DirectoryVisibility>);
    final options = tester.widget<DropdownButton<DirectoryVisibility>>(
      visibility,
    );
    expect(options.items!.map((item) => item.value), [
      DirectoryVisibility.app,
      DirectoryVisibility.appGuest,
    ]);
    await tester.scrollUntilVisible(
      find.textContaining('Para aparecer también en la web'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(visibility);
    await tester.pumpAndSettle();
    await tester.tap(visibility);
    await tester.pumpAndSettle();
    await tester.tap(find.text('En la app, también sin cuenta').last);
    await tester.pumpAndSettle();
    final acceptance = find.byType(CheckboxListTile);
    await tester.ensureVisible(acceptance);
    expect(tester.widget<CheckboxListTile>(acceptance).value, isFalse);
    await pressSave(tester);
    expect(repository.writes, 0);
    await tester.ensureVisible(acceptance);
    await tester.tap(acceptance);
    await tester.pumpAndSettle();
    await pressSave(tester);
    expect(repository.writes, 1);
    expect(repository.submitted?.visibility, DirectoryVisibility.appGuest);
    expect(repository.published, isTrue);
  });

  testWidgets('validación visible al guardar desde el final del formulario', (
    tester,
  ) async {
    final repository = DraftRepository();
    await tester.pumpWidget(editor(repository));
    await tester.pumpAndSettle();
    final name = find.widgetWithText(TextField, 'Nombre profesional');
    await tester.scrollUntilVisible(
      name,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(name, '');
    await pressSave(tester);
    expect(repository.writes, 0);
    expect(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.text('Indica un nombre de hasta 80 caracteres.'),
          )
          .hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('fallo de guardado visible y reintento conserva la edición', (
    tester,
  ) async {
    final repository = DraftRepository()..failSave = true;
    await tester.pumpWidget(editor(repository));
    await tester.pumpAndSettle();
    final name = find.widgetWithText(TextField, 'Nombre profesional');
    await tester.scrollUntilVisible(
      name,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(name, 'Nombre editado');
    await pressSave(tester);
    expect(repository.writes, 1);
    expect(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.text('Fallo de guardado de prueba.'),
          )
          .hitTestable(),
      findsOneWidget,
    );
    repository.failSave = false;
    await pressSave(tester);
    expect(repository.writes, 2);
    expect(repository.submitted!.name, 'Nombre editado');
    expect(repository.published, isFalse);
    expect(find.text('Ficha guardada.').hitTestable(), findsOneWidget);
    expect(find.text('Fallo de guardado de prueba.'), findsNothing);
  });

  testWidgets(
    'cuenta sin prestación puede preparar borrador sin activar publicación',
    (tester) async {
      final repository = DraftRepository();
      await tester.pumpWidget(
        MaterialApp(
          home: TrainerDirectoryEditor(
            repository: repository,
            photo: (_) async => Uint8List(0),
            uploadPhoto: (_, _) async => 'unused',
            discardPhoto: (_) async {},
            cleanupPhotoDrafts: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'La publicación del directorio está en preparación',
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Publicar ficha'),
        450,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final publish = find.widgetWithText(SwitchListTile, 'Publicar ficha');
      expect(tester.widget<SwitchListTile>(publish).onChanged, isNull);
      await tester.scrollUntilVisible(
        find.text('Guardar ficha'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar ficha'));
      await tester.pumpAndSettle();
      expect(repository.writes, 1);
      expect(repository.published, isFalse);
    },
  );
}
