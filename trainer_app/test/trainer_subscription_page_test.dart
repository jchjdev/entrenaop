import 'package:entrenaop_trainer/trainer_subscription_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Paid extends SubscriptionFixture {
  int submissions = 0;
  @override
  Future<TrainerContracts> contracts({
    String? withdrawOrder,
    String? claimant,
  }) async {
    if (withdrawOrder != null) {
      expect(withdrawOrder, 'order');
      expect(claimant, 'Ana');
      submissions++;
    }
    return TrainerContracts(
      (terms: 'v1', processing: 'd1'),
      'Texto',
      'Encargo',
      [
        {
          'id': 'order',
          'title': 'Profesional',
          'created_at': '2026-12-28',
          'paid': true,
          'acceptances': [],
          if (submissions > 0)
            'withdrawal': {
              'reference': 'ref-01',
              'claimant': 'Ana',
              'submitted_at': '2026-12-28T15:00:00Z',
            },
        },
      ],
    );
  }
}

class SubscriptionFixture implements TrainerSubscriptionRepository {
  @override
  Future<TrainerContracts> contracts({
    String? withdrawOrder,
    String? claimant,
  }) async => const TrainerContracts(
    (terms: 'v1', processing: 'd1'),
    'Texto',
    'Encargo',
    [],
  );
  @override
  Future<SubscriptionJson> checkout(String offerId, ContractVersions accepted) {
    expect(accepted, (terms: 'v1', processing: 'd1'));
    return act('checkout', offerId: offerId);
  }

  bool suspended = false;
  final actions = <String>[];
  bool enabled = true;
  bool confirmed = false;
  bool refunded = false;
  bool disputed = false;
  bool pending = false;
  bool mfa = true;
  @override
  Future<bool> assured() async => mfa;
  @override
  Future<SubscriptionJson> status() async => {
    'sandbox': true,
    'enabled': enabled,
    'suspended': suspended,
    'offers': [
      {
        'id': 'offer',
        'title': 'Ensayo de contratación',
        'amount': 100,
        'currency': 'EUR',
        'interval': 'month',
        'capacity': 5,
      },
    ],
    'subscription': confirmed || pending
        ? {
            'id': 'order',
            'state': confirmed ? 'active' : 'open',
            'payment_refunded': refunded,
            'payment_disputed': disputed,
            'paid_until': '2026-11-28T12:00:00Z',
            'cancel_at_period_end': true,
          }
        : null,
  };
  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) async {
    actions.add(action);
    if (action == 'refresh') return {'state': 'open', 'confirmed': false};
    return {'url': 'https://checkout.stripe.com/c/pay/cs_test_Fixture'};
  }
}

class PlanCatalogueFixture extends SubscriptionFixture {
  String? selected;
  bool directoryEnabled = false;
  int activeClients = 0;
  List<int> capacities = const [5, 10];
  @override
  Future<SubscriptionJson> status() async => {
    'sandbox': true,
    'enabled': true,
    'active_clients': activeClients,
    'subscription': pending
        ? {
            'id': 'order',
            'state': 'open',
            'offer_id': 'professional-10',
            'title': 'professional 10',
            'amount': 2000,
            'capacity': 10,
            'currency': 'EUR',
            'interval': 'month',
          }
        : null,
    'offers': [
      for (final capacity in capacities) ...[
        for (final plan in ['basic', 'professional', 'complete'])
          {
            'id': '$plan-$capacity',
            'title': '$plan $capacity',
            'amount': capacity * 100 + 1000,
            'currency': 'EUR',
            'interval': 'month',
            'capacity': capacity,
            'plan_key': plan,
            'directory_option': plan != 'basic',
            'directory_enabled': directoryEnabled && plan != 'basic',
          },
        {
          'id': 'basic-directory-$capacity',
          'title': 'Básico con directorio $capacity',
          'amount': capacity * 100 + 1490,
          'currency': 'EUR',
          'interval': 'month',
          'capacity': capacity,
          'plan_key': 'basic',
          'directory_option': true,
          'directory_enabled': directoryEnabled,
        },
      ],
    ],
  };
  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) async {
    selected = offerId;
    return super.act(action, offerId: offerId, changeId: changeId);
  }
}

class ConcurrentPlanFixture extends PlanCatalogueFixture {
  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) async {
    pending = true;
    throw StateError('Otra pestaña ya preparó un pago');
  }
}

