import 'domain/trainer_subscription_repository.dart';
export 'domain/trainer_subscription_repository.dart';

import 'dart:async';

import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'trainer_capacity_picker.dart';
import 'trainer_contract_dialog.dart';
import 'trainer_settings_frame.dart';

Uri trainerChangePaymentDestination(Object? value) {
  final uri = Uri.tryParse(value is String ? value : '');
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host != 'invoice.stripe.com' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort) {
    throw StateError('Destino de factura inválido.');
  }
  return uri;
}

class TrainerSubscriptionPage extends StatefulWidget {
  const TrainerSubscriptionPage({
    super.key,
    required this.repository,
    this.openPayment,
    this.returnedFromCheckout = false,
  });
  final TrainerSubscriptionRepository repository;
  final Future<bool> Function(Uri uri)? openPayment;
  final bool returnedFromCheckout;
  @override
  State<TrainerSubscriptionPage> createState() =>
      _TrainerSubscriptionPageState();
}

class _TrainerSubscriptionPageState extends State<TrainerSubscriptionPage> {
  static const _scheduledNotice =
      'Cambio programado para la renovación. Conservas las plazas actuales hasta esa fecha.';

  SubscriptionJson? _data;
  int? _capacity;
  bool _directoryAddon = false;
  bool _busy = false;
  bool _reviewing = false;
  String? _error, _notice;
  Uri? _changePayment;
  bool _capacityValid = true;
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initialLoad();
  }

  Future<void> _initialLoad() async {
    await _load();
    if (mounted &&
        widget.returnedFromCheckout &&
        _data?['subscription'] != null) {
      // Volver de Stripe solicita conciliación; nunca concede acceso por la URL.
      await _act('refresh');
    }
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await widget.repository.status();
      if (mounted) {
        setState(() {
          _data = data;
          _capacity ??= (data['subscription'] as Map?)?['capacity'] as int?;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo comprobar la suscripción. Reintenta.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _act(
    String action, {
    String? offerId,
    SubscriptionJson? checkoutOffer,
    String? changeId,
    String? cancelChangeFirst,
    String? expectedCurrentOffer,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    var canceledPrevious = false;
    try {
      final assured = await widget.repository.assured();
      if (!mounted) return;
      if (!assured) {
        // Al renovar la sesión, el router puede retirar la ruta de MFA sin
        // completar su navegación. La oferta debe volver a estar disponible.
        unawaited(context.push<void>('/security?next=subscription'));
        return;
      }
      if (cancelChangeFirst != null) {
        final cancellation = await widget.repository.act(
          'cancel_change',
          changeId: cancelChangeFirst,
        );
        if (cancellation['state'] != 'canceled_change') {
          throw StateError(
            'El cambio ya se ha resuelto. Revisa la suscripción.',
          );
        }
        canceledPrevious = true;
        final current = await widget.repository.status();
        if (!mounted) return;
        setState(() => _data = current);
        if ((current['subscription'] as Map?)?['offer_id'] !=
                expectedCurrentOffer ||
            current['suspended'] == true) {
          throw StateError(
            'La suscripción ha cambiado. Revisa su estado actual.',
          );
        }
      }
      ContractVersions? accepted;
      if (action == 'checkout' || action == 'contracts') {
        setState(() => _reviewing = true);
        try {
          accepted = await showDialog<ContractVersions>(
            context: context,
            barrierDismissible: false,
            builder: (_) => TrainerContractDialog(
              repository: widget.repository,
              offer: checkoutOffer,
            ),
          );
        } finally {
          if (mounted) setState(() => _reviewing = false);
        }
        if (!mounted || accepted == null || action == 'contracts') return;
      }
      final result = action == 'checkout'
          ? await widget.repository.checkout(offerId!, accepted!)
          : await widget.repository.act(
              action,
              offerId: offerId,
              changeId: changeId,
            );
      if (!mounted) return;
      if (result['url'] != null) {
        final uri = trainerPaymentDestination(
          result['url'],
          portal: action == 'portal',
        );
        final opened =
            await (widget.openPayment?.call(uri) ??
                launchUrl(uri, webOnlyWindowName: '_self'));
        if (!opened) throw StateError('No se abrió Stripe.');
      } else {
        final data = await widget.repository.status();
        if (mounted) {
          setState(() {
            _data = data;
            _changePayment = result['payment_url'] == null
                ? null
                : trainerChangePaymentDestination(result['payment_url']);
            _notice = switch (result['state']) {
              'scheduled' => _scheduledNotice,
              'payment_pending' =>
                'El cambio espera el pago. Conservas la cobertura ya pagada.',
              'canceled_change' =>
                'Cambio anulado. La suscripción actual se mantiene.',
              _ =>
                result['confirmed'] == true
                    ? '${data['sandbox'] == true ? 'Pago de prueba' : 'Pago'} confirmado. Tu plan y tus plazas están actualizados.'
                    : action == 'quote_change'
                    ? 'Revisa el importe y la fecha antes de confirmar.'
                    : 'Estado actualizado. El acceso solo se activa cuando el servidor confirma el pago.',
            };
          });
          if (action == 'quote_change' || action == 'confirm_change') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _scroll.hasClients) {
                _scroll.animateTo(
                  0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                );
              }
            });
          }
        }
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = canceledPrevious
              ? 'Se anuló el cambio anterior, pero no se pudo revisar la ampliación. No se ha confirmado ningún cobro. Revisa el estado y vuelve a elegir la ampliación.'
              : 'No se pudo completar la comprobación. Puedes reintentar sin crear otro pedido.',
        );
      }
      // Otra pestaña puede haber preparado una oferta diferente. Recuperamos
      // el pedido autorizado antes de permitir reintentar con una selección vieja.
      try {
        final current = await widget.repository.status();
        if (mounted) setState(() => _data = current);
      } catch (_) {
        // El error se conserva si tampoco podemos confirmar el estado del servidor.
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reviewExpansion(
    Map change,
    Map offer,
    String currentOffer,
  ) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ampliar plazas ahora'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${offer['title']} · ${_money(offer['amount'])} / mes'),
              const SizedBox(height: 12),
              Text(
                'Se anulará el cambio programado a ${(change['offer'] as Map)['title']}. Esta ampliación mantiene tu nivel actual.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Stripe calculará la diferencia del periodo. La verás antes de confirmar el pago. Después podrás volver a programar la bajada de nivel para la renovación.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Conservar cambio programado'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Revisar ampliación'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    setState(() {
      _capacity = offer['capacity'] as int;
      _capacityValid = true;
      _directoryAddon =
          offer['plan_key'] == 'basic' && offer['directory_option'] == true;
    });
    await _act(
      'quote_change',
      offerId: offer['id'] as String,
      cancelChangeFirst: change['id'] as String,
      expectedCurrentOffer: currentOffer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sub = _data?['subscription'] as Map?;
    final offers = (_data?['offers'] as List?) ?? const [];
    final state = sub?['state'];
    final paymentRefunded = sub?['payment_refunded'] == true;
    final paymentDisputed = sub?['payment_disputed'] == true;
    final paymentInterrupted = paymentRefunded || paymentDisputed;
    final change = _data?['change'] as Map?;
    final changeState = change?['state'];
    final notice = _notice == _scheduledNotice && changeState != 'scheduled'
        ? null
        : _notice;
    final openChange =
        change != null &&
        [
          'prepared',
          'quoted',
          'processing',
          'payment_pending',
          'scheduled',
        ].contains(changeState);
    final canChoose =
        (!paymentInterrupted || state == 'canceled') &&
        (!openChange || ['prepared', 'quoted'].contains(changeState)) &&
        (sub == null ||
            [
              'prepared',
              'open',
              'expired',
              'canceled',
              'active',
            ].contains(state));
    final pendingOffer =
        !paymentInterrupted && ['prepared', 'open'].contains(state)
        ? (sub?['offer_id'] as String?)
        : null;
    final catalogue = offers
        .where(
          (o) => ['basic', 'professional', 'complete'].contains(o['plan_key']),
        )
        .toList();
    final directoryAvailable = catalogue.any(
      (offer) => offer['directory_enabled'] == true,
    );
    final sourceOffer = change?['from_offer'] as Map?;
    final futureOffer = change?['offer'] as Map?;
    final moreSeatsAtRenewal =
        change?['kind'] == 'renewal' &&
        futureOffer?['capacity'] is num &&
        sub?['capacity'] is num &&
        (futureOffer!['capacity'] as num) > (sub!['capacity'] as num);
    // Solo proponemos el mismo nivel y prestaciones: el servidor sigue decidiendo
    // el importe y la activación. No convertimos una bajada en un cobro inmediato.
    final expansionOffer =
        sourceOffer?['id'] == sub?['offer_id'] && moreSeatsAtRenewal
        ? catalogue
              .where(
                (o) =>
                    o['plan_key'] == sourceOffer?['plan_key'] &&
                    o['directory_option'] == sourceOffer?['directory_option'] &&
                    o['capacity'] == futureOffer['capacity'] &&
                    (o['amount'] as num) > (sourceOffer!['amount'] as num),
              )
              .firstOrNull
        : null;
    final capacities =
        catalogue.map((o) => o['capacity'] as int).toSet().toList()..sort();
    final selected = capacities.contains(_capacity)
        ? _capacity
        : capacities.firstOrNull;
    final activeClients = (_data?['active_clients'] as num?)?.toInt() ?? 0;
    final pendingOffers = offers.where((o) => o['id'] == pendingOffer).toList();
    // La oferta puede dejar de venderse mientras existe un pedido propio abierto.
    // El estado autorizado del servidor conserva su importe y su identidad.
    final visibleOffers = pendingOffer != null
        ? pendingOffers.isNotEmpty
              ? pendingOffers
              : [
                  {...sub!, 'id': pendingOffer},
                ]
        : catalogue.isEmpty
        ? offers
        : catalogue
              .where(
                (o) =>
                    o['capacity'] == selected &&
                    (o['plan_key'] != 'basic' ||
                        (o['directory_option'] == true) == _directoryAddon),
              )
              .toList();
    final basic = catalogue
        .where((o) => o['capacity'] == selected && o['plan_key'] == 'basic')
        .toList();
    final withDirectory = basic
        .where((o) => o['directory_option'] == true)
        .firstOrNull;
    final withoutDirectory = basic
        .where((o) => o['directory_option'] != true)
        .firstOrNull;
    final addon = withDirectory == null || withoutDirectory == null
        ? null
        : ((withDirectory['amount'] as num) -
                  (withoutDirectory['amount'] as num)) /
              100;
    final showConfiguration =
        _data?['suspended'] != true &&
        canChoose &&
        pendingOffer == null &&
        catalogue.isNotEmpty;
    final showOffers =
        _data?['suspended'] != true && canChoose && visibleOffers.isNotEmpty;
    return TrainerSettingsFrame(
      controller: _scroll,
      onBack: () => context.go('/account'),
      sections: (context) => [
        const ProfessionalSectionHeader(
          title: 'Plan y facturación',
          subtitle:
              'Contratación en pruebas · sin movimientos reales de dinero',
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : () => _act('contracts'),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Contratos y desistimiento'),
          ),
        ),
        const SizedBox(height: 24),
        if (_busy && !_reviewing) const LinearProgressIndicator(),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (notice != null && _data?['suspended'] != true) Text(notice),
        if (_changePayment != null)
          FilledButton.icon(
            onPressed: _busy
                ? null
                : () async {
                    await (widget.openPayment?.call(_changePayment!) ??
                        launchUrl(
                          _changePayment!,
                          webOnlyWindowName: '_blank',
                        ));
                  },
            icon: const Icon(Icons.open_in_new),
            label: const Text('Pagar diferencia en Stripe'),
          ),
        if (_data?['suspended'] == true)
          const EntrenaCard(
            child: Text(
              'Acceso profesional suspendido por EntrenaOP. Tu historial se conserva y tu cuenta de deportista sigue disponible. La suspensión no cancela los cobros: puedes gestionar tu suscripción desde aquí. Contacta con EntrenaOP para revisar el acceso.',
            ),
          ),
        if (_data != null && _data!['enabled'] != true)
          const EntrenaCard(
            child: Text(
              'Estamos preparando la contratación de prueba. La cuenta y los accesos concedidos por EntrenaOP se conservan.',
            ),
          ),
        if (openChange) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: EntrenaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      changeState == 'scheduled'
                          ? 'Cambio programado'
                          : changeState == 'payment_pending'
                          ? 'Cambio pendiente de pago'
                          : 'Revisar cambio de plan',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${(change['offer'] as Map)['title']} · ${(change['offer'] as Map)['capacity']} plazas',
                    ),
                    Text(
                      'Nueva cuota: ${_money((change['offer'] as Map)['amount'])} / mes',
                    ),
                    if (change['amount'] != null)
                      Text(
                        'Importe ahora: ${_money(change['amount'])} (pruebas)',
                      ),
                    if (changeState == 'quoted')
                      const Text(
                        'La revisión vale durante 10 minutos. Si caduca, pulsa de nuevo «Revisar cambio» para actualizarla.',
                      ),
                    Text(
                      change['kind'] == 'renewal'
                          ? 'Se aplicará al renovar: ${_date(change['effective_at'] ?? '')}.'
                          : 'Se aplicará cuando Stripe confirme el pago de la diferencia. Mantienes la fecha de renovación.',
                    ),
                    if (change['kind'] == 'renewal') ...[
                      const SizedBox(height: 12),
                      Text(
                        'No hay nada que pagar ahora por este cambio. Hasta renovar conservas ${sub?['capacity'] ?? 'las'} plazas de tu plan actual.',
                      ),
                      if (moreSeatsAtRenewal)
                        const Text(
                          'Aumentan las plazas, pero el cambio reduce el nivel, alguna prestación o la cuota. Por eso se aplaza el cambio completo; las plazas nuevas aún no están disponibles.',
                        ),
                      if (changeState == 'scheduled' &&
                          expansionOffer != null &&
                          _data?['suspended'] != true) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Para ampliar hoy manteniendo tu nivel: ${expansionOffer['title']} · ${_money(expansionOffer['amount'])} / mes.',
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _reviewExpansion(
                                  change,
                                  expansionOffer,
                                  sub!['offer_id'] as String,
                                ),
                          key: const ValueKey('expand-current-plan'),
                          icon: const Icon(Icons.group_add_outlined),
                          label: const Text('Ampliar plazas ahora'),
                        ),
                      ],
                    ],
                    const Text(
                      'El nuevo cupo debe cubrir a todos tus alumnos activos. Las incorporaciones respetarán el cupo de destino desde que confirmes el cambio.',
                    ),
                    const Text(
                      'Los regalos y compras personales de Pro se conservan. Las prestaciones incluidas se ajustan cuando entra en vigor el nuevo plan.',
                    ),
                    if (change['kind'] == 'immediate' &&
                        changeState == 'quoted') ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Al confirmar, Stripe intentará cobrar la diferencia con el método de pago guardado. Si necesita tu intervención, podrás completar el pago en Stripe.',
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        if (['quoted', 'processing'].contains(changeState))
                          FilledButton(
                            key: const ValueKey('confirm-subscription-change'),
                            onPressed: _busy || _data?['suspended'] == true
                                ? null
                                : () => _act(
                                    'confirm_change',
                                    changeId: change['id'] as String,
                                  ),
                            child: Text(
                              changeState == 'processing'
                                  ? 'Reintentar el mismo cambio'
                                  : change['kind'] == 'renewal'
                                  ? 'Programar para la renovación'
                                  : 'Confirmar y pagar diferencia (pruebas)',
                            ),
                          ),
                        if (changeState == 'payment_pending')
                          OutlinedButton(
                            onPressed: _busy ? null : () => _act('refresh'),
                            child: const Text('Comprobar pago del cambio'),
                          ),
                        OutlinedButton(
                          onPressed: _busy
                              ? null
                              : () => _act(
                                  'cancel_change',
                                  changeId: change['id'] as String,
                                ),
                          child: const Text('Anular cambio'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        if (sub != null || showConfiguration) ...[
          ProfessionalCatalogGrid(
            maxColumns: 2,
            minCardWidth: 360,
            uniformHeight: false,
            children: [
              if (sub != null)
                EntrenaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paymentDisputed
                            ? 'Pago en disputa'
                            : paymentRefunded
                            ? 'Pago devuelto'
                            : switch (state) {
                                'active' => 'Suscripción activa',
                                'past_due' => 'Pago pendiente de resolver',
                                'canceled' => 'Suscripción cancelada',
                                'expired' => 'Intento de contratación caducado',
                                _ => 'Contratación pendiente',
                              },
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      if (sub['title'] case final String title) Text(title),
                      if (sub['amount'] case final num amount)
                        Text(
                          '${(amount / 100).toStringAsFixed(2)} € / ${sub['interval'] == 'year' ? 'año' : 'mes'}',
                        ),
                      if (pendingOffer != null)
                        const Text(
                          'Continúa esta contratación. No se cambia de plan mientras el pago esté pendiente.',
                        ),
                      if (paymentRefunded)
                        const Text(
                          'El acceso incluido de este periodo ha finalizado.',
                        ),
                      if (paymentDisputed)
                        const Text(
                          'El acceso incluido de este periodo está suspendido por un contracargo.',
                        ),
                      if (!paymentInterrupted && sub['paid_until'] != null)
                        Text(
                          'Periodo pagado hasta ${_date(sub['paid_until'])}',
                        ),
                      if (!paymentInterrupted &&
                          sub['cancel_at_period_end'] == true)
                        const Text(
                          'La cancelación está programada para el final del periodo pagado.',
                        ),
                      const Text(
                        'Los accesos de regalo de ADMIN se conservan por separado.',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          OutlinedButton(
                            onPressed: _busy ? null : () => _act('refresh'),
                            child: const Text('Comprobar pago'),
                          ),
                          if (paymentInterrupted ||
                              [
                                'active',
                                'past_due',
                                'canceled',
                              ].contains(state))
                            OutlinedButton(
                              onPressed: _busy ? null : () => _act('portal'),
                              child: const Text('Gestionar suscripción'),
                            ),
                          if (state == 'active' &&
                              !paymentInterrupted &&
                              _data?['suspended'] != true)
                            FilledButton(
                              onPressed: () => context.go('/home'),
                              child: const Text('Entrar al panel'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (showConfiguration)
                EntrenaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Configurar plazas',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: TrainerCapacityPicker(
                            value: selected!,
                            capacities: capacities,
                            enabled: !_busy,
                            onChanged: (value) => setState(() {
                              _capacityValid = value != null;
                              if (value != null) _capacity = value;
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final capacity in [5, 10, 20, 35, 50, 75, 100])
                            if (capacities.contains(capacity))
                              ActionChip(
                                label: Text('$capacity'),
                                backgroundColor: capacity == selected
                                    ? Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer
                                    : null,
                                onPressed: _busy
                                    ? null
                                    : () {
                                        FocusScope.of(context).unfocus();
                                        setState(() {
                                          _capacity = capacity;
                                          _capacityValid = true;
                                        });
                                      },
                              ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'El precio mensual se calcula por tramos. Cada tramo adicional tiene un precio por plaza menor.',
                      ),
                      if (activeClients > selected)
                        Text(
                          'Tienes $activeClients alumnos activos. Elige un cupo suficiente o desactiva los alumnos que ya no entrenan contigo.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      if (addon != null)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Aparecer como preparador en la app (+${addon.toStringAsFixed(2)} €/mes)',
                          ),
                          subtitle: Text(
                            directoryAvailable
                                ? 'Publicar la ficha es opcional. Incluido en Profesional y Completo.'
                                : 'En estas pruebas, contratarlo aún no activa tu visibilidad.',
                          ),
                          value: _directoryAddon,
                          onChanged: _busy
                              ? null
                              : (value) =>
                                    setState(() => _directoryAddon = value),
                        ),
                      Text(
                        directoryAvailable
                            ? 'Para publicar tu ficha necesitas una foto y aceptar las condiciones.'
                            : 'La visibilidad por suscripción sigue pendiente.',
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        if (showOffers) ...[
          Text(
            pendingOffer == null ? 'Planes disponibles' : 'Tu contratación',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ProfessionalCatalogGrid(
            minCardWidth: 295,
            maxColumns: 3,
            children: [
              for (final offer in visibleOffers)
                EntrenaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            offer['title'] as String,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${(offer['amount'] / 100).toStringAsFixed(2)} € / ${offer['interval'] == 'year' ? 'año' : 'mes'}',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text('${offer['capacity']} plazas de alumnos'),
                          Text(
                            '${((offer['amount'] as num) / 100 / (offer['capacity'] as num)).toStringAsFixed(2)} € por plaza contratada al mes',
                          ),
                          const SizedBox(height: 12),
                          if ([
                            'basic',
                            'professional',
                            'complete',
                          ].contains(offer['plan_key']))
                            Text(switch (offer['plan_key']) {
                              'professional' => 'Planificación manual, perfil y Pro personal incluidos. Previsto: asistencia para preparar propuestas.',
                              'complete' => 'Planificación manual, perfil, Pro personal y Pro autónomo para tus alumnos activos. Previsto: asistencia para preparar propuestas.',
                              _ => 'Planificación manual. Puedes añadir el perfil en la app como complemento.',
                            }),
                          if ([
                                'professional',
                                'complete',
                              ].contains(offer['plan_key']) ||
                              offer['directory_option'] == true)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                offer['directory_enabled'] == true
                                    ? 'Puedes publicar tu ficha con este plan.'
                                    : 'Visibilidad de la ficha pendiente de activación.',
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: FilledButton(
                          key: ValueKey('trainer-offer-${offer['id']}'),
                          onPressed:
                              _busy ||
                                  (!_capacityValid &&
                                      pendingOffer == null &&
                                      catalogue.isNotEmpty) ||
                                  _data?['enabled'] != true ||
                                  (offer['capacity'] is num &&
                                      activeClients >
                                          (offer['capacity'] as num)) ||
                                  (state == 'active' &&
                                      offer['id'] == sub?['offer_id'])
                              ? null
                              : () => _act(
                                  state == 'active'
                                      ? 'quote_change'
                                      : 'checkout',
                                  offerId: offer['id'] as String,
                                  checkoutOffer: Map<String, dynamic>.from(
                                    offer,
                                  ),
                                ),
                          child: Text(
                            state == 'active'
                                ? ((offer['id'] == sub?['offer_id'])
                                      ? 'Plan actual'
                                      : 'Revisar cambio')
                                : state == 'open'
                                ? 'Continuar pago de prueba'
                                : 'Contratar en pruebas',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        if (showConfiguration) ...[
          const Text(
            'Herramientas comunes en todos los niveles: ejercicios, sesiones y programas; agenda y citas; asignación, resultados, técnica, formularios y conversación. Para mí e inactivos no ocupan plaza. El alumno realiza lo pautado sin comprar Pro.',
          ),
          const SizedBox(height: 16),
        ],
        const Text(
          'Esta suscripción cubre las herramientas profesionales y las prestaciones de tu plan. El pago de tus alumnos por tus servicios se gestiona por separado.',
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _busy ? null : _load,
            child: const Text('Actualizar estado'),
          ),
        ),
      ],
    );
  }

  String _date(Object value) {
    final date = DateTime.tryParse(value.toString())?.toLocal();
    return date == null
        ? 'pendiente de comprobar'
        : '${date.day}/${date.month}/${date.year}';
  }

  String _money(Object? amount) =>
      '${((amount as num? ?? 0) / 100).toStringAsFixed(2)} €';
}
