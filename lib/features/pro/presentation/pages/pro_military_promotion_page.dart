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
  List<ProCampaignRedemption> _campaigns = [];
  ProCampaignPromotion? get _campaignRepository =>
      widget.repository is ProCampaignPromotion
      ? widget.repository as ProCampaignPromotion
      : null;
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
      if (_request != null &&
          !_busy &&
          (ModalRoute.of(context)?.isCurrent ?? true) &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _refresh();
      }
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
    if (_campaignRepository case final repository?) {
      _campaigns = await repository.campaignRedemptions();
    }
  });

  Future<void> _submit() => _run(() async {
    _request = await widget.repository.submitMilitaryRequest();
    _eligible = _request!.eligible;
    _declared = false;
  });

  Future<void> _redeem() => _run(() async {
    if (_campaignRepository case final repository?) {
      final result = await repository.redeemCampaign(_code.text);
      if (result.status != 'not_found') {
        if (result.id != null) {
          _campaigns = await repository.campaignRedemptions();
          if (mounted) _code.clear();
          _message = result.status == 'assigned'
              ? 'Plaza reservada. Revisa las condiciones y contrata cuando quieras antes de la fecha límite.'
              : 'Esta cuenta ya ha usado el código de campaña.';
        } else {
          _message = switch (result.status) {
            'sold_out' => 'Se han agotado las plazas de esta promoción.',
            'unavailable' =>
              'Esta promoción no está disponible en este momento.',
            'apple_unavailable' => 'No quedan códigos de Apple disponibles. No se ha reservado ninguna plaza.',
            'active_pro' => 'Ya tienes acceso Pro; podrás utilizar la campaña cuando termine tu acceso actual, si sigue disponible.',
            _ => 'No se ha podido reservar la plaza.',
          };
        }
        return;
      }
    }
    _message = 'Código promocional incorrecto o caducado.';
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
    if (_campaignRepository case final repository?) {
      _campaigns = await repository.campaignRedemptions();
    }
    _message = access.isPro
        ? 'Tu acceso Pro está activo.'
        : 'Todavía no hay una compra confirmada.';
  });

  Future<void> _buyCampaign(ProCampaignRedemption campaign) => _run(() async {
    final access = await _campaignRepository!.buyCampaign(campaign.id!);
    _campaigns = await _campaignRepository!.campaignRedemptions();
    _message = access.isPro ? 'Tu acceso Pro está activo.' : 'No hay todavía una compra confirmada. Comprueba el acceso tras cerrar la tienda.';
  });

  String _euros(int cents) =>
      '${(cents / 100).toStringAsFixed(2).replaceAll('.', ',')} €';

  Widget _campaignCard(ProCampaignRedemption campaign) {
    final apple = campaign.store == 'apple';
    final sameStore =
        apple == (widget.repository.nativeStore == ProNativeStore.apple);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              campaign.name ?? 'Promoción',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              '${_euros(campaign.firstPriceCents!)} el primer año',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              'Después ${_euros(campaign.renewalPriceCents!)} al año. Renovación automática.',
            ),
            if (campaign.endsAt case final end?)
              Text(
                'Hasta el ${MaterialLocalizations.of(context).formatCompactDate(end.toLocal())}.',
              ),
            if (campaign.status == 'confirmed')
              const Text('Compra promocional confirmada.')
            else if (campaign.status == 'expired')
              const Text('La promoción ha caducado.')
            else if (!sameStore)
              Text(
                'Plaza reservada en ${apple ? 'App Store' : 'Google Play'}. Continúa en ese dispositivo.',
              )
            else ...[
              if (apple)
                const Text(
                  'Se copiará tu código personal de Apple. Pégalo en el diálogo de App Store y comprueba el importe antes de confirmar.',
                ),
              FilledButton(
                onPressed: _busy ? null : () => _buyCampaign(campaign),
                child: Text(
                  apple
                      ? 'Canjear en App Store'
                      : 'Contratar por ${_euros(campaign.firstPriceCents!)}',
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _checkAccess,
                child: const Text('Comprobar acceso'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Promociones')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    'Tarifa militar de Pro',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Text(
                    '34,95 € al año con renovación al mismo precio para militares acreditados.',
                  ),
                  if (_eligible) ...[
                    const Text(
                      'Tu tarifa está autorizada. Ya puedes contratar Pro a 34,95 € por año en la tienda.',
                    ),
                    if (_request?.verifiedUntil case final date?)
                      Text(
                        'Verificación vigente hasta el ${MaterialLocalizations.of(context).formatCompactDate(date.toLocal())}.',
                      ),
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
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Text(
                      'Contacta con ayuda@entrenaop.es desde tu correo institucional si dispones de él. Podemos indicarte otras formas de acreditación. Oculta los datos que no necesitemos verificar.',
                    ),
                    if (_request?.id case final reference?) ...[
                      FilledButton(
                        onPressed: _busy ? null : _sendVerification,
                        child: const Text('Contactar para verificar'),
                      ),
                      Text(
                        'Referencia de solicitud',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      SelectableText(
                        reference,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () async {
                                await Clipboard.setData(
                                  ClipboardData(text: reference),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Referencia copiada.'),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.copy),
                        label: const Text('Copiar referencia'),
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
                          : (value) =>
                                setState(() => _declared = value ?? false),
                    ),
                    FilledButton(
                      onPressed: _busy || !_declared ? null : _submit,
                      child: const Text('Solicitar tarifa militar'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_campaignRepository != null) ...[
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      'Campañas promocionales',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Text(
                      'Introduce tu código para reservar una plaza. Cada cuenta puede utilizar la campaña una vez.',
                    ),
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
                  ],
                ),
              ),
            ),
            for (final campaign in _campaigns) ...[
              const SizedBox(height: 12),
              _campaignCard(campaign),
            ],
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
