import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';

import '../application/admin_pro_access_repository.dart';

class AdminAccountDeletionQueue extends StatefulWidget {
  const AdminAccountDeletionQueue({required this.repository, super.key});
  final AdminAccountDeletionRepository repository;

  @override
  State<AdminAccountDeletionQueue> createState() =>
      _AdminAccountDeletionQueueState();
}

class _AdminAccountDeletionQueueState extends State<AdminAccountDeletionQueue> {
  List<AdminAccountDeletionRequest> _requests = [];
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? retry}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (retry != null) await widget.repository.retryDeletion(retry);
      final requests = await widget.repository.deletionRequests();
      if (mounted) setState(() => _requests = requests);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo consultar o revisar la solicitud. Actualiza la lista.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _reason(AdminAccountDeletionRequest request) =>
      switch (request.reviewReason) {
        'administration' => 'Acceso o registros administrativos',
        'identity_provider' => 'Identidad de un proveedor externo',
        'billing' => 'Compras y obligaciones comerciales',
        'store_billing' => 'Retirada de datos del proveedor de compras',
        'store_shared' =>
          'Compras compartidas con otra identidad. Revisión del proveedor',
        'professional' => 'Relaciones o datos profesionales compartidos',
        'device_connection' => 'Conexión de dispositivo pendiente de retirar',
        'media' => 'Archivos pendientes de eliminación',
        'shared_content' => 'Contenidos compartidos',
        'data_integrity' => 'Dependencias de datos pendientes de resolver',
        _ => 'Pendiente de procesamiento',
      };

  Future<void> _confirmRetry(AdminAccountDeletionRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reevaluar eliminación'),
        content: const Text(
          'Si ya están resueltas las dependencias, se ejecutará la eliminación definitiva solicitada por esta persona.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reevaluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _load(retry: request.id);
  }

  @override
  Widget build(BuildContext context) => EntrenaCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Solicitudes de eliminación de cuenta',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              onPressed: _busy ? null : () => _load(),
              tooltip: 'Actualizar solicitudes de eliminación',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error case final error?) Text(error),
        if (!_busy && _error == null && _requests.isEmpty)
          const Text('No hay solicitudes pendientes.'),
        for (final request in _requests)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(request.email),
            subtitle: Text('${_reason(request)}\nReferencia ${request.id}'),
            trailing: request.state == 'review'
                ? OutlinedButton(
                    onPressed: _busy ? null : () => _confirmRetry(request),
                    child: const Text('Reevaluar'),
                  )
                : const Text('Pendiente'),
          ),
      ],
    ),
  );
}
