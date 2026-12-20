import 'trainer_message_inbox_scope.dart';
import 'trainer_guide_steps.dart';
import 'trainer_follow_up_repository.dart';
import 'trainer_follow_up_scope.dart';
import 'application/trainer_operations_repository.dart' show TrainerReviewItem;

import 'dart:async';

import 'package:trainer_access/application/trainer_messages.dart';
import 'package:trainer_access/trainer_technique_inbox.dart';
import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_editor_ui/professional_tools_workspace.dart';

/// Los formularios mantienen toda la pantalla y su guard de salida propio.
class TrainerShell extends StatefulWidget {
  const TrainerShell({
    super.key,
    required this.location,
    required this.child,
    this.loadInbox,
    this.loadFollowUp,
    this.readResult,
    this.readVideo,
    this.messageChanges,
    this.guide,
  });
  final ProfessionalGuideController? guide;
  final Future<TrainerMessageInbox> Function()? loadInbox;
  final Future<TrainerFollowUpAlerts> Function()? loadFollowUp;
  final Future<void> Function(String, int)? readResult;
  final Future<void> Function(String)? readVideo;
  final Listenable? messageChanges;
  final String location;
  final Widget child;
  static const destinations = [
    ('/home', 'Inicio', Icons.home_outlined),
    ('/clients', 'Alumnos', Icons.people_outline),
    ('/self', 'Para mí', Icons.person_outline),
    ('/agenda', 'Agenda', Icons.calendar_month_outlined),
    ('/exercises', 'Ejercicios', Icons.sports_gymnastics),
    ('/warmups', 'Calentamientos', Icons.wb_sunny_outlined),
    ('/workouts', 'Sesiones', Icons.fitness_center),
    ('/programs', 'Programas', Icons.view_week_outlined),
    ('/reviews', 'Revisiones', Icons.fact_check_outlined),
    ('/forms', 'Formularios', Icons.assignment_outlined),
    ('/assessments', 'Pruebas y simulacros', Icons.timer_outlined),
    ('/groups', 'Grupos', Icons.groups_outlined),
    ('/media', 'Vídeos', Icons.video_library_outlined),
    ('/recurrence', 'Programar semanas', Icons.event_repeat_outlined),
    ('/messages', 'Conversaciones', Icons.chat_bubble_outline),
    ('/reports', 'Informes', Icons.insights),
    ('/settings', 'Mi cuenta', Icons.settings_outlined),
    ('/directory-profile', 'Mi ficha pública', Icons.badge_outlined),
    ('/subscription', 'Plan y facturación', Icons.credit_card_outlined),
  ];
  @override
  State<TrainerShell> createState() => _TrainerShellState();
}

