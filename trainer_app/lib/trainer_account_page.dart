import 'package:trainer_access/legal/domain.dart';
import 'package:trainer_access/legal/presentation.dart';

import 'trainer_guide_steps.dart';
import 'trainer_catalog_page.dart';

import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/application/trainer_access.dart';
import 'package:trainer_access/application/trainer_security.dart';
import 'package:trainer_access/account_deletion/domain.dart';
import 'package:trainer_access/account_deletion/presentation.dart';

class TrainerAccountPage extends StatefulWidget {
  const TrainerAccountPage({
    super.key,
    required this.email,
    required this.access,
    required this.security,
    required this.onSignOut,
    this.accountDeletion,
    this.terms,
  });
  final String email;
  final TrainerRepository access;
  final TrainerSecurity security;
  final Future<void> Function() onSignOut;
  final AccountDeletionRepository? accountDeletion;
  final TermsRepository? terms;
  @override
  State<TrainerAccountPage> createState() => _TrainerAccountPageState();
}

class _TrainerAccountPageState extends State<TrainerAccountPage> {
  late Future<({TrainerAccess access, bool assured})> _future = _load();
  bool _busy = false;
  String? _error;
  Future<({TrainerAccess access, bool assured})> _load() async => (
    access: await widget.access.access(),
    assured: await widget.security.assured(),
  );
  Future<void> _signOut() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSignOut();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo cerrar la sesión. Reintenta.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _refresh() => setState(() {
    _future = _load();
  });

  Widget _section(BuildContext context, String title, List<Widget> children) =>
      EntrenaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<({TrainerAccess access, bool assured})>(
    future: _future,
    builder: (context, snapshot) => TrainerCatalogPage(
      title: 'Mi cuenta',
      subtitle: widget.email,
      refresh: _busy || snapshot.connectionState != ConnectionState.done
          ? null
          : _refresh,
      actions: [
        const ProfessionalGuideButton(),
        OutlinedButton.icon(
          onPressed: _busy ? null : _signOut,
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
      ],
      children: [
        if (_error != null) Text(_error!),
        if (snapshot.connectionState != ConnectionState.done)
          const LinearProgressIndicator(),
        if (snapshot.hasError)
          TextButton(
            onPressed: _refresh,
            child: const Text('No se pudo comprobar la cuenta. Reintentar'),
          ),
        ProfessionalCatalogGrid(
          minCardWidth: 315,
          maxColumns: 3,
          uniformHeight: false,
          children: [
            _section(context, 'Plan y facturación', [
              const Text(
                'Consulta tu plan, cambia plazas y gestiona pagos y facturas.',
              ),
              const SizedBox(height: 16),
              ProfessionalGuideTarget(
                id: TrainerGuideTargets.billing,
                child: FilledButton.icon(
                  onPressed: () => context.push('/subscription'),
                  icon: const Icon(Icons.credit_card),
                  label: const Text('Gestionar plan y facturación'),
                ),
              ),
            ]),
            if (snapshot.data case final account?) ...[
              _section(context, 'Acceso profesional', [
                Text(account.access.status),
                Text(
                  '${account.access.activeClients}/${account.access.limit} plazas ocupadas',
                ),
                if (account.access.validUntil case final date?)
                  Text('Vigente hasta ${trainerDate(date)}'),
                const SizedBox(height: 12),
                const Text(
                  'La suscripción personal Pro se gestiona por separado.',
                ),
              ]),
              _section(context, 'Seguridad', [
                Text(
                  account.assured
                      ? 'Doble factor validado en esta sesión'
                      : 'Es necesario verificar el autenticador',
                ),
              ]),
            ],
            TrialLegalLinks(repository: widget.terms),
            if (widget.accountDeletion case final repository?)
              _section(context, 'Datos de mi cuenta', [
                const Text(
                  'Gestiona la eliminación de tu cuenta de EntrenaOP y de los datos asociados.',
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => showAccountDeletion(
                    context,
                    repository,
                    security: widget.security,
                    onSignOut: widget.onSignOut,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar mi cuenta'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ]),
          ],
        ),
      ],
    ),
  );
}
