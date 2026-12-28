import 'pro_contract_fixture.dart';

import 'dart:async';

import 'package:entrenaop/features/pro/data/revenuecat_pro_purchase_repository.dart';
import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/pro/domain/pro_offer.dart';
import 'package:entrenaop/features/pro/domain/pro_purchases.dart';
import 'package:entrenaop/features/pro/presentation/bloc/pro_purchase_cubit.dart';
import 'package:entrenaop/features/pro/presentation/widgets/pro_purchase_panel.dart';
import 'package:entrenaop/features/pro/presentation/widgets/pro_access_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:entrenaop/core/di/injection_container.dart';
import 'package:entrenaop/core/router/app_router.dart';
import 'package:entrenaop/core/router/material_app_route.dart';
import 'package:entrenaop/features/pro/presentation/pages/pro_pages.dart';
import 'package:entrenaop/features/auth/domain/entities/auth_session_change.dart';
import 'package:entrenaop/features/auth/domain/entities/user_entity.dart';
import 'package:entrenaop/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../support/account_auth_fixture.dart';

const configuration = ProPurchaseConfiguration(
  key: 'test_fixture',
  development: true,
  debug: true,
  mobile: true,
);
ProAccess access({bool pro = true, String user = 'a'}) => ProAccess(
  userId: user,
  isPro: pro,
  checkedAt: DateTime.utc(2026, 10, 13),
  validUntil: pro ? DateTime.utc(2026, 11, 13) : null,
  personalExercises: 0,
  personalSessions: 0,
  source: pro ? 'revenuecat' : null,
  billingEnvironment: pro ? 'SANDBOX' : null,
);
final catalogProducts = [
  for (final period in ProBillingPeriod.values)
    ProStoreProduct(
      period: period,
      identifier: period.name,
      price: period == ProBillingPeriod.annual ? 29.99 : 3.99,
      priceLabel: period == ProBillingPeriod.annual
          ? '29,99 US\$'
          : '3,99 US\$',
      currencyCode: 'USD',
    ),
];

class Store extends ProStoreGateway {
  int purchases = 0, restorations = 0;
  final identities = <String>[];
  Completer<void>? pending;
  Completer<bool>? activeCheck;
  PlatformException? error;
  bool active = false;
  @override
  Future<void> identify(String userId) async {
    identities.add(userId);
  }

  @override
  Future<List<ProStoreProduct>> products() async => catalogProducts;
  @override
  Future<bool> hasActivePro() async =>
      activeCheck == null ? active : await activeCheck!.future;
  @override
  Future<void> purchase(ProBillingPeriod period) async {
    purchases++;
    if (error != null) throw error!;
    if (pending != null) await pending!.future;
  }

  @override
  Future<void> restore() async {
    restorations++;
  }
}

class _AppleStoreForPurchase extends RevenueCatStoreGateway {
  _AppleStoreForPurchase(super.configuration);
  int purchases = 0;

  @override
  Future<void> identify(String userId) async {}

  @override
  Future<bool> hasActivePro() async => false;

  @override
  Future<void> purchase(ProBillingPeriod period) async {
    purchases++;
  }
}

class _ManagePurchases
    implements ProPurchaseRepository, ProSubscriptionManagement {
  @override
  final contracts = ContractFixture();
  int openings = 0;
  int synchronizations = 0;
  Future<ProAccess> Function()? synchronizedAccess;
  @override
  bool get enabled => true;
  @override
  bool get managementEnabled => true;
  @override
  String get unavailableMessage => '';
  @override
  Future<void> manageSubscription() async {
    openings++;
  }

  @override
  Future<List<ProStoreProduct>> products() async => catalogProducts;
  @override
  Future<ProAccess> purchase(ProBillingPeriod period) async => access();
  @override
  Future<ProAccess> restore() async => access();
  @override
  Future<ProAccess> synchronize() async {
    synchronizations++;
    return synchronizedAccess == null ? access() : synchronizedAccess!();
  }
}

class _SandboxRefundPurchases extends _ManagePurchases
    implements ProSandboxRefund {
  int requests = 0;
  @override
  bool get sandboxRefundEnabled => true;
  @override
  Future<bool> requestSandboxRefund() async {
    requests++;
    return true;
  }
}

