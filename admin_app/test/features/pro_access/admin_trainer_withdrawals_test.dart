import 'package:entrenaop_admin/features/pro_access/application/admin_pro_access_repository.dart';
import 'package:entrenaop_admin/features/pro_access/presentation/admin_trainer_withdrawals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Queue implements AdminWithdrawalRepository {
  String? action;
  @override
  Future<List<WithdrawalRequest>> withdrawals({String? review}) async {
    action = review;
    return review != null
        ? []
        : [
            WithdrawalRequest(
              reference: 'ref1',
              order: 'pedido1',
              email: 'qa@example.invalid',
              name: 'Prueba',
              date: DateTime(2026),
            ),
          ];
  }
}

void main() {
  testWidgets('La revisión requiere confirmación y retira solo su referencia', (
    tester,
  ) async {
    final q = _Queue();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AdminTrainerWithdrawals(repository: q)),
      ),
    );
    await tester.pumpAndSettle();
    for (final button in ['Volver', 'Confirmar revisión']) {
      expect(q.action, isNull);
      await tester.tap(find.text('Marcar como revisado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }
    expect(q.action, 'ref1');
    expect(find.textContaining('pendientes · 0'), findsOneWidget);
  });
}
