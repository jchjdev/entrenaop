import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum _AccountChoice { signIn, signUp }

class GuestAccountPrompt {
  String? _returnLocation;

  String? takeReturnLocation() {
    final location = _returnLocation;
    _returnLocation = null;
    return location;
  }

  void explore(BuildContext context, {bool tools = false}) {
    _returnLocation = null;
    context.push(tools ? '/explorar/herramientas' : '/explorar');
  }

  void signIn(BuildContext context, {String? returnLocation}) {
    _returnLocation = returnLocation;
    context.go('/');
  }

  Future<void> show(
    BuildContext context, {
    required String message,
    required String returnLocation,
  }) async {
    final choice = await showDialog<_AccountChoice>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Tu cuenta',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 12),
              Text(message),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context, _AccountChoice.signUp),
                child: const Text(
                  'Crear cuenta gratis',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, _AccountChoice.signIn),
                child: const Text(
                  'Iniciar sesión',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Seguir explorando',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    // Los destinos salen de las acciones de la app, nunca de la URL pública.
    if (choice == _AccountChoice.signIn) {
      signIn(context, returnLocation: returnLocation);
    } else {
      _returnLocation = returnLocation;
      context.go('/sign-up');
    }
  }
}
