import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_access/account_deletion/domain.dart';
import 'package:trainer_access/account_deletion/presentation.dart';
import 'package:trainer_access/application/trainer_security.dart';

class _Repository implements AccountDeletionRepository {
  AccountDeletionRequest? saved;
  int requests = 0;
  bool loseResponse = false;
  bool needsSecondFactor = false;

  @override
  Future<AccountDeletionRequest?> current() async {
    if (needsSecondFactor) {
      throw const AccountDeletionException(AccountDeletionFailure.secondFactor);
    }
    return saved;
  }

  @override
  Future<AccountDeletionRequest> request(String confirmation) async {
    expect(confirmation, 'ELIMINAR');
    requests++;
    saved ??= AccountDeletionRequest(
      id: 'deletion-reference',
      state: AccountDeletionState.requested,
      requestedAt: DateTime.utc(2026, 12, 23),
    );
    if (loseResponse) {
      throw const AccountDeletionException(AccountDeletionFailure.unavailable);
    }
    return saved!;
  }
}

class _Security implements TrainerSecurity {
  _Security(this.repository);
  final _Repository repository;
  @override
  Future<bool> assured() async => !repository.needsSecondFactor;
  @override
  Future<List<String>> factors() async => ['factor'];
  @override
  Future<TrainerTotpSetup> enroll() async =>
      throw UnsupportedError('Ya existe un autenticador');
  @override
  Future<void> verify(String factor, String code) async {
    expect(factor, 'factor');
    expect(code, '123456');
    repository.needsSecondFactor = false;
  }
}

Future<void> _open(
  WidgetTester tester,
  _Repository repository, {
  TrainerSecurity? security,
  Future<void> Function()? onSignOut,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAccountDeletion(
              context,
              repository,
              security: security,
              onSignOut: onSignOut,
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el cierre tardío de la baja conserva la pantalla de acceso', (
    tester,
  ) async {
    final repository = _Repository()
      ..saved = AccountDeletionRequest(
        id: 'reference',
        state: AccountDeletionState.requested,
        requestedAt: DateTime.utc(2026, 12, 28),
      );
    final signOut = Completer<void>();
    await _open(tester, repository, onSignOut: () => signOut.future);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pump();
    // El cambio de identidad inicia la navegación antes de terminar el logout.
    unawaited(
      navigator.pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Iniciar sesión')),
        ),
        (_) => false,
      ),
    );
    await tester.pump();
    signOut.complete();
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'la cuenta que exige MFA puede verificarlo desde el mismo diálogo',
    (tester) async {
      final repository = _Repository()..needsSecondFactor = true;
      await _open(tester, repository, security: _Security(repository));
      expect(
        find.text('Introduce el código de tu aplicación de autenticación.'),
        findsOneWidget,
      );
      expect(find.text('Solicitar eliminación'), findsNothing);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verificar'));
      await tester.pumpAndSettle();
      expect(find.text('Solicitar eliminación'), findsOneWidget);
      expect(repository.requests, 0);
    },
  );
  testWidgets('la confirmación explícita inicia una solicitud una sola vez', (
    tester,
  ) async {
    final repository = _Repository();
    await _open(tester, repository);
    final submit = find.widgetWithText(FilledButton, 'Solicitar eliminación');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'ELIMINAR');
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(repository.requests, 1);
    expect(find.text('Tu solicitud está registrada.'), findsOneWidget);
    expect(find.text('deletion-reference'), findsOneWidget);
    expect(submit, findsNothing);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Tu solicitud está registrada.'), findsOneWidget);
    expect(repository.requests, 1);
  });

  testWidgets('recupera una solicitud registrada si la respuesta se pierde', (
    tester,
  ) async {
    final repository = _Repository()..loseResponse = true;
    await _open(tester, repository);
    await tester.enterText(find.byType(TextField), 'ELIMINAR');
    await tester.pumpAndSettle();
    final submit = find.text('Solicitar eliminación');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Solicitar eliminación'), findsNothing);
    await tester.tap(find.text('Actualizar estado'));
    await tester.pumpAndSettle();
    expect(find.text('Tu solicitud está registrada.'), findsOneWidget);
    expect(repository.requests, 1);
  });

  testWidgets(
    'permite conservar la referencia y salir tras registrar la baja',
    (tester) async {
      final repository = _Repository();
      var signedOut = false;
      await _open(
        tester,
        repository,
        onSignOut: () async {
          signedOut = true;
        },
      );
      await tester.enterText(find.byType(TextField), 'ELIMINAR');
      await tester.pumpAndSettle();
      final submit = find.text('Solicitar eliminación');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('deletion-reference'), findsOneWidget);
      expect(find.text('Copiar referencia'), findsOneWidget);
      expect(signedOut, isFalse);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(signedOut, isTrue);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets(
    'una solicitud en revisión no anuncia que la cuenta se haya eliminado',
    (tester) async {
      final repository = _Repository()
        ..saved = AccountDeletionRequest(
          id: 'review-reference',
          state: AccountDeletionState.review,
          requestedAt: DateTime.utc(2026, 12, 23),
        );
      await _open(tester, repository);
      expect(find.text('Tu solicitud está en revisión.'), findsOneWidget);
      expect(find.text('review-reference'), findsOneWidget);
      expect(find.text('Solicitar eliminación'), findsNothing);
    },
  );
}
