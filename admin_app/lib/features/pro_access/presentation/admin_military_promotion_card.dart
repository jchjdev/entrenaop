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
            'Las solicitudes aprobadas habilitan la tarifa automáticamente. También puedes emitir un código individual para un canje excepcional.',
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(switch (_status!['status']) {
              'issued' => 'Código emitido, pendiente de canje.',
              'redeemed' => 'Código validado por el deportista.',
              'expired' => 'Verificación o código caducado.',
              'approved' => 'Tarifa militar autorizada.',
              _ => 'Sin código vigente.',
            }),
            if (DateTime.tryParse(_status!['expires_at'] as String? ?? '')
                case final expiry?)
              Text(
                'Vigente hasta el ${MaterialLocalizations.of(context).formatCompactDate(expiry.toLocal())}',
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _busy || _status!['status'] == 'approved'
                      ? null
                      : _issue,
                  child: const Text('Emitir código manual'),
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
                  child: Text(
                    _status!['status'] == 'approved'
                        ? 'Retirar autorización'
                        : 'Invalidar código',
                  ),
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
