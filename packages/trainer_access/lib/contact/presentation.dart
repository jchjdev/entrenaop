import 'dart:async';

import 'package:entrena_ui/conversation_view.dart';
import 'package:flutter/material.dart';

import '../directory/domain.dart';
import '../trainer_messages.dart';
import 'domain.dart';
import 'policy.dart';

String contactStateLabel(ContactConversation c) => c.relationId != null
    ? 'Vínculo de preparación creado'
    : switch (c.state) {
        ContactState.fresh => 'Primer contacto',
        ContactState.pending =>
          c.isTrainer
              ? 'Solicitud pendiente'
              : 'Esperando respuesta del preparador',
        ContactState.accepted => 'Conversación aceptada',
        ContactState.declined => 'Contacto rechazado',
        ContactState.blocked => 'Contacto bloqueado',
      };

String contactReadOnlyMessage(ContactConversation c) => switch (c.state) {
  ContactState.pending =>
    c.isTrainer ? 'Acepta el contacto para poder responder.' : 'Tu primer mensaje está enviado. No puedes enviar más hasta que el preparador acepte el contacto.',
  ContactState.declined =>
    c.isTrainer
        ? 'Has rechazado esta solicitud. No se pueden enviar más mensajes.'
        : 'El preparador ha rechazado la solicitud. No puedes enviar más mensajes a este contacto.',
  ContactState.blocked =>
    'Este contacto está bloqueado. No se pueden enviar más mensajes.',
  _ => 'Esta conversación no admite nuevos mensajes ahora. Puedes consultar el historial.',
};

String contactConversationNotice(ContactConversation c) {
  if (c.relationId != null) {
    return 'El vínculo de preparación ya está creado. Abre su chat para continuar.';
  }
  if (c.invitationId != null && c.state == ContactState.accepted) {
    return c.isTrainer
        ? 'Invitación enviada. El contacto debe aceptarla para iniciar el seguimiento.'
        : 'Tu preparador te ha invitado a entrenar con su seguimiento. Puedes aceptar la invitación aquí.';
  }
  return switch (c.state) {
    ContactState.fresh => contactNotice,
    ContactState.pending ||
    ContactState.declined ||
    ContactState.blocked => contactStateLabel(c),
    ContactState.accepted =>
      c.isTrainer
          ? 'Contacto aceptado. Podéis conversar e invitar a la persona como alumna; deberá aceptar la invitación.'
          : 'El preparador ha aceptado el contacto. Ya puedes escribirle. Para empezar el seguimiento necesitarás aceptar su invitación de alumno.',
  };
}

class ContactInboxPage extends StatefulWidget {
  const ContactInboxPage({
    super.key,
    required this.repository,
    required this.onOpen,
    this.hideLinked = false,
    this.asTrainer,
    this.embedded = false,
    this.selectedId,
    this.refreshChanges,
  });
  final ContactRepository repository;
  final FutureOr<void> Function(ContactConversation) onOpen;
  final bool hideLinked;
  final bool? asTrainer;
  final bool embedded;
  final String? selectedId;
  final Listenable? refreshChanges;
  @override
  State<ContactInboxPage> createState() => _ContactInboxPageState();
}

