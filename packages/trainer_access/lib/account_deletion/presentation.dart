import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/trainer_security.dart';
import 'domain.dart';

Future<void> showAccountDeletion(
  BuildContext context,
  AccountDeletionRepository repository, {
  TrainerSecurity? security,
  Future<void> Function()? onSignOut,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => AccountDeletionDialog(
    repository: repository,
    security: security,
    onSignOut: onSignOut,
  ),
);

class AccountDeletionDialog extends StatefulWidget {
  const AccountDeletionDialog({
    required this.repository,
    this.security,
    this.onSignOut,
    super.key,
  });

  final AccountDeletionRepository repository;
  final TrainerSecurity? security;
  final Future<void> Function()? onSignOut;

  @override
  State<AccountDeletionDialog> createState() => _AccountDeletionDialogState();
}

class _AccountDeletionDialogState extends State<AccountDeletionDialog> {
  final _confirmation = TextEditingController();
  final _code = TextEditingController();
  String? _factor;
  AccountDeletionRequest? _request;
  bool _busy = true;
  bool _loaded = false;
  String? _error;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _confirmation.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(Object error) => switch (error) {
    AccountDeletionException(failure: AccountDeletionFailure.identity) =>
      'Vuelve a iniciar sesión con tu cuenta y comprueba la solicitud.',
    AccountDeletionException(failure: AccountDeletionFailure.secondFactor) =>
      'Verifica primero el segundo factor de tu cuenta.',
    AccountDeletionException(failure: AccountDeletionFailure.confirmation) =>
      'Escribe ELIMINAR para confirmar la solicitud.',
    _ => 'No se ha podido confirmar la operación. Actualiza el estado antes de reintentar.',
  };

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
      _factor = null;
    });
    try {
      final result = await widget.repository.current();
      if (mounted) {
        setState(() {
          _loaded = true;
          _request = result;
        });
      }
    } catch (error) {
      if (error is AccountDeletionException &&
          error.failure == AccountDeletionFailure.secondFactor &&
          widget.security != null) {
        try {
          final factors = await widget.security!.factors();
          if (mounted) setState(() => _factor = factors.firstOrNull);
        } catch (_) {
          // El error recuperable permite volver a consultar el factor registrado.
        }
      }
      if (mounted) {
        setState(() {
          _loaded = false;
          _error = _message(error);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final factor = _factor;
    if (_busy || factor == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.security!.verify(factor, _code.text.trim());
      if (mounted) {
        _code.clear();
        await _load();
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo verificar el código. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy ||
        !_loaded ||
        _request != null ||
        _confirmation.text != 'ELIMINAR') {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final request = await widget.repository.request(_confirmation.text);
      if (mounted) setState(() => _request = request);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loaded = false;
          _error = _message(error);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyReference(String reference) async {
    try {
      await Clipboard.setData(ClipboardData(text: reference));
      if (mounted) setState(() => _copied = true);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Selecciona la referencia para copiarla.');
      }
    }
  }

  Future<void> _signOut() async {
    if (_busy || widget.onSignOut == null) return;
    final dialog = ModalRoute.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSignOut!();
      // La sesión puede redirigir al acceso mientras el diálogo sigue montado
      // durante la transición. Un segundo pop cerraría la pantalla nueva.
      if (mounted && dialog?.isCurrent == true) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo cerrar la sesión. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Eliminar mi cuenta'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_request case final request?) ...[
          Text(
            request.state == AccountDeletionState.review
                ? 'Tu solicitud está en revisión.'
                : 'Tu solicitud está registrada.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tramitaremos la eliminación de tu cuenta. El proceso puede necesitar tiempo si tienes compras, datos compartidos o conexiones a dispositivos. Conserva esta referencia para consultar el estado.',
          ),
          const SizedBox(height: 12),
          SelectableText(request.id),
          TextButton.icon(
            onPressed: _busy ? null : () => _copyReference(request.id),
            icon: const Icon(Icons.copy),
            label: Text(_copied ? 'Referencia copiada' : 'Copiar referencia'),
          ),
          TextButton(
            onPressed: _busy ? null : _load,
            child: const Text('Actualizar estado'),
          ),
        ] else if (_factor != null) ...[
          const Text('Introduce el código de tu aplicación de autenticación.'),
          TextField(
            controller: _code,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Código de verificación',
            ),
          ),
        ] else if (_loaded) ...[
          const Text(
            'Esta acción solicita la eliminación definitiva de tu cuenta de EntrenaOP, incluida tu cuenta de Trainer si la utilizas, tus datos y entrenamientos. Si eres preparador, finalizará el servicio con tus alumnos y ellos conservarán su historial. Se revisarán los registros que debamos conservar por obligación legal.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Las suscripciones gestionadas por Apple o Google pueden seguir renovándose hasta que las canceles en la tienda. Si tienes una suscripción profesional, revisa también tu facturación.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirmation,
            enabled: !_busy,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Escribe ELIMINAR'),
          ),
        ],
        if (_busy) const LinearProgressIndicator(),
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton(
            onPressed: _busy ? null : _load,
            child: const Text('Actualizar estado'),
          ),
        ],
      ],
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: Text(_request == null ? 'Volver' : 'Cerrar'),
      ),
      if (_request == null && _factor != null)
        FilledButton(
          onPressed: _busy || !RegExp(r'^\d{6}$').hasMatch(_code.text.trim())
              ? null
              : _verify,
          child: const Text('Verificar'),
        )
      else if (_request == null && _loaded)
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: _busy || _confirmation.text != 'ELIMINAR' ? null : _submit,
          child: const Text('Solicitar eliminación'),
        ),
      if (_request != null && widget.onSignOut != null)
        FilledButton(
          onPressed: _busy ? null : _signOut,
          child: const Text('Cerrar sesión'),
        ),
    ],
  );
}
