import 'package:entrenaop/features/pro/presentation/widgets/pro_contract_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pro_contract_fixture.dart';

void main() {
  for (final scenario in [
    'volver',
    'offline',
    'cambio',
    'aceptar',
    'consulta',
  ]) {
    testWidgets('Contrato Pro · $scenario', (t) async {
      final fixture = ContractFixture();
      String? accepted;
      final consult = scenario == 'consulta';
      await t.binding.setSurfaceSize(const Size(340, 620));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  accepted = await reviewPro(
                    context,
                    fixture,
                    offer: consult ? null : 'Pro anual · 39,99 €',
                    receiptStore: consult ? 'APP_STORE' : null,
                  );
                },
                child: const Text('Ver'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('Ver');
      if (consult) {
        expect(find.byType(CheckboxListTile), findsNothing);
        await tap('Abrir historial de Apple');
        expect(fixture.opened?.host, 'reportaproblem.apple.com');
        await tap('Google Play');
        await tap('Formulario de desistimiento de Google');
        expect(fixture.opened?.path, '/googleplay/contact/withdrawal_form');
        await tap('Solicitar reembolso en Google Play');
        expect(fixture.opened?.path, '/googleplay/workflow/9813244');
        await tap('Modelo de desistimiento');
        String? copied;
        final messenger = t.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await tap('Copiar modelo');
        expect(copied, contains('desisto de mi suscripción'));
        expect(find.text('Modelo copiado'), findsOneWidget);
        await tap('Cerrar');
      } else {
        expect(
          t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
        if (scenario == 'volver') {
          await tap('Volver');
        } else {
          await tap('Acepto las condiciones de Pro');
          if (scenario == 'cambio') fixture.account = 'b';
          if (scenario == 'offline') fixture.fail = true;
          await tap('Continuar a la tienda');
          if (scenario != 'aceptar') {
            expect(
              find.textContaining('La compra no se ha iniciado'),
              findsOneWidget,
            );
            await tap('Volver');
          }
        }
      }
      expect(accepted, scenario == 'aceptar' ? 'a' : null);
      expect(fixture.accepts, scenario == 'aceptar' ? 1 : 0);
      expect(t.takeException(), isNull);
    });
  }
}