class _ContactInboxPageState extends State<ContactInboxPage> {
  final _items = <ContactConversation>[];
  bool _busy = false, _more = false;
  bool _refreshPending = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    widget.refreshChanges?.addListener(_refresh);
    _load();
  }

  @override
  void didUpdateWidget(ContactInboxPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshChanges != widget.refreshChanges) {
      oldWidget.refreshChanges?.removeListener(_refresh);
      widget.refreshChanges?.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.refreshChanges?.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (_busy) {
      _refreshPending = true;
    } else {
      _load();
    }
  }

  Future<void> _load({bool more = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final page = await widget.repository.inbox(
        before: more && _items.isNotEmpty ? _items.last : null,
      );
      if (mounted) {
        setState(() {
          if (!more) _items.clear();
          _items.addAll(page.items);
          _more = page.items.length == 50;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = directoryError(e));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (_refreshPending) {
          _refreshPending = false;
          _load();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _items
        .where(
          (c) =>
              (!widget.hideLinked || c.relationId == null) &&
              (widget.asTrainer == null || c.isTrainer == widget.asTrainer),
        )
        .toList();
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text('Contactos y solicitudes'),
              actions: [
                IconButton(
                  onPressed: _busy ? null : _load,
                  tooltip: 'Actualizar',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: EdgeInsets.all(widget.embedded ? 12 : 16),
          children: [
            if (widget.embedded)
              ListTile(
                title: const Text('Contactos y solicitudes'),
                contentPadding: const EdgeInsets.only(left: 12),
                trailing: IconButton(
                  onPressed: _busy ? null : _load,
                  tooltip: 'Actualizar contactos',
                  icon: const Icon(Icons.refresh),
                ),
              ),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null) ...[
              Text(_error!),
              TextButton(onPressed: _load, child: const Text('Reintentar')),
            ],
            if (!_busy && visible.isEmpty && _error == null)
              Text(
                widget.hideLinked
                    ? 'No hay contactos sin vincular en esta página. Los chats de alumnos están en Alumnos.'
                    : 'Todavía no tienes contactos del directorio.',
              ),
            for (final c in visible) _contactRow(context, c),
            if (_more)
              TextButton(
                onPressed: _busy ? null : () => _load(more: true),
                child: const Text('Ver más contactos'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _contactRow(BuildContext context, ContactConversation contact) {
    final tile = ListTile(
      selected: widget.selectedId != null && widget.selectedId == contact.id,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: widget.embedded ? const Icon(Icons.person_outline) : null,
      title: Text(contact.name),
      subtitle: Text(
        contact.invitationId != null
            ? contact.isTrainer
                  ? 'Invitación pendiente de aceptar'
                  : 'Invitación de preparación recibida'
            : contactStateLabel(contact),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        await widget.onOpen(contact);
        if (mounted) await _load();
      },
    );
    return widget.embedded ? tile : Card(child: tile);
  }
}

/// Compone el chat existente con el contexto y las acciones del primer contacto.
class ContactConversationPage extends StatefulWidget {
  const ContactConversationPage({
    super.key,
    required this.repository,
    required this.onService,
    this.profileId,
    this.contactId,
    this.onRead,
    this.onStateChanged,
  }) : assert((profileId == null) != (contactId == null));
  final ContactRepository repository;
  final String? profileId, contactId;
  final ValueChanged<String> onService;
  final VoidCallback? onRead;
  final VoidCallback? onStateChanged;
  @override
  State<ContactConversationPage> createState() =>
      _ContactConversationPageState();
}

class _ContactConversationPageState extends State<ContactConversationPage> {
  ContactConversation? _context;
  String? _id;
  bool _acting = false, _redirected = false;
  final _read = <String>{};
  @override
  void initState() {
    super.initState();
    _id = widget.contactId;
  }

  void _service(String relationId) {
    if (_redirected) return;
    _redirected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onService(relationId);
    });
  }

  Future<ConversationHeader> _header() async {
    final c = _id == null
        ? await widget.repository.open(widget.profileId!)
        : await widget.repository.context(_id!);
    _context = c;
    _id = c.id;
    if (c.relationId case final id?) _service(id);
    return ConversationHeader(
      title: c.name,
      canSend: c.canSend && c.relationId == null,
      notice: contactConversationNotice(c),
      readOnlyMessage: contactReadOnlyMessage(c),
      actions: (refresh) => [
        if (c.isTrainer &&
            c.state == ContactState.accepted &&
            c.relationId == null &&
            c.canSend &&
            c.invitationId == null)
          FilledButton.icon(
            onPressed: _acting ? null : () => _invitation(c, refresh),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Invitar como alumno'),
          ),
        if (!c.isTrainer && c.canSend && c.invitationId != null)
          FilledButton.icon(
            onPressed: _acting ? null : () => _invitation(c, refresh),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Aceptar preparador'),
          ),
        if (c.relationId case final relation?)
          FilledButton(
            onPressed: () => widget.onService(relation),
            child: const Text('Abrir chat de preparación'),
          ),
        TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Privacidad del contacto'),
              scrollable: true,
              content: const SizedBox(
                width: 600,
                child: SelectableText(contactPrivacyInformation),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ),
          child: const Text('Privacidad del contacto'),
        ),
        if (c.canDecide) ...[
          FilledButton(
            onPressed: _acting
                ? null
                : () => _decide(ContactState.accepted, refresh),
            child: const Text('Aceptar contacto'),
          ),
          OutlinedButton(
            onPressed: _acting
                ? null
                : () => _decide(ContactState.declined, refresh),
            child: const Text('Rechazar contacto'),
          ),
        ],
        if (c.id != null &&
            c.relationId == null &&
            c.state != ContactState.blocked)
          TextButton(
            onPressed: _acting
                ? null
                : () => _decide(ContactState.blocked, refresh),
            child: const Text('Bloquear contacto'),
          ),
        if (c.id != null && !c.isTrainer)
          TextButton(
            onPressed: _acting ? null : _report,
            child: const Text('Denunciar preparador'),
          ),
      ],
    );
  }

  Future<void> _decide(
    ContactState state,
    Future<void> Function() refresh,
  ) async {
    if (_acting || _id == null) return;
    if (state == ContactState.blocked &&
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('¿Bloquear este contacto?'),
                content: const Text(
                  'Este contacto dejará de admitir mensajes. Se conserva la conversación en consulta.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Bloquear'),
                  ),
                ],
              ),
            ) !=
            true) {
      return;
    }
    if (!mounted) return;
    setState(() => _acting = true);
    try {
      await widget.repository.decide(_id!, state);
      widget.onStateChanged?.call();
      await refresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(directoryError(e))));
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _invitation(
    ContactConversation contact,
    Future<void> Function() refresh,
  ) async {
    if (_acting || contact.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          contact.isTrainer
              ? 'Invitar a ${contact.name}'
              : 'Aceptar a ${contact.name}',
        ),
        content: Text(
          contact.isTrainer
              ? 'Recibirá la invitación en esta conversación. La plaza se ocupará si acepta.'
              : 'Te vincularás con este preparador para entrenar con su seguimiento. Compartir tu calendario se decide por separado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              contact.isTrainer ? 'Enviar invitación' : 'Aceptar preparador',
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted || _acting) return;
    setState(() => _acting = true);
    try {
      if (contact.isTrainer) {
        await widget.repository.inviteStudent(contact.id!);
      } else {
        await widget.repository.acceptInvitation(
          contact.id!,
          contact.invitationId!,
        );
      }
      if (!mounted) return;
      widget.onStateChanged?.call();
      await refresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(directoryError(e))));
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _report() async {
    final details = TextEditingController();
    DirectoryReportReason reason = DirectoryReportReason.other;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Denunciar al preparador'),
          scrollable: true,
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'La denuncia se revisará en ADMIN. Puedes bloquear el contacto para detener nuevos mensajes.',
                ),
                DropdownButtonFormField<DirectoryReportReason>(
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: reason,
                  items: DirectoryReportReason.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(switch (r) {
                            DirectoryReportReason.explicit =>
                              'Contenido explícito',
                            DirectoryReportReason.harassment => 'Acoso u odio',
                            DirectoryReportReason.impersonation =>
                              'Suplantación',
                            DirectoryReportReason.spam => 'Spam o engaño',
                            DirectoryReportReason.misleading =>
                              'Información profesional falsa',
                            DirectoryReportReason.other => 'Otro motivo',
                          }),
                        ),
                      )
                      .toList(),
                  onChanged: (r) => update(() => reason = r!),
                ),
                TextField(
                  controller: details,
                  maxLength: 850,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Explica el motivo',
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
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enviar denuncia'),
            ),
          ],
        ),
      ),
    );
    final body = details.text;
    details.dispose();
    if (confirmed != true || !mounted) return;
    try {
      await widget.repository.report(_id!, reason, body);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Denuncia recibida para revisión.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(directoryError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) => ConversationView(
    header: _header,
    refreshInterval: const Duration(seconds: 15),
    messageLabel: 'Mensaje',
    load: (before) async => _id == null
        ? []
        : (await widget.repository.messages(
                _id!,
                beforeAt: before?.createdAt,
                beforeId: before?.id,
              ))
              .map(
                (m) => ConversationEntry(
                  id: m.id,
                  body: m.body,
                  createdAt: m.createdAt,
                  mine: m.mine,
                ),
              )
              .toList(),
    send: (operation, body) async {
      if (_id == null) {
        final c = await widget.repository.request(
          operationId: operation,
          profileId: widget.profileId!,
          body: body,
        );
        _id = c.id;
        if (c.relationId case final id?) _service(id);
      } else {
        await widget.repository.send(
          operationId: operation,
          contactId: _id!,
          body: body,
        );
      }
    },
    onDisplayed: (rows) async {
      if (_context?.isTrainer != true || _id == null) return;
      final ids = rows
          .where((m) => !m.mine && !_read.contains(m.id))
          .map((m) => m.id)
          .toList();
      await widget.repository.markRead(_id!, ids);
      _read.addAll(ids);
      if (ids.isNotEmpty) widget.onRead?.call();
    },
    newOperationId: trainerMessageOperationId,
    errorLabel: directoryError,
  );
}
