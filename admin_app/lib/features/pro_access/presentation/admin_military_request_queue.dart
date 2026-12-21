import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/admin_pro_access_repository.dart';

class AdminMilitaryRequestQueue extends StatefulWidget {
  const AdminMilitaryRequestQueue({
    required this.repository,
    this.onCountChanged,
    super.key,
  });

  final AdminMilitaryPromotionRepository repository;
  final ValueChanged<int>? onCountChanged;

  @override
  State<AdminMilitaryRequestQueue> createState() =>
      _AdminMilitaryRequestQueueState();
}

class _AdminMilitaryRequestQueueState extends State<AdminMilitaryRequestQueue> {
  AdminMilitaryRequestDirectory? _directory;
  final _selected = <String>{};
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => _run(() async {});

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      final directory = await widget.repository.militaryRequests();
      if (!mounted) return;
      _directory = directory;
      _selected.retainAll(directory.requests.map((request) => request.id));
      widget.onCountChanged?.call(directory.count);
    } catch (_) {
      _message = 'No se pudo actualizar la bandeja. Vuelve a intentarlo.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _review({required bool approve}) async {
    final ids = _selected.toList();
    String? method;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(
            approve
                ? 'Aprobar ${ids.length} solicitudes'
                : 'Rechazar ${ids.length} solicitudes',
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  approve
                      ? 'Confirma que has comprobado la condición militar de cada cuenta seleccionada. La tarifa se habilitará automáticamente en sus cuentas.'
                      : 'Las cuentas podrán presentar una nueva solicitud. No se modificarán compras vigentes.',
                ),
                if (approve) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: method,
                    decoration: const InputDecoration(
                      labelText: 'Método de comprobación',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'institutional_email',
                        child: Text('Correo institucional'),
                      ),
                      DropdownMenuItem(
                        value: 'redacted_evidence',
                        child: Text('Acreditación con datos ocultos'),
                      ),
                      DropdownMenuItem(
                        value: 'known_person',
                        child: Text('Conocimiento directo'),
                      ),
                    ],
                    onChanged: (value) => update(() => method = value),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: approve && method == null
                  ? null
                  : () => Navigator.pop(context, true),
              child: Text(approve ? 'Aprobar' : 'Rechazar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() async {
      final count = await widget.repository.reviewMilitaryRequests(
        ids,
        approve: approve,
        method: method,
      );
      _message = approve
          ? 'Solicitudes aprobadas: $count.'
          : 'Solicitudes rechazadas: $count.';
      _selected.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Solicitudes de tarifa militar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Actualizar solicitudes',
                onPressed: _busy ? null : _load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const Text(
            'Verifica las solicitudes recibidas por correo y aprueba las cuentas correspondientes. EntrenaOP habilitará la tarifa durante la vigencia de la verificación.',
          ),
          if (_directory case final directory?) ...[
            const SizedBox(height: 12),
            Text('${directory.count} pendientes'),
            if (directory.requests.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            if (_selected.length == directory.requests.length) {
                              _selected.clear();
                            } else {
                              _selected.addAll(
                                directory.requests.map((request) => request.id),
                              );
                            }
                          }),
                    child: Text(
                      _selected.length == directory.requests.length
                          ? 'Deseleccionar visibles'
                          : 'Seleccionar visibles',
                    ),
                  ),
                  FilledButton(
                    onPressed: _busy || _selected.isEmpty
                        ? null
                        : () => _review(approve: true),
                    child: Text('Aprobar (${_selected.length})'),
                  ),
                  OutlinedButton(
                    onPressed: _busy || _selected.isEmpty
                        ? null
                        : () => _review(approve: false),
                    child: const Text('Rechazar'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final request in directory.requests)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(request.email),
                  subtitle: Text(
                    'Solicitud del ${MaterialLocalizations.of(context).formatCompactDate(request.requestedAt.toLocal())} · ${request.id}',
                  ),
                  value: _selected.contains(request.id),
                  onChanged: _busy
                      ? null
                      : (selected) => setState(() {
                          if (selected == true) {
                            _selected.add(request.id);
                          } else {
                            _selected.remove(request.id);
                          }
                        }),
                  secondary: IconButton(
                    tooltip: 'Copiar referencia',
                    icon: const Icon(Icons.copy),
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: request.id)),
                  ),
                ),
              if (directory.count > directory.requests.length)
                const Text(
                  'Se muestran las primeras 100 solicitudes. Al tramitarlas aparecerán las restantes.',
                ),
            ] else
              const Text('No hay solicitudes por revisar.'),
          ],
          if (_busy) const LinearProgressIndicator(),
          if (_message != null) Text(_message!),
        ],
      ),
    ),
  );
}
