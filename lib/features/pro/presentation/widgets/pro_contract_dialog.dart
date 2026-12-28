import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/pro_contract_terms.dart';
import '../../domain/pro_purchases.dart';

Future<String?> reviewPro(
  BuildContext context,
  ProContracts contracts, {
  String? offer,
  String? receiptStore,
}) {
  final account = contracts.account;
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _Contract(
      contracts: contracts,
      offer: offer,
      account: account,
      initial: billingChannel(receiptStore, contracts.store),
    ),
  );
}

class _Contract extends StatefulWidget {
  const _Contract({
    required this.contracts,
    required this.offer,
    required this.account,
    required this.initial,
  });
  final ProContracts contracts;
  final String? offer, account;
  final ProNativeStore? initial;
  @override
  State<_Contract> createState() => _ContractState();
}

class _ContractState extends State<_Contract> {
  late ProNativeStore? channel = widget.initial;
  static const model =
      'Comunico que desisto de mi suscripción a EntrenaOP Pro.\nPedido y fecha __________\nNombre y correo de compra __________\nDomicilio __________\nFecha de la solicitud __________';
  bool copied = false;
  bool checked = false, busy = false;
  String? error;
  late Future<DateTime?> stamp = read();
  Future<DateTime?> read() async {
    final account = widget.account;
    if (account == null) return null;
    return widget.contracts.acceptedAt(account, channel, accept: false);
  }

  Future<void> accept() async {
    if (!checked || busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final account = widget.account;
      if (account == null ||
          account != widget.contracts.account ||
          channel != widget.contracts.store) {
        throw StateError('Sesión cambiada');
      }
      final date = await widget.contracts.acceptedAt(
        account,
        channel,
        accept: true,
      );
      if (date == null || widget.contracts.account != account) {
        throw StateError('Sin confirmación');
      }
      if (mounted) Navigator.pop(context, account);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'No se pudo registrar la aceptación. Comprueba tu cuenta y la conexión. La compra no se ha iniciado.';
        });
      }
    }
  }

  Widget link(String title, Uri url) => TextButton(
    onPressed: busy
        ? null
        : () async {
            try {
              if (await widget.contracts.open(url)) return;
            } catch (_) {}
            if (mounted) {
              setState(() => error = 'Abre este enlace en el navegador\n$url');
            }
          },
    child: Text(title),
  );

  @override
  Widget build(BuildContext context) {
    final store = channel;
    final offer = widget.offer;
    return PopScope<String>(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Condiciones de Pro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (offer != null)
              Text(offer, style: Theme.of(context).textTheme.titleMedium),
            const Text(
              'Versión ${ProContracts.version} · Pruebas sin cargos reales',
            ),
            const Text(
              'Pro amplía los límites de la cuenta y da acceso a funciones avanzadas durante la suscripción. Comprueba el precio final, el periodo y la renovación en la tienda antes de confirmar.',
            ),
            const Text(
              'La renovación es automática hasta que la canceles en la tienda de compra. Conservarás Pro hasta el fin del periodo abonado, salvo revocación o reembolso. Al terminar, se aplican los límites Free si no tienes otro acceso. Tu historial se conserva. Eliminar tu cuenta no cancela la suscripción de la tienda.',
            ),
            const Text(
              'Las promociones tienen duración y requisitos propios. Reservar un código no activa Pro. Al acabar la promoción se aplica el precio de renovación mostrado. Las tarifas especiales requieren acreditación.',
            ),
            const Divider(),
            Text(
              'Desistimiento y reembolsos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (offer == null)
              Wrap(
                spacing: 8,
                children: [
                  for (final option in ProNativeStore.values)
                    ChoiceChip(
                      label: Text(option.label),
                      selected: store == option,
                      onSelected: (_) => setState(() {
                        channel = option;
                        error = null;
                        stamp = read();
                      }),
                    ),
                ],
              ),
            if (store != null) ...[
              Text(store.withdrawal),
              const Text(
                'Usa la cuenta de la compra y conserva el acuse de la tienda. Abrir un enlace, cancelar la renovación o copiar el modelo no presenta la solicitud. La aceptación de estas condiciones no implica renunciar a tus derechos.',
              ),
              if (offer == null) ...[
                link(
                  store == ProNativeStore.apple
                      ? 'Abrir historial de Apple'
                      : 'Formulario de desistimiento de Google',
                  store.history,
                ),
                link('Solicitar reembolso en ${store.label}', store.refund),
                link('Contactar con ${store.label}', store.support),
                ExpansionTile(
                  title: const Text('Modelo de desistimiento'),
                  children: [
                    const SelectableText(model),
                    TextButton.icon(
                      onPressed: () async {
                        try {
                          await Clipboard.setData(
                            const ClipboardData(text: model),
                          );
                          if (mounted) setState(() => copied = true);
                        } catch (_) {
                          if (mounted) {
                            setState(
                              () =>
                                  error = 'Selecciona el texto para copiarlo.',
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.copy),
                      label: Text(copied ? 'Modelo copiado' : 'Copiar modelo'),
                    ),
                  ],
                ),
              ],
              link('Condiciones de ${store.label}', store.policy),
            ] else
              const Text(
                'Simulador de compra. Consulta las vías de cada tienda en Mi suscripción.',
              ),
            if (offer == null)
              FutureBuilder<DateTime?>(
                key: ValueKey(channel),
                future: stamp,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('No se pudo consultar la aceptación.');
                  }
                  if (snapshot.data case final date?) {
                    return Text(
                      'Primera aceptación de esta versión · ${date.toLocal()}',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            if (offer != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: checked,
                onChanged: busy
                    ? null
                    : (v) => setState(() => checked = v == true),
                title: const Text('Acepto las condiciones de Pro'),
              ),
            if (error != null) SelectableText(error!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(offer == null ? 'Cerrar' : 'Volver'),
          ),
          if (offer != null)
            FilledButton(
              onPressed: checked && !busy ? accept : null,
              child: Text(busy ? 'Registrando…' : 'Continuar a la tienda'),
            ),
        ],
      ),
    );
  }
}
