import 'trainer_message_inbox_scope.dart';

import 'package:flutter/material.dart';
import 'package:entrena_ui/entrena_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/application/trainer_access.dart';
import 'package:trainer_access/trainer_access.dart' show trainerError;

import 'application/trainer_client_workspace_repository.dart';

class TrainerClientConversationRoute extends StatefulWidget {
  const TrainerClientConversationRoute({
    super.key,
    required this.repository,
    required this.clientId,
    required this.conversation,
  });
  final TrainerClientWorkspaceRepository repository;
  final String clientId;
  final Widget Function(String relationId) conversation;
  @override
  State<TrainerClientConversationRoute> createState() =>
      _TrainerClientConversationRouteState();
}

class _TrainerClientConversationRouteState
    extends State<TrainerClientConversationRoute> {
  late Future<TrainerClientWorkspace> _future = widget.repository.get(
    widget.clientId,
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<TrainerClientWorkspace>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: TextButton(
            onPressed: () => setState(() {
              _future = widget.repository.get(widget.clientId);
            }),
            child: Text('${trainerError(snapshot.error!)} Reintentar'),
          ),
        );
      }
      final workspace = snapshot.data!;
      final relationId =
          workspace.client.activeRelationId ??
          workspace.relations.firstOrNull?['id'] as String?;
      if (relationId == null) {
        return const Center(
          child: Text('No hay una etapa del servicio con conversación.'),
        );
      }
      return widget.conversation(relationId);
    },
  );
}

/// Acceso directo a las fichas autorizadas, sin consultar conversaciones ajenas.
class TrainerClientDirectoryPage extends StatefulWidget {
  const TrainerClientDirectoryPage({
    super.key,
    required this.repository,
    required this.reports,
    this.embedded = false,
    this.selectedClientId,
    this.onOpenThread,
  });
  final TrainerRepository repository;
  final bool reports, embedded;
  final String? selectedClientId;
  final void Function(TrainerClient client, String? unreadRelationId)?
  onOpenThread;
  @override
  State<TrainerClientDirectoryPage> createState() =>
      _TrainerClientDirectoryPageState();
}

class _TrainerClientDirectoryPageState
    extends State<TrainerClientDirectoryPage> {
  List<TrainerClient> _items = [];
  bool _busy = true, _more = false;
  String? _error;
  String _search = '';
  TrainerClientState _state = TrainerClientState.active;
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
      final rows = await widget.repository.clients(
        state: _state,
        before: more ? _items.last : null,
      );
      if (mounted) {
        setState(() {
          _items = more ? [..._items, ...rows] : rows;
          _more = rows.length == 50;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = trainerError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(BuildContext context, TrainerClient client) {
    final pending = widget.reports
        ? null
        : TrainerMessageInboxScope.client(context, client.personId);
    final relation = pending != null && pending.unreadCount > 0
        ? pending.relationId
        : null;
    if (widget.onOpenThread case final open?) {
      open(client, relation);
    } else {
      context.go(
        relation != null
            ? '/conversations/$relation'
            : '/clients/${client.personId}${widget.reports ? '?area=progress' : '/conversation'}',
      );
    }
  }

  Widget _compactRow(BuildContext context, TrainerClient client) {
    final unread =
        TrainerMessageInboxScope.client(
          context,
          client.personId,
        )?.unreadCount ??
        0;
    return ListTile(
      key: ValueKey('trainer-inbox-student-${client.personId}'),
      selected: widget.selectedClientId == client.personId,
      selectedTileColor: context.visuals.accentSoft,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: const Icon(Icons.person_outline),
      title: Text(client.name),
      subtitle: client.active ? null : const Text('Historial de conversación'),
      trailing: unread > 0
          ? Badge.count(count: unread)
          : const Icon(Icons.chevron_right, size: 18),
      onTap: _busy ? null : () => _open(context, client),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = ProfessionalWorkspaceScope.isDesktop(context);
    final filtered = _items.where(
      (c) => c.name.toLowerCase().contains(_search.toLowerCase()),
    );
    final refresh = IconButton(
      tooltip: 'Actualizar alumnos',
      onPressed: _busy ? null : _load,
      icon: const Icon(Icons.refresh),
    );
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(
                widget.reports ? 'Informes y evolución' : 'Conversaciones',
              ),
              actions: [
                IconButton(
                  tooltip: 'Actualizar',
                  onPressed: _busy ? null : _load,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView(
            padding: EdgeInsets.all(widget.embedded ? 12 : 24),
            children: [
              if (!widget.embedded) ...[
                Text(
                  widget.reports
                      ? 'Elige un alumno para consultar su evolución y exportar su informe.'
                      : 'Elige un alumno para abrir la conversación de tu servicio.',
                ),
                const SizedBox(height: 16),
              ],
              if (widget.embedded)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: 'Buscar alumno',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (value) => setState(() => _search = value),
                      ),
                    ),
                    refresh,
                  ],
                ),
              if (widget.embedded) const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final state in TrainerClientState.values)
                    ChoiceChip(
                      label: Text(switch (state) {
                        TrainerClientState.active => 'Activos',
                        TrainerClientState.inactive => 'Inactivos',
                        TrainerClientState.archived => 'Archivados',
                      }),
                      selected: _state == state,
                      onSelected: _busy
                          ? null
                          : (_) {
                              setState(() {
                                _state = state;
                                _items = [];
                              });
                              _load();
                            },
                    ),
                ],
              ),
              if (!widget.embedded) ...[
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Buscar entre los alumnos cargados',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) => setState(() => _search = value),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (_busy) const LinearProgressIndicator(),
              if (_error != null)
                TextButton(onPressed: _load, child: Text('$_error Reintentar')),
              if (!_busy && _error == null && filtered.isEmpty)
                Text(
                  _search.trim().isEmpty
                      ? 'No hay alumnos en este estado.'
                      : 'No hay coincidencias entre los alumnos cargados.',
                ),
              if (widget.embedded)
                for (final client in filtered) _compactRow(context, client)
              else
                ProfessionalCatalogGrid(
                  maxColumns: desktop ? 2 : 3,
                  children: [
                    for (final client in filtered)
                      ProfessionalResourceCard(
                        leading: ProfessionalResourceIcon(
                          widget.reports
                              ? Icons.insights
                              : Icons.chat_bubble_outline,
                        ),
                        title: Text(client.name),
                        subtitle: Text(
                          widget.reports
                              ? 'Evolución y exportación del servicio'
                              : client.active
                              ? 'Conversación activa'
                              : 'Historial de conversación',
                        ),
                        trailing: widget.reports
                            ? const Icon(Icons.chevron_right)
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TrainerClientMessageBadge(
                                    clientId: client.personId,
                                    enabled: !_busy,
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                        onTap: _busy ? null : () => _open(context, client),
                      ),
                  ],
                ),
              if (_more)
                TextButton(
                  onPressed: _busy ? null : () => _load(more: true),
                  child: const Text('Cargar más alumnos'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
