import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/pro/domain/pro_purchases.dart';
import 'package:entrenaop/features/pro/presentation/pages/pro_military_promotion_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Promotion implements ProMilitaryPromotion {
  @override
  bool get militaryEnabled => true;
  @override
  ProNativeStore get nativeStore => ProNativeStore.google;
  bool eligible = false;
  int purchases = 0;

  @override
  Future<bool> hasMilitaryPromotion() async => eligible;
  @override
  Future<bool> redeemMilitaryPromotion(String code) async =>
      eligible = code == 'OP-CORRECTO';
  @override
  Future<String?> appleOfferCode() async => null;
  @override
  Future<void> presentAppleOffer() async {}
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
}
