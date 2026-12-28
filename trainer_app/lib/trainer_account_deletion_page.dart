import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/account_deletion/domain.dart';
import 'package:trainer_access/account_deletion/presentation.dart';
import 'package:trainer_access/application/trainer_security.dart';

import 'trainer_account_pages.dart';

class TrainerAccountDeletionPage extends StatefulWidget {
  const TrainerAccountDeletionPage({
    required this.receipts,
    this.account,
    this.security,
    this.onSignOut,
    super.key,
  });

  final AccountDeletionReceiptRepository receipts;
  final AccountDeletionRepository? account;
  final TrainerSecurity? security;
  final Future<void> Function()? onSignOut;

  @override
  State<TrainerAccountDeletionPage> createState() =>
      _TrainerAccountDeletionPageState();
}

class _TrainerAccountDeletionPageState
    extends State<TrainerAccountDeletionPage> {
  final _reference = TextEditingController();
  String? _result;
  bool _busy = false;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      final receipt = await widget.receipts.find(_reference.text.trim());
      if (mounted) {
        setState(
          () => _result = receipt == null
              ? 'No encontramos esa referencia.'
              : receipt.completed
              ? 'La eliminación de la cuenta ha finalizado.'
              : receipt.accountRemoved
              ? 'Tu cuenta de EntrenaOP ya está eliminada. Quedan comprobaciones con proveedores externos.'
              : 'La solicitud se está tramitando.',
        );
      }
    } on FormatException {
      if (mounted) {
        setState(() => _result = 'Revisa la referencia de la solicitud.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _result = 'No se pudo consultar la referencia. Reintenta.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TrainerAccountFrame(
    title: 'Eliminar mi cuenta de EntrenaOP',
    back: false,
    children: [
      const Text(
        'Puedes solicitar la eliminación de tu cuenta desde aquí y comprobar la tramitación con la referencia que recibas.',
      ),
      const SizedBox(height: 16),
      if (widget.account case final account?)
        FilledButton(
          onPressed: () => showAccountDeletion(
            context,
            account,
            security: widget.security,
            onSignOut: widget.onSignOut,
          ),
          child: const Text('Solicitar eliminación'),
        )
      else
        FilledButton(
          onPressed: () => context.go('/login?next=account-deletion'),
          child: const Text('Iniciar sesión para solicitar la eliminación'),
        ),
      const SizedBox(height: 20),
      TextField(
        controller: _reference,
        enabled: !_busy,
        onChanged: (_) {
          if (_result != null) setState(() => _result = null);
        },
        decoration: const InputDecoration(
          labelText: 'Referencia de la solicitud',
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy ? null : _lookup,
        child: const Text('Consultar estado'),
      ),
      if (_busy) const LinearProgressIndicator(),
      if (_result case final result?)
        Padding(padding: const EdgeInsets.only(top: 12), child: Text(result)),
    ],
  );
}
