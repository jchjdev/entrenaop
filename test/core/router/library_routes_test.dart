import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/guided_programs/domain/guided_program_repository.dart';

import '../../support/guided_program_fixture.dart';
import '../../support/account_auth_fixture.dart';

import '../../support/pro_access_fixture.dart';

import 'package:entrenaop/core/di/injection_container.dart';
import 'package:entrenaop/features/dashboard/domain/repositories/home_favorites_repository.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/home_favorites.dart';
import 'package:entrenaop/core/router/app_router.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/auth/domain/entities/auth_session_change.dart';
import 'package:entrenaop/features/auth/domain/entities/user_entity.dart';
import 'package:entrenaop/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:entrenaop/features/auth/presentation/bloc/auth_state.dart';
import 'package:entrenaop/features/exercises/domain/entities/exercise_entity.dart';
import 'package:entrenaop/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:entrenaop/features/exercises/domain/usecases/create_exercise_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercises_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercise_by_id_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/update_exercise_usecase.dart';
import 'package:entrenaop/features/guest/data/guest_welcome_preferences.dart';
import 'package:entrenaop/features/guest/presentation/guest_account_prompt.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/preparation_program.dart';
import 'package:entrenaop/features/preparation_goal/domain/repositories/preparation_goal_repository.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';
import 'package:entrenaop/features/workouts/domain/repositories/workout_repository.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/features/workouts/domain/usecases/get_starter_workout_usecase.dart';
import 'package:entrenaop/features/workouts/domain/usecases/workout_execution_usecases.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_preview_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_core/exercise_image.dart';

