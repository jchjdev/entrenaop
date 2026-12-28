import 'package:entrenaop_admin/features/pro_access/application/admin_pro_access_repository.dart';
import 'package:entrenaop_admin/features/pro_access/presentation/admin_account_deletion_queue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Queue implements AdminAccountDeletionRepository {
  int retries = 0;
  @override
  Future<List<AdminAccountDeletionRequest>> deletionRequests() async => [
    if (retries == 0)
      AdminAccountDeletionRequest(
        id: 'deletion',
        email: 'tester@example.invalid',
        state: 'review',
        reviewReason: 'professional',
        requestedAt: DateTime.utc(2026, 12, 23),
      ),
  ];
  @override
  Future<String> retryDeletion(String requestId) async {
    expect(requestId, 'deletion');
    retries++;
    return 'completed';
  }
}

void main() {
  testWidgets('una reevaluación requiere confirmar y actualiza la cola', (
    tester,
  ) async {
    final queue = _Queue();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AdminAccountDeletionQueue(repository: queue)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Relaciones o datos profesionales compartidos\nReferencia deletion',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Reevaluar'));
    await tester.pumpAndSettle();
    expect(queue.retries, 0);
    await tester.tap(find.text('Volver'));
    await tester.pumpAndSettle();
    expect(queue.retries, 0);
    await tester.tap(find.text('Reevaluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reevaluar'));
    await tester.pumpAndSettle();
    expect(queue.retries, 1);
    expect(find.text('No hay solicitudes pendientes.'), findsOneWidget);
  });
}
