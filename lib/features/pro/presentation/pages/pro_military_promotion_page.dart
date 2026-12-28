import '../widgets/pro_contract_dialog.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/pro_access.dart';
import '../../domain/pro_purchases.dart';

class ProMilitaryPromotionPage extends StatefulWidget {
  const ProMilitaryPromotionPage({
    required this.repository,
    this.onVerified,
    super.key,
  });

  final ProMilitaryPromotion repository;
  final VoidCallback? onVerified;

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
  Timer? _purchaseCheckTimer;
  bool _verifiedPurchase = false;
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
      if ((_request != null || _campaigns.isNotEmpty) &&
          !_busy &&
          _purchaseCheckTimer == null &&
          (ModalRoute.of(context)?.isCurrent ?? true) &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _refresh();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _busy) return;
    if (_verifiedPurchase) {
      _returnAfterPurchase();
    } else if (_purchaseCheckTimer != null) {
      _checkAccess();
    } else {
      _refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _purchaseCheckTimer?.cancel();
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
        if (result.status == 'unavailable') {
          _campaigns = await repository.campaignRedemptions();
        }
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
    final body =
        'Solicito acreditar mi condición de militar de las Fuerzas Armadas.\n\n'
        'Referencia: $id\nCorreo de mi cuenta de EntrenaOP: \n\n'
        'Si no dispones de correo institucional militar, indica el número y la fecha del BOD, '
        'así como la página o referencia de la resolución en la que figure tu condición militar '
        'o de reservista. No es necesario que adjuntes el documento.';
    final uri = Uri(
      scheme: 'mailto',
      path: 'ayuda@entrenaop.es',
      query:
          'subject=${Uri.encodeComponent('Solicitud tarifa militar · $id')}&body=${Uri.encodeComponent(body)}',
    );
    if (!await launchUrl(uri)) {
      _message = 'Escribe a ayuda@entrenaop.es indicando la referencia de tu solicitud.';
    }
  });

  void _returnAfterPurchase() {
    if (!mounted ||
        !_verifiedPurchase ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    _verifiedPurchase = false;
    widget.onVerified?.call();
  }

  bool _verified(ProAccess access) {
    if (!access.isPro) return false;
    _purchaseCheckTimer?.cancel();
    _purchaseCheckTimer = null;
    _message = 'Tu acceso Pro está activo.';
    _verifiedPurchase = true;
    _returnAfterPurchase();
    return true;
  }

  void _schedulePurchaseChecks() {
    if (!mounted) return;
    _purchaseCheckTimer?.cancel();
    var attempts = 0;
    // La confirmación puede llegar después de cerrar la hoja de la tienda.
    _purchaseCheckTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (_busy ||
          !mounted ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      if (++attempts >= 4) {
        timer.cancel();
        _purchaseCheckTimer = null;
      }
      unawaited(_checkAccess());
    });
  }

  Future<void> _completePurchase(
    String offer,
    Future<ProAccess> Function() purchase,
  ) async {
    final contracts = widget.repository.contracts;
    final id = await reviewPro(context, contracts, offer: offer);
    if (!mounted || id == null || contracts.account != id) return;
    await _run(() async {
      try {
        final access = await purchase();
        if (_verified(access)) return;
        _message = 'Compra pendiente de confirmación. Comprobaremos tu acceso automáticamente.';
        _schedulePurchaseChecks();
      } on ProPurchaseException catch (error) {
        if (error.pending) _schedulePurchaseChecks();
        rethrow;
      }
    });
  }

  Future<void> _purchase() => _completePurchase(
    'Pro anual · 34,95 € al año, también al renovar',
    widget.repository.buyMilitaryOffer,
  );

  Future<void> _checkAccess() => _run(() async {
    final access = await widget.repository.synchronize();
    if (_verified(access)) return;
    if (_campaignRepository case final repository?) {
      _campaigns = await repository.campaignRedemptions();
    }
    _message = _purchaseCheckTimer == null
        ? 'Todavía no hay una compra confirmada.'
        : 'Compra pendiente de confirmación. Comprobaremos tu acceso automáticamente.';
  });

  Future<void> _buyCampaign(
    ProCampaignRedemption campaign,
  ) => _completePurchase(
    'Pro · ${_euros(campaign.firstPriceCents!)} el primer año. Después ${_euros(campaign.renewalPriceCents!)} al año.',
    () => _campaignRepository!.buyCampaign(campaign.id!),
  );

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
                onPressed: _busy || _purchaseCheckTimer != null
                    ? null
                    : () => _buyCampaign(campaign),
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
          if (_campaignRepository != null) ...[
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
          if (_campaignRepository != null) const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: ExpansionTile(
              title: const Text('Tarifas especiales'),
              subtitle: Text(
                _eligible
                    ? 'Acreditación aprobada'
                    : _request?.status == 'pending'
                    ? 'Solicitud pendiente de revisión'
                    : 'Consultar opciones de acreditación',
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    if (_eligible) ...[
                      const Text(
                        'Tu acreditación está aprobada. Puedes contratar Pro por 34,95 € al año, con renovación al mismo precio.',
                      ),
                      if (_request?.verifiedUntil case final date?)
                        Text(
                          'Verificación vigente hasta el ${MaterialLocalizations.of(context).formatCompactDate(date.toLocal())}.',
                        ),
                      FilledButton(
                        onPressed: _busy || _purchaseCheckTimer != null
                            ? null
                            : _purchase,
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
                        'Si eres miembro de las Fuerzas Armadas, contacta con ayuda@entrenaop.es desde tu correo institucional militar, si dispones de él. Si necesitas otra vía de acreditación, te indicaremos qué información es suficiente. Comparte únicamente los datos imprescindibles.',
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
                      const Text(
                        'Acreditación reservada a miembros de las Fuerzas Armadas.',
                      ),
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
                        title: const Text(
                          'Declaro que soy militar de las Fuerzas Armadas.',
                        ),
                        value: _declared,
                        onChanged: _busy
                            ? null
                            : (value) =>
                                  setState(() => _declared = value ?? false),
                      ),
                      FilledButton(
                        onPressed: _busy || !_declared ? null : _submit,
                        child: const Text('Solicitar acreditación'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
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
