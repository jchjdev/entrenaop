import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/pro_purchases.dart';

class ProMilitaryPromotionPage extends StatefulWidget {
  const ProMilitaryPromotionPage({required this.repository, super.key});

  final ProMilitaryPromotion repository;

  @override
  State<ProMilitaryPromotionPage> createState() =>
      _ProMilitaryPromotionPageState();
}

class _ProMilitaryPromotionPageState extends State<ProMilitaryPromotionPage> {
  final _code = TextEditingController();
  bool _eligible = false;
  bool _busy = false;
  bool _appleCodeCopied = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _run(() async {
      _eligible = await widget.repository.hasMilitaryPromotion();
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } on ProPurchaseException catch (error) {
      _message = error.message;
    } catch (_) {
      _message = 'No se pudo completar la operación. Vuelve a intentarlo.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _redeem() => _run(() async {
    _eligible = await widget.repository.redeemMilitaryPromotion(_code.text);
    if (_eligible) {
      if (mounted) _code.clear();
    } else {
      _message = 'Código incorrecto, caducado o asignado a otra cuenta.';
    }
  });

  Future<void> _purchase() => _run(() async {
    if (widget.repository.nativeStore == ProNativeStore.apple) {
      final code = await widget.repository.appleOfferCode();
      if (code == null) {
        _message = 'Aún no hay códigos de prueba de Apple disponibles.';
        return;
      }
      if (!mounted) return;
      await Clipboard.setData(ClipboardData(text: code));
      _appleCodeCopied = true;
      _message = 'Código de Apple copiado. Abre el canje, pégalo y comprueba el importe antes de confirmar.';
    } else {
      final access = await widget.repository.buyMilitaryOffer();
      _message = access.isPro
          ? 'Tu acceso Pro está activo.'
          : 'Compra pendiente de confirmación. Comprueba el acceso.';
    }
  });

  Future<void> _checkAccess() => _run(() async {
    final access = await widget.repository.synchronize();
    _message = access.isPro
        ? 'Tu acceso Pro está activo.'
        : 'Todavía no hay una compra confirmada.';
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Canjear código promocional')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Tarifa militar de Pro',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          const Text(
            'Prueba de la oferta anual. Si has recibido un código de EntrenaOP, introdúcelo en tu cuenta.',
          ),
          const SizedBox(height: 16),
          if (!_eligible) ...[
            TextField(
              controller: _code,
              enabled: !_busy,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Código promocional',
              ),
            ),
            FilledButton(
              onPressed: _busy ? null : _redeem,
              child: const Text('Validar código'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Solicita tu código a ayuda@entrenaop.es indicando el correo de tu cuenta.',
            ),
          ] else ...[
            const Text(
              'Código validado. La oferta de prueba cuesta 34,95 € el primer año. Después, la suscripción renueva al precio anual ordinario (39,99 € actualmente) si no se cancela. La renovación de la tarifa militar está pendiente de configurar.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _purchase,
              child: Text(
                widget.repository.nativeStore == ProNativeStore.apple
                    ? 'Copiar código de Apple'
                    : 'Pro anual · 34,95 € de prueba',
              ),
            ),
            if (widget.repository.nativeStore == ProNativeStore.apple)
              OutlinedButton(
                onPressed: _busy || !_appleCodeCopied
                    ? null
                    : () => _run(widget.repository.presentAppleOffer),
                child: const Text('Abrir canje en App Store'),
              ),
            OutlinedButton(
              onPressed: _busy ? null : _checkAccess,
              child: const Text('Comprobar acceso'),
            ),
          ],
          if (_busy) const LinearProgressIndicator(),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!),
          ],
        ],
      ),
    ),
  );
}