void main() {
  testWidgets(
    'la compra de Apple comprueba ambos grupos incluso con otra cuenta de EntrenaOP',
    (tester) async {
      const apple = ProPurchaseConfiguration(
        key: 'appl_fixture',
        development: true,
        debug: true,
        mobile: true,
        nativeStore: ProNativeStore.apple,
      );
      const channel = MethodChannel('es.entrenaop/subscriptions');
      final messenger = tester.binding.defaultBinaryMessenger;
      bool? active = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'hasActiveAppleSubscription');
        expect(
          call.arguments,
          containsAll([
            'entrenaop_pro_monthly',
            'entrenaop_pro_annual',
            'entrenaop_pro_military_annual',
            'entrenaop_pro_military_annual_apple',
          ]),
        );
        return active;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final store = _AppleStoreForPurchase(apple);
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: apple,
        store: store,
        owner: () => 'a',
        confirm: (_) async => access(),
      );
      await expectLater(
        repository.purchase(ProBillingPeriod.monthly),
        throwsA(isA<ProPurchaseException>()),
      );
      expect(store.purchases, 0);
      active = null;
      await expectLater(
        repository.purchase(ProBillingPeriod.annual),
        throwsA(isA<ProPurchaseException>()),
      );
      expect(store.purchases, 0);
      active = false;
      expect(
        (await repository.purchase(ProBillingPeriod.annual)).isPro,
        isTrue,
      );
      expect(store.purchases, 1);
    },
  );

  testWidgets(
    'una beta Apple exige Sandbox verificado antes de iniciar el SDK',
    (tester) async {
      const beta = ProPurchaseConfiguration(
        key: 'appl_fixture',
        development: true,
        debug: false,
        mobile: true,
        nativeStore: ProNativeStore.apple,
        appleSandboxDistribution: true,
      );
      expect(beta.enabled, isTrue);
      const native = MethodChannel('es.entrenaop/subscriptions');
      const sdk = MethodChannel('purchases_flutter');
      final messenger = tester.binding.defaultBinaryMessenger;
      var sandbox = false;
      var sdkCalls = 0;
      messenger.setMockMethodCallHandler(native, (call) async {
        expect(call.method, 'isVerifiedSandbox');
        return sandbox;
      });
      messenger.setMockMethodCallHandler(sdk, (_) async {
        sdkCalls++;
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(native, null);
        messenger.setMockMethodCallHandler(sdk, null);
      });
      final gateway = RevenueCatStoreGateway(beta);
      await expectLater(
        gateway.identify('athlete'),
        throwsA(isA<ProPurchaseException>()),
      );
      expect(sdkCalls, 0);
      sandbox = true;
      await gateway.identify('athlete');
      expect(sdkCalls, greaterThan(0));
    },
  );

  testWidgets(
    'la devolución de prueba comprueba la compra Sandbox de Apple antes de abrir la hoja',
    (tester) async {
      const sdk = MethodChannel('purchases_flutter');
      final messenger = tester.binding.defaultBinaryMessenger;
      var sandbox = true;
      var sheetOpenings = 0;
      messenger.setMockMethodCallHandler(sdk, (call) async {
        switch (call.method) {
          case 'invalidateCustomerInfoCache':
            return null;
          case 'beginRefundRequestForEntitlement':
            expect(call.arguments, {'entitlementIdentifier': 'pro'});
            sheetOpenings++;
            return 0;
          case 'getCustomerInfo':
            final entitlement = {
              'identifier': 'pro',
              'isActive': true,
              'willRenew': true,
              'latestPurchaseDate': '2026-12-20T12:00:00Z',
              'originalPurchaseDate': '2026-12-20T12:00:00Z',
              'productIdentifier': 'entrenaop_pro_monthly',
              'isSandbox': sandbox,
              'store': 'APP_STORE',
            };
            return {
              'entitlements': {
                'all': {'pro': entitlement},
                'active': {'pro': entitlement},
              },
              'allPurchaseDates': {},
              'activeSubscriptions': ['entrenaop_pro_monthly'],
              'allPurchasedProductIdentifiers': ['entrenaop_pro_monthly'],
              'nonSubscriptionTransactions': [],
              'firstSeen': '2026-12-20T12:00:00Z',
              'originalAppUserId': 'athlete',
              'allExpirationDates': {},
              'requestDate': '2026-12-20T12:05:00Z',
            };
          default:
            throw StateError(call.method);
        }
      });
      addTearDown(() => messenger.setMockMethodCallHandler(sdk, null));
      final gateway = RevenueCatStoreGateway(
        const ProPurchaseConfiguration(
          key: 'appl_fixture',
          development: true,
          debug: true,
          mobile: true,
          nativeStore: ProNativeStore.apple,
        ),
      );
      expect(await gateway.requestSandboxRefund(() {}), true);
      sandbox = false;
      await expectLater(
        gateway.requestSandboxRefund(() {}),
        throwsA(isA<ProPurchaseException>()),
      );
      expect(sheetOpenings, 1);
    },
  );

  testWidgets(
    'solicitar devolución muestra la recepción y conserva Pro hasta confirmación del servidor',
    (tester) async {
      final purchases = _SandboxRefundPurchases();
      final now = DateTime.utc(2026, 12, 21);
      final expiry = now.add(const Duration(hours: 1));
      await tester.pumpWidget(
        MaterialApp(
          home: ProSubscriptionPage(
            purchases: purchases,
            loadAccess: () async => ProAccess(
              userId: 'athlete',
              isPro: true,
              checkedAt: now,
              validUntil: expiry,
              personalExercises: 0,
              personalSessions: 0,
              source: 'revenuecat',
              billingEnvironment: 'SANDBOX',
              subscription: ProSubscriptionDetails(
                productIdentifier: 'entrenaop_pro_monthly',
                store: 'app_store',
                validUntil: expiry,
                lastPriceAmount: 3.99,
                lastPriceCurrency: 'EUR',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final refund = find.text('Solicitar devolución de prueba');
      await tester.ensureVisible(refund);
      await tester.tap(refund);
      await tester.pumpAndSettle();
      expect(purchases.requests, 1);
      expect(find.text('Pro activo'), findsOneWidget);
      expect(
        find.textContaining('Solicitud recibida por Apple'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'la compra consulta el estado de tienda tras invalidar la caché',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      const sdk = MethodChannel('purchases_flutter');
      final calls = <String>[];
      var cacheInvalidated = false;
      final previous = {
        'identifier': 'pro',
        'isActive': true,
        'willRenew': false,
        'latestPurchaseDate': '2026-12-20T12:00:00Z',
        'originalPurchaseDate': '2026-12-20T12:00:00Z',
        'productIdentifier': 'entrenaop_pro_monthly',
        'isSandbox': true,
        'store': 'PLAY_STORE',
      };
      messenger.setMockMethodCallHandler(sdk, (call) async {
        calls.add(call.method);
        if (call.method == 'invalidateCustomerInfoCache') {
          cacheInvalidated = true;
          return null;
        }
        expect(call.method, 'getCustomerInfo');
        return {
          'entitlements': {
            'all': {'pro': previous},
            'active': cacheInvalidated ? {} : {'pro': previous},
          },
          'allPurchaseDates': {},
          'activeSubscriptions': cacheInvalidated
              ? []
              : ['entrenaop_pro_monthly'],
          'allPurchasedProductIdentifiers': ['entrenaop_pro_monthly'],
          'nonSubscriptionTransactions': [],
          'firstSeen': '2026-12-20T12:00:00Z',
          'originalAppUserId': 'athlete',
          'allExpirationDates': {},
          'requestDate': '2026-12-20T12:05:00Z',
        };
      });
      addTearDown(() => messenger.setMockMethodCallHandler(sdk, null));
      final gateway = RevenueCatStoreGateway(configuration);
      expect(await gateway.hasActivePro(), false);
      cacheInvalidated = false;
      expect(await gateway.activeProProductIdentifier(), isNull);
      expect(calls, [
        'invalidateCustomerInfoCache',
        'getCustomerInfo',
        'invalidateCustomerInfoCache',
        'getCustomerInfo',
      ]);
    },
  );

  for (final delayed in [false, true]) {
    testWidgets(
      'Mi suscripción se actualiza al volver de comprar (retardo: $delayed)',
      (tester) async {
        var confirmed = false;
        final checkedAt = DateTime.utc(2026, 12, 20);
        Future<ProAccess> load() async => ProAccess(
          userId: 'athlete',
          isPro: confirmed,
          checkedAt: checkedAt,
          validUntil: confirmed
              ? checkedAt.add(const Duration(hours: 1))
              : null,
          source: confirmed ? 'revenuecat' : null,
          billingEnvironment: confirmed ? 'SANDBOX' : null,
          personalExercises: 2,
          personalSessions: 19,
          subscription: confirmed
              ? ProSubscriptionDetails(
                  productIdentifier: delayed
                      ? ProPurchaseConfiguration.appleMilitaryAnnualProduct
                      : ProPurchaseConfiguration.militaryAnnualProduct,
                  store: 'app_store',
                  validUntil: checkedAt.add(const Duration(hours: 1)),
                  lastPriceAmount: 34.95,
                  lastPriceCurrency: 'EUR',
                )
              : null,
        );
        final router = GoRouter(
          initialLocation: '/pro/subscription',
          routes: [
            GoRoute(
              path: '/pro/subscription',
              builder: (_, _) => ProSubscriptionPage(loadAccess: load),
            ),
            GoRoute(
              path: '/pro',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () {
                    confirmed = !delayed;
                    context.pop();
                  },
                  child: const Text('Volver de la compra'),
                ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        expect(find.text('Cuenta Free'), findsOneWidget);
        await tester.ensureVisible(find.text('Conocer Pro'));
        await tester.tap(find.text('Conocer Pro'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Volver de la compra'));
        await tester.pumpAndSettle();
        if (delayed) {
          expect(find.text('Cuenta Free'), findsOneWidget);
          confirmed = true;
          await tester.pump(const Duration(seconds: 4));
          await tester.pumpAndSettle();
        }
        expect(find.text('Pro activo'), findsOneWidget);
        expect(find.text('Cuenta Free'), findsNothing);
        expect(find.text('Anual · tarifa especial'), findsOneWidget);
        expect(find.textContaining(RegExp(r'34[,.]95')), findsOneWidget);
        expect(find.text('Sesiones propias: 19'), findsOneWidget);
      },
    );
  }

  testWidgets('la gestión de prueba en iPhone ofrece la ruta de Sandbox', (
    tester,
  ) async {
    final purchases = _ManagePurchases();
    await tester.pumpWidget(
      MaterialApp(
        home: ProSubscriptionPage(
          loadAccess: () async => access(),
          purchases: purchases,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final help = find.text('¿No ves tu suscripción de prueba?');
    await tester.ensureVisible(help);
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cuenta Sandbox → Gestionar'), findsOneWidget);
    expect(purchases.openings, 0);
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Mi suscripción abre la gestión y vuelve a Free al caducar', (
    tester,
  ) async {
    final purchases = _ManagePurchases();
    var pro = true;
    final checkedAt = DateTime.utc(2026, 12, 20);
    Future<ProAccess> load() async => ProAccess(
      userId: 'athlete',
      isPro: pro,
      checkedAt: checkedAt,
      validUntil: pro ? checkedAt.add(const Duration(seconds: 30)) : null,
      source: pro ? 'revenuecat' : null,
      billingEnvironment: pro ? 'SANDBOX' : null,
      personalExercises: 9,
      personalSessions: 5,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ProSubscriptionPage(loadAccess: load, purchases: purchases),
      ),
    );
    await tester.pumpAndSettle();
    final manage = find.text('Gestionar o cancelar suscripción');
    await tester.ensureVisible(manage);
    await tester.tap(manage);
    await tester.pumpAndSettle();
    expect(purchases.openings, 1);
    expect(find.text('Pro activo'), findsOneWidget);
    pro = false;
    await tester.pump(const Duration(seconds: 32));
    await tester.pumpAndSettle();
    expect(find.text('Cuenta Free'), findsOneWidget);
    expect(manage, findsOneWidget);
    expect(find.text('Ejercicios propios: 9/8'), findsOneWidget);
  });

  testWidgets('comprueba una renovación tardía tras vencer la cobertura real', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final start = DateTime.utc(2026, 12, 20);
    var checkedAt = start;
    var expiry = start.add(const Duration(seconds: 30));
    Future<ProAccess> load() async => ProAccess(
      userId: 'athlete',
      isPro: expiry.isAfter(checkedAt),
      checkedAt: checkedAt,
      validUntil: expiry.isAfter(checkedAt) ? expiry : null,
      source: expiry.isAfter(checkedAt) ? 'revenuecat' : null,
      personalExercises: 9,
      personalSessions: 5,
    );
    final purchases = _ManagePurchases()..synchronizedAccess = load;
    await tester.pumpWidget(
      MaterialApp(
        home: ProSubscriptionPage(loadAccess: load, purchases: purchases),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pro activo'), findsOneWidget);

    checkedAt = start.add(const Duration(seconds: 32));
    await tester.pump(const Duration(seconds: 32));
    await tester.pumpAndSettle();
    expect(purchases.synchronizations, 1);
    expect(find.text('Cuenta Free'), findsOneWidget);

    checkedAt = start.add(const Duration(seconds: 40));
    expiry = start.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Pro activo'), findsOneWidget);
    expect(purchases.synchronizations, 1);
  });

  testWidgets(
    'la gestión abre la tienda de origen, incluso desde otro sistema',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      const sdk = MethodChannel('purchases_flutter');
      const native = MethodChannel('es.entrenaop/subscriptions');
      final entitlement = {
        'identifier': 'pro',
        'isActive': true,
        'willRenew': true,
        'latestPurchaseDate': '2026-12-20T12:00:00Z',
        'originalPurchaseDate': '2026-12-20T12:00:00Z',
        'productIdentifier': 'entrenaop_pro_annual',
        'isSandbox': true,
        'store': 'APP_STORE',
      };
      messenger.setMockMethodCallHandler(sdk, (call) async {
        expect(call.method, 'getCustomerInfo');
        return {
          'entitlements': {
            'all': {'pro': entitlement},
            'active': {'pro': entitlement},
          },
          'allPurchaseDates': {},
          'activeSubscriptions': ['entrenaop_pro_annual'],
          'allPurchasedProductIdentifiers': ['entrenaop_pro_annual'],
          'nonSubscriptionTransactions': [],
          'firstSeen': '2026-12-20T12:00:00Z',
          'originalAppUserId': 'athlete',
          'allExpirationDates': {},
          'requestDate': '2026-12-20T12:00:00Z',
          'managementURL': 'https://apps.apple.com/account/subscriptions',
        };
      });
      var shown = 0;
      messenger.setMockMethodCallHandler(native, (call) async {
        expect(call.method, 'manage');
        shown++;
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(sdk, null);
        messenger.setMockMethodCallHandler(native, null);
      });
      final opened = <Uri>[];
      final gateway = RevenueCatStoreGateway(
        const ProPurchaseConfiguration(
          key: 'appl_fixture',
          development: true,
          debug: true,
          mobile: true,
          nativeStore: ProNativeStore.apple,
        ),
        openManagementUrl: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      await gateway.manageSubscription(() {});
      expect(shown, 1);
      await expectLater(
        gateway.manageSubscription(() {
          throw const ProPurchaseException('Cuenta distinta');
        }),
        throwsA(isA<ProPurchaseException>()),
      );
      expect(shown, 1);
      expect(opened, isEmpty);
      entitlement['store'] = 'PLAY_STORE';
      await gateway.manageSubscription(() {});
      expect(shown, 1);
      expect(opened.single.host, 'play.google.com');
      expect(
        opened.single.queryParameters['package'],
        'com.entrenaOp.entrenaop',
      );
    },
  );

  testWidgets(
    'una confirmación sin respuesta termina pendiente con un único intento de compra',
    (tester) async {
      final store = Store();
      final unanswered = Completer<ProAccess>();
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => 'a',
        confirm: (_) => unanswered.future,
        waitBeforeConfirmationRetry: () async {},
      );
      final cubit = ProPurchaseCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final operation = cubit.buy(ProBillingPeriod.annual, acceptedBy: 'a');
      await tester.pump();
      for (var attempt = 0; attempt < 3; attempt++) {
        await tester.pump(const Duration(seconds: 12));
      }
      await operation;
      expect(cubit.state.phase, ProPurchasePhase.pending);
      expect(store.purchases, 1);
    },
  );
  test(
    'una anual con confirmación tardía activa Pro sin restaurar ni recomprar',
    () async {
      final store = Store();
      var confirmations = 0;
      var waits = 0;
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => 'a',
        confirm: (_) async => access(pro: ++confirmations >= 2),
        waitBeforeConfirmationRetry: () async {
          waits++;
        },
      );
      expect((await repository.purchase(ProBillingPeriod.annual)).isPro, true);
      expect(confirmations, 2);
      expect(waits, 1);
      expect(store.purchases, 1);
      expect(store.restorations, 0);
    },
  );
  test('un fallo transitorio después de comprar se vuelve a comprobar sin pagar otra vez', () async {
    final store = Store();
    var confirmations = 0;
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: store,
      owner: () => 'a',
      confirm: (_) async {
        if (++confirmations == 1) {
          throw StateError('Confirmación temporalmente no disponible');
        }
        return access();
      },
      waitBeforeConfirmationRetry: () async {},
    );
    expect((await repository.purchase(ProBillingPeriod.monthly)).isPro, true);
    expect(store.purchases, 1);
    expect(confirmations, 2);
  });
  test('Pro incluido no confirma una compra de tienda pendiente', () async {
    final store = Store();
    var personalConfirmed = false;
    var confirmations = 0;
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: store,
      owner: () => 'a',
      confirm: (_) async {
        confirmations++;
        return personalConfirmed
            ? access()
            : ProAccess(
                userId: 'a',
                isPro: true,
                checkedAt: DateTime.utc(2026, 12, 21),
                validUntil: DateTime.utc(2027, 1, 21),
                personalExercises: 0,
                personalSessions: 0,
                source: 'trainer_client_plan',
              );
      },
      waitBeforeConfirmationRetry: () async {},
    );
    final cubit = ProPurchaseCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.buy(ProBillingPeriod.annual, acceptedBy: 'a');
    expect(confirmations, 3);
    expect(cubit.state.phase, ProPurchasePhase.pending);
    await cubit.synchronize();
    expect(cubit.state.phase, ProPurchasePhase.pending);
    personalConfirmed = true;
    await cubit.synchronize();
    expect(cubit.state.phase, ProPurchasePhase.active);
    expect(store.purchases, 1);
  });
  test('cambiar de cuenta durante la espera corta los reintentos', () async {
    var owner = 'a';
    var confirmations = 0;
    final wait = Completer<void>();
    final waiting = Completer<void>();
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: Store(),
      owner: () => owner,
      confirm: (_) async {
        confirmations++;
        return access(pro: false);
      },
      waitBeforeConfirmationRetry: () {
        waiting.complete();
        return wait.future;
      },
    );
    final operation = repository.purchase(ProBillingPeriod.annual);
    final rejected = expectLater(
      operation,
      throwsA(isA<ProPurchaseException>()),
    );
    await waiting.future;
    owner = 'b';
    wait.complete();
    await rejected;
    expect(confirmations, 1);
  });
  testWidgets(
    'confirmación retrasada cambia la oferta a Ya tienes Pro automáticamente',
    (tester) async {
      final store = Store();
      var confirmed = false;
      var confirmations = 0;
      final wait = Completer<void>();
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => 'a',
        confirm: (_) async {
          confirmed = ++confirmations >= 2;
          return access(pro: confirmed);
        },
        waitBeforeConfirmationRetry: () => wait.future,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ProOfferPage(
            purchases: repository,
            loadAccess: () async => access(pro: confirmed),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final buy = find.text('Probar por 29,99 US\$/año');
      await tester.ensureVisible(buy);
      await tester.tap(buy);
      await acceptPro(tester);
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Comprobando el acceso con el servidor…'),
        findsOneWidget,
      );
      expect(find.text('Ya tienes Pro'), findsNothing);
      wait.complete();
      await tester.pumpAndSettle();
      expect(find.text('Ya tienes Pro'), findsOneWidget);
      expect(find.text('Seguir con Free'), findsNothing);
      expect(store.purchases, 1);
      expect(store.restorations, 0);
    },
  );
  for (final nested in [false, true]) {
    testWidgets(
      'la vuelta del diálogo de Apple conserva la compra en curso (gate: $nested)',
      (tester) async {
        final store = Store()..pending = Completer<void>();
        var confirmed = false;
        Completer<ProAccess>? refresh;
        Future<ProAccess> loadAccess() async =>
            refresh == null ? access(pro: confirmed) : await refresh.future;
        final repository = RevenueCatProPurchaseRepository(
          contracts: ContractFixture(),
          configuration: configuration,
          store: store,
          owner: () => 'a',
          confirm: (_) async {
            confirmed = true;
            return access();
          },
        );
        await tester.pumpWidget(
          MaterialApp(
            home: nested
                ? ProAccessGate(
                    load: loadAccess,
                    purchases: repository,
                    child: const Text('Área Pro'),
                  )
                : ProOfferPage(purchases: repository, loadAccess: loadAccess),
          ),
        );
        await tester.pumpAndSettle();
        final buy = find.text('Probar por 29,99 US\$/año');
        await tester.ensureVisible(buy);
        await tester.tap(buy);
        await acceptPro(tester);
        await tester.pump();
        expect(store.purchases, 1);
        refresh = Completer<ProAccess>();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(
          find.text('Comprobando el acceso con el servidor…'),
          findsOneWidget,
        );
        final pendingRefresh = refresh;
        refresh = null;
        pendingRefresh.complete(access(pro: false));
        await tester.pump();
        expect(
          find.text('Comprobando el acceso con el servidor…'),
          findsOneWidget,
        );

        store.pending!.complete();
        await tester.pumpAndSettle();
        expect(find.text('Ya tienes Pro'), findsOneWidget);
        expect(find.text('Seguir con Free'), findsNothing);
        expect(store.purchases, 1);
      },
    );
  }
  for (final path in ['/pro', '/pro/subscription']) {
    testWidgets(
      'volver a Mi plan desde $path no duplica la navegación principal',
      (tester) async {
        final repository = _Repository();
        final rootKey = GlobalKey<NavigatorState>();
        final router = GoRouter(
          navigatorKey: rootKey,
          initialLocation: '/profile',
          routes: [
            StatefulShellRoute.indexedStack(
              pageBuilder: (_, state, shell) =>
                  MaterialPage<Object?>(key: state.pageKey, child: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    materialAppRoute(
                      path: '/plan',
                      builder: (_, _) =>
                          const Scaffold(body: Text('Mi plan abierto')),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    materialAppRoute(
                      path: '/profile',
                      builder: (_, _) =>
                          const Scaffold(body: Text('Perfil abierto')),
                    ),
                  ],
                ),
              ],
            ),
            materialAppRoute(
              path: '/pro',
              builder: (_, _) => ProOfferPage(
                purchases: repository,
                loadAccess: () async => access(pro: repository.buys > 0),
              ),
            ),
            materialAppRoute(
              path: '/pro/subscription',
              builder: (_, _) =>
                  ProSubscriptionPage(loadAccess: () async => access()),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        router.push<void>(path);
        await tester.pumpAndSettle();
        if (path == '/pro') {
          final buy = find.text('Probar por 29,99 US\$/año');
          await tester.ensureVisible(buy);
          await tester.tap(buy);
          await acceptPro(tester);
          await tester.pumpAndSettle();
          expect(find.text('Ya tienes Pro'), findsOneWidget);
          expect(find.text('Seguir con Free'), findsNothing);
          expect(find.text('Probar por 29,99 US\$/año'), findsNothing);
        }
        final returnToPlan = find.text('Ir a Mi plan');
        await tester.ensureVisible(returnToPlan);
        await tester.tap(returnToPlan);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(router.state.uri.path, '/plan');
        expect(find.text('Mi plan abierto'), findsOneWidget);
      },
    );
  }
  for (final path in ['/pro', '/pro/subscription']) {
    testWidgets('cambiar cuenta en $path descarta el estado Pro anterior', (
      tester,
    ) async {
      final fixture = AccountAuthFixture();
      final auth = fixture.cubit()..watchAuthState();
      await auth.checkCurrentUser();
      sl.registerSingleton<ProAccessRepository>(
        _AccountAccess(owner: () => (auth.state as AuthAuthenticated).user.id),
      );
      addTearDown(sl.reset);
      final router = AppRouter(auth);
      addTearDown(router.dispose);
      addTearDown(auth.close);
      addTearDown(fixture.changes.close);
      router.config.go(path);
      await tester.pumpWidget(
        BlocProvider.value(
          value: auth,
          child: MaterialApp.router(routerConfig: router.config),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pro activo'), findsOneWidget);
      fixture.changes.add(
        AuthSessionChange(
          UserEntity(
            id: 'b',
            email: 'otra@example.invalid',
            role: 'user',
            createdAt: DateTime.utc(2026, 10, 13),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pro activo'), findsNothing);
      expect(
        find.text(path == '/pro' ? 'Seguir con Free' : 'Cuenta Free'),
        findsOneWidget,
      );
    });
  }
  test('la clave de Test Store requiere desarrollo móvil debug', () {
    expect(configuration.enabled, true);
    for (final value in [
      const ProPurchaseConfiguration(
        key: '',
        development: true,
        debug: true,
        mobile: true,
      ),
      const ProPurchaseConfiguration(
        key: 'test_fixture',
        development: false,
        debug: true,
        mobile: true,
      ),
      const ProPurchaseConfiguration(
        key: 'test_fixture',
        development: true,
        debug: false,
        mobile: true,
      ),
      const ProPurchaseConfiguration(
        key: 'test_fixture',
        development: true,
        debug: true,
        mobile: false,
      ),
      const ProPurchaseConfiguration(
        key: 'appl_fixture',
        development: true,
        debug: true,
        mobile: true,
      ),
    ]) {
      expect(value.enabled, false);
    }
  });
  test(
    'el catálogo nativo requiere clave y plataforma correctas en Dev debug',
    () {
      const google = ProPurchaseConfiguration(
        key: 'goog_fixture',
        development: true,
        debug: true,
        mobile: true,
        nativeStore: ProNativeStore.google,
      );
      const apple = ProPurchaseConfiguration(
        key: 'appl_fixture',
        development: true,
        debug: true,
        mobile: true,
        nativeStore: ProNativeStore.apple,
      );
      expect(google.enabled, isTrue);
      expect(apple.enabled, isTrue);
      expect(
        google.militaryProductIdentifier,
        'entrenaop_pro_military_annual:annual',
      );
      expect(
        apple.militaryProductIdentifier,
        'entrenaop_pro_military_annual_apple',
      );
      expect(
        ProPurchaseConfiguration.isMilitaryProduct(
          'entrenaop_pro_military_annual',
        ),
        isTrue,
      );
      expect(
        ProPurchaseConfiguration.isMilitaryProduct(
          apple.militaryProductIdentifier,
        ),
        isTrue,
      );
      expect(
        google.productIdentifier(ProBillingPeriod.monthly),
        'entrenaop_pro_monthly:monthly',
      );
      expect(
        google.productIdentifier(ProBillingPeriod.annual),
        'entrenaop_pro_annual:annual',
      );
      expect(
        apple.productIdentifier(ProBillingPeriod.monthly),
        'entrenaop_pro_monthly',
      );
      expect(
        const ProPurchaseConfiguration(
          key: 'appl_fixture',
          development: true,
          debug: true,
          mobile: true,
          nativeStore: ProNativeStore.google,
          appleSandboxDistribution: true,
        ).enabled,
        isFalse,
      );
      expect(
        const ProPurchaseConfiguration(
          key: 'goog_fixture',
          development: true,
          debug: false,
          mobile: true,
          nativeStore: ProNativeStore.google,
          appleSandboxDistribution: true,
        ).enabled,
        isFalse,
      );
      expect(
        const ProPurchaseConfiguration(
          key: 'appl_fixture',
          development: false,
          debug: false,
          mobile: true,
          nativeStore: ProNativeStore.apple,
          appleSandboxDistribution: true,
        ).enabled,
        isFalse,
      );
      expect(
        const ProPurchaseConfiguration(
          key: 'appl_fixture',
          development: true,
          debug: false,
          mobile: true,
          nativeStore: ProNativeStore.apple,
        ).enabled,
        isFalse,
      );
      expect(
        const ProPurchaseConfiguration(
          key: 'goog_fixture',
          development: false,
          debug: true,
          mobile: true,
          nativeStore: ProNativeStore.google,
        ).enabled,
        isFalse,
      );
    },
  );
  test(
    'el resultado de tienda no concede Pro si el servidor devuelve Free',
    () async {
      final store = Store();
      var confirmations = 0;
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => 'a',
        confirm: (_) async {
          confirmations++;
          return access(pro: false);
        },
        waitBeforeConfirmationRetry: () async {},
      );
      final result = await repository.purchase(ProBillingPeriod.monthly);
      expect(store.purchases, 1);
      expect(result.isPro, false);
      expect(confirmations, 3);
    },
  );
  test(
    'cambiar cuenta durante la compra no verifica con la cuenta nueva',
    () async {
      final store = Store()..pending = Completer<void>();
      var owner = 'a';
      var confirmations = 0;
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => owner,
        confirm: (_) async {
          confirmations++;
          return access();
        },
      );
      final operation = repository.purchase(ProBillingPeriod.monthly);
      final rejected = expectLater(
        operation,
        throwsA(isA<ProPurchaseException>()),
      );
      await Future<void>.delayed(Duration.zero);
      owner = 'b';
      store.pending!.complete();
      await rejected;
      expect(confirmations, 0);
    },
  );
  test('un recibo ya activo se concilia sin volver a comprar', () async {
    final store = Store()..active = true;
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: store,
      owner: () => 'a',
      confirm: (_) async => access(),
    );
    expect((await repository.purchase(ProBillingPeriod.annual)).isPro, true);
    expect(store.purchases, 0);
  });
  test(
    'cambiar cuenta antes del diálogo impide iniciar la compra anterior',
    () async {
      final store = Store()..activeCheck = Completer<bool>();
      var owner = 'a';
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => owner,
        confirm: (_) async => access(),
      );
      final operation = repository.purchase(ProBillingPeriod.annual);
      final rejected = expectLater(
        operation,
        throwsA(isA<ProPurchaseException>()),
      );
      await Future<void>.delayed(Duration.zero);
      owner = 'b';
      store.activeCheck!.complete(false);
      await rejected;
      expect(store.purchases, 0);
    },
  );
  test('restaurar sin compras vigentes permite suscribirse después', () async {
    final repository = _Repository()..result = access(pro: false);
    final cubit = ProPurchaseCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.restore();
    expect(cubit.state.phase, ProPurchasePhase.ready);
    await cubit.buy(ProBillingPeriod.monthly, acceptedBy: 'a');
    expect(repository.buys, 1);
    expect(cubit.state.phase, ProPurchasePhase.pending);
  });
  test('cancelar el diálogo no confirma ni activa el acceso', () async {
    final store = Store()..error = PlatformException(code: '1');
    var confirmations = 0;
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: store,
      owner: () => 'a',
      confirm: (_) async {
        confirmations++;
        return access();
      },
    );
    await expectLater(
      repository.purchase(ProBillingPeriod.monthly),
      throwsA(
        isA<ProPurchaseException>().having(
          (e) => e.cancelled,
          'cancelled',
          true,
        ),
      ),
    );
    expect(confirmations, 0);
  });
  test(
    'un pago rechazado conserva la oferta y permite un nuevo intento',
    () async {
      final store = Store()..error = PlatformException(code: '2');
      var confirmations = 0;
      final repository = RevenueCatProPurchaseRepository(
        contracts: ContractFixture(),
        configuration: configuration,
        store: store,
        owner: () => 'a',
        confirm: (_) async {
          confirmations++;
          return access();
        },
      );
      final cubit = ProPurchaseCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.buy(ProBillingPeriod.monthly, acceptedBy: 'a');
      expect(cubit.state.phase, ProPurchasePhase.ready);
      expect(cubit.state.access, isNull);
      expect(cubit.state.message, contains('Vuelve a intentarlo'));
      expect(confirmations, 0);

      store.error = null;
      await cubit.buy(ProBillingPeriod.monthly, acceptedBy: 'a');
      expect(store.purchases, 2);
      expect(confirmations, 1);
      expect(cubit.state.phase, ProPurchasePhase.active);
    },
  );
  test('una respuesta de servidor de otra identidad se rechaza', () async {
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: Store(),
      owner: () => 'a',
      confirm: (_) async => access(user: 'b'),
    );
    await expectLater(
      repository.restore(),
      throwsA(isA<ProPurchaseException>()),
    );
  });
  test(
    'evita operaciones simultáneas y repetir compra pendiente de verificación',
    () async {
      final repository = _Repository()..pending = Completer<ProAccess>();
      final cubit = ProPurchaseCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final operation = cubit.buy(ProBillingPeriod.monthly, acceptedBy: 'a');
      await cubit.buy(ProBillingPeriod.annual, acceptedBy: 'a');
      expect(repository.buys, 1);
      repository.pending!.complete(access(pro: false));
      await operation;
      expect(cubit.state.phase, ProPurchasePhase.pending);
      await cubit.buy(ProBillingPeriod.annual, acceptedBy: 'a');
      expect(repository.buys, 1);
      repository.pending = null;
      await cubit.synchronize();
      expect(cubit.state.phase, ProPurchasePhase.active);
    },
  );
  test('un fallo de confirmación después de comprar pide comprobar, no repetir compra', () async {
    final repository = RevenueCatProPurchaseRepository(
      contracts: ContractFixture(),
      configuration: configuration,
      store: Store(),
      owner: () => 'a',
      confirm: (_) async => throw StateError('Sin conexión'),
      waitBeforeConfirmationRetry: () async {},
    );
    final cubit = ProPurchaseCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.buy(ProBillingPeriod.annual, acceptedBy: 'a');
    expect(cubit.state.phase, ProPurchasePhase.pending);
  });
  testWidgets(
    'precio y moneda proceden del catálogo y solo confirma tras servidor',
    (tester) async {
      final repository = _Repository();
      var verified = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProPurchasePanel(
              repository: repository,
              onVerified: () {
                verified++;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Probar por 29,99 US\$/año'), findsOneWidget);
      expect(find.textContaining('29,99 €'), findsNothing);
      await tester.tap(find.text('Probar por 29,99 US\$/año'));
      await acceptPro(tester);
      await tester.pumpAndSettle();
      expect(verified, 1);
    },
  );
  testWidgets(
    'la confirmación pendiente mantiene compra deshabilitada y permite consultar',
    (tester) async {
      final repository = _Repository()..result = access(pro: false);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProPurchasePanel(repository: repository, onVerified: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Probar por 29,99 US\$/año'));
      await acceptPro(tester);
      await tester.pumpAndSettle();
      expect(find.text('Comprobar acceso'), findsOneWidget);
      final buy = find.widgetWithText(
        FilledButton,
        'Probar por 29,99 US\$/año',
      );
      expect(tester.widget<FilledButton>(buy).onPressed, isNull);
      repository.result = access();
      await tester.tap(find.text('Comprobar acceso'));
      await tester.pumpAndSettle();
      expect(repository.buys, 1);
    },
  );
}

class _Repository implements ProPurchaseRepository {
  @override
  final contracts = ContractFixture();
  Completer<ProAccess>? pending;
  ProAccess result = access();
  int buys = 0;
  @override
  bool get enabled => true;
  @override
  String get unavailableMessage => 'No disponible';
  @override
  Future<List<ProStoreProduct>> products() async => catalogProducts;
  @override
  Future<ProAccess> purchase(ProBillingPeriod period) async {
    buys++;
    return pending == null ? result : pending!.future;
  }

  @override
  Future<ProAccess> restore() async => result;
  @override
  Future<ProAccess> synchronize() async => result;
}

class _AccountAccess implements ProAccessRepository {
  _AccountAccess({required this.owner});
  final String Function() owner;
  @override
  Future<ProAccess> load() async => access(pro: owner() != 'b', user: owner());
}