void main() {
  setUp(
    () => sl.registerSingleton<ProAccessRepository>(
      ProAccessFixture(isPro: true),
    ),
  );
  testWidgets('una sola entrada de invitado reúne las herramientas en Inicio', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    sl.registerSingleton<WorkoutCueService>(_SilentWorkoutCues());
    sl.registerSingleton<PreparationGoalRepository>(_GuestPreparations());
    addTearDown(sl.reset);
    await _registerGuestWelcome();
    final login = AccountAuthFixture();
    final auth = login.cubit()..watchAuthState();
    login.changes.add(const AuthSessionChange(null));
    addTearDown(auth.close);
    addTearDown(login.changes.close);
    final router = AppRouter(auth);
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(auth, router));
    await tester.pumpAndSettle();

    String location() => router.config.routeInformationProvider.value.uri.path;
    final explore = find.text('Explorar sin cuenta');
    expect(explore, findsOneWidget);
    expect(find.text('Herramientas sin cuenta'), findsNothing);
    await tester.ensureVisible(explore);
    await tester.tap(explore);
    await tester.pumpAndSettle();
    expect(location(), '/explorar');
    expect(find.text('Bienvenido a EntrenaOP'), findsOneWidget);
    final hide = find.text('No volver a mostrar');
    await Scrollable.ensureVisible(tester.element(hide), alignment: 0.45);
    await tester.pumpAndSettle();
    expect(hide.hitTestable(), findsOneWidget);
    await tester.tap(hide.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido a EntrenaOP'), findsNothing);
    expect(sl<GuestWelcomePreferences>().isHidden, isTrue);
    router.config.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(explore);
    await tester.tap(explore);
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido a EntrenaOP'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Explorar preparaciones'), findsOneWidget);
    expect(find.text('Explorar Biblioteca'), findsOneWidget);
    expect(find.text('Herramientas'), findsOneWidget);

    for (final (label, segment, title) in [
      ('Ritmos de carrera', 'ritmos', 'Calculadora de ritmos'),
      ('Calculadora TGCF', 'tgcf', 'Calculadora TGCF'),
      ('Reloj', 'reloj', 'Reloj'),
    ]) {
      final tool = find.text(label);
      await tester.scrollUntilVisible(tool, 100);
      await Scrollable.ensureVisible(tester.element(tool), alignment: 0.45);
      await tester.pumpAndSettle();
      expect(tool.hitTestable(), findsOneWidget, reason: label);
      await tester.tap(tool.hitTestable());
      // La ruta se prueba sin esperar la lectura asíncrona del baremo.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(location(), '/explorar/herramientas/$segment', reason: label);
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
      expect(find.byType(NavigationBar).hitTestable(), findsNothing);
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();
      expect(location(), '/explorar');
      expect(find.byType(NavigationBar), findsOneWidget);
    }

    router.config.go('/explorar/herramientas/ritmos');
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(AppBar, 'Calculadora de ritmos'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton).hitTestable());
    await tester.pumpAndSettle();
    expect(location(), '/explorar');
    router.config.go('/explorar/herramientas');
    await tester.pumpAndSettle();
    expect(location(), '/explorar');
    expect(auth.state, isA<AuthUnauthenticated>());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'el aviso de cuenta permite cancelar con letra doble y poca altura',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 340));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(sl.reset);
      final prompt = GuestAccountPrompt();
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => prompt.show(
                  context,
                  message: 'Crea una cuenta para seguir este programa y guardar tu progreso.',
                  returnLocation: '/library/programs/program',
                ),
                child: const Text('Seguir programa'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Seguir programa'));
      await tester.pumpAndSettle();
      final cancel = find.text('Seguir explorando');
      await tester.ensureVisible(cancel);
      await tester.pumpAndSettle();
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(prompt.takeReturnLocation(), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('el invitado consulta una sesión y vuelve a su ficha tras entrar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final workouts = _Workouts(guestData: true);
    _register(_Exercises(), workouts: workouts);
    sl.registerSingleton(GetWorkoutTemplateUseCase(workouts));
    sl.registerSingleton(GetPublicWorkoutsUseCase(workouts));
    final guided = GuidedTestRepository()..followed = false;
    sl.registerSingleton<GuidedProgramReader>(guided);
    sl.registerSingleton<PreparationGoalRepository>(_GuestPreparations());
    addTearDown(sl.reset);
    await _registerGuestWelcome();
    await sl<GuestWelcomePreferences>().hide();
    final login = AccountAuthFixture();
    final auth = login.cubit()..watchAuthState();
    login.changes.add(const AuthSessionChange(null));
    addTearDown(auth.close);
    addTearDown(login.changes.close);
    final router = AppRouter(auth);
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(auth, router));
    await tester.pumpAndSettle();

    Future<void> tap(String label) async {
      final text = find.text(label);
      expect(text, findsOneWidget);
      await tester.ensureVisible(text);
      final button = text.hitTestable();
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tap('Explorar sin cuenta');
    expect(find.byType(NavigationBar), findsOneWidget);
    final shell = find.ancestor(
      of: find.byType(NavigationBar),
      matching: find.byType(Scaffold),
    );
    expect(tester.widget<Scaffold>(shell).extendBody, isTrue);
    await tap('Entrena');
    expect(
      router.config.routeInformationProvider.value.uri.path,
      '/explorar/entrena',
    );
    expect(tester.widget<Scaffold>(shell).extendBody, isTrue);
    expect(find.text('Evaluación TGCF 2027'), findsOneWidget);
    expect(find.text('Añadir preparación'), findsNothing);
    await tap('Ver acceso Pro');
    expect(
      find.text(
        'Seguir esta preparación con un plan adaptativo requiere EntrenaOP Pro. Entra con tu cuenta para ver las opciones de acceso.',
      ),
      findsOneWidget,
    );
    await tap('Seguir explorando');
    await tap('Inicio');
    await tap('Explorar preparaciones');
    expect(
      router.config.routeInformationProvider.value.uri.path,
      '/explorar/entrena',
    );
    await tap('Me costó acabar');
    expect(find.text('Rodaje fácil para recuperar'), findsOneWidget);
    await tap('Biblioteca');
    await tap('Programas');
    await tap('Hipertrofia básica');
    await tap('Seguir programa');
    expect(
      find.text(
        'Crea una cuenta para seguir este programa y guardar tu progreso.',
      ),
      findsOneWidget,
    );
    await tap('Seguir explorando');
    expect(guided.followed, isFalse);
    await tap('Push Press');
    expect(find.text('Vista de la sesión'), findsOneWidget);
    await tap('Empezar sesión');
    await tap('Seguir explorando');
    expect(workouts.starts, 0);
    await tester.tap(find.byTooltip('Volver').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton).hitTestable());
    await tester.pumpAndSettle();
    expect(
      router.config.routeInformationProvider.value.uri.path,
      '/explorar/biblioteca',
    );
    await tap('Ejercicios');
    final ownExercises = find.text('Ver los míos');
    await Scrollable.ensureVisible(
      tester.element(ownExercises),
      alignment: 0.45,
    );
    await tap('Ver los míos');
    expect(
      find.text('Entra con tu cuenta para consultar tu biblioteca personal.'),
      findsOneWidget,
    );
    await tap('Seguir explorando');
    await tap('Explorar ejercicios');
    expect(find.text('Sentadilla de catálogo'), findsOneWidget);
    expect(find.text('Ejercicio privado'), findsNothing);
    await tester.tap(find.byTooltip('Crear ejercicio').hitTestable());
    await tester.pumpAndSettle();
    expect(
      find.text('Entra con tu cuenta para crear y guardar tus ejercicios.'),
      findsOneWidget,
    );
    final createButton = find.widgetWithText(
      FilledButton,
      'Crear cuenta gratis',
    );
    final signInButton = find.widgetWithText(OutlinedButton, 'Iniciar sesión');
    expect(
      tester.getSize(createButton).width,
      tester.getSize(signInButton).width,
    );
    expect(
      tester.getRect(createButton).bottom,
      lessThan(tester.getRect(signInButton).top),
    );
    await tap('Seguir explorando');
    await tester.tap(find.byTooltip('Volver a Biblioteca').hitTestable());
    await tester.pumpAndSettle();
    await tap('Sesiones');
    final ownSessions = find.text('Ver las mías');
    await Scrollable.ensureVisible(
      tester.element(ownSessions),
      alignment: 0.45,
    );
    await tap('Ver las mías');
    expect(
      find.text('Entra con tu cuenta para consultar tu biblioteca personal.'),
      findsOneWidget,
    );
    await tap('Seguir explorando');
    await tap('Explorar sesiones');
    expect(find.text('Push Press'), findsOneWidget);
    await tap('Sesión inicial de EntrenaOP');
    await tap('Empezar sesión');
    expect(
      find.text('Entra con tu cuenta para entrenar y guardar tu progreso.'),
      findsOneWidget,
    );
    await tap('Seguir explorando');
    expect(
      router.config.routeInformationProvider.value.uri.path,
      '/explorar/biblioteca/sesiones/${GetStarterWorkoutUseCase.starterTemplateId}',
    );
    expect(auth.state, isA<AuthUnauthenticated>());
    expect(workouts.starts, 0);
    await tap('Empezar sesión');
    await tap('Iniciar sesión');
    expect(router.config.routeInformationProvider.value.uri.path, '/');
    await auth.signIn(email: 'persona@example.com', password: 'ejemplo123');
    await tester.pumpAndSettle();
    expect(
      router.config.routeInformationProvider.value.uri.path,
      '/plan/starter-session',
    );
    expect(workouts.starts, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un enlace directo a un creador o al historial exige cuenta', (
    tester,
  ) async {
    final login = AccountAuthFixture();
    final auth = login.cubit()..watchAuthState();
    login.changes.add(const AuthSessionChange(null));
    addTearDown(auth.close);
    addTearDown(login.changes.close);
    final router = AppRouter(auth);
    addTearDown(router.dispose);
    addTearDown(sl.reset);
    await tester.pumpWidget(_app(auth, router));
    await tester.pumpAndSettle();
    for (final path in [
      '/library/exercises/new',
      '/plan/library/new-running',
      '/assessment/fas-history',
      '/my-trainer',
    ]) {
      router.config.go(path);
      await tester.pumpAndSettle();
      expect(
        router.config.routeInformationProvider.value.uri.path,
        '/',
        reason: path,
      );
    }
  });
  for (final width in [390.0, 1000.0]) {
    for (final path in [
      '/plan/starter-session',
      '/plan/library/session-test',
    ]) {
      testWidgets(
        'vista de sesión dedicada y regreso al origen: $path, $width',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(width, 950));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          _register(_Exercises());
          addTearDown(sl.reset);
          final auth = _Auth();
          final router = AppRouter(auth);
          addTearDown(router.dispose);
          router.config.go('/library/exercises?tab=personal');
          await tester.pumpWidget(_app(auth, router));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), 'privado');
          await tester.pumpAndSettle();
          router.config.push(path);
          await tester.pumpAndSettle();
          expect(find.text('Vista de la sesión'), findsOneWidget);
          expect(find.byType(NavigationBar), findsNothing);
          expect(find.byType(NavigationRail), findsNothing);
          await tester.tap(find.byTooltip('Volver'));
          await tester.pumpAndSettle();
          expect(
            router.config.routeInformationProvider.value.uri.toString(),
            '/library/exercises?tab=personal',
          );
          expect(
            tester.widget<TextField>(find.byType(TextField)).controller!.text,
            'privado',
          );
          expect(find.text('Ejercicio privado'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Un enlace directo también debe abrir sin navegación de secciones.
          router.config.go(path);
          await tester.pumpAndSettle();
          expect(find.text('Vista de la sesión'), findsOneWidget);
          expect(find.byType(NavigationBar), findsNothing);
          expect(find.byType(NavigationRail), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byTooltip('Volver'));
          await tester.pumpAndSettle();
          expect(
            router.config.routeInformationProvider.value.uri.path,
            path == '/plan/starter-session' ? '/library' : '/plan/library',
          );
          expect(
            width < 840
                ? find.byType(NavigationBar)
                : find.byType(NavigationRail),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('la colección se renueva al cambiar de cuenta en la misma ruta', (
    tester,
  ) async {
    final repository = _Exercises()
      ..exercises.add(_exercise('Ejercicio de otra cuenta', owner: 'other'));
    _register(repository);
    addTearDown(sl.reset);
    final auth = _SwitchableAuth();
    addTearDown(auth.close);
    final router = AppRouter(auth);
    addTearDown(router.dispose);
    router.config.go('/library/exercises?tab=personal');
    await tester.pumpWidget(_app(auth, router));
    await tester.pumpAndSettle();
    expect(find.text('Ejercicio privado'), findsOneWidget);
    expect(find.text('Ejercicio de otra cuenta'), findsNothing);
    auth.change('other');
    await tester.pumpAndSettle();
    expect(find.text('Ejercicio privado'), findsNothing);
    expect(find.text('Ejercicio de otra cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'editar conserva búsqueda, protege el borrador y reintenta sin perder campos',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _Exercises()..failUpdate = true;
      _register(repository);
      addTearDown(sl.reset);
      final auth = _Auth();
      final router = AppRouter(auth);
      addTearDown(router.dispose);
      router.config.go('/library/exercises?tab=personal');
      await tester.pumpWidget(_app(auth, router));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'privado');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ejercicio privado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar ejercicio'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      final name = find.byKey(const ValueKey('personal-exercise-name'));
      await tester.enterText(name, 'Ejercicio privado mejorado');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('¿Salir sin guardar?'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      final save = find.text('Guardar ejercicio');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.textContaining('Puedes reintentarlo.'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(name).controller!.text,
        'Ejercicio privado mejorado',
      );
      repository.failUpdate = false;
      await tester.pump(const Duration(seconds: 5));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        router.config.routeInformationProvider.value.uri.path,
        '/library/exercises',
      );
      expect(find.text('Ejercicio privado mejorado'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'privado',
      );
      expect(repository.updated, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('un enlace directo no permite editar ejercicios oficiales', (
    tester,
  ) async {
    _register(_Exercises());
    addTearDown(sl.reset);
    final auth = _Auth();
    final router = AppRouter(auth);
    addTearDown(router.dispose);
    router.config.go('/library/exercises/Sentadilla%20de%20cat%C3%A1logo/edit');
    await tester.pumpWidget(_app(auth, router));
    await tester.pumpAndSettle();
    expect(
      find.text('Este ejercicio no está disponible para editar.'),
      findsOneWidget,
    );
    expect(find.text('Guardar ejercicio'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final (route, content) in [
    ('/library', 'Sesiones EntrenaOP'),
    ('/library/exercises', 'Sentadilla de catálogo'),
    (HomeShortcut.personalExercises.route, 'Ejercicio privado'),
    ('/plan/library', 'Sesiones de EntrenaOP'),
    (HomeShortcut.personalSessions.route, 'Tus sesiones'),
  ]) {
    testWidgets('$route pertenece a Biblioteca y conserva el enlace', (
      tester,
    ) async {
      final repository = _Exercises();
      _register(repository);
      addTearDown(sl.reset);
      final auth = _Auth();
      final router = AppRouter(auth);
      addTearDown(router.dispose);
      router.config.go(route);
      await tester.pumpWidget(_app(auth, router));
      await tester.pumpAndSettle();
      expect(
        router.config.routeInformationProvider.value.uri.toString(),
        route,
      );
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.destinations, hasLength(5));
      expect(bar.selectedIndex, 1);
      expect(find.text(content), findsOneWidget);
      if (route.contains('tab=personal') && route.contains('exercises')) {
        expect(find.text('Sentadilla de catálogo'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'el creador real de ejercicios vuelve a la colección y la recarga',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _Exercises();
      _register(repository);
      addTearDown(sl.reset);
      final auth = _Auth();
      final router = AppRouter(auth);
      addTearDown(router.dispose);
      router.config.go('/library');
      await tester.pumpWidget(_app(auth, router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ejercicios'));
      await tester.pumpAndSettle();
      final create = find.text('Crear ejercicio');
      await tester.ensureVisible(create);
      await tester.pumpAndSettle();
      await tester.tap(create);
      await tester.pumpAndSettle();
      expect(find.text('Crear ejercicio personal'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('personal-exercise-name')),
        'Mi remo',
      );
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('¿Salir sin guardar?'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Mi remo'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('personal-exercise-muscles')),
        'espalda',
      );
      final save = find.text('Guardar ejercicio');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(repository.created, 1);
      expect(find.text('Mi remo'), findsOneWidget);
      expect(
        router.config.routeInformationProvider.value.uri.toString(),
        '/library/exercises?tab=personal',
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'volver a pulsar Biblioteca recupera su portada desde una colección',
    (tester) async {
      _register(_Exercises());
      addTearDown(sl.reset);
      final auth = _Auth();
      final router = AppRouter(auth);
      addTearDown(router.dispose);
      router.config.go('/plan/library?tab=personal');
      await tester.pumpWidget(_app(auth, router));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Biblioteca'),
      );
      await tester.pumpAndSettle();
      expect(router.config.routeInformationProvider.value.uri.path, '/library');
      expect(find.text('Sesiones EntrenaOP'), findsOneWidget);
    },
  );
  testWidgets(
    'la sesión de un programa usa la vista dedicada y vuelve al programa',
    (tester) async {
      _register(_Exercises());
      addTearDown(sl.reset);
      final workouts = GuidedTestWorkouts();
      sl.registerSingleton<GuidedProgramRepository>(GuidedTestRepository());
      sl.registerSingleton<WorkoutRepository>(workouts);
      sl.registerSingleton(GetWorkoutTemplateUseCase(workouts));
      sl.registerSingleton(StartWorkoutExecutionUseCase(workouts));
      final auth = _Auth(), router = AppRouter(_Auth());
      addTearDown(router.dispose);
      router.config.go('/library/programs/program/session/0/0');
      await tester.pumpWidget(_app(auth, router));
      await tester.pumpAndSettle();
      expect(find.text('Vista de la sesión'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Ajustes de esta sesión'), findsOneWidget);
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(
        router.config.routeInformationProvider.value.uri.path,
        '/library/programs/program',
      );
      expect(tester.takeException(), isNull);
    },
  );
}

class _SilentWorkoutCues extends Fake implements WorkoutCueService {
  @override
  Future<void> prepare() async {}
}

Future<void> _registerGuestWelcome() async {
  SharedPreferences.setMockInitialValues({});
  sl.registerSingleton(
    GuestWelcomePreferences(await SharedPreferences.getInstance()),
  );
}

Widget _app(AuthCubit auth, AppRouter router) => BlocProvider<AuthCubit>.value(
  value: auth,
  child: MaterialApp.router(
    theme: EntrenaTheme.dark,
    routerConfig: router.config,
  ),
);

void _register(_Exercises repository, {_Workouts? workouts}) {
  sl.registerSingleton(GetExercisesUseCase(repository));
  sl.registerSingleton(CreateExerciseUseCase(repository));
  sl.registerSingleton(GetExerciseByIdUseCase(repository));
  sl.registerSingleton(UpdateExerciseUseCase(repository));
  final workoutRepository = workouts ?? _Workouts();
  sl.registerFactoryParam<WorkoutPreviewCubit, String, void>(
    (id, _) => WorkoutPreviewCubit(
      templateId: id,
      getWorkoutTemplate: GetWorkoutTemplateUseCase(workoutRepository),
      startExecution: StartWorkoutExecutionUseCase(workoutRepository),
    )..load(),
  );
  sl.registerFactory(
    () => WorkoutLibraryCubit(
      getPublicWorkouts: GetPublicWorkoutsUseCase(workoutRepository),
      getPersonalWorkouts: GetPersonalWorkoutsUseCase(workoutRepository),
      duplicatePersonalWorkout: DuplicatePersonalWorkoutUseCase(
        workoutRepository,
      ),
      archivePersonalWorkout: ArchivePersonalWorkoutUseCase(workoutRepository),
    )..load(),
  );
}

class _Auth implements AuthCubit {
  @override
  AuthState get state => AuthAuthenticated(
    user: UserEntity(
      id: 'me',
      email: 'me@example.test',
      role: 'free',
      createdAt: DateTime(2026),
    ),
  );
  @override
  Stream<AuthState> get stream => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Exercises implements ExerciseRepository {
  int created = 0;
  int updated = 0;
  bool failUpdate = false;
  final exercises = [
    _exercise('Sentadilla de catálogo', official: true),
    _exercise('Ejercicio privado'),
  ];
  @override
  Future<List<ExerciseEntity>> getExercises() async => List.of(exercises);
  @override
  Future<ExerciseEntity?> getExerciseById(String id) async =>
      exercises.where((e) => e.id == id).firstOrNull;
  @override
  Future<void> updateExercise(
    ExerciseEntity exercise, {
    ExerciseImageUpload? image,
    bool removeImage = false,
  }) async {
    if (failUpdate) throw Exception('Fallo simulado');
    updated++;
    exercises[exercises.indexWhere((e) => e.id == exercise.id)] = exercise;
  }

  @override
  Future<ExerciseEntity> createExercise(
    PersonalExerciseDraft draft, {
    ExerciseImageUpload? image,
  }) async {
    created++;
    final exercise = _exercise(draft.name);
    exercises.add(exercise);
    return exercise;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ExerciseEntity _exercise(
  String name, {
  bool official = false,
  String owner = 'me',
}) => ExerciseEntity(
  id: name,
  name: name,
  muscleGroups: const ['piernas'],
  equipment: const [],
  difficulty: 'inicial',
  exerciseType: 'repeticiones',
  isPublic: official,
  origin: official ? ExerciseOrigin.system : ExerciseOrigin.user,
  createdBy: official ? null : owner,
);

class _SwitchableAuth extends Cubit<AuthState> implements AuthCubit {
  _SwitchableAuth() : super(_stateFor('me'));
  void change(String userId) => emit(_stateFor(userId));
  static AuthState _stateFor(String userId) => AuthAuthenticated(
    user: UserEntity(
      id: userId,
      email: '$userId@example.invalid',
      role: 'free',
      createdAt: DateTime(2026),
    ),
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GuestPreparations extends Fake implements PreparationGoalRepository {
  @override
  Future<List<PreparationProgram>> getAvailablePrograms() async => const [
    PreparationProgram(
      id: 'fas_periodic_assessment',
      name: 'Evaluación TGCF 2027',
      kind: PreparationProgramKind.internalAssessment,
    ),
  ];
}

class _Workouts implements WorkoutRepository {
  _Workouts({this.guestData = false});

  final bool guestData;
  int starts = 0;

  @override
  Future<WorkoutTemplate?> getTemplateById(String id) async =>
      guestData ? guidedWorkoutFixture : null;
  @override
  Future<String> startExecution(String id) async {
    starts++;
    return 'unexpected-start';
  }

  @override
  Future<List<WorkoutTemplateSummary>> getPublicTemplates() async => [
    if (guestData)
      const WorkoutTemplateSummary(
        id: 'session',
        name: 'Push Press',
        description: null,
        estimatedDurationMinutes: 40,
        origin: WorkoutTemplateOrigin.system,
        version: 1,
      ),
  ];
  @override
  Future<List<WorkoutTemplateSummary>> getPersonalTemplates() async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
