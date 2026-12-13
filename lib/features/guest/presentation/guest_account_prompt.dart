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

  void explore(BuildContext context) {
    _returnLocation = null;
    context.push('/explorar');
  }

  Future<void> show(
    BuildContext context, {
    required String message,
    required String returnLocation,
  }) async {
    final choice = await showDialog<_AccountChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tu cuenta de EntrenaOP'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Seguir explorando'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, _AccountChoice.signUp),
            child: const Text('Crear cuenta gratis'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _AccountChoice.signIn),
            child: const Text('Iniciar sesión'),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    // Los destinos salen de las acciones de la app, nunca de la URL pública.
    _returnLocation = returnLocation;
    context.go(choice == _AccountChoice.signIn ? '/' : '/sign-up');
  }
}
