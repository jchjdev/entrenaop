import 'dart:async';

import 'src/professional_workspace.dart';

import 'package:flutter/material.dart';

import 'src/workflow_exit_guard.dart';

class ConversationEntry {
  const ConversationEntry({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.mine,
    this.contextLabel,
  });
  final String id, body;
  final DateTime createdAt;
  final bool mine;
  final String? contextLabel;
}

class ConversationHeader {
  const ConversationHeader({
    required this.title,
    required this.canSend,
    this.notice,
    this.readOnlyMessage,
    this.actions,
  });
  final String title;
  final bool canSend;
  final String? notice, readOnlyMessage;
  final List<Widget> Function(Future<void> Function() refresh)? actions;
}

/// Presentación compartida: identidad, acceso y persistencia se inyectan.
class ConversationView extends StatefulWidget {
  const ConversationView({
    super.key,
    required this.header,
    required this.load,
    required this.send,
    required this.newOperationId,
    required this.errorLabel,
    this.refreshInterval,
    this.onDisplayed,
    this.messageLabel = 'Mensaje para la preparación',
    this.appBarActions = const [],
  });
  final Future<ConversationHeader> Function() header;
  final Future<List<ConversationEntry>> Function(ConversationEntry? before)
  load;
  final Future<void> Function(String operationId, String body) send;
  final String Function() newOperationId;
  final String Function(Object error) errorLabel;
  final Duration? refreshInterval;
  final Future<void> Function(List<ConversationEntry> entries)? onDisplayed;
  final String messageLabel;
  final List<Widget> appBarActions;
  @override
  State<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<ConversationView>
    with WidgetsBindingObserver {
  final _body = TextEditingController();
  final _scroll = ScrollController();
  bool _loaded = false, _newMessages = false;
  List<ConversationEntry> _items = [];
  ConversationHeader? _header;
  bool _busy = true, _sending = false, _more = false;
  String? _error, _sendError, _operation, _pending;
  WorkflowExitController? _exit;
  Timer? _timer;
  Completer<void>? _loading;
  bool get _visible =>
      (WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed) &&
      TickerMode.valuesOf(context).enabled &&
      (ModalRoute.of(context)?.isCurrent ?? true);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final interval = widget.refreshInterval;
    if (interval != null && interval > Duration.zero) {
      _timer = Timer.periodic(interval, (_) {
        if (mounted && _visible && !_sending && _loading == null) {
          _load(quiet: true);
        }
      });
    }
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = WorkflowExitScope.maybeOf(context);
    if (next != _exit) {
      if (_exit?.onExit == _requestExit) _exit?.onExit = null;
      _exit = next;
      _exit?.onExit = _requestExit;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (_exit?.onExit == _requestExit) _exit?.onExit = null;
    _scroll.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<bool> _requestExit() async {
    if (_sending) return false;
    if (_body.text.trim().isEmpty && _pending == null) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('¿Salir de la conversación?'),
            content: Text(
              _pending == null ? 'El mensaje todavía no se ha enviado.' : 'El envío no está confirmado. Al salir conservarás los mensajes ya recibidos, pero perderás este reintento.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Continuar'),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Salir'),
              ),
            ],
          ),
        ) ==
        true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        widget.refreshInterval != null &&
        mounted &&
        _visible &&
        !_sending) {
      _load(quiet: true);
    }
  }

  Future<void> _load({bool more = false, bool quiet = false}) async {
    while (_loading != null) {
      if (quiet) return;
      await _loading!.future;
      if (!mounted) return;
    }
    var pixels = 0.0, extent = 0.0;
    var stick = false, updated = false;
    final completion = Completer<void>();
    _loading = completion;
    if (!quiet) {
      setState(() {
        _busy = true;
        _error = null;
      });
    }
    try {
      final header = await widget.header();
      final rows = await widget.load(
        more && _items.isNotEmpty ? _items.last : null,
      );
      if (!mounted) return;
      final position = _scroll.hasClients ? _scroll.position : null;
      pixels = position?.pixels ?? 0.0;
      extent = position?.maxScrollExtent ?? 0.0;
      stick =
          !more &&
          (!_loaded || !quiet || _sending || (position?.extentAfter ?? 0) < 80);
      updated = true;
      setState(() {
        final incoming = rows.any(
          (row) => !_items.any((old) => old.id == row.id),
        );
        if (quiet && !stick && incoming) _newMessages = true;
        if (stick) _newMessages = false;
        _loaded = true;
        _header = header;
        _error = null;
        // Si llegaron más de una página, reinicia el cursor para no ocultar el hueco.
        final overlaps = rows.any((r) => _items.any((old) => old.id == r.id));
        final retain = more || (quiet && (rows.length < 50 || overlaps));
        _items =
            {
              for (final entry in retain ? [..._items, ...rows] : rows)
                entry.id: entry,
            }.values.toList()..sort((a, b) {
              final date = b.createdAt.compareTo(a.createdAt);
              return date != 0 ? date : b.id.compareTo(a.id);
            });
        if (more || !retain) _more = rows.length == 50;
      });
      // Se acredita solo la página recibida y presentada; nunca los envíos concurrentes.
      if (widget.onDisplayed != null) {
        await WidgetsBinding.instance.endOfFrame;
        if (mounted && _visible) await widget.onDisplayed!(rows);
      }
    } catch (e) {
      if (mounted) setState(() => _error = widget.errorLabel(e));
    } finally {
      if (mounted && !quiet) setState(() => _busy = false);
      _loading = null;
      completion.complete();
      if (mounted && updated) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scroll.hasClients) return;
          final current = _scroll.position;
          // Al anteponer historial, conserva la zona que se estaba leyendo.
          final target = stick
              ? current.maxScrollExtent
              : more
              ? pixels + current.maxScrollExtent - extent
              : pixels;
          if (stick) {
            _scrollLatest();
          } else {
            _scroll.jumpTo(target.clamp(0.0, current.maxScrollExtent));
          }
        });
      }
    }
  }

  void _scrollLatest([int remaining = 3]) {
    if (!mounted || !_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
    if (remaining == 0) return;
    // ListView estima las filas fuera de pantalla. Reajusta de forma acotada
    // tras medirlas para alcanzar el último mensaje, también con texto largo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients && _scroll.position.extentAfter > 1) {
        _scrollLatest(remaining - 1);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _send() async {
    if (_sending || _busy || (_header?.canSend != true && _pending == null)) {
      return;
    }
    final text = _pending ?? _body.text.trim();
    if (text.isEmpty || text.length > 4000) return;
    setState(() {
      _sending = true;
      _sendError = null;
      _operation ??= widget.newOperationId();
      _pending ??= text;
    });
    try {
      await widget.send(_operation!, _pending!);
      if (!mounted) return;
      setState(() {
        _operation = null;
        _pending = null;
        _body.clear();
      });
      await _load();
    } catch (e) {
      if (mounted) setState(() => _sendError = widget.errorLabel(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _messageField() => TextField(
    controller: _body,
    enabled: !_sending && _pending == null,
    readOnly: _header?.canSend != true,
    maxLength: 4000,
    minLines: 1,
    maxLines: 4,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      labelText: widget.messageLabel,
      counterText: _body.text.length < 3800 ? '' : null,
      helperText: _header?.canSend != true && _pending == null
          ? 'Puedes copiar tu borrador.'
          : null,
      helperMaxLines: 2,
    ),
  );

  Widget _sendButton() => FilledButton.icon(
    onPressed:
        (_header?.canSend != true && _pending == null) ||
            _busy ||
            _sending ||
            (_pending ?? _body.text.trim()).isEmpty
        ? null
        : _send,
    icon: const Icon(Icons.send_outlined),
    label: Text(
      _pending == null ? 'Enviar mensaje' : 'Reintentar el mismo envío',
    ),
  );

  Widget _composer(bool desktop) => LayoutBuilder(
    builder: (context, constraints) {
      final inline = desktop
          ? constraints.maxWidth >= 540
          : constraints.maxWidth >= 300 &&
                MediaQuery.textScalerOf(context).scale(1) <= 1.3 &&
                _header?.canSend == true &&
                _pending == null;
      final field = _messageField();
      final button = _sendButton();
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (inline)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: field),
                const SizedBox(width: 12),
                button,
              ],
            )
          else
            field,
          if (_sendError != null) Text(_sendError!),
          if (!inline) Align(alignment: Alignment.centerRight, child: button),
        ],
      );
    },
  );

  Widget _mobileEntry(BuildContext context, ConversationEntry entry) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sender = entry.mine ? 'Tú' : _header?.title ?? 'Respuesta recibida';
    return Align(
      alignment: entry.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .86,
        child: Align(
          alignment: entry.mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            key: ValueKey(entry.id),
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: entry.mine
                  ? colors.primaryContainer
                  : colors.surfaceContainerHigh,
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  sender,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: entry.mine
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
                if (entry.contextLabel case final contextLabel?)
                  Text(contextLabel, style: theme.textTheme.bodySmall),
                SelectableText(entry.body, style: theme.textTheme.bodyLarge),
                Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  child: Text(
                    TimeOfDay.fromDateTime(entry.createdAt.toLocal())
                        .format(context),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _desktopEntry(BuildContext context, ConversationEntry entry) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.labelMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final sender = entry.mine ? 'Tú' : _header?.title ?? 'Respuesta recibida';
    final local = entry.createdAt.toLocal();
    final timestamp = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: true,
    );
    return Padding(
      key: ValueKey(entry.id),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: entry.mine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.76),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: entry.mine
                    ? colors.primaryContainer
                    : colors.surfaceContainerHigh,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(entry.mine ? 12 : 4),
                  topRight: Radius.circular(entry.mine ? 4 : 12),
                  bottomLeft: const Radius.circular(12),
                  bottomRight: const Radius.circular(12),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          sender,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: entry.mine
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                          ),
                        ),
                        Text(timestamp, style: style),
                      ],
                    ),
                    if (entry.contextLabel case final label?)
                      Text(label, style: style),
                    const SizedBox(height: 3),
                    SelectableText(entry.body),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateDivider(BuildContext context, DateTime date) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: LayoutBuilder(
      builder: (context, size) => Row(
        children: [
          const Expanded(child: Divider()),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: size.maxWidth * .8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                MaterialLocalizations.of(context)
                    .formatFullDate(date.toLocal()),
                style: Theme.of(context).textTheme.labelMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final desktop = ProfessionalWorkspaceScope.isDesktop(context);
    final chronological = _items.reversed.toList();
    final view = Scaffold(
      appBar: AppBar(
        title: Text(_header?.title ?? 'Conversación'),
        actions: [
          ...widget.appBarActions,
          IconButton(
            onPressed: _busy || _sending ? null : _load,
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: desktop ? 760 : 900),
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_busy) const LinearProgressIndicator(),
                    if (_header?.notice case final notice?) Text(notice),
                    if (_header?.actions case final actions?)
                      Wrap(spacing: 8, runSpacing: 8, children: actions(_load)),
                    if (_error != null) ...[
                      Text(_error!),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Reintentar consulta'),
                      ),
                    ],
                    if (_more)
                      TextButton(
                        onPressed: _busy || _sending
                            ? null
                            : () => _load(more: true),
                        child: const Text('Cargar mensajes anteriores'),
                      ),
                    if (!_busy && _items.isEmpty && _error == null)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Todavía no hay mensajes.'),
                      ),
                    for (final (index, entry) in chronological.indexed) ...[
                      if (index == 0 ||
                          !DateUtils.isSameDay(
                            chronological[index - 1].createdAt.toLocal(),
                            entry.createdAt.toLocal(),
                          ))
                        _dateDivider(context, entry.createdAt),
                      if (desktop) _desktopEntry(context, entry),
                      if (!desktop) _mobileEntry(context, entry),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_newMessages)
            TextButton.icon(
              onPressed: () {
                setState(() => _newMessages = false);
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _scrollLatest(),
                );
              },
              icon: const Icon(Icons.arrow_downward),
              label: const Text('Ver mensajes nuevos'),
            ),
          if (_header?.canSend == false)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  _header?.readOnlyMessage ?? 'Conversación conservada en consulta. El servicio no admite nuevos envíos ahora.',
                ),
              ),
            ),
          if (_header?.canSend == true ||
              _pending != null ||
              _body.text.trim().isNotEmpty)
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: desktop
                      ? Border(
                          top: BorderSide(
                            color: Theme.of(context).dividerColor,
                          ),
                        )
                      : null,
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: desktop ? 760 : 1200,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: _composer(desktop),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (!desktop) return view;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Material(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: view,
          ),
        ),
      ),
    );
  }
}
