import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/account_deletion/domain.dart';
import 'package:entrenaop_trainer/trainer_account_deletion_page.dart';
import 'package:entrenaop_trainer/trainer_account_page.dart';

import '../../packages/trainer_access/test_support/fake_trainer_repository.dart';
import 'trainer_security_page_test.dart' show SecurityFake;

class _Receipts implements AccountDeletionReceiptRepository {
  @override
  Future<AccountDeletionReceipt?> find(String reference) async =>
      switch (reference) {
        'fixture' => const AccountDeletionReceipt(completed: true),
        'pending' => const AccountDeletionReceipt(completed: false),
        'malformed' => throw const FormatException(),
        'external' => const AccountDeletionReceipt(
          completed: false,
          accountRemoved: true,
        ),
        _ => null,
      };
}

class _DeletionRepository implements AccountDeletionRepository {
  @override
  Future<AccountDeletionRequest?> current() async => null;
  @override
  Future<AccountDeletionRequest> request(String confirmation) async =>
      throw UnsupportedError('No se confirma en esta prueba');
}

void main() {
  testWidgets('el preparador abre la solicitud desde Mi cuenta', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TrainerAccountPage(
          email: 'prueba@example.invalid',
          access: FakeTrainerRepository(),
          security: SecurityFake(),
          onSignOut: () async {},
          accountDeletion: _DeletionRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final link = find.text('Eliminar mi cuenta');
    await tester.scrollUntilVisible(link, 220);
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });
  testWidgets(
    'la persona sin sesión puede consultar la referencia de una cuenta eliminada',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: TrainerAccountDeletionPage(receipts: _Receipts())),
      );
      await tester.enterText(find.byType(TextField), 'fixture');
      await tester.tap(find.text('Consultar estado'));
      await tester.pumpAndSettle();
      expect(
        find.text('La eliminación de la cuenta ha finalizado.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('cada estado corresponde solo a la referencia consultada', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TrainerAccountDeletionPage(receipts: _Receipts())),
    );
    String? previous;
    for (final entry in {
      'fixture': 'La eliminación de la cuenta ha finalizado.',
      ' pending ': 'La solicitud se está tramitando.',
      'unknown': 'No encontramos esa referencia.',
      'malformed': 'Revisa la referencia de la solicitud.',
    }.entries) {
      await tester.enterText(find.byType(TextField), entry.key);
      await tester.pump();
      if (previous != null) expect(find.text(previous), findsNothing);
      await tester.tap(find.text('Consultar estado'));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
      previous = entry.value;
    }
  });

  testWidgets(
    'el enlace de inicio de sesión conserva el destino de eliminación',
    (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                TrainerAccountDeletionPage(receipts: _Receipts()),
          ),
          GoRoute(
            path: '/login',
            builder: (_, state) => Scaffold(
              body: Text(state.uri.queryParameters['next'] ?? 'sin destino'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(
        find.text('Iniciar sesión para solicitar la eliminación'),
      );
      await tester.pumpAndSettle();
      expect(find.text('account-deletion'), findsOneWidget);
    },
  );

  testWidgets(
    'distingue la cuenta retirada de una comprobación externa pendiente',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: TrainerAccountDeletionPage(receipts: _Receipts())),
      );
      await tester.enterText(find.byType(TextField), 'external');
      await tester.tap(find.text('Consultar estado'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Tu cuenta de EntrenaOP ya está eliminada. Quedan comprobaciones con proveedores externos.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('La eliminación de la cuenta ha finalizado.'),
        findsNothing,
      );
    },
  );
}
