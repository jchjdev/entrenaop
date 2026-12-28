import 'pro_contract_fixture.dart';

import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/pro/domain/pro_purchases.dart';
import 'package:entrenaop/features/pro/domain/pro_offer.dart';
import 'package:entrenaop/features/pro/presentation/pages/pro_military_promotion_page.dart';
import 'package:entrenaop/features/pro/presentation/widgets/pro_purchase_panel.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Promotion implements ProMilitaryPromotion, ProPurchaseRepository {
  @override
  final contracts = ContractFixture();
  @override
  bool get militaryEnabled => true;
  @override
  ProNativeStore get nativeStore => ProNativeStore.google;
  bool eligible = false;
  MilitaryPromotionRequest request = const MilitaryPromotionRequest(
    status: 'none',
    eligible: false,
  );
  int purchases = 0;
  int ordinaryPurchases = 0;
  @override
  bool get enabled => true;
  @override
  String get unavailableMessage => '';
  @override
  Future<List<ProStoreProduct>> products() async => const [
    ProStoreProduct(
      period: ProBillingPeriod.annual,
      identifier: 'annual',
      price: 39.99,
      priceLabel: '39,99 €',
      currencyCode: 'EUR',
    ),
    ProStoreProduct(
      period: ProBillingPeriod.monthly,
      identifier: 'monthly',
      price: 3.99,
      priceLabel: '3,99 €',
      currencyCode: 'EUR',
    ),
  ];
  @override
  Future<ProAccess> purchase(ProBillingPeriod period) async {
    ordinaryPurchases++;
    return synchronize();
  }

  @override
  Future<ProAccess> restore() => synchronize();

  @override
  Future<bool> hasMilitaryPromotion() async => eligible;
  @override
  Future<MilitaryPromotionRequest> militaryRequest() async =>
      MilitaryPromotionRequest(
        status: request.status,
        eligible: eligible,
        id: request.id,
      );
  @override
  Future<MilitaryPromotionRequest> submitMilitaryRequest() async =>
      request = const MilitaryPromotionRequest(
        status: 'pending',
        eligible: false,
        id: 'ref-test',
      );
  @override
  Future<ProStoreProduct> militaryProduct() async => const ProStoreProduct(
    period: ProBillingPeriod.annual,
    identifier: 'entrenaop_pro_military_annual:annual',
    price: 34.95,
    priceLabel: '34,95 €',
    currencyCode: 'EUR',
    isMilitary: true,
  );
  @override
  Future<ProAccess> buyMilitaryOffer() async {
    purchases++;
    return synchronize();
  }

  @override
  Future<ProAccess> synchronize() async => ProAccess(
    userId: 'athlete',
    isPro: false,
    checkedAt: DateTime.utc(2026, 12, 20),
    personalExercises: 0,
    personalSessions: 0,
  );
}

class _CampaignPromotion extends _Promotion implements ProCampaignPromotion {
  final List<ProCampaignRedemption> redemptions = [];
  bool campaignEnabled = true;
  int campaignPurchases = 0;
  bool confirmed = false;
  @override
  Future<ProAccess> synchronize() async {
    final checkedAt = DateTime.utc(2026, 12, 20);
    return ProAccess(
      userId: 'athlete',
      isPro: confirmed,
      checkedAt: checkedAt,
      validUntil: confirmed ? checkedAt.add(const Duration(hours: 1)) : null,
      personalExercises: 0,
      personalSessions: 0,
    );
  }

  @override
  Future<List<ProCampaignRedemption>> campaignRedemptions() async => [
    if (campaignEnabled) ...redemptions,
  ];
  @override
  Future<ProCampaignRedemption> redeemCampaign(String code) async {
    if (!campaignEnabled) {
      return const ProCampaignRedemption(status: 'unavailable');
    }
    if (code == 'AGOTADA') {
      return const ProCampaignRedemption(status: 'sold_out');
    }
    if (code != 'ENTRENA200') {
      return const ProCampaignRedemption(status: 'not_found');
    }
    const redemption = ProCampaignRedemption(
      status: 'assigned',
      id: 'campaign-reservation',
      name: 'Lanzamiento',
      store: 'google',
      firstPriceCents: 2499,
      renewalPriceCents: 3999,
      googleOffer: 'launch',
    );
    redemptions.add(redemption);
    return redemption;
  }

  @override
  Future<ProAccess> buyCampaign(String redemptionId) async {
    expect(redemptionId, 'campaign-reservation');
    campaignPurchases++;
    return synchronize();
  }
}

