import 'package:entrenaop/features/pro/domain/pro_purchases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class ContractFixture implements ProContracts {
  @override
  String? account = 'a';
  @override
  ProNativeStore? store = ProNativeStore.google;
  bool fail = false;
  int accepts = 0;
  Uri? opened;
  @override
  Future<DateTime?> acceptedAt(
    String owner,
    ProNativeStore? channel, {
    required bool accept,
  }) async {
    if (fail) throw StateError('offline');
    if (!accept) return null;
    accepts++;
    return DateTime.utc(2026);
  }

  @override
  Future<bool> open(Uri destination) async {
    opened = destination;
    return true;
  }
}

Future<void> acceptPro(WidgetTester t) async {
  await t.pumpAndSettle();
  final check = find.text('Acepto las condiciones de Pro');
  await t.ensureVisible(check);
  await t.pumpAndSettle();
  await t.tap(check);
  await t.pump();
  await t.tap(find.widgetWithText(FilledButton, 'Continuar a la tienda'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}
