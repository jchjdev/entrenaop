import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/pro/domain/pro_purchases.dart';
import 'package:entrenaop/features/pro/domain/pro_offer.dart';
import 'package:entrenaop/features/pro/presentation/pages/pro_military_promotion_page.dart';
import 'package:entrenaop/features/pro/presentation/widgets/pro_purchase_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Promotion implements ProMilitaryPromotion, ProPurchaseRepository {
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
  Future<bool> redeemMilitaryPromotion(String code) async =>
      eligible = code == 'OP-CORRECTO';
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

void main() {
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
      expect(find.text('Anual militar'), findsOneWidget);
      expect(find.text('34,95 € / año'), findsOneWidget);
      expect(find.text('39,99 € / año'), findsNothing);
      final button = find.text('Probar por 34,95 €/año');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(repository.purchases, 1);
      expect(repository.ordinaryPurchases, 0);
    },
  );
  testWidgets(
    'el código válido muestra la oferta sin iniciar ni conceder Pro',
    (tester) async {
      final repository = _Promotion();
      await tester.pumpWidget(
        MaterialApp(home: ProMilitaryPromotionPage(repository: repository)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pro anual · 34,95 € de prueba'), findsNothing);
      await tester.enterText(find.byType(TextField), 'OP-AJENO');
      await tester.tap(find.text('Validar código'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Código incorrecto'), findsOneWidget);
      expect(repository.purchases, 0);

      await tester.enterText(find.byType(TextField), 'OP-CORRECTO');
      await tester.tap(find.text('Validar código'));
      await tester.pumpAndSettle();
      expect(find.text('Pro anual · 34,95 € de prueba'), findsOneWidget);
      expect(repository.purchases, 0);
      await tester.tap(find.text('Pro anual · 34,95 € de prueba'));
      await tester.pumpAndSettle();
      expect(repository.purchases, 1);
      expect(
        find.textContaining('Compra pendiente de confirmación'),
        findsOneWidget,
      );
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
      await tester.tap(find.text('Declaro que actualmente soy militar.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Solicitar tarifa militar'));
      await tester.pumpAndSettle();
      expect(find.text('Solicitud pendiente'), findsOneWidget);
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
