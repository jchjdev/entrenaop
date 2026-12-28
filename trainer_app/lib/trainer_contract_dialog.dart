import 'package:flutter/material.dart';

import 'domain/trainer_subscription_repository.dart';
import 'trainer_csv_export.dart';

class TrainerContractDialog extends StatefulWidget {
  const TrainerContractDialog({
    super.key,
    required this.repository,
    this.offer,
  });
  final TrainerSubscriptionRepository repository;
  final SubscriptionJson? offer;
  @override
  State<TrainerContractDialog> createState() => _ContractState();
}

class _ContractState extends State<TrainerContractDialog> {
  TrainerContracts? docs;
  bool terms = false, processing = false, busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load({String? order, String? name}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = await widget.repository.contracts(
        withdrawOrder: order,
        claimant: name,
      );
      if (!mounted) return;
      setState(() {
        docs = value;
        busy = false;
      });
      if (order != null) {
        final item = value.orders.singleWhere((o) => o['id'] == order);
        await save(receipt(item), 'desistimiento');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = order == null ? 'No se pudieron consultar los contratos.' : 'Comprueba el estado antes de reenviar. Puedes recuperar el justificante desde aquí.';
        });
      }
    }
  }

  String receipt(SubscriptionJson o) {
    final w = o['withdrawal'] as Map;
    return 'Desistimiento de prueba de Trainer\nSolicitante: ${w['claimant']}\nDesisto del contrato ${o['id']} · ${o['title']}\nPresentado: ${w['submitted_at']}\nReferencia: ${w['reference']}';
  }

  Future<void> save(String text, String label) async {
    final ok = await downloadTrainerCsv(
      'trainer-$label.csv',
      trainerCsvEncode([
        [text],
      ]),
    );
    if (!ok && mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: const Text('Copia para conservar'),
          content: SelectableText(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> withdraw(SubscriptionJson o) async {
    String name = '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          scrollable: true,
          title: const Text('Revisa tu desistimiento'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(
                'Desisto del contrato ${o['title']} · ${o['id']}.\n\nRecibirás el justificante en esta cuenta y se intentará descargar una copia. En pruebas, el equipo revisará tu solicitud sin cancelar ni reembolsar automáticamente.',
              ),
              TextField(
                maxLength: 150,
                decoration: const InputDecoration(
                  labelText: 'Nombre y apellidos',
                ),
                onChanged: (v) => update(() => name = v.trim()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: name.isEmpty ? null : () => Navigator.pop(ctx, name),
              child: const Text('Confirmar desistimiento'),
            ),
          ],
        ),
      ),
    );
    if (mounted && result != null) {
      await load(order: o['id'] as String, name: result);
    }
  }

  Widget document(String title, String version, String body) => ExpansionTile(
    title: Text(title),
    subtitle: Text(version),
    children: [
      TextButton.icon(
        onPressed: () => save(body, version),
        icon: const Icon(Icons.download),
        label: const Text('Guardar copia'),
      ),
      SelectableText(body),
    ],
  );
  Widget history(SubscriptionJson o) {
    final w = o['withdrawal'] as Map?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              o['title'] as String,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SelectableText('Pedido ${o['id']} · ${o['created_at']}'),
            if (w != null) ...[
              SelectableText(receipt(o)),
              Text(
                w['reviewed_at'] == null
                    ? 'Pendiente de revisión'
                    : 'Revisado por el equipo',
              ),
              OutlinedButton(
                onPressed: () => save(receipt(o), 'desistimiento'),
                child: const Text('Guardar justificante'),
              ),
            ] else if (o['paid'] == true)
              FilledButton(
                onPressed: busy ? null : () => withdraw(o),
                child: const Text('Desistir del contrato aquí'),
              )
            else
              const Text('Pedido sin pago confirmado'),
            for (final a in o['acceptances'] as List)
              SelectableText(
                'Aceptación · ${a['accepted_at']}\n${a['terms']} · ${a['processing']}\n${a['offer']['capacity']} plazas · ${(a['offer']['amount'] / 100).toStringAsFixed(2)} €',
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = docs;
    final offer = widget.offer;
    final accepted = d?.confirm(
      acceptsTerms: terms,
      acceptsProcessing: processing,
    );
    return AlertDialog(
      scrollable: true,
      title: Text(
        offer == null
            ? 'Contratos y desistimiento'
            : 'Revisa tu contratación de prueba',
      ),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (busy) const LinearProgressIndicator(),
            if (error != null) ...[
              Text(error!),
              TextButton(
                onPressed: () => load(),
                child: const Text('Actualizar contratos'),
              ),
            ],
            if (d != null) ...[
              if (offer != null)
                Text(
                  '${offer['title']} · ${offer['capacity']} plazas\n${(offer['amount'] / 100).toStringAsFixed(2)} € al mes · renovación automática de prueba. Sin cargos reales.',
                ),
              if (offer == null) ...[
                const Text(
                  'Puedes presentar tu solicitud para revisión aunque el periodo habitual de 14 días haya pasado. La contratación profesional no genera por sí sola el derecho de desistimiento de consumo.',
                ),
                if (d.orders.isEmpty)
                  const Text('No tienes pedidos registrados.'),
                for (final order in d.orders) history(order),
              ],
              document(
                'Condiciones de contratación',
                d.versions.terms,
                d.terms,
              ),
              if (offer != null)
                CheckboxListTile(
                  value: terms,
                  onChanged: (v) => setState(() => terms = v == true),
                  title: const Text(
                    'Acepto las condiciones de contratación de prueba',
                  ),
                ),
              document(
                'Acuerdo de tratamiento de datos',
                d.versions.processing,
                d.processing,
              ),
              if (offer != null)
                CheckboxListTile(
                  value: processing,
                  onChanged: (v) => setState(() => processing = v == true),
                  title: const Text(
                    'Acepto el encargo de tratamiento de prueba',
                  ),
                ),
              if (offer != null)
                const Text(
                  'Usa solo datos ficticios. Este ensayo no formaliza un encargo real ni autoriza el tratamiento de datos de salud.',
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy && docs != null ? null : () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        if (offer != null)
          FilledButton(
            onPressed: accepted == null
                ? null
                : () => Navigator.pop(context, accepted),
            child: const Text('Continuar al pago de prueba'),
          ),
      ],
    );
  }
}