class _TrainerShellState extends State<TrainerShell>
    with WidgetsBindingObserver {
  TrainerMessageInbox? _inbox;
  bool _checking = false, _checkFailed = false;
  bool _checkingFollowUp = false, _followUpFailed = false;
  TrainerFollowUpAlerts? _alerts;
  int _followUpVersion = 0;
  TrainerFollowUpAlerts get _current =>
      _alerts ?? const TrainerFollowUpAlerts();
  List<TrainerReviewItem> get _reviews => _current.reviews;
  List<TrainerTechniquePending> get _technique => _current.videos;
  Timer? _timer;
  int get _unread => (_inbox?.totalUnread ?? 0) + (_inbox?.contactUnread ?? 0);
  int get _pending => _current.count;
  int get _noticeCount => _unread + _pending;
  bool get _hasContactRequests => (_inbox?.contactPending ?? 0) > 0;
  bool get _hasNotice =>
      _noticeCount > 0 ||
      _hasContactRequests ||
      _checkFailed ||
      _followUpFailed;
  bool get _foreground =>
      WidgetsBinding.instance.lifecycleState == null ||
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.messageChanges?.addListener(_refreshInbox);
    if (widget.loadInbox != null || widget.loadFollowUp != null) {
      _refreshNotices();
      _timer = Timer.periodic(const Duration(seconds: 30), (_) {
        _refreshNotices();
      });
    }
  }

  @override
  void didUpdateWidget(TrainerShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messageChanges != widget.messageChanges) {
      oldWidget.messageChanges?.removeListener(_refreshInbox);
      widget.messageChanges?.addListener(_refreshInbox);
    }
    if (oldWidget.location != widget.location) _refreshNotices();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshNotices();
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.messageChanges?.removeListener(_refreshInbox);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _refreshInbox() async {
    if (_checking || widget.loadInbox == null || !_foreground) return;
    _checking = true;
    try {
      final inbox = await widget.loadInbox!();
      if (mounted) {
        setState(() {
          _inbox = inbox;
          _checkFailed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _checkFailed = true);
    } finally {
      _checking = false;
    }
  }

  void _refreshNotices() {
    if (!_foreground) return;
    unawaited(_refreshInbox());
    unawaited(_refreshFollowUp());
  }

  Future<void> _refreshFollowUp() async {
    final load = widget.loadFollowUp;
    if (_checkingFollowUp || load == null || !_foreground) return;
    _checkingFollowUp = true;
    final version = _followUpVersion;
    try {
      final alerts = await load();
      if (mounted && version == _followUpVersion) {
        setState(() {
          _alerts = alerts;
          _followUpFailed = false;
        });
      }
    } catch (_) {
      if (mounted && version == _followUpVersion) {
        setState(() => _followUpFailed = true);
      }
    } finally {
      _checkingFollowUp = false;
      // Una respuesta iniciada antes de leer el aviso no debe resucitarlo.
      if (mounted && version != _followUpVersion) unawaited(_refreshFollowUp());
    }
  }

  Future<void> _readResult(String assignmentId, int revision) async {
    await widget.readResult!(assignmentId, revision);
    if (!mounted) return;
    _updateAfterRead(
      TrainerFollowUpAlerts(
        reviews: _reviews
            .where(
              (item) =>
                  item.assignment.id != assignmentId ||
                  item.assignment.resultRevision > revision,
            )
            .toList(),
        videos: _technique,
      ),
    );
  }

  Future<void> _readVideo(String videoId) async {
    await widget.readVideo!(videoId);
    if (!mounted) return;
    _updateAfterRead(
      TrainerFollowUpAlerts(
        reviews: _reviews,
        videos: _technique.where((item) => item.id != videoId).toList(),
      ),
    );
  }

  void _updateAfterRead(TrainerFollowUpAlerts alerts) {
    _followUpVersion++;
    setState(() => _alerts = alerts);
    unawaited(_refreshFollowUp());
  }

  Widget _messageIcon(IconData icon) => Badge.count(
    count: _unread,
    isLabelVisible: _unread > 0,
    child: Icon(icon),
  );
  Future<void> _openInbox() async {
    final relationId = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .75,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(
                  widget.loadFollowUp == null
                      ? 'Mensajes sin leer'
                      : 'Avisos de alumnos',
                ),
              ),
              if (_reviews.isNotEmpty) ...[
                ListTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: Text(
                    'Resultados nuevos · ${_reviews.length}${_reviews.length == TrainerFollowUpAlerts.reviewLimit ? '+' : ''}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pop(sheetContext, '/alerts?kind=result'),
                ),
                for (final item in _reviews.take(5))
                  ListTile(
                    title: Text(item.clientName),
                    subtitle: Text(item.assignment.name),
                    onTap: () => Navigator.pop(
                      sheetContext,
                      trainerPendingResultPath(item),
                    ),
                  ),
              ],
              if (_technique.isNotEmpty)
                ExpansionTile(
                  leading: const Icon(Icons.video_library_outlined),
                  initiallyExpanded: _technique.length <= 3,
                  title: Text(
                    'Vídeos de técnica nuevos · ${_technique.length}${_technique.length == TrainerTechniquePending.pageSize ? '+' : ''}',
                  ),
                  children: [
                    for (final item in _technique)
                      ListTile(
                        title: Text(item.clientName),
                        subtitle: Text(item.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(
                          sheetContext,
                          trainerPendingVideoPath(item),
                        ),
                      ),
                    if (_technique.length == TrainerTechniquePending.pageSize)
                      TextButton(
                        onPressed: () => Navigator.pop(
                          sheetContext,
                          '/clients?view=technique',
                        ),
                        child: const Text('Consultar técnica por alumno'),
                      ),
                  ],
                ),
              if ((_inbox?.contactPending ?? 0) > 0 ||
                  (_inbox?.contactUnread ?? 0) > 0)
                ListTile(
                  leading: const Icon(Icons.forum_outlined),
                  title: const Text('Contactos del directorio'),
                  subtitle: Text(
                    '${_inbox?.contactPending ?? 0} solicitudes pendientes · ${_inbox?.contactUnread ?? 0} mensajes sin leer',
                  ),
                  onTap: () => Navigator.pop(sheetContext, '@contacts'),
                ),
              if (_checkFailed)
                const ListTile(
                  title: Text(
                    'No se pudo actualizar el contador. Vuelve a comprobarlo.',
                  ),
                ),
              if (_followUpFailed)
                ListTile(
                  title: const Text(
                    'No se pudo actualizar todo el seguimiento.',
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _refreshNotices();
                    },
                    child: const Text('Reintentar'),
                  ),
                ),
              for (final item
                  in _inbox?.conversations ?? <TrainerUnreadConversation>[])
                ListTile(
                  leading: Badge.count(
                    count: item.unreadCount,
                    child: const Icon(Icons.chat_bubble_outline),
                  ),
                  title: Text(item.clientName),
                  subtitle: Text('${item.unreadCount} mensajes sin leer'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(sheetContext, item.relationId),
                ),
              if ((_inbox?.conversations.length ?? 0) == 50)
                const ListTile(
                  title: Text(
                    'Se muestran las 50 conversaciones más recientes. El contador incluye todas.',
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext, ''),
                child: const Text('Ver todas las conversaciones'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || relationId == null) return;
    if (relationId.startsWith('/')) {
      if (relationId != location) context.push(relationId);
      return;
    }
    context.go(
      relationId == '@contacts'
          ? '/messages?tab=contacts'
          : relationId.isEmpty
          ? '/messages'
          : '/conversations/$relationId',
    );
  }

  Widget _noticeButton() => IconButton(
    key: const ValueKey('trainer-message-notices'),
    tooltip: _pending > 0
        ? 'Avisos de alumnos · $_noticeCount pendientes'
        : _unread == 0 && _hasContactRequests
        ? 'Contactos del directorio pendientes'
        : _checkFailed
        ? 'No se pudieron comprobar los mensajes. Reintentar'
        : _followUpFailed
        ? 'Avisos de alumnos · actualización incompleta'
        : '$_unread mensajes sin leer',
    onPressed:
        _checkFailed &&
            _noticeCount == 0 &&
            !_hasContactRequests &&
            !_followUpFailed
        ? _refreshNotices
        : _openInbox,
    icon: Badge.count(
      count: _noticeCount,
      isLabelVisible: _noticeCount > 0,
      child: const Icon(Icons.notifications_outlined),
    ),
  );

  final _scaffold = GlobalKey<ScaffoldState>();
  String get location => widget.location;
  Widget get child => widget.child;
  static const destinations = TrainerShell.destinations;
  static final compactDestinations = [
    for (final path in const ['/home', '/clients', '/agenda', '/workouts'])
      destinations.indexWhere((destination) => destination.$1 == path),
  ];
  static const navigationSections = {
    '/home': 'TU ESPACIO',
    '/exercises': 'BIBLIOTECA',
    '/reviews': 'SEGUIMIENTO',
    '/groups': 'ORGANIZACIÓN',
    '/messages': 'SERVICIO',
  };

  @override
  Widget build(BuildContext context) => TrainerFollowUpScope(
    alerts: _alerts,
    failed: _followUpFailed,
    refresh: _refreshFollowUp,
    readResult: widget.readResult == null ? null : _readResult,
    readVideo: widget.readVideo == null ? null : _readVideo,
    child: TrainerMessageInboxScope(
      inbox: _inbox,
      child: ProfessionalToolsWorkspace(
        child: widget.guide == null
            ? Builder(builder: _buildShell)
            : ProfessionalGuideHost(
                controller: widget.guide!,
                offerOnEntry: location == '/home',
                currentPath: location,
                steps: trainerGuideSteps,
                onNavigate: (path) => context.go(path),
                child: Builder(builder: _buildShell),
              ),
      ),
    ),
  );

  Widget _buildShell(BuildContext context) {
    final section = location == '/alerts' ? '/clients' : location;
    final index = destinations.indexWhere((d) => section.startsWith(d.$1));
    final selected = index >= 0
        ? index
        : destinations.indexWhere(
            (d) =>
                d.$1 ==
                (location.startsWith('/conversations/') ||
                        location.startsWith('/contacts')
                    ? '/messages'
                    : '/agenda'),
          );
    void go(int value) {
      if (location != destinations[value].$1) {
        context.go(
          destinations[value].$1 == '/messages' &&
                  (_inbox?.totalUnread ?? 0) == 0 &&
                  (_inbox?.contactUnread ?? 0) > 0
              ? '/messages?tab=contacts'
              : destinations[value].$1,
        );
      }
    }

    Future<void> more() async {
      final openGuide = ProfessionalGuideHost.openerOf(context);
      final destination = await showModalBottomSheet<int>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .85,
        ),
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              if (openGuide != null)
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Guía de uso'),
                  onTap: () => Navigator.pop(sheetContext, -2),
                ),
              ListTile(
                leading: const Icon(Icons.speed),
                title: const Text('Calculadora de ritmos'),
                subtitle: const Text('Herramientas'),
                trailing: const ProfessionalThemeButton(),
                onTap: () => Navigator.pop(sheetContext, -1),
              ),
              for (final (i, destination) in destinations.indexed)
                if (!compactDestinations.contains(i))
                  ListTile(
                    leading: destination.$1 == '/messages'
                        ? _messageIcon(destination.$3)
                        : Icon(destination.$3),
                    title: Text(destination.$2),
                    trailing: _followUpBadge(destination.$1),
                    selected: selected == i,
                    onTap: () => Navigator.pop(sheetContext, i),
                  ),
            ],
          ),
        ),
      );
      if (destination != null && context.mounted) {
        if (destination == -1) {
          ProfessionalToolsWorkspace.openCalculator(context);
        } else if (destination == -2) {
          openGuide?.call();
        } else {
          go(destination);
        }
      }
    }

    return ProfessionalWorkspaceShell(
      scaffoldKey: _scaffold,
      navigation: ProfessionalNavigationSurface(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EntrenaWordmark.adaptive(width: 132),
                    SizedBox(height: 8),
                    Text(
                      'PREPARADORES',
                      style: TextStyle(fontSize: 10, letterSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    for (var i = 0; i < destinations.length; i++) ...[
                      if (navigationSections[destinations[i].$1]
                          case final heading?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 14, 10, 7),
                          child: Text(
                            heading,
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: .9,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ),
                      ListTile(
                        dense: true,
                        minTileHeight: 36,
                        minVerticalPadding: 4,
                        key: ValueKey('trainer-nav-${destinations[i].$1}'),
                        selected: selected == i,
                        selectedTileColor: context.visuals.accentSoft,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                        ),
                        minLeadingWidth: 22,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        leading: destinations[i].$1 == '/messages'
                            ? _messageIcon(destinations[i].$3)
                            : Icon(destinations[i].$3, size: 18),
                        title: Text(destinations[i].$2),
                        trailing: _followUpBadge(destinations[i].$1),
                        onTap: () => go(i),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(),
              const ProfessionalGuideButton(navigation: true),
              const Align(
                alignment: Alignment.centerLeft,
                child: ProfessionalToolsButton(),
              ),
            ],
          ),
        ),
      ),
      headerBuilder: (context, desktop) => desktop
          ? AppBar(
              automaticallyImplyLeading: false,
              title: Text(
                'Preparadores / ${destinations[selected].$2}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              actions: [
                if (_hasNotice) _noticeButton(),
                const ProfessionalThemeButton(),
                const ProfessionalToolsButton(iconOnly: true),
                const SizedBox(width: 12),
              ],
            )
          : const SizedBox.shrink(),
      compactNavigation: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (_hasNotice) _noticeButton(),
              for (var i = 0; i < 5; i++)
                Expanded(
                  child: TextButton(
                    onPressed: i == 4 ? more : () => go(compactDestinations[i]),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 8,
                      ),
                      backgroundColor:
                          (i == 4
                              ? !compactDestinations.contains(selected)
                              : compactDestinations[i] == selected)
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _compactIcon(i),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            i == 4
                                ? 'Más'
                                : destinations[compactDestinations[i]].$2,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      child: child,
    );
  }

  Widget _compactIcon(int index) {
    if (index == compactDestinations.length) {
      return const Icon(Icons.more_horiz);
    }
    final destination = destinations[compactDestinations[index]];
    final icon = Icon(destination.$3);
    return _followUpBadge(destination.$1, icon) ?? icon;
  }

  Widget? _followUpBadge(String destination, [Widget? child]) {
    final (total, partial, title) = switch (destination) {
      '/clients' => (_pending, _current.partial, 'avisos nuevos'),
      '/media' => (
        _technique.length,
        _technique.length == TrainerTechniquePending.pageSize,
        'vídeos nuevos',
      ),
      '/reviews' => (
        _reviews.length,
        _reviews.length == TrainerFollowUpAlerts.reviewLimit,
        'resultados nuevos',
      ),
      _ => (0, false, ''),
    };
    if (total == 0) return null;
    final count = '$total${partial ? '+' : ''}';
    return Tooltip(
      message: '$title: $count',
      child: Badge(
        key: ValueKey(
          destination == '/clients'
              ? 'trainer-nav-alert-count'
              : 'trainer-nav-alert-count-$destination',
        ),
        label: Text(count),
        child: child,
      ),
    );
  }
}
