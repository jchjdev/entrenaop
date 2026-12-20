import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/pro_purchases.dart';

class ProMilitaryPromotionPage extends StatefulWidget {
  const ProMilitaryPromotionPage({required this.repository, super.key});

  final ProMilitaryPromotion repository;

  @override
  State<ProMilitaryPromotionPage> createState() =>
      _ProMilitaryPromotionPageState();
}

class _ProMilitaryPromotionPageState extends State<ProMilitaryPromotionPage>
    with WidgetsBindingObserver {
  final _code = TextEditingController();
  MilitaryPromotionRequest? _request;
  Timer? _refreshTimer;
  bool _eligible = false;
  bool _busy = false;
  bool _declared = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    _refreshTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_request?.status == 'pending' && !_busy) _refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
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

  Future<void> _refresh() => _run(() async {
    final request = await widget.repository.militaryRequest();
    _request = request;
    _eligible = request.eligible;
  });

  Future<void> _submit() => _run(() async {
    _request = await widget.repository.submitMilitaryRequest();
    _eligible = _request!.eligible;
    _declared = false;
  });

  Future<void> _redeem() => _run(() async {
    _eligible = await widget.repository.redeemMilitaryPromotion(_code.text);
    if (_eligible) {
      if (mounted) _code.clear();
    } else {
      _message = 'Código incorrecto, caducado o asignado a otra cuenta.';
    }
  });

  Future<void> _sendVerification() => _run(() async {
    final id = _request?.id;
    if (id == null) return;
    final uri = Uri(
      scheme: 'mailto',
      path: 'ayuda@entrenaop.es',
      query:
          'subject=${Uri.encodeComponent('Solicitud tarifa militar · $id')}&body=${Uri.encodeComponent('Referencia: $id\nCorreo de mi cuenta de EntrenaOP: ')}',
    );
    if (!await launchUrl(uri)) {
      _message = 'Escribe a ayuda@entrenaop.es indicando la referencia de tu solicitud.';
    }
  });

  Future<void> _purchase() => _run(() async {
    final access = await widget.repository.buyMilitaryOffer();
    _message = access.isPro
        ? 'Tu acceso Pro está activo.'
        : 'Compra pendiente de confirmación. Comprueba el acceso.';
  });

  Future<void> _checkAccess() => _run(() async {
    final access = await widget.repository.synchronize();
    _message = access.isPro
        ? 'Tu acceso Pro está activo.'
        : 'Todavía no hay una compra confirmada.';
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tarifa militar y promociones')),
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
            '34,95 € al año con renovación al mismo precio. Disponible para militares con solicitud aprobada.',
          ),
          const SizedBox(height: 16),
          if (_eligible) ...[
            const Text(
              'Tu tarifa está autorizada. Ya puedes contratar Pro a 34,95 € por año en la tienda.',
            ),
            if (_request?.verifiedUntil case final date?)
              Text(
                'Verificación vigente hasta el ${MaterialLocalizations.of(context).formatCompactDate(date.toLocal())}.',
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _purchase,
              child: const Text('Pro anual · 34,95 € de prueba'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : _checkAccess,
              child: const Text('Comprobar acceso'),
            ),
          ] else if (_request?.status == 'pending') ...[
            Text(
              'Solicitud pendiente',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Escribe a ayuda@entrenaop.es desde tu correo institucional si dispones de él. Si necesitas otra forma de acreditar tu condición, te indicaremos por correo qué información es suficiente. Oculta los datos que no hagan falta para verificarla.',
            ),
            const SizedBox(height: 12),
            if (_request?.id case final reference?) ...[
              SelectableText(reference),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => Clipboard.setData(ClipboardData(text: reference)),
                icon: const Icon(Icons.copy),
                label: const Text('Copiar referencia'),
              ),
              FilledButton(
                onPressed: _busy ? null : _sendVerification,
                child: const Text('Contactar para verificar'),
              ),
            ],
            TextButton(
              onPressed: _busy ? null : _refresh,
              child: const Text('Actualizar solicitud'),
            ),
            const Text(
              'Cuando se apruebe, la tarifa se habilitará directamente en tu cuenta.',
            ),
          ] else if (_request != null) ...[
            if (_request!.status == 'rejected')
              const Text(
                'La solicitud anterior no se ha aprobado. Puedes solicitar una nueva revisión.',
              ),
            if (_request!.status == 'expired')
              const Text(
                'La verificación anterior ha caducado. Solicita una nueva comprobación.',
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Declaro que actualmente soy militar.'),
              value: _declared,
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _declared = value ?? false),
            ),
            FilledButton(
              onPressed: _busy || !_declared ? null : _submit,
              child: const Text('Solicitar tarifa militar'),
            ),
            const SizedBox(height: 24),
          ],
          if (!_eligible) ...[
            Text(
              '¿Ya tienes un código?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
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
            OutlinedButton(
              onPressed: _busy ? null : _redeem,
              child: const Text('Validar código'),
            ),
          ],
          if (_busy) const LinearProgressIndicator(),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!),
          ],
          if (_request == null && !_busy)
            TextButton(onPressed: _refresh, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}
