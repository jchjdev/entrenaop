import 'package:entrena_ui/entrena_ui.dart' show EntrenaTheme;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_access/directory/domain.dart';
import 'package:trainer_access/directory/links.dart';
import 'package:trainer_access/directory/presentation.dart';

DirectoryProfile sampleDirectoryProfile({
  String id = 'one',
  String email = 'coach@example.test',
  String website = '',
  String? photo = 'coach/photo.jpg',
  DirectoryVisibility visibility = DirectoryVisibility.app,
  bool favorite = false,
  bool contactAvailable = false,
  String provinceCode = '',
  String island = '',
  String city = '',
  DirectoryMode mode = DirectoryMode.online,
}) => DirectoryProfile(
  id: id,
  name: 'Ervi · Carrera',
  description: 'Preparación de carrera para oposiciones',
  specialties: const ['Carrera'],
  services: const ['Seguimiento'],
  mode: mode,
  city: city,
  provinceCode: provinceCode,
  island: island,
  visibility: visibility,
  email: email,
  website: website,
  photoPath: photo,
  favorite: favorite,
  contactAvailable: contactAvailable,
);

class FakeDirectory implements DirectoryRepository {
  @override
  bool signedIn = true;
  DirectoryVisibility visibility = DirectoryVisibility.app;
  bool saved = false, fail = false, empty = false;
  bool guestContact = false;
  int calls = 0, reportsSent = 0;
  (String, DirectoryReportReason, String)? lastReport;
  Set<String> selectedSpecialties = {};
  @override
  Future<List<DirectorySpecialty>> specialtyCatalog() async => const [
    DirectorySpecialty('running', 'Carrera'),
    DirectorySpecialty('swimming', 'Natación'),
  ];
  @override
  Future<DirectoryPage> search({
    String query = '',
    DirectoryMode? mode,
    String city = '',
    bool favorites = false,
    String? after,
    Set<String> specialtyIds = const {},
  }) async {
    calls++;
    selectedSpecialties = specialtyIds;
    if (fail) throw const DirectoryFailure('Sin conexión de prueba');
    return DirectoryPage(
      empty || (favorites && !saved)
          ? []
          : [sampleDirectoryProfile(favorite: saved, visibility: visibility)],
      null,
    );
  }

  @override
  Future<DirectoryProfile> profile(String id) async => sampleDirectoryProfile(
    favorite: saved,
    visibility: visibility,
    contactAvailable: guestContact,
  );
  @override
  Future<void> favorite(String id, bool value) async {
    saved = value;
  }

  @override
  Future<void> report(
    String id,
    DirectoryReportReason reason,
    String details,
  ) async {
    reportsSent++;
    lastReport = (id, reason, details);
  }

  @override
  Future<DirectoryOwnerProfile> own() async => throw UnimplementedError();
  @override
  Future<DirectoryOwnerProfile> save(
    DirectoryProfile profile, {
    required int revision,
    required bool published,
    required bool consent,
  }) async => throw UnimplementedError();
  @override
  Future<List<DirectoryReport>> reports({String? after}) async => [];
  @override
  Future<void> moderate(
    String reportId, {
    required bool suspend,
    required String reason,
  }) async {}
}

Widget directory(
  FakeDirectory repository, {
  String? id,
  VoidCallback? onSignIn,
  ValueChanged<DirectoryProfile>? onGuestContact,
}) => MaterialApp(
  home: TrainerDirectoryPage(
    repository: repository,
    profileId: id,
    loadPhoto: (_) async => Uint8List(0),
    onOpen: (_) {},
    onContact: (_) async => true,
    onSignIn: onSignIn,
    onGuestContact: onGuestContact,
    publicBase: trainerDirectoryPublicBase,
  ),
);

