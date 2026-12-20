import 'dart:async';

import 'package:entrenaop/core/navigation/section_refresh_boundary.dart';
import 'package:entrenaop/features/notifications/push_notifications_scope.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/presentation/app_dates.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/student_notice_repository.dart';
import '../widgets/professional_resources.dart';
import '../student_navigation.dart';
import '../student_notice_routes.dart';

class ProfessionalHubPage extends StatefulWidget {
  const ProfessionalHubPage({
    super.key,
    required this.repository,
    required this.userId,
    this.onOpen,
    this.focusNotices = false,
    this.initialNoticeKind,
    this.noticeEvents,
  });
  final StudentNoticeRepository repository;
  final String userId;
  final Future<void> Function(String)? onOpen;
  final bool focusNotices;
  final StudentNoticeKind? initialNoticeKind;
  final Stream<void>? noticeEvents;

  @override
  State<ProfessionalHubPage> createState() => _ProfessionalHubPageState();
}

class _ProfessionalHubPageState extends State<ProfessionalHubPage>
    with WidgetsBindingObserver {
  StudentNoticeSnapshot? _data;
  List<StudentNotice> _items = [];
  late StudentNoticeKind? _kind = widget.initialNoticeKind;
  bool _busy = true;
  bool _unreadOnly = true;
  String? _error, _action;
  int _request = 0;
  StreamSubscription<void>? _push;
  late bool _showNotices = widget.focusNotices;

  bool get _showDiscovery =>
      !_showNotices &&
      !_busy &&
      _error == null &&
      _data?.resources.hasContent == false;

  Widget _findTrainer() => OutlinedButton.icon(
    onPressed: () => _openRoute('/directory'),
    icon: const Icon(Icons.person_search_outlined),
    label: const Text('Buscar preparador'),
  );

  Widget _discoveryCard(BuildContext context) => EntrenaCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tu espacio con el preparador',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text(
          'Busca un profesional o consulta tus invitaciones y vínculos. Aquí tendrás tus conversaciones, pautas y seguimiento cuando estén disponibles.',
        ),
        const SizedBox(height: 16),
        Align(alignment: Alignment.centerLeft, child: _findTrainer()),
      ],
    ),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _listenPush();
  }

  void _listenPush() {
    unawaited(_push?.cancel());
    _push = widget.noticeEvents?.listen((_) {
      if (mounted) _load();
    });
  }

  @override
  void didUpdateWidget(covariant ProfessionalHubPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.noticeEvents != widget.noticeEvents) _listenPush();
    final enterNotices = !oldWidget.focusNotices && widget.focusNotices;
    final resetPending = enterNotices && !_unreadOnly;
    if (oldWidget.focusNotices != widget.focusNotices) {
      _showNotices = widget.focusNotices;
    }
    if (enterNotices) _unreadOnly = true;
    final changedAccount =
        oldWidget.userId != widget.userId ||
        oldWidget.repository != widget.repository;
    final changedDestination =
        oldWidget.initialNoticeKind != widget.initialNoticeKind;
    if (changedAccount || changedDestination || resetPending) {
      if (oldWidget.userId != widget.userId) _data = null;
      _items = [];
      _kind = widget.initialNoticeKind;
      _action = null;
      _load();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        (GoRouter.maybeOf(context)?.state.uri.path ?? '/my-trainer') ==
            '/my-trainer') {
      _load();
    }
  }

  Future<void> _load({bool more = false}) async {
    if (more && (_busy || _items.isEmpty)) return;
    final request = ++_request;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await widget.repository.snapshot(
        before: more ? _items.last : null,
        kind: _kind,
        unreadOnly: _unreadOnly,
      );
      if (!mounted || request != _request) return;
      StudentNavigationScope.maybeOf(context)?.acceptSnapshot(data);
      setState(() {
        _data = data;
        _items = more
            ? {
                for (final item in [..._items, ...data.items]) item.id: item,
              }.values.toList()
            : data.items;
      });
    } catch (_) {
      if (mounted && request == _request) {
        setState(
          () => _error =
              'No se pudo actualizar tu seguimiento. Puedes reintentar.',
        );
      }
    } finally {
      if (mounted && request == _request) setState(() => _busy = false);
    }
  }

  Future<void> _openRoute(String route) async {
    final owner = widget.userId;
    if (widget.onOpen case final open?) {
      await open(route);
    } else {
      await context.push(route);
    }
    if (mounted && owner == widget.userId) await _load();
  }

  void _selectView(bool notices) {
    final resetPending = notices && !_showNotices && !_unreadOnly;
    setState(() {
      _showNotices = notices;
      if (resetPending) _unreadOnly = true;
    });
    if (resetPending) unawaited(_load());
    // Un acceso contextual puede volver a abrir Avisos tras visitar Resumen.
    if (GoRouter.maybeOf(context)?.state.uri.path == '/my-trainer') {
      context.go(notices ? studentNoticeInboxRoute() : '/my-trainer');
    }
  }

  void _selectKind(StudentNoticeKind? kind) {
    if (_kind == kind) return;
    final router = GoRouter.maybeOf(context);
    if (router != null && router.state.uri.path == '/my-trainer') {
      router.replace(studentNoticeInboxRoute(kind));
      return;
    }
    setState(() {
      _kind = kind;
      _items = [];
    });
    _load();
  }

  void _toggleHistory() {
    setState(() {
      _unreadOnly = !_unreadOnly;
      _items = [];
    });
    unawaited(_load());
  }

  Future<void> _noticeAction(
    StudentNotice notice, {
    required bool acknowledge,
  }) async {
    if (_action != null) return;
    final owner = widget.userId;
    final repository = widget.repository;
    setState(() {
      _action = notice.id;
      _error = null;
    });
    try {
      if (acknowledge) {
        await repository.ack(notice.id, generation: notice.groupGeneration);
        if (!mounted ||
            owner != widget.userId ||
            repository != widget.repository) {
          return;
        }
        await _load();
      } else {
        final target = await repository.resolve(
          notice.id,
          generation: notice.groupGeneration,
        );
        if (!mounted ||
            owner != widget.userId ||
            repository != widget.repository) {
          return;
        }
        final route = target == null ? null : studentNoticeTargetRoute(target);
        if (route == null) {
          setState(
            () => _error = 'Este contenido ya no está disponible. El aviso se conserva sin marcar como leído.',
          );
          return;
        }
        await _openRoute(route);
      }
    } catch (_) {
      if (mounted &&
          owner == widget.userId &&
          repository == widget.repository) {
        setState(
          () => _error = acknowledge
              ? 'No se pudo marcar el aviso como leído. Reintenta cuando tengas conexión.'
              : 'No se pudo abrir el contenido. El aviso sigue sin marcar como leído.',
        );
      }
    } finally {
      if (mounted &&
          owner == widget.userId &&
          repository == widget.repository) {
        setState(() => _action = null);
      }
    }
  }

  @override
  void dispose() {
    _request++;
    unawaited(_push?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _viewSelector() {
    final unreadCount = _data?.unreadCount ?? 0;
    return SegmentedButton<bool>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: [
        const ButtonSegment(value: false, label: Text('Resumen')),
        ButtonSegment(
          value: true,
          label: Text(
            unreadCount > 0 ? 'Avisos · $unreadCount' : 'Avisos',
            textAlign: TextAlign.center,
          ),
        ),
      ],
      selected: {_showNotices},
      onSelectionChanged: (views) => _selectView(views.single),
    );
  }

  @override
  Widget build(BuildContext context) => SectionRefreshBoundary(
    location: '/my-trainer',
    onVisible: _load,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Preparador'),
        actions: [_noticeButton(context)],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                32 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                _viewSelector(),
                SizedBox(
                  height: 16,
                  child: _busy
                      ? const Align(
                          alignment: Alignment.bottomCenter,
                          child: LinearProgressIndicator(minHeight: 2),
                        )
                      : null,
                ),
                if (_error != null) ...[
                  Text(_error!),
                  TextButton(
                    onPressed: _busy ? null : _load,
                    child: const Text('Reintentar seguimiento'),
                  ),
                ],
                if (!_showNotices) ...[
                  if (_showDiscovery) _discoveryCard(context),
                  if (_data case final data?)
                    ProfessionalResources(
                      resources: data.resources,
                      onOpen: _openRoute,
                      unreadByKind: data.unreadByKind,
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (!_showDiscovery) _findTrainer(),
                      OutlinedButton.icon(
                        onPressed: () => _openRoute('/contacts'),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text('Mis contactos e invitaciones'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _openRoute('/profile/trainer'),
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Vínculo e historial'),
                      ),
                    ],
                  ),
                ],
                if (_showNotices)
                  if (_data case final data?) ...[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${data.unreadCount} sin leer',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: _busy || _action != null
                              ? null
                              : _toggleHistory,
                          child: Text(
                            _unreadOnly ? 'Ver historial' : 'Ver solo sin leer',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final kind in [null, ...StudentNoticeKind.values])
                          ChoiceChip(
                            label: _categoryLabel(kind, data),
                            labelStyle: Theme.of(context).chipTheme.labelStyle,
                            showCheckmark: false,
                            selected: _kind == kind,
                            onSelected: _busy ? null : (_) => _selectKind(kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!_busy && _visibleItems.isEmpty)
                      Text(
                        _unreadOnly && _kind == null && data.unreadCount == 0
                            ? 'Estás al día.'
                            : _unreadOnly
                            ? 'No hay avisos sin leer en esta categoría.'
                            : 'No hay avisos en esta categoría.',
                      ),
                    for (final item in _visibleItems)
                      Card(
                        key: ValueKey(item.id),
                        shape: item.readAt == null
                            ? RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              )
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  if (item.readAt == null)
                                    const Badge(label: Text('Nuevo')),
                                ],
                              ),
                              if (item.trainerName case final name?) Text(name),
                              if (item.eventCount > 1)
                                Text(
                                  item.newCount > 0
                                      ? '${item.newCount} novedades pendientes · ${item.eventCount} en el historial'
                                      : '${item.eventCount} novedades en el historial',
                                ),
                              const SizedBox(height: 4),
                              Text(
                                '${_kindLabel(item.kind)} · ${formatAppDate(item.createdAt.toLocal())} · ${item.readAt == null ? 'Sin leer' : 'Leído'}',
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton.tonal(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                      foregroundColor: Theme.of(context)
                                          .colorScheme
                                          .onSecondaryContainer,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(fontSize: 15),
                                    ),
                                    onPressed: _action != null
                                        ? null
                                        : () => _noticeAction(
                                            item,
                                            acknowledge: false,
                                          ),
                                    child: const Text('Abrir contenido'),
                                  ),
                                  if (item.readAt == null)
                                    OutlinedButton(
                                      onPressed: _action != null
                                          ? null
                                          : () => _noticeAction(
                                              item,
                                              acknowledge: true,
                                            ),
                                      child: const Text('Marcar como leído'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (data.hasMore && _items.isNotEmpty)
                      TextButton(
                        onPressed: _busy ? null : () => _load(more: true),
                        child: const Text('Cargar avisos anteriores'),
                      ),
                  ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Iterable<StudentNotice> get _visibleItems =>
      _unreadOnly ? _items.where((item) => item.readAt == null) : _items;

  Widget _categoryLabel(StudentNoticeKind? kind, StudentNoticeSnapshot data) {
    final count = kind == null
        ? data.unreadCount
        : data.unreadByKind[kind] ?? 0;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        Text(_kindLabel(kind)),
        if (count > 0)
          Semantics(
            label: '$count sin leer',
            excludeSemantics: true,
            child: Badge.count(count: count),
          ),
      ],
    );
  }

  Widget _noticeButton(BuildContext context) {
    final push = PushNotificationsScope.maybeOf(context);
    final enabled =
        push != null &&
        push.available &&
        push.serverAvailable &&
        push.enabled &&
        push.personalEnabled;
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: 'Ajustes de avisos del preparador',
      onPressed: () => _openRoute('/my-trainer/notice-settings'),
      icon: Icon(
        enabled
            ? Icons.notifications_active_outlined
            : Icons.notifications_off_outlined,
        color: enabled ? colors.primary : colors.onSurfaceVariant,
      ),
    );
  }
}

String _kindLabel(StudentNoticeKind? kind) => switch (kind) {
  null => 'Todos',
  StudentNoticeKind.message => 'Mensajes',
  StudentNoticeKind.form => 'Formularios',
  StudentNoticeKind.assessment => 'Pruebas',
  StudentNoticeKind.techniqueFeedback => 'Técnica',
  StudentNoticeKind.assignment => 'Pautas',
  StudentNoticeKind.appointment => 'Citas',
};
