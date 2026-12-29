import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_access/legal/domain.dart';
import 'package:trainer_access/legal/presentation.dart';

class _Terms implements TermsRepository {
  int reads = 0, writes = 0;
  bool loseResponse = false;
  DateTime? receipt;
  @override
  Future<DateTime?> acceptedAt() async {
    reads++;
    return receipt;
  }

  @override
  Future<DateTime> accept() async {
    writes++;
    receipt = DateTime(2026, 12, 28);
    if (loseResponse) throw Exception();
    return receipt!;
  }
}

void main() {
  testWidgets('La consulta pública y la privacidad no registran nada', (
    tester,
  ) async {
    final terms = _Terms();
    for (final privacy in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            key: ValueKey(privacy),
            body: TrialDocument(
              privacy: privacy,
              repository: privacy ? terms : null,
            ),
          ),
        ),
      );
      if (privacy) {
        await tester.scrollUntilVisible(find.text('Carrera con el móvil'), 120);
        expect(find.text('Carrera con el móvil'), findsOneWidget);
        expect(
          find.textContaining('sin enviar las coordenadas'),
          findsOneWidget,
        );
      }
      await tester.fling(find.byType(ListView), const Offset(0, -4000), 5000);
      await tester.pumpAndSettle();
      expect(find.byType(TermsAcceptance), findsNothing);
    }
    expect(terms.reads + terms.writes, 0);
  });
  for (final lost in [false, true]) {
    testWidgets('Confirmación explícita, respuesta perdida $lost', (
      tester,
    ) async {
      final terms = _Terms()..loseResponse = lost;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TrialLegalLinks(repository: terms)),
        ),
      );
      await tester.tap(find.text('Condiciones de uso'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(terms.writes, 0);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      if (lost) {
        await tester.ensureVisible(find.text('Consultar de nuevo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Consultar de nuevo'));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Aceptadas el 28/12/2026'), findsOneWidget);
      expect(terms.writes, 1);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(TrialLegalLinks), findsOneWidget);
    });
  }
}