void main() {
  testWidgets('el invitado puede leer la ficha y solo Contactar pide cuenta', (
    tester,
  ) async {
    final repository = FakeDirectory()
      ..signedIn = false
      ..visibility = DirectoryVisibility.appGuest
      ..guestContact = true;
    DirectoryProfile? selected;
    await tester.pumpWidget(
      directory(
        repository,
        id: 'one',
        onSignIn: () => fail('La ficha no debe pedir cuenta al abrirse'),
        onGuestContact: (profile) => selected = profile,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ervi · Carrera'), findsOneWidget);
    expect(find.text('Correo'), findsNothing);
    expect(find.byTooltip('Copiar Correo'), findsNothing);
    expect(find.text('Copiar enlace de la ficha'), findsNothing);
    expect(find.textContaining('guardar favoritos'), findsNothing);
    final contact = find.text('Contactar');
    await tester.ensureVisible(contact);
    await tester.tap(contact);
    expect(selected?.id, 'one');
  });
  testWidgets('el directorio invita a entrar cuando no hay fichas públicas', (
    tester,
  ) async {
    final repository = FakeDirectory()
      ..signedIn = false
      ..empty = true;
    var requests = 0;
    await tester.pumpWidget(directory(repository, onSignIn: () => requests++));
    await tester.pumpAndSettle();
    final entry = find.text('Iniciar sesión para ver preparadores');
    expect(find.byType(TextField), findsNothing);
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    expect(requests, 1);
    expect(repository.saved, isFalse);
    expect(repository.reportsSent, 0);
  });
  testWidgets('las fichas públicas admiten búsqueda con letra ampliada', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = FakeDirectory()
      ..signedIn = false
      ..visibility = DirectoryVisibility.web;
    await tester.pumpWidget(
      MaterialApp(
        theme: EntrenaTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: TrainerDirectoryPage(
          repository: repository,
          loadPhoto: (_) async => Uint8List(0),
          onOpen: (_) {},
          onContact: (_) async => true,
          onSignIn: () {},
          publicBase: trainerDirectoryPublicBase,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).first, 'Natación');
    repository.empty = true;
    final search = find.text('Buscar');
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Iniciar sesión para ver preparadores'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('filtra por varias especialidades del mismo catálogo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = FakeDirectory();
    await tester.pumpWidget(directory(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filtrar por especialidades'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Carrera'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Natación'));
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(repository.selectedSpecialties, {'running', 'swimming'});
    expect(find.text('Especialidades (2)'), findsOneWidget);
  });

  testWidgets('copiar ficha web conserva la ruta pública del portal', (
    tester,
  ) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add(
            (call.arguments as Map<Object?, Object?>)['text'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });
    final repository = FakeDirectory()..visibility = DirectoryVisibility.web;
    await tester.pumpWidget(directory(repository, id: 'one'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Copiar enlace de la ficha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copiar enlace de la ficha'));
    await tester.pumpAndSettle();
    expect(copied, ['https://trainer.entrenaop.es/#/directory/one']);
    final uri = Uri.parse(copied.single);
    expect(uri.path, '/');
    expect(Uri.parse(uri.fragment).path, '/directory/one');
  });
  test('publicar exige foto y aceptación; guardar borrador no publica', () {
    expect(
      sampleDirectoryProfile().validate(publishing: true, consent: false),
      contains('Acepta'),
    );
    expect(
      sampleDirectoryProfile(photo: null)
          .validate(publishing: true, consent: true),
      contains('foto'),
    );
    expect(
      sampleDirectoryProfile(photo: null)
          .validate(publishing: false, consent: false),
      isNull,
    );
  });
  test('contactos rechazan credenciales y esquemas ejecutables', () {
    expect(
      sampleDirectoryProfile(website: 'https://user:secret@example.test')
          .validate(publishing: false, consent: false),
      contains('HTTPS'),
    );
    expect(
      sampleDirectoryProfile(website: 'javascript:alert(1)')
          .validate(publishing: false, consent: false),
      contains('HTTPS'),
    );
    expect(
      sampleDirectoryProfile(email: 'correo\ninyectado@example.test')
          .validate(publishing: false, consent: false),
      contains('correo'),
    );
    expect(
      sampleDirectoryProfile(email: '')
          .validate(publishing: false, consent: false),
      contains('contacto'),
    );
    expect(sampleDirectoryProfile().contacts.single.uri.scheme, 'mailto');
  });
  testWidgets('buscar y guardar favorito no crean vínculos', (tester) async {
    final repository = FakeDirectory();
    await tester.pumpWidget(directory(repository));
    await tester.pumpAndSettle();
    expect(find.text('Ervi · Carrera'), findsOneWidget);
    await tester.ensureVisible(find.text('Guardar en favoritos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar en favoritos'));
    await tester.pumpAndSettle();
    expect(repository.saved, isTrue);
    expect(find.text('Quitar de favoritos'), findsOneWidget);
    expect(find.text('Aceptar invitación'), findsNothing);
  });
  testWidgets('fallo de búsqueda ofrece recuperación', (tester) async {
    final repository = FakeDirectory()..fail = true;
    await tester.pumpWidget(directory(repository));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión de prueba'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Ervi · Carrera'), findsOneWidget);
  });
  testWidgets(
    'solo app no ofrece enlace público y denuncia informa de la revisión',
    (tester) async {
      final repository = FakeDirectory();
      await tester.pumpWidget(directory(repository, id: 'one'));
      await tester.pumpAndSettle();
      expect(find.text('Copiar enlace de la ficha'), findsNothing);
      await tester.ensureVisible(find.text('Denunciar perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Denunciar perfil'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'La denuncia se revisará. No oculta automáticamente el perfil.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Enviar denuncia'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byType(DropdownButtonFormField<DirectoryReportReason>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spam o enlaces engañosos').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Enlace incorrecto.');
      await tester.tap(find.text('Enviar denuncia'));
      await tester.pumpAndSettle();
      expect(repository.reportsSent, 1);
      expect(repository.lastReport, (
        'one',
        DirectoryReportReason.spam,
        'Enlace incorrecto.',
      ));
      expect(find.text('Ervi · Carrera'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
    testWidgets(
      'denuncia separa los campos y sus etiquetas a $width px y texto $scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = FakeDirectory();
        await tester.pumpWidget(
          MaterialApp(
            theme: EntrenaTheme.dark,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: TrainerDirectoryPage(
              repository: repository,
              profileId: 'one',
              loadPhoto: (_) async => Uint8List(0),
              onOpen: (_) {},
              onContact: (_) async => true,
              publicBase: trainerDirectoryPublicBase,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Denunciar perfil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Denunciar perfil'));
        await tester.pumpAndSettle();
        final selector = find.byType(
          DropdownButtonFormField<DirectoryReportReason>,
        );
        await tester.ensureVisible(selector);
        await tester.pumpAndSettle();
        await tester.tap(selector);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Información profesional falsa').last);
        await tester.pumpAndSettle();
        final input = find.byType(TextField).last;
        await tester.ensureVisible(input);
        await tester.pumpAndSettle();
        await tester.enterText(input, 'Necesita revisión esta ficha.');
        await tester.pumpAndSettle();
        final summary = find.text(
          'La denuncia se revisará. No oculta automáticamente el perfil.',
        );
        final reasonLabel = find.text('Elige el motivo');
        final detailsLabel = find.text('Explica qué debemos revisar');
        expect(
          tester.getRect(reasonLabel).top,
          greaterThanOrEqualTo(tester.getRect(summary).bottom + 8),
        );
        expect(
          tester.getRect(detailsLabel).top,
          greaterThanOrEqualTo(tester.getRect(selector).bottom + 8),
        );
        expect(find.text('Necesita revisión esta ficha.'), findsOneWidget);
        expect(repository.reportsSent, 0);
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();
        final cancel = find.widgetWithText(TextButton, 'Cancelar');
        expect(cancel.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(cancel);
        await tester.pumpAndSettle();
        expect(repository.reportsSent, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('visitante puede consultar pero no tiene acciones personales', (
    tester,
  ) async {
    final repository = FakeDirectory()..signedIn = false;
    await tester.pumpWidget(directory(repository, id: 'one'));
    await tester.pumpAndSettle();
    expect(find.text('Ervi · Carrera'), findsOneWidget);
    expect(find.text('Guardar en favoritos'), findsNothing);
    expect(find.text('Denunciar perfil'), findsNothing);
  });
}
