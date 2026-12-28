import 'package:flutter/material.dart';

import '../application/admin_pro_access_repository.dart';

class AdminTrainerWithdrawals extends StatefulWidget {
  const AdminTrainerWithdrawals({super.key, required this.repository});
  final AdminWithdrawalRepository repository;
  @override
  State<AdminTrainerWithdrawals> createState() => _WithdrawalState();
}

class _WithdrawalState extends State<AdminTrainerWithdrawals> {
  List<WithdrawalRequest> items = [];
  bool busy = false, failed = false;
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh([String? reference]) async {
    if (busy) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final result = await widget.repository.withdrawals(review: reference);
      if (mounted) {
        setState(() {
          items = result;
          busy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          busy = false;
          items = [];
        });
      }
    }
  }

  Future<void> review(WithdrawalRequest item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Marcar como revisado?'),
        scrollable: true,
        content: Text(
          'Pedido ${item.order}. Se retirará de pendientes. Esta acción no cancela la suscripción ni devuelve dinero.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar revisión'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await refresh(item.reference);
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  failed
                      ? 'No se pudieron consultar los desistimientos'
                      : busy
                      ? 'Consultando desistimientos…'
                      : 'Desistimientos de Trainer pendientes · ${items.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Actualizar desistimientos',
                onPressed: busy ? null : () => refresh(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          for (final item in items) ...[
            const Divider(),
            SelectableText(
              '${item.name} · ${item.email}\n${item.date.toLocal()}\nPedido ${item.order}\nReferencia ${item.reference}',
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: busy ? null : () => review(item),
                child: const Text('Marcar como revisado'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
