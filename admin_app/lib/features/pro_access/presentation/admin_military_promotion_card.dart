import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/admin_pro_access_repository.dart';

class AdminMilitaryPromotionCard extends StatefulWidget {
  const AdminMilitaryPromotionCard({
    required this.repository,
    required this.userId,
    super.key,
  });
  final AdminMilitaryPromotionRepository repository;
  final String userId;

  @override
  State<AdminMilitaryPromotionCard> createState() =>
      _AdminMilitaryPromotionCardState();
}

class _AdminMilitaryPromotionCardState
    extends State<AdminMilitaryPromotionCard> {
  Map<String, dynamic>? _status;
  bool _busy = false;
  String? _code;
  String? _message;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      _status = await widget.repository.militaryStatus(widget.userId);
    } catch (_) {
      _message = 'No se pudo completar la operación. Comprueba el entorno de pruebas y vuelve a intentarlo.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _issue() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emitir código militar'),
        content: const Text(
          'Confirma que has comprobado la solicitud para esta cuenta. Se emitirá un código individual de prueba válido durante 30 días y se invalidará el anterior.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Emitir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      _code = await widget.repository.issueMilitaryCode(widget.userId);
    });
  }

  Future<void> _import() async {
    final codes = TextEditingController();
    DateTime? expiry;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Importar códigos de Apple de prueba'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Pega los códigos de un solo uso generados en App Store Connect para el entorno de pruebas, uno por línea.',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: codes,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Códigos'),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final selected = await showDatePicker(
                      context: context,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 180)),
                      initialDate: now.add(const Duration(days: 30)),
                    );
                    if (selected != null) update(() => expiry = selected);
                  },
                  icon: const Icon(Icons.event),
                  label: Text(
                    expiry == null
                        ? 'Caducidad en App Store Connect'
                        : MaterialLocalizations.of(context)
                              .formatCompactDate(expiry!),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: expiry == null
                  ? null
                  : () => Navigator.pop(context, true),
              child: const Text('Importar'),
            ),
          ],
        ),
      ),
    );
    final values = codes.text
        .split(RegExp(r'\s+'))
        .where((code) => code.isNotEmpty)
        .toList();
    codes.dispose();
    if (!mounted || accepted != true || expiry == null) return;
    await _run(() async {
      final count = await widget.repository.importAppleCodes(values, expiry!);
      _message = 'Códigos de Apple importados: $count.';
    });
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tarifa militar · pruebas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Emite el código después de verificar manualmente la solicitud. Envíalo al correo de la cuenta. No se guardan documentos de acreditación.',
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(switch (_status!['status']) {
              'issued' => 'Código emitido, pendiente de canje.',
              'redeemed' => 'Código validado por el deportista.',
              'expired' => 'Código caducado.',
              _ => 'Sin código vigente.',
            }),
            Text('Códigos Apple disponibles: ${_status!['apple_available']}'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _busy ? null : _issue,
                  child: const Text('Emitir código'),
                ),
                OutlinedButton(
                  onPressed: _busy || _status!['status'] == 'none'
                      ? null
                      : () => _run(() async {
                          await widget.repository.revokeMilitaryCode(
                            widget.userId,
                          );
                          _code = null;
                        }),
                  child: const Text('Invalidar código'),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : _import,
                  child: const Text('Importar códigos Apple'),
                ),
              ],
            ),
          ],
          if (_code != null) ...[
            const SizedBox(height: 12),
            const Text(
              'Copia este código ahora. No se recupera posteriormente.',
            ),
            SelectableText(_code!),
            TextButton.icon(
              onPressed: () => Clipboard.setData(ClipboardData(text: _code!)),
              icon: const Icon(Icons.copy),
              label: const Text('Copiar código'),
            ),
          ],
          if (_busy) const LinearProgressIndicator(),
          if (_message != null) Text(_message!),
          if (_status == null && !_busy)
            TextButton(
              onPressed: () => _run(() async {}),
              child: const Text('Reintentar'),
            ),
        ],
      ),
    ),
  );
}
