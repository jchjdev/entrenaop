import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/application/trainer_access.dart';
import 'package:trainer_access/trainer_access.dart' show trainerError;

import '../../../core/admin_management_table.dart';
import 'admin_trainer_access_card.dart';

class AdminTrainersPage extends StatefulWidget {
  const AdminTrainersPage({super.key, required this.repository});
  final TrainerRepository repository;
  @override
  State<AdminTrainersPage> createState() => _AdminTrainersPageState();
}

class _AdminTrainersPageState extends State<AdminTrainersPage> {
  List<ManagedTrainer> _trainers = [];
  ManagedTrainer? _selected;
  bool _busy = true, _more = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final rows = await widget.repository.managedTrainers(
        afterId: more ? _trainers.last.id : null,
      );
      if (mounted) {
        setState(() {
          _trainers = more ? [..._trainers, ...rows] : rows;
          _more = rows.length == 50;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _trainers = [];
          _error = trainerError(e);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final desktop = ProfessionalWorkspaceScope.isDesktop(context);
    final trainer = _selected;
    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: desktop ? 1280 : 760),
          child: ListView(
            key: PageStorageKey('managed-trainers-${trainer?.id ?? 'list'}'),
            padding: const EdgeInsets.all(24),
            children: [
              ProfessionalSectionHeader(
                title: trainer?.name ?? 'Accesos profesionales',
                subtitle: trainer?.email ?? 'Consulta el estado del acceso profesional y las plazas de cada entrenador.',
                alignActionsEnd: true,
                actions: [
                  TextButton.icon(
                    onPressed: () => context.go('/accounts'),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Cuentas registradas'),
                  ),
                  if (trainer == null)
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _load,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Actualizar entrenadores'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _selected = null);
                        _load();
                      },
                      child: const Text('Volver a los entrenadores'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_busy) const LinearProgressIndicator(),
              if (_error != null) Text(_error!),
              if (trainer != null)
                AdminTrainerAccessCard(
                  key: ValueKey(trainer.id),
                  repository: widget.repository,
                  userId: trainer.id,
                )
              else ...[
                if (!_busy && _error == null && _trainers.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Todavía no hay accesos profesionales concedidos.',
                      ),
                    ),
                  ),
                if (desktop && _trainers.isNotEmpty)
                  AdminManagementTable(
                    columns: const [
                      ('Entrenador', 2),
                      ('Correo', 3),
                      ('Estado', 2),
                      ('Plazas ocupadas', 2),
                    ],
                    rows: [
                      for (final trainer in _trainers)
                        (
                          cells: <Widget>[
                            Text(trainer.name),
                            Text(trainer.email),
                            Text(trainer.status),
                            Text('${trainer.activeClients} / ${trainer.limit}'),
                          ],
                          onTap: _busy
                              ? null
                              : () => setState(() => _selected = trainer),
                        ),
                    ],
                  ),
                if (!desktop)
                  for (final trainer in _trainers)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: Text(trainer.name),
                        subtitle: Text(
                          '${trainer.email}\n${trainer.status} · ${trainer.activeClients}/${trainer.limit} alumnos',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _busy
                            ? null
                            : () => setState(() => _selected = trainer),
                      ),
                    ),
                if (_more)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _busy ? null : () => _load(more: true),
                      child: const Text('Más entrenadores'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