void main() {
  testWidgets('una campaña desactivada desaparece al actualizar la página', (
    tester,
  ) async {
    final repository = _CampaignPromotion();
    await repository.redeemCampaign('ENTRENA200');
    await tester.pumpWidget(
      MaterialApp(home: ProMilitaryPromotionPage(repository: repository)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lanzamiento'), findsOneWidget);

    repository.campaignEnabled = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Lanzamiento'), findsNothing);
    expect(find.text('Contratar por 24,99 €'), findsNothing);
    expect(repository.redemptions, hasLength(1));
  });

  testWidgets('la referencia del BOD se pide exclusivamente en el correo', (
    tester,
  ) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    Uri? email;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'launch');
      email = Uri.parse(call.arguments['url'] as String);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final repository = _Promotion()
      ..request = const MilitaryPromotionRequest(
        status: 'pending',
        eligible: false,
        id: 'ref-test',
      );
    await tester.pumpWidget(
      MaterialApp(home: ProMilitaryPromotionPage(repository: repository)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarifas especiales'));
    await tester.pumpAndSettle();
    expect(find.textContaining('fecha del BOD'), findsNothing);
    final contact = find.text('Contactar para verificar');
    await tester.ensureVisible(contact);
    await tester.tap(contact);
    await tester.pumpAndSettle();
    expect(email?.scheme, 'mailto');
    expect(email?.path, 'ayuda@entrenaop.es');
    expect(
      email?.queryParameters['subject'],
      'Solicitud tarifa militar · ref-test',
    );
    expect(email?.queryParameters['body'], contains('Referencia: ref-test'));
    expect(
      email?.queryParameters['body'],
      contains(
        'Si no dispones de correo institucional militar, indica el número y la fecha del BOD, así como la página o referencia de la resolución en la que figure tu condición militar o de reservista. No es necesario que adjuntes el documento.',
      ),
    );
  });

  for (final delayed in [false, true]) {
    testWidgets(
      'la campaña vuelve al origen solo tras confirmar Pro (retraso: $delayed)',
      (tester) async {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        final repository = _CampaignPromotion()..confirmed = !delayed;
        await repository.redeemCampaign('ENTRENA200');
        var returns = 0;
        await tester.pumpWidget(
          MaterialApp(
            home: ProMilitaryPromotionPage(
              repository: repository,
              onVerified: () => returns++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final buy = find.text('Contratar por 24,99 €');
        await tester.scrollUntilVisible(
          buy.hitTestable(),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(buy);
        await acceptPro(tester);
        await tester.pumpAndSettle();
        if (delayed) {
          expect(returns, 0);
          repository.confirmed = true;
          await tester.pump(const Duration(seconds: 6));
          await tester.pumpAndSettle();
        }
        expect(returns, 1);
        expect(repository.campaignPurchases, 1);
        await tester.pump(const Duration(seconds: 6));
        expect(returns, 1);
      },
    );
  }

  testWidgets(
    'promociones mantiene botones separados y texto legible a 320 px',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _CampaignPromotion()
        ..request = const MilitaryPromotionRequest(
          status: 'pending',
          eligible: false,
          id: '00000000-0000-4000-8000-000000000001',
        );
      await tester.pumpWidget(
        MaterialApp(
          theme: EntrenaTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: ProMilitaryPromotionPage(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      final contact = find.text('Contactar para verificar');
      final copy = find.text('Copiar referencia');
      expect(find.text('Promociones'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Tarifas especiales').hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Tarifas especiales'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        contact.hitTestable(),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        copy.hitTestable(),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getRect(copy).top,
        greaterThan(tester.getRect(contact).bottom),
      );
      await tester.scrollUntilVisible(
        find.text('Campañas promocionales').hitTestable(),
        -240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Campañas promocionales'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'las campañas muestran el precio inicial y la renovación y requieren otra acción para comprar',
    (tester) async {
      final repository = _CampaignPromotion();
      await tester.pumpWidget(
        MaterialApp(home: ProMilitaryPromotionPage(repository: repository)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lanzamiento'), findsNothing);
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'AGOTADA');
      await tester.ensureVisible(find.text('Validar código'));
      await tester.tap(find.text('Validar código'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.text('Se han agotado las plazas de esta promoción.'),
      );
      expect(repository.campaignPurchases, 0);
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'ENTRENA200');
      await tester.ensureVisible(find.text('Validar código'));
      await tester.tap(find.text('Validar código'));
      await tester.pumpAndSettle();
      expect(repository.campaignPurchases, 0);
      await tester.ensureVisible(find.text('24,99 € el primer año'));
      expect(
        find.text('Después 39,99 € al año. Renovación automática.'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Contratar por 24,99 €').hitTestable(),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Contratar por 24,99 €'));
      await acceptPro(tester);
      await tester.pumpAndSettle();
      expect(repository.campaignPurchases, 1);
    },
  );
  testWidgets(
    'la oferta principal reemplaza el precio anual al aprobar la tarifa',
    (tester) async {
      final repository = _Promotion()..eligible = true;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProPurchasePanel(
                repository: repository,
                onVerified: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Anual · tarifa especial'), findsOneWidget);
      expect(find.text('34,95 € / año'), findsOneWidget);
      expect(find.text('39,99 € / año'), findsNothing);
      final button = find.text('Probar por 34,95 €/año');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await acceptPro(tester);
      await tester.pumpAndSettle();
      expect(repository.purchases, 1);
      expect(repository.ordinaryPurchases, 0);
    },
  );
  testWidgets(
    'un código militar antiguo no concede la tarifa de acreditación',
    (tester) async {
      final repository = _CampaignPromotion();
      await tester.pumpWidget(
        MaterialApp(home: ProMilitaryPromotionPage(repository: repository)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pro anual · 34,95 € de prueba'), findsNothing);
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'OP-CORRECTO');
      await tester.ensureVisible(find.text('Validar código'));
      await tester.tap(find.text('Validar código'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Código promocional incorrecto'),
        findsOneWidget,
      );
      expect(find.text('Pro anual · 34,95 € de prueba'), findsNothing);
      expect(repository.purchases, 0);
      expect(repository.campaignPurchases, 0);
    },
  );
  testWidgets(
    'la aprobación y retirada actualizan el precio, incluso si se pulsa una tarifa anterior',
    (tester) async {
      final repository = _Promotion()..eligible = true;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProPurchasePanel(
                repository: repository,
                onVerified: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('34,95 € / año'), findsOneWidget);
      repository.eligible = false;
      final oldPrice = find.text('Probar por 34,95 €/año');
      await tester.ensureVisible(oldPrice);
      await tester.tap(oldPrice);
      await acceptPro(tester);
      await tester.pumpAndSettle();
      expect(repository.purchases, 0);
      expect(repository.ordinaryPurchases, 0);
      expect(find.text('39,99 € / año'), findsOneWidget);
      repository.eligible = true;
      final refresh = find.text('Actualizar modalidades');
      await tester.ensureVisible(refresh);
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.text('34,95 € / año'), findsOneWidget);
      expect(repository.purchases, 0);
    },
  );
  testWidgets(
    'la solicitud aprobada habilita el precio sin teclear otro código',
    (tester) async {
      final repository = _Promotion();
      await tester.pumpWidget(
        MaterialApp(home: ProMilitaryPromotionPage(repository: repository)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tarifas especiales'), findsOneWidget);
      final declaration = find.text(
        'Declaro que soy militar de las Fuerzas Armadas.',
      );
      expect(declaration, findsNothing);
      expect(find.textContaining('34,95 €'), findsNothing);
      await tester.tap(find.text('Tarifas especiales'));
      await tester.pumpAndSettle();
      expect(find.textContaining('34,95 €'), findsNothing);
      expect(
        find.text('Acreditación reservada a miembros de las Fuerzas Armadas.'),
        findsOneWidget,
      );
      await tester.tap(declaration);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Solicitar acreditación'));
      await tester.pumpAndSettle();
      expect(find.text('Solicitud pendiente'), findsOneWidget);
      expect(
        find.textContaining(
          'Si eres miembro de las Fuerzas Armadas, contacta con ayuda@entrenaop.es',
        ),
        findsOneWidget,
      );
      expect(find.text('Pro anual · 34,95 € de prueba'), findsNothing);
      repository.eligible = true;
      repository.request = const MilitaryPromotionRequest(
        status: 'approved',
        eligible: true,
        id: 'ref-test',
      );
      await tester.ensureVisible(find.text('Actualizar solicitud'));
      await tester.tap(find.text('Actualizar solicitud'));
      await tester.pumpAndSettle();
      expect(find.text('Pro anual · 34,95 € de prueba'), findsOneWidget);
      expect(repository.purchases, 0);
    },
  );
}
