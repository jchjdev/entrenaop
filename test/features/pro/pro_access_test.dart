import 'dart:async';

import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/pro/domain/pro_offer.dart';
import 'package:entrenaop/features/pro/presentation/pages/pro_pages.dart';
import 'package:entrenaop/features/pro/presentation/widgets/pro_access_widgets.dart';
import 'package:entrenaop/features/pro/presentation/widgets/pro_discovery_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/pro_access_fixture.dart';
import '../../helpers/performance_visual_review.dart';

import 'package:entrenaop/core/theme/entrena_theme.dart';

void main() {
  setUpAll(loadReviewFont);
  Map<String, dynamic> snapshot({String tier = 'free'}) => {
    'user_id': 'fixture',
    'tier': tier,
    'checked_at': '2026-10-10T12:00:00Z',
    'valid_until': tier == 'pro' ? '2026-11-10T12:00:00Z' : null,
    'source': tier == 'pro' ? 'development_manual' : null,
    'personal_exercises': 9,
    'personal_sessions': 5,
  };
  test('Free conserva recuentos superiores a su cuota después de caducar', () {
    final access = ProAccess.fromJson(snapshot());
    expect(access.isPro, false);
    expect(access.personalExercises, 9);
    expect(access.personalSessions, 5);
    expect(access.exerciseLimit, 8);
    expect(access.sessionLimit, 4);
  });
  test('Pro requiere vigencia comprobada y no tiene las cuotas Free', () {
    final access = ProAccess.fromJson(snapshot(tier: 'pro'));
    expect(access.isPro, true);
    expect(access.exerciseLimit, isNull);
    expect(access.sessionLimit, isNull);
    expect(
      () => ProAccess.fromJson({
        ...snapshot(tier: 'pro'),
        'valid_until': '2026-10-09T12:00:00Z',
      }),
      throwsFormatException,
    );
    expect(
      () => ProAccess.fromJson({...snapshot(tier: 'pro'), 'valid_until': null}),
      throwsFormatException,
    );
    expect(
      () => ProAccess.fromJson(snapshot(tier: 'admin')),
      throwsFormatException,
    );
  });
  test('solo un regalo administrativo admite Pro sin fecha de fin', () {
    final gift = ProAccess.fromJson({
      ...snapshot(tier: 'pro'),
      'source': 'administrative_gift',
      'valid_until': null,
    });
    expect(gift.isPro, true);
    expect(gift.validUntil, isNull);
    expect(gift.exerciseLimit, isNull);
    for (final source in ['revenuecat', 'development_manual', null]) {
      expect(
        () => ProAccess.fromJson({
          ...snapshot(tier: 'pro'),
          'source': source,
          'valid_until': null,
        }),
        throwsFormatException,
      );
    }
  });
  testWidgets('Pro incluido se distingue de una compra personal', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProSubscriptionPage(
          loadAccess: () async => ProAccess.fromJson({
            ...snapshot(tier: 'pro'),
            'source': 'trainer_client_plan',
            'trainer_pro_source': 'trainer_client_plan',
            'trainer_pro_valid_until': '2026-11-10T12:00:00Z',
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pro activo'), findsOneWidget);
    expect(
      find.textContaining('Incluido en tu servicio de preparación'),
      findsOneWidget,
    );
    expect(find.textContaining('Acceso de prueba'), findsNothing);
  });
  test('el importe confirmado es opcional y no modifica el derecho Pro', () {
    final response = {
      ...snapshot(tier: 'pro'),
      'source': 'revenuecat',
      'billing_environment': 'SANDBOX',
      'subscription': {
        'product_identifier': 'entrenaop_pro_military_annual',
        'store': 'app_store',
        'valid_until': '2026-11-10T12:00:00Z',
        'last_price_amount': 34.95,
        'last_price_currency': 'EUR',
      },
    };
    final access = ProAccess.fromJson(response);
    expect(access.isPro, isTrue);
    expect(access.subscription?.lastPriceAmount, 34.95);
    expect(access.subscription?.lastPriceCurrency, 'EUR');
    final missing = ProAccess.fromJson({
      ...response,
      'subscription': {
        ...(response['subscription'] as Map<String, Object>),
        'last_price_amount': null,
        'last_price_currency': null,
      },
    });
    expect(missing.isPro, isTrue);
    expect(missing.subscription?.lastPriceAmount, isNull);
    expect(ProAccess.fromJson(snapshot(tier: 'pro')).subscription, isNull);
  });
  testWidgets(
    'el regalo indefinido no se presenta como una suscripción ni una prueba temporal',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProSubscriptionPage(
            loadAccess: () async => ProAccess.fromJson({
              ...snapshot(tier: 'pro'),
              'source': 'administrative_gift',
              'valid_until': null,
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pro activo'), findsOneWidget);
      expect(find.textContaining('sin fecha de fin'), findsOneWidget);
      expect(find.textContaining('Suscripción de prueba'), findsNothing);
    },
  );
  testWidgets(
    'el periodo sandbox muestra hora local y explica su duración acelerada',
    (tester) async {
      final expiry = DateTime.utc(2026, 10, 13, 22, 1);
      final local = expiry.toLocal();
      await tester.pumpWidget(
        MaterialApp(
          home: ProSubscriptionPage(
            loadAccess: () async => ProAccess.fromJson({
              ...snapshot(tier: 'pro'),
              'source': 'revenuecat',
              'billing_environment': 'SANDBOX',
              'valid_until': expiry.toIso8601String(),
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'a las ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')} (hora local)',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('los periodos se aceleran'), findsOneWidget);
      expect(find.text('Pro activo'), findsOneWidget);
    },
  );
  test('solo códigos comerciales conocidos abren la oferta', () {
    expect(
      ProAccessDenied.fromDetails('free_exercise_limit')?.restriction,
      ProRestriction.exercises,
    );
    expect(
      ProAccessDenied.fromDetails('free_session_limit')?.restriction,
      ProRestriction.sessions,
    );
    expect(
      ProAccessDenied.fromDetails('pro_required')?.restriction,
      ProRestriction.adaptiveProgram,
    );
    expect(ProAccessDenied.fromDetails('42501'), isNull);
  });
  Future<void> mount(WidgetTester tester, Widget child) async {
    if (capturePerformanceReview) {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
    }
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('review-boundary'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: EntrenaTheme.dark,
          home: Scaffold(body: child),
        ),
      ),
    );
  }

  for (final pro in [false, true]) {
    testWidgets('la oferta con acceso $pro no invita a cambiar un Pro a Free', (
      tester,
    ) async {
      final repository = ProAccessFixture(isPro: pro);
      await mount(tester, ProOfferPage(loadAccess: repository.load));
      await tester.pumpAndSettle();
      expect(find.text('Ya tienes Pro'), pro ? findsOneWidget : findsNothing);
      expect(find.text('Seguir con Free'), pro ? findsNothing : findsOneWidget);
      expect(
        find.text('El mismo Pro. Elige cómo pagar.'),
        pro ? findsNothing : findsOneWidget,
      );
      await capturePerformanceWidget(
        tester,
        pro ? 'pro-oferta-cuenta-activa' : 'pro-oferta-cuenta-free',
      );
    });
    testWidgets('el acceso $pro protege incluso la URL directa del programa', (
      tester,
    ) async {
      final repository = ProAccessFixture(isPro: pro);
      await mount(
        tester,
        ProAccessGate(
          load: repository.load,
          child: const Text('Configuración real'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Configuración real'),
        pro ? findsOneWidget : findsNothing,
      );
      expect(find.byType(ProOfferPage), pro ? findsNothing : findsOneWidget);
    });
    testWidgets('Mi suscripción muestra el estado $pro del servidor', (
      tester,
    ) async {
      final repository = ProAccessFixture(isPro: pro);
      await mount(tester, ProSubscriptionPage(loadAccess: repository.load));
      await tester.pumpAndSettle();
      expect(find.text(pro ? 'Pro activo' : 'Cuenta Free'), findsOneWidget);
      expect(find.text('Conocer Pro'), pro ? findsNothing : findsOneWidget);
      if (pro) {
        expect(
          find.textContaining('No es una suscripción de pago'),
          findsOneWidget,
        );
      }
      await capturePerformanceWidget(
        tester,
        pro ? 'pro-acceso-activo' : 'pro-acceso-free',
      );
    });
  }
  testWidgets('carga y error de verificación no se interpretan como Free', (
    tester,
  ) async {
    final pending = Completer<ProAccess>();
    var attempt = 0;
    Future<ProAccess> load() =>
        attempt++ == 0 ? pending.future : ProAccessFixture(isPro: true).load();
    await mount(
      tester,
      ProAccessGate(load: load, child: const Text('Configuración real')),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ProOfferPage), findsNothing);
    pending.completeError(StateError('Sin conexión'));
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.byType(ProOfferPage), findsNothing);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Configuración real'), findsOneWidget);
  });
  testWidgets(
    'una oferta sin acceso comprobado permite reintentar sin mostrar Free',
    (tester) async {
      final pending = Completer<ProAccess>();
      var attempt = 0;
      Future<ProAccess> load() => attempt++ == 0
          ? pending.future
          : ProAccessFixture(isPro: true).load();
      await mount(tester, ProOfferPage(loadAccess: load));
      await tester.pump();
      expect(find.text('Seguir con Free'), findsNothing);
      pending.completeError(StateError('Sin conexión'));
      await tester.pumpAndSettle();
      expect(find.text('Seguir con Free'), findsNothing);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Ya tienes Pro'), findsOneWidget);
    },
  );
  testWidgets(
    'la oferta de una cuenta Pro continúa en su preparación de origen',
    (tester) async {
      final repository = ProAccessFixture(isPro: true);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => ProOfferPage(
              loadAccess: repository.load,
              offerContext: const ProOfferContext(goalId: 'goal'),
            ),
          ),
          GoRoute(
            path: '/plan/goal/goal/training',
            builder: (_, _) => const Scaffold(body: Text('Programa')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar con mi preparación'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/plan/goal/goal/training');
    },
  );
  testWidgets(
    'el acceso Pro contextual abre configuración sin volver a pagar',
    (tester) async {
      final repository = ProAccessFixture(isPro: true);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: ProDiscoveryCard(
                loadAccess: repository.load,
                offerContext: const ProOfferContext(goalId: 'goal'),
              ),
            ),
          ),
          GoRoute(
            path: '/plan/goal/goal/training',
            builder: (_, _) => const Scaffold(body: Text('Programa')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Configurar mi plan'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/plan/goal/goal/training');
    },
  );
}