class RetiredPendingFixture extends PlanCatalogueFixture {
  RetiredPendingFixture() {
    pending = true;
  }
  @override
  Future<SubscriptionJson> status() async {
    final data = await super.status();
    data['offers'] = (data['offers'] as List)
        .where((o) => o['id'] != 'professional-10')
        .toList();
    return data;
  }
}

class PlanChangeFixture extends PlanCatalogueFixture {
  final operations = <String>[];
  Map<String, dynamic>? change;
  String kind = 'immediate';
  int capacity = 5;
  @override
  Future<SubscriptionJson> status() async => {
    ...await super.status(),
    'suspended': suspended,
    'subscription': {
      'id': 'order',
      'state': 'active',
      'offer_id': 'basic-$capacity',
      'title': 'Básico actual',
      'capacity': capacity,
      'amount': 1500,
      'interval': 'month',
      'paid_until': '2099-11-30T12:00:00Z',
    },
    'change': change,
  };
  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) async {
    operations.add(action);
    if (action == 'quote_change') {
      selected = offerId;
      final offers = (await super.status())['offers'] as List;
      change = {
        'id': 'change-one',
        'state': 'quoted',
        'kind': kind,
        'amount': kind == 'renewal' ? 0 : 620,
        'effective_at': '2099-11-30T12:00:00Z',
        'offer': offers.firstWhere((o) => o['id'] == offerId),
      };
      return {'change': change};
    }
    if (action == 'confirm_change') {
      expect(changeId, 'change-one');
      change!['state'] = kind == 'renewal' ? 'scheduled' : 'applied';
      return {
        'state': kind == 'renewal' ? 'scheduled' : 'active',
        'confirmed': kind != 'renewal',
      };
    }
    if (action == 'cancel_change') {
      change!['state'] = 'canceled';
      return {'state': 'canceled_change'};
    }
    return {'confirmed': false};
  }
}

class MixedPlanChangeFixture extends PlanChangeFixture {
  MixedPlanChangeFixture() {
    change = {
      'id': 'change-one',
      'state': 'scheduled',
      'kind': 'renewal',
      'amount': 0,
      'effective_at': '2099-11-30T12:00:00Z',
      'from_offer': {
        'id': 'complete-5',
        'plan_key': 'complete',
        'directory_option': true,
        'amount': 1500,
      },
      'offer': {
        'id': 'professional-10',
        'title': 'Profesional diez',
        'capacity': 10,
        'amount': 2000,
      },
    };
  }
  bool failQuote = false, changedDuringCancel = false;
  String current = 'complete-5';
  @override
  Future<SubscriptionJson> status() async {
    final data = await super.status();
    data['subscription'] = {
      ...data['subscription'] as Map,
      'offer_id': current,
      'capacity': 5,
      'title': 'Completo cinco',
    };
    return data;
  }

  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) async {
    if (action == 'quote_change' && failQuote) {
      operations.add(action);
      throw StateError('No se pudo consultar Stripe');
    }
    final result = await super.act(
      action,
      offerId: offerId,
      changeId: changeId,
    );
    if (action == 'cancel_change' && changedDuringCancel) {
      current = 'professional-10';
    }
    return result;
  }
}

