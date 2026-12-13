import 'package:entrenaop/core/navigation/app_shell.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/guided_programs/domain/guided_program_repository.dart';
import 'package:entrenaop/features/library/presentation/library_hub_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/performance_visual_review.dart';
import '../../support/guided_program_fixture.dart';

void main() {
  setUpAll(loadReviewFont);
  testWidgets(
    'las tarjetas y acciones de invitado coinciden con la Biblioteca con cuenta',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      final layout = <String, Rect>{};
      for (final guest in [false, true]) {
        final router = _shellRouter(
          guided: GuidedTestRepository(),
          guest: guest,
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            key: ValueKey(guest),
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
        for (final (tab, official, personal, explore, browse, create) in [
          (
            'Sesiones',
            'Sesiones EntrenaOP',
            'Mis sesiones',
            'Explorar sesiones',
            'Ver las mías',
            'Crear sesión',
          ),
          (
            'Ejercicios',
            'Ejercicios EntrenaOP',
            'Mis ejercicios',
            'Explorar ejercicios',
            'Ver los míos',
            'Crear ejercicio',
          ),
        ]) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();
          final positions = <String, Rect>{
            for (final title in [official, personal])
              title: tester.getRect(
                find.ancestor(
                  of: find.text(title),
                  matching: find.byType(EntrenaCard),
                ),
              ),
            for (final action in [explore, browse, create])
              action: tester.getRect(find.text(action).hitTestable()),
          };
          if (guest) {
            expect(positions, {
              for (final key in positions.keys) key: layout[key],
            });
          } else {
            layout.addAll(positions);
          }
        }
      }
      expect(tester.takeException(), isNull);
    },
  );

  for (final (size, sideBySide) in [
    (const Size(768, 1024), true),
    (const Size(1024, 768), true),
    (const Size(507, 1024), false),
  ]) {
    testWidgets('las tarjetas quedan compactas en tablet a $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = _shellRouter(guided: GuidedTestRepository());
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: EntrenaTheme.dark,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Programas').hitTestable(), findsOneWidget);

      for (final (tab, official, personal, browse, create) in [
        (
          'Sesiones',
          'Sesiones EntrenaOP',
          'Mis sesiones',
          'Explorar sesiones',
          'Crear sesión',
        ),
        (
          'Ejercicios',
          'Ejercicios EntrenaOP',
          'Mis ejercicios',
          'Explorar ejercicios',
          'Crear ejercicio',
        ),
      ]) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        final cards = [
          for (final title in [official, personal])
            tester.getRect(
              find.ancestor(
                of: find.text(title),
                matching: find.byType(EntrenaCard),
              ),
            ),
        ];
        expect(cards.first.height, lessThan(220));
        expect(cards.last.height, lessThan(220));
        expect(cards.first.height, cards.last.height);
        if (sideBySide) {
          expect(cards.first.top, cards.last.top);
          expect(cards.first.right, lessThan(cards.last.left));
        } else {
          expect(cards.first.left, cards.last.left);
          expect(cards.first.bottom, lessThan(cards.last.top));
        }
        expect(find.text(browse).hitTestable(), findsOneWidget);
        expect(find.text(create).hitTestable(), findsOneWidget);
        await capturePerformanceWidget(
          tester,
          'biblioteca-tablet-${tab.toLowerCase()}-${size.width.toInt()}',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
  for (final size in [const Size(390, 844), const Size(412, 915)]) {
    testWidgets('las dos tarjetas caben sin scroll con navegación a $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      final router = _shellRouter(guided: GuidedTestRepository());
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          debugShowCheckedModeBanner: false,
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
      for (final (tab, official, personal, browse, create) in [
        (
          'Sesiones',
          'Sesiones EntrenaOP',
          'Mis sesiones',
          'Ver las mías',
          'Crear sesión',
        ),
        (
          'Ejercicios',
          'Ejercicios EntrenaOP',
          'Mis ejercicios',
          'Ver los míos',
          'Crear ejercicio',
        ),
      ]) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(find.text(browse).hitTestable(), findsOneWidget);
        expect(find.text(create).hitTestable(), findsOneWidget);
        final cardHeights = [
          for (final title in [official, personal])
            tester
                .getSize(
                  find.ancestor(
                    of: find.text(title),
                    matching: find.byType(EntrenaCard),
                  ),
                )
                .height,
        ];
        expect(cardHeights.first, cardHeights.last, reason: tab);
        for (final scroll in tester.stateList<ScrollableState>(
          find.byType(Scrollable),
        )) {
          if (scroll.position.axis == Axis.vertical) {
            expect(
              scroll.position.maxScrollExtent,
              lessThanOrEqualTo(.5),
              reason: tab,
            );
          }
        }
        if (capturePerformanceReview) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pumpAndSettle();
        }
        await capturePerformanceWidget(
          tester,
          'biblioteca-${tab.toLowerCase()}-${size.width.toInt()}',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
  for (final size in [const Size(320, 780), const Size(1100, 850)]) {
    testWidgets('Biblioteca cambia de contenido sin bajar a ${size.width}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(theme: EntrenaTheme.dark, home: const LibraryHubPage()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sesiones EntrenaOP').hitTestable(), findsOneWidget);
      expect(find.text('Mis sesiones'), findsOneWidget);
      expect(find.text('Explorar ejercicios').hitTestable(), findsNothing);

      await tester.tap(find.text('Ejercicios'));
      await tester.pumpAndSettle();
      expect(find.text('Ejercicios EntrenaOP').hitTestable(), findsOneWidget);
      expect(find.text('Mis ejercicios'), findsOneWidget);
      expect(find.text('Explorar sesiones').hitTestable(), findsNothing);
      await tester.ensureVisible(find.text('Crear ejercicio'));
      expect(find.text('Crear ejercicio').hitTestable(), findsOneWidget);

      await tester.tap(find.text('Sesiones'));
      await tester.pumpAndSettle();
      expect(find.text('Sesiones EntrenaOP').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('deslizar cambia entre sesiones y ejercicios', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: EntrenaTheme.dark, home: const LibraryHubPage()),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byType(TabBarView), const Offset(-600, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Ejercicios EntrenaOP').hitTestable(), findsOneWidget);
    await tester.fling(find.byType(TabBarView), const Offset(600, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Sesiones EntrenaOP').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cabe en móvil con el texto ampliado al doble', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: EntrenaTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const LibraryHubPage(),
      ),
    );
    await tester.pumpAndSettle();
    final vertical = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Crear sesión'),
      150,
      scrollable: vertical,
    );
    await tester.ensureVisible(find.text('Ejercicios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ejercicios'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Crear ejercicio'),
      150,
      scrollable: vertical,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('cada tarjeta abre su colección, incluida la personal', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
    );
    await tester.pumpAndSettle();
    final cases = [
      ('Sesiones', 'Explorar sesiones', '/plan/library', ''),
      ('Sesiones', 'Ver las mías', '/plan/library', 'personal'),
      ('Ejercicios', 'Explorar ejercicios', '/library/exercises', ''),
      ('Ejercicios', 'Ver los míos', '/library/exercises', 'personal'),
    ];
    for (final (section, label, path, tab) in cases) {
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();
      final finder = find.text(label).first;
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, path);
      expect(
        router.routeInformationProvider.value.uri.queryParameters['tab'] ?? '',
        tab,
      );
      router.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
    'crear sesión ofrece ambos editores y guardar abre Mis sesiones',
    (tester) async {
      final router = _router();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Crear sesión'));
      await tester.tap(find.text('Crear sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Fuerza y acondicionamiento'), findsOneWidget);
      expect(find.text('Carrera'), findsOneWidget);
      await tester.tap(find.text('Carrera'));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/plan/library/new-running',
      );
      await tester.tap(find.text('Guardar ejemplo'));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/plan/library?tab=personal',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('guardar un ejercicio abre Mis ejercicios; cancelar no navega', (
    tester,
  ) async {
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: EntrenaTheme.dark, routerConfig: router),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ejercicios'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Crear ejercicio'));
    await tester.tap(find.text('Crear ejercicio'));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/library');
    await tester.ensureVisible(find.text('Crear ejercicio'));
    await tester.tap(find.text('Crear ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar ejemplo'));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.toString(),
      '/library/exercises?tab=personal',
    );
  });
}

GoRouter _shellRouter({GuidedProgramRepository? guided, bool guest = false}) =>
    GoRouter(
      initialLocation: '/library',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => RepaintBoundary(
            key: const ValueKey('review-boundary'),
            child: AppShell(navigationShell: shell),
          ),
          branches: [
            for (final path in [
              '/home',
              '/plan',
              '/library',
              '/evolution',
              '/profile',
            ])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (_, _) => path == '/library'
                        ? LibraryHubPage(
                            guided: guided,
                            guestLibrary: guest ? '/explorar/biblioteca' : null,
                            onGuestOpenPersonal: guest ? (_) {} : null,
                            onGuestCreateExercise: guest ? () {} : null,
                            onGuestCreateSession: guest ? () {} : null,
                          )
                        : const Scaffold(),
                  ),
                ],
              ),
          ],
        ),
      ],
    );

GoRouter _router() {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    initialLocation: '/library',
    routes: [
      GoRoute(path: '/library', builder: (_, _) => const LibraryHubPage()),
      GoRoute(
        path: '/plan/library',
        builder: (_, _) => const Scaffold(body: Text('Colección de sesiones')),
      ),
      GoRoute(
        path: '/library/exercises',
        builder: (_, _) =>
            const Scaffold(body: Text('Colección de ejercicios')),
      ),
      for (final path in [
        '/plan/library/new',
        '/plan/library/new-running',
        '/library/exercises/new',
      ])
        GoRoute(
          path: path,
          builder: (context, _) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => context.pop('created'),
                child: const Text('Guardar ejemplo'),
              ),
            ),
          ),
        ),
    ],
  );
}