void main() {
  testWidgets(
    'Desistir requiere confirmación, entrega copia y no abre Stripe',
    (tester) async {
      final repo = _Paid()..confirmed = true;
      await tester.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Contratos y desistimiento'));
      await tester.pumpAndSettle();
      for (final button in ['Volver', 'Confirmar desistimiento']) {
        final start = find.text('Desistir del contrato aquí');
        await tester.ensureVisible(start);
        await tester.pumpAndSettle();
        await tester.tap(start);
        await tester.pumpAndSettle();
        expect(repo.submissions, 0);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Confirmar desistimiento'),
              )
              .onPressed,
          isNull,
        );
        await tester.enterText(find.byType(TextField).last, 'Ana');
        await tester.pumpAndSettle();
        await tester.tap(find.text(button).last);
        await tester.pumpAndSettle();
      }
      expect(repo.submissions, 1);
      expect(repo.actions, isEmpty);
      expect(find.text('Copia para conservar'), findsOneWidget);
      await tester.tap(find.text('Cerrar').last);
      await tester.pumpAndSettle();
      expect(find.text('Guardar justificante'), findsOneWidget);
      expect(find.text('Desistir del contrato aquí'), findsNothing);
    },
  );
  testWidgets('escritorio mantiene el cupo compacto y compara tres planes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = PlanCatalogueFixture()..directoryEnabled = true;
    await tester.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await tester.pumpAndSettle();
    final capacity = find.byKey(const ValueKey('trainer-capacity'));
    expect(tester.getSize(capacity).width, lessThan(250));
    final basic = tester.getTopLeft(find.text('basic 5'));
    final professional = tester.getTopLeft(find.text('professional 5'));
    final complete = tester.getTopLeft(find.text('complete 5'));
    expect(basic.dy, professional.dy);
    expect(professional.dy, complete.dy);
    expect(basic.dx, lessThan(professional.dx));
    expect(professional.dx, lessThan(complete.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('explica las condiciones de la ficha habilitada', (t) async {
    final repo = PlanCatalogueFixture()..directoryEnabled = true;
    await t.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.byType(SwitchListTile));
    await t.pumpAndSettle();
    expect(
      find.textContaining('Incluido en Profesional y Completo'),
      findsOneWidget,
    );
    expect(
      find.textContaining('contratarlo aún no activa tu visibilidad'),
      findsNothing,
    );
    expect(
      find.textContaining('Para publicar tu ficha necesitas una foto'),
      findsOneWidget,
    );
    expect(repo.actions, isEmpty);
    expect(t.takeException(), isNull);
  });
  testWidgets('todos los planes exigen plazas para los alumnos activos', (
    t,
  ) async {
    t.view.physicalSize = const Size(1600, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final repo = PlanCatalogueFixture()..activeClients = 6;
    await t.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Tienes 6 alumnos activos'), findsOneWidget);
    for (final plan in ['basic', 'professional', 'complete']) {
      final button = find.byKey(ValueKey('trainer-offer-$plan-5'));
      await t.ensureVisible(button);
      expect(t.widget<FilledButton>(button).onPressed, isNull);
    }
    await t.ensureVisible(find.widgetWithText(ActionChip, '10'));
    await t.tap(find.widgetWithText(ActionChip, '10'));
    await t.pumpAndSettle();
    for (final plan in ['basic', 'professional', 'complete']) {
      expect(
        t
            .widget<FilledButton>(
              find.byKey(ValueKey('trainer-offer-$plan-10')),
            )
            .onPressed,
        isNotNull,
      );
    }
  });
  Future<void> openExpansion(
    WidgetTester t,
    MixedPlanChangeFixture repo,
  ) async {
    await t.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await t.pumpAndSettle();
    final expand = find.byKey(const ValueKey('expand-current-plan'));
    await t.scrollUntilVisible(
      expand,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(expand);
    await t.pumpAndSettle();
  }

  testWidgets(
    'más plazas con bajada de nivel se explica y revisar ampliación no cobra',
    (t) async {
      final repo = MixedPlanChangeFixture();
      await openExpansion(t, repo);
      expect(
        find.textContaining('No hay nada que pagar ahora'),
        findsOneWidget,
      );
      expect(repo.operations, isEmpty);
      await t.tap(find.text('Conservar cambio programado'));
      await t.pumpAndSettle();
      expect(repo.operations, isEmpty);
      expect(repo.change!['state'], 'scheduled');
      await t.tap(find.byKey(const ValueKey('expand-current-plan')));
      await t.pumpAndSettle();
      await t.tap(find.text('Revisar ampliación'));
      await t.pumpAndSettle();
      expect(repo.operations, ['cancel_change', 'quote_change']);
      expect(repo.selected, 'complete-10');
      expect(repo.change!['state'], 'quoted');
      expect(
        find.text('Confirmar y pagar diferencia (pruebas)'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'si Stripe falla después de anular se conserva el acceso y no se confirma cargo',
    (t) async {
      final repo = MixedPlanChangeFixture()..failQuote = true;
      await openExpansion(t, repo);
      await t.tap(find.text('Revisar ampliación'));
      await t.pumpAndSettle();
      expect(repo.operations, ['cancel_change', 'quote_change']);
      expect(repo.current, 'complete-5');
      expect(repo.change!['state'], 'canceled');
      await t.scrollUntilVisible(
        find.textContaining('Se anuló el cambio anterior'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(
        find.textContaining('No se ha confirmado ningún cobro'),
        findsOneWidget,
      );
      expect(
        t
            .widget<TextFormField>(
              find.byKey(const ValueKey('trainer-capacity')),
            )
            .controller!
            .text,
        '10',
      );
    },
  );
  testWidgets(
    'si la renovación ocurre al anular obliga a revisar y no prepara otra ampliación',
    (t) async {
      final repo = MixedPlanChangeFixture()..changedDuringCancel = true;
      await openExpansion(t, repo);
      await t.tap(find.text('Revisar ampliación'));
      await t.pumpAndSettle();
      expect(repo.operations, ['cancel_change']);
      expect(repo.current, 'professional-10');
    },
  );
  testWidgets(
    'la suspensión permite anular un cambio pero no confirmar nuevos cargos',
    (tester) async {
      final repo = PlanChangeFixture()..suspended = true;
      repo.change = {
        'id': 'change-one',
        'state': 'quoted',
        'kind': 'renewal',
        'amount': 0,
        'effective_at': '2099-11-30T12:00:00Z',
        'offer': {'title': 'Básico reducido', 'capacity': 5, 'amount': 1500},
      };
      await tester.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await tester.pumpAndSettle();
      final confirm = find.byKey(const ValueKey('confirm-subscription-change'));
      await tester.scrollUntilVisible(confirm, 250);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      final cancel = find.text('Anular cambio');
      await tester.ensureVisible(cancel);
      await tester.pumpAndSettle();
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(repo.operations, ['cancel_change']);
    },
  );
  Future<void> chooseChange(
    WidgetTester tester,
    PlanChangeFixture repo, {
    int capacity = 10,
  }) async {
    await tester.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('trainer-capacity')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('trainer-capacity')),
      '$capacity',
    );
    await tester.pumpAndSettle();
    final review = find.byKey(ValueKey('trainer-offer-basic-$capacity'));
    await tester.scrollUntilVisible(
      review,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(review);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'revisar ampliación muestra diferencia sin cobrar hasta confirmar',
    (tester) async {
      final repo = PlanChangeFixture();
      await chooseChange(tester, repo);
      expect(repo.operations, ['quote_change']);
      expect(find.text('Importe ahora: 6.20 € (pruebas)'), findsOneWidget);
      expect(find.textContaining('cuando Stripe confirme'), findsOneWidget);
      expect(find.textContaining('método de pago guardado'), findsOneWidget);
      final confirm = find.byKey(const ValueKey('confirm-subscription-change'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(repo.operations, ['quote_change', 'confirm_change']);
      expect(repo.selected, 'basic-10');
      expect(
        find.text(
          'Pago de prueba confirmado. Tu plan y tus plazas están actualizados.',
        ),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'reducción muestra fecha y coste cero y permite anular el cambio programado',
    (tester) async {
      final repo = PlanChangeFixture()..kind = 'renewal';
      await chooseChange(tester, repo);
      expect(find.text('Importe ahora: 0.00 € (pruebas)'), findsOneWidget);
      expect(find.textContaining('Se aplicará al renovar:'), findsOneWidget);
      final confirm = find.byKey(const ValueKey('confirm-subscription-change'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('Cambio programado'), findsOneWidget);
      final cancel = find.text('Anular cambio');
      await tester.ensureVisible(cancel);
      await tester.pumpAndSettle();
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(repo.operations, [
        'quote_change',
        'confirm_change',
        'cancel_change',
      ]);
      expect(find.text('Cambio programado'), findsNothing);
    },
  );
  testWidgets(
    'actualizar conserva el aviso mientras la bajada siga programada y lo retira al aplicarse',
    (tester) async {
      final repo = PlanChangeFixture()
        ..kind = 'renewal'
        ..capacity = 10;
      await chooseChange(tester, repo, capacity: 5);
      final confirm = find.byKey(const ValueKey('confirm-subscription-change'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      final notice = find.textContaining(
        'Cambio programado para la renovación.',
      );
      final update = find.text('Actualizar estado');
      final heading = find.text('Plan y facturación');
      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(update, 200, scrollable: list);
      await tester.pumpAndSettle();
      await tester.tap(update);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(heading, -250, scrollable: list);
      await tester.pumpAndSettle();
      expect(notice, findsOneWidget);

      repo.change = null;
      repo.capacity = 5;
      await tester.scrollUntilVisible(update, 200, scrollable: list);
      await tester.tap(update);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(heading, -300, scrollable: list);
      await tester.pumpAndSettle();
      expect(find.text('Cambio programado'), findsNothing);
      expect(notice, findsNothing);
      await tester.scrollUntilVisible(
        find.text('Plan actual'),
        200,
        scrollable: list,
      );
      expect(repo.operations, ['quote_change', 'confirm_change']);
    },
  );
  test(
    'la factura pendiente solo puede abrirse en el destino de Stripe esperado',
    () {
      expect(
        trainerChangePaymentDestination('https://invoice.stripe.com/i/test_own')
            .host,
        'invoice.stripe.com',
      );
      for (final value in [
        'https://evil.invalid/',
        'http://invoice.stripe.com/i/a',
        'https://x@invoice.stripe.com/i/a',
        'https://invoice.stripe.com:444/i/a',
      ]) {
        expect(() => trainerChangePaymentDestination(value), throwsStateError);
      }
    },
  );
  testWidgets('no ofrece pagar al suspendido sin suscripción activa', (
    tester,
  ) async {
    final repo = SubscriptionFixture()..suspended = true;
    await tester.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Acceso profesional suspendido'),
      findsOneWidget,
    );
    expect(find.text('Contratar en pruebas'), findsNothing);
    expect(find.text('Continuar pago de prueba'), findsNothing);
    expect(repo.actions, isEmpty);
  });

  testWidgets(
    'la suspensión conserva gestión de cobros y oculta nuevas compras',
    (tester) async {
      final repo = SubscriptionFixture()
        ..confirmed = true
        ..suspended = true;
      await tester.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Acceso profesional suspendido'),
        findsOneWidget,
      );
      expect(find.text('Gestionar suscripción'), findsOneWidget);
      expect(find.text('Entrar al panel'), findsNothing);
      expect(find.byKey(const ValueKey('trainer-capacity')), findsNothing);
      expect(repo.actions, isEmpty);
    },
  );

  testWidgets(
    'la devolución total conserva la gestión y muestra el fin del acceso',
    (tester) async {
      final repo = SubscriptionFixture()
        ..confirmed = true
        ..refunded = true;
      await tester.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pago devuelto'), findsOneWidget);
      expect(
        find.text('El acceso incluido de este periodo ha finalizado.'),
        findsOneWidget,
      );
      expect(find.text('Gestionar suscripción'), findsOneWidget);
      expect(find.text('Suscripción activa'), findsNothing);
      expect(find.text('Entrar al panel'), findsNothing);
      expect(find.text('Revisar cambio'), findsNothing);
    },
  );

  testWidgets('el contracargo conserva el portal y suspende el acceso', (
    tester,
  ) async {
    final repo = SubscriptionFixture()
      ..confirmed = true
      ..disputed = true;
    await tester.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pago en disputa'), findsOneWidget);
    expect(find.text('Gestionar suscripción'), findsOneWidget);
    expect(find.text('Entrar al panel'), findsNothing);
    expect(find.text('Revisar cambio'), findsNothing);
    expect(find.textContaining('Periodo pagado hasta'), findsNothing);
  });

  testWidgets(
    'conserva diez plazas y el complemento al volver del autenticador',
    (t) async {
      final repo = PlanCatalogueFixture()..mfa = false;
      final router = GoRouter(
        initialLocation: '/subscription',
        routes: [
          GoRoute(
            path: '/subscription',
            builder: (_, _) => TrainerSubscriptionPage(
              repository: repo,
              openPayment: (_) async => true,
            ),
          ),
          GoRoute(
            path: '/security',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () {
                  repo.mfa = true;
                  // La renovación de la sesión puede reconstruir el historial.
                  context.go('/subscription');
                },
                child: const Text('Autenticador verificado'),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(MaterialApp.router(routerConfig: router));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('trainer-capacity')), '10');
      await t.pumpAndSettle();
      await t.ensureVisible(find.byType(SwitchListTile));
      await t.pumpAndSettle();
      await t.tap(find.byType(SwitchListTile));
      await t.pumpAndSettle();
      final pay = find.byKey(
        const ValueKey('trainer-offer-basic-directory-10'),
      );
      await t.scrollUntilVisible(
        pay,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(pay);
      await t.pumpAndSettle();
      expect(repo.actions, isEmpty);
      expect(find.text('Autenticador verificado'), findsOneWidget);
      await t.tap(find.text('Autenticador verificado'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('trainer-capacity')),
        -200,
      );
      await t.pumpAndSettle();
      expect(
        t
            .widget<TextFormField>(
              find.byKey(const ValueKey('trainer-capacity')),
            )
            .controller!
            .text,
        '10',
      );
      expect(find.text('Básico con directorio 10'), findsOneWidget);
      expect(find.text('basic 5'), findsNothing);
      expect(repo.actions, isEmpty);
      await t.ensureVisible(pay);
      await t.pumpAndSettle();
      await t.tap(pay);
      await t.pumpAndSettle();
      await acceptContracts(t);
      expect(repo.selected, 'basic-directory-10');
      expect(repo.actions, ['checkout']);
    },
  );

  testWidgets(
    'recupera la oferta de otra pestaña tras un conflicto al preparar',
    (t) async {
      final repo = ConcurrentPlanFixture();
      await t.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('trainer-offer-basic-5')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('trainer-offer-basic-5')));
      await t.pumpAndSettle();
      await acceptContracts(t);
      expect(find.byKey(const ValueKey('trainer-capacity')), findsNothing);
      expect(find.text('basic 5'), findsNothing);
      expect(find.text('professional 10'), findsWidgets);
    },
  );

  testWidgets(
    'un pedido propio retoma su oferta retirada sin comprar el catálogo nuevo',
    (t) async {
      final repo = RetiredPendingFixture();
      await t.pumpWidget(
        MaterialApp(
          home: TrainerSubscriptionPage(
            repository: repo,
            openPayment: (_) async => true,
          ),
        ),
      );
      await t.pumpAndSettle();
      final pay = find.byKey(const ValueKey('trainer-offer-professional-10'));
      await t.scrollUntilVisible(
        pay,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(pay);
      await t.pumpAndSettle();
      await acceptContracts(t);
      expect(repo.selected, 'professional-10');
      expect(repo.actions, ['checkout']);
      expect(find.byKey(const ValueKey('trainer-capacity')), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('un pago pendiente conserva oferta y cupo al continuar', (
    t,
  ) async {
    final repo = PlanCatalogueFixture()..pending = true;
    await t.pumpWidget(
      MaterialApp(
        home: TrainerSubscriptionPage(
          repository: repo,
          openPayment: (uri) async => true,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('trainer-capacity')), findsNothing);
    expect(find.text('basic 5'), findsNothing);
    final button = find.text('Continuar pago de prueba');
    await t.ensureVisible(button);
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
    await acceptContracts(t);
    expect(repo.selected, 'professional-10');
  });
  testWidgets(
    'elige cupo y extra usando el catálogo del servidor sin precios enviados por Flutter',
    (t) async {
      final repo = PlanCatalogueFixture();
      await t.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('basic 5'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('basic 5'), findsOneWidget);
      expect(find.text('professional 10'), findsNothing);
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('trainer-capacity')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.enterText(find.byKey(const ValueKey('trainer-capacity')), '10');
      await t.pumpAndSettle();
      final toggle = find.byType(SwitchListTile);
      await t.ensureVisible(toggle);
      await t.pumpAndSettle();
      await t.tap(toggle);
      await t.pumpAndSettle();
      final button = find.byKey(
        const ValueKey('trainer-offer-basic-directory-10'),
      );
      await t.scrollUntilVisible(
        button,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(button);
      await t.pumpAndSettle();
      await acceptContracts(t);
      expect(repo.selected, 'basic-directory-10');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'cupo por unidades y entrada inválida nunca contrata la selección anterior',
    (t) async {
      final repo = PlanCatalogueFixture()
        ..capacities = List.generate(96, (i) => i + 5);
      await t.pumpWidget(
        MaterialApp(
          home: TrainerSubscriptionPage(
            repository: repo,
            openPayment: (_) async => true,
          ),
        ),
      );
      await t.pumpAndSettle();
      final field = find.byKey(const ValueKey('trainer-capacity'));
      await t.enterText(field, '4');
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('trainer-offer-basic-5')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        t
            .widget<FilledButton>(
              find.byKey(const ValueKey('trainer-offer-basic-5')),
            )
            .onPressed,
        isNull,
      );
      expect(repo.actions, isEmpty);
      await t.scrollUntilVisible(
        field,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.enterText(field, '7');
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Ampliar cupo'));
      await t.pumpAndSettle();
      expect(t.widget<TextFormField>(field).controller!.text, '8');
      await t.tap(find.byTooltip('Reducir cupo'));
      await t.pumpAndSettle();
      expect(t.widget<TextFormField>(field).controller!.text, '7');
      final buy = find.byKey(const ValueKey('trainer-offer-basic-7'));
      await t.scrollUntilVisible(
        buy,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(buy);
      await t.pumpAndSettle();
      await acceptContracts(t);
      expect(repo.selected, 'basic-7');
      expect(repo.actions, ['checkout']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'un atajo corrige el texto inválido y respeta los límites del cupo',
    (t) async {
      final repo = PlanCatalogueFixture()
        ..capacities = List.generate(96, (i) => i + 5);
      await t.pumpWidget(
        MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
      );
      await t.pumpAndSettle();
      final field = find.byKey(const ValueKey('trainer-capacity'));
      expect(
        t
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
            )
            .onPressed,
        isNull,
      );
      await t.enterText(field, '101');
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ActionChip, '100'));
      await t.pumpAndSettle();
      expect(t.widget<TextFormField>(field).controller!.text, '100');
      expect(
        t
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.add_circle_outline),
            )
            .onPressed,
        isNull,
      );
      expect(find.text('Elige un cupo disponible.'), findsNothing);
    },
  );

  test(
    'solo acepta los destinos Stripe esperados, sin credenciales ni puertos',
    () {
      expect(
        trainerPaymentDestination(
          'https://checkout.stripe.com/c/pay/fixture',
          portal: false,
        ).host,
        'checkout.stripe.com',
      );
      for (final value in [
        'https://checkout.stripe.com.evil.invalid',
        'http://checkout.stripe.com',
        'https://user@checkout.stripe.com',
        'https://checkout.stripe.com:444',
      ]) {
        expect(
          () => trainerPaymentDestination(value, portal: false),
          throwsStateError,
        );
      }
    },
  );
  testWidgets('contratación inactiva no inicia Checkout y explica el ensayo', (
    tester,
  ) async {
    final repo = SubscriptionFixture()..enabled = false;
    await tester.pumpWidget(
      MaterialApp(home: TrainerSubscriptionPage(repository: repo)),
    );
    await tester.pumpAndSettle();
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Contratar en pruebas'),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Contratación en pruebas · sin movimientos reales de dinero'),
      findsOneWidget,
    );
    expect(repo.actions, isEmpty);
  });
  testWidgets('pago abre Checkout sin fingir que la cuenta está activada', (
    tester,
  ) async {
    final repo = SubscriptionFixture();
    Uri? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: TrainerSubscriptionPage(
          repository: repo,
          openPayment: (uri) async {
            opened = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Contratar en pruebas'));
    await tester.tap(find.text('Contratar en pruebas'));
    await tester.pumpAndSettle();
    expect(repo.actions, isEmpty);
    await acceptContracts(tester);
    expect(repo.actions, ['checkout']);
    expect(opened?.host, 'checkout.stripe.com');
    expect(find.text('Suscripción activa'), findsNothing);
  });
  testWidgets(
    'el retorno solicita conciliación, pero no activa un pago pendiente',
    (tester) async {
      final repo = SubscriptionFixture()..pending = true;
      await tester.pumpWidget(
        MaterialApp(
          home: TrainerSubscriptionPage(
            repository: repo,
            returnedFromCheckout: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.actions, ['refresh']);
      expect(find.text('Suscripción activa'), findsNothing);
      expect(find.text('Contratación pendiente'), findsOneWidget);
      expect(find.textContaining('Estado actualizado.'), findsOneWidget);
    },
  );
  testWidgets(
    'una URL de retorno sin pedido no inicia compra ni concede acceso',
    (tester) async {
      final repo = SubscriptionFixture();
      await tester.pumpWidget(
        MaterialApp(
          home: TrainerSubscriptionPage(
            repository: repo,
            returnedFromCheckout: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.actions, isEmpty);
      expect(find.text('Suscripción activa'), findsNothing);
    },
  );
}

Future<void> acceptContracts(WidgetTester tester) async {
  final next = find.widgetWithText(FilledButton, 'Continuar al pago de prueba');
  for (final box in [
    'Acepto las condiciones de contratación de prueba',
    'Acepto el encargo de tratamiento de prueba',
  ]) {
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.ensureVisible(find.text(box));
    await tester.pumpAndSettle();
    await tester.tap(find.text(box));
    await tester.pumpAndSettle();
  }
  await tester.tap(next);
  await tester.pumpAndSettle();
}
