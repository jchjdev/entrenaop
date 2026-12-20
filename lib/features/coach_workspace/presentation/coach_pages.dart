import '../../../core/navigation/workspace_navigation_scope.dart';
import '../../../core/presentation/app_dates.dart';
import 'coach_planning_agenda.dart';
import 'coach_planning_pages.dart';
import 'coach_notification_settings.dart';
import 'coach_mobile_style.dart';

import 'package:trainer_access/application/trainer_calendar.dart';
import 'package:workout_core/performance_time.dart';
import 'package:workout_core/professional_assessment.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/application/trainer_access.dart';
import 'package:trainer_access/trainer_access.dart' show trainerError;

import '../domain/coach_workspace_repository.dart';
import 'coach_workspace_scope.dart';

String coachDate(DateTime d) => formatAppDate(d);
String coachClientRoute(String id) =>
    '/coach/clients/${Uri.encodeComponent(id)}';
String coachAssignmentRoute(String id) =>
    '/coach/assignment/${Uri.encodeComponent(id)}';

String coachReceivedWorkoutRoute(String id) =>
    '/coach/agenda/received/${Uri.encodeComponent(id)}';

class CoachLoad<T> extends StatefulWidget {
  const CoachLoad({super.key, required this.load, required this.builder});
  final Future<T> Function() load;
  final Widget Function(BuildContext, T, VoidCallback) builder;
  @override
  State<CoachLoad<T>> createState() => _CoachLoadState<T>();
}

class _CoachLoadState<T> extends State<CoachLoad<T>> {
  late Future<T> _future = widget.load();
  void _refresh() {
    if (!mounted) return;
    final future = widget.load();
    setState(() {
      _future = future;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(trainerError(snapshot.error!)),
                TextButton(
                  onPressed: _refresh,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      }
      return widget.builder(context, snapshot.data as T, _refresh);
    },
  );
}

class CoachPagedList<T> extends StatefulWidget {
  const CoachPagedList({
    super.key,
    required this.title,
    required this.load,
    required this.row,
    required this.pageSize,
    this.header,
    this.filter,
    this.empty = 'No hay elementos.',
    this.embedded = false,
    this.searchLabel = 'Buscar entre los alumnos cargados',
    this.refreshParent,
  });
  final String title, empty, searchLabel;
  final Future<List<T>> Function(T? before) load;
  final Widget Function(BuildContext, T) row;
  final bool Function(T, String)? filter;
  final int pageSize;
  final Widget? header;
  final bool embedded;
  final VoidCallback? refreshParent;
  @override
  State<CoachPagedList<T>> createState() => _CoachPagedListState<T>();
}

class _CoachPagedListState<T> extends State<CoachPagedList<T>> {
  final List<T> _items = [];
  bool _loading = false, _more = true, _retryRefresh = false;
  String? _error;
  String _query = '';
  int _generation = 0;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    final generation = ++_generation;
    _retryRefresh = refresh;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await widget.load(
        refresh || _items.isEmpty ? null : _items.last,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        if (refresh) _items.clear();
        _items.addAll(rows);
        _more = rows.length == widget.pageSize;
      });
    } catch (e) {
      if (mounted && generation == _generation) {
        setState(() => _error = trainerError(e));
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Future<void> refresh() async {
      if (widget.refreshParent case final refreshParent?) {
        refreshParent();
      } else {
        await _load(refresh: true);
      }
    }

    final content = RefreshIndicator(onRefresh: refresh, child: _list(context));
    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        actions: [
          const WorkspaceReturnAction(),
          IconButton(
            onPressed: _loading ? null : refresh,
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: content,
    );
  }

  Widget _list(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      if (widget.header != null) widget.header!,
      if (widget.filter != null) ...[
        TextField(
          decoration: InputDecoration(
            labelText: widget.searchLabel,
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
        ),
        const SizedBox(height: 12),
      ],
      if (_error != null) ...[
        Text(_error!),
        TextButton(
          onPressed: () => _load(refresh: _retryRefresh),
          child: const Text('Reintentar'),
        ),
      ],
      if (_loading) const LinearProgressIndicator(),
      for (final item in _items)
        if (widget.filter == null || widget.filter!(item, _query))
          widget.row(context, item),
      if (_items.isEmpty && !_loading && _error == null)
        Padding(padding: const EdgeInsets.all(24), child: Text(widget.empty)),
      if (_more && !_loading && _error == null)
        TextButton(onPressed: _load, child: const Text('Cargar más')),
    ],
  );
}

class CoachSummaryPage extends StatefulWidget {
  const CoachSummaryPage({super.key});
  @override
  State<CoachSummaryPage> createState() => _CoachSummaryPageState();
}

class _CoachSummaryPageState extends State<CoachSummaryPage> {
  late Future<List<CoachAssignment>> _agenda;
  late DateTime _today;
  CoachWorkspaceRepository? _repository;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = CoachWorkspaceScope.of(context).controller;
    final day = DateUtils.dateOnly(DateTime.now());
    if (_repository != controller.repository || _today != day) {
      _repository = controller.repository;
      _today = day;
      _agenda = controller.repository.agenda(day, day);
    }
  }

  Future<void> _refresh() async {
    final scope = CoachWorkspaceScope.of(context);
    final day = DateUtils.dateOnly(DateTime.now());
    final agenda = scope.controller.repository.agenda(day, day);
    setState(() {
      _today = day;
      _agenda = agenda;
    });
    await scope.controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final scope = CoachWorkspaceScope.of(context);
    final reviews = scope.controller.reviews;
    final technique = scope.controller.technique;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparador'),
        actions: [
          const WorkspaceReturnAction(),
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar resumen',
          ),
        ],
      ),
      body: FutureBuilder(
        future: _agenda,
        builder: (context, snapshot) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Text(
                'Hoy · ${coachDate(_today)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (scope.controller.followUpFailed)
                TextButton(
                  onPressed: scope.controller.refresh,
                  child: const Text('Reintentar avisos de alumnos'),
                ),
              const SizedBox(height: 16),
              if (scope.contacts != null &&
                  scope.controller.pendingContacts > 0)
                CoachNavigationCard(
                  title: 'Solicitudes de contacto',
                  subtitle:
                      '${scope.controller.pendingContacts} pendientes de revisar',
                  icon: Icons.person_add_alt_1_outlined,
                  onTap: () => context.go('/coach/messages/contacts'),
                ),
              LayoutBuilder(
                builder: (context, size) {
                  final stacked =
                      size.maxWidth < 340 ||
                      MediaQuery.textScalerOf(context).scale(1) > 1.3;
                  final cards = [
                    _CoachMetric(
                      label: 'Sin leer',
                      count: scope.controller.unread,
                      icon: Icons.chat_bubble_outline,
                      stacked: stacked,
                      onTap: () => context.go('/coach/messages'),
                    ),
                    _CoachMetric(
                      label: 'Resultados',
                      count: reviews.length,
                      icon: Icons.fact_check_outlined,
                      stacked: stacked,
                      onTap: () => context.push('/coach/reviews'),
                    ),
                    _CoachMetric(
                      label: 'Vídeos',
                      count: technique.length,
                      icon: Icons.video_library_outlined,
                      stacked: stacked,
                      onTap: () => context.push('/coach/videos'),
                    ),
                  ];
                  return stacked
                      ? Column(
                          children: [
                            for (final card in cards)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: card,
                              ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(child: cards[i]),
                            ],
                          ],
                        );
                },
              ),
              CoachSectionHeading(
                title: 'Entrenamientos de hoy',
                action: 'Ver agenda',
                onAction: () => context.go('/coach/agenda'),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator(),
              if (snapshot.hasError)
                Text(trainerError(snapshot.error!))
              else if (snapshot.data?.isEmpty == true)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No tienes entrenamientos pautados para hoy.'),
                ),
              for (final item in snapshot.data?.take(3) ?? <CoachAssignment>[])
                CoachAssignmentTile(item: item),
              if (reviews.isNotEmpty) ...[
                CoachSectionHeading(
                  title: 'Resultados nuevos',
                  action: 'Ver todos',
                  onAction: () => context.push('/coach/reviews'),
                ),
                for (final item in reviews.take(2))
                  CoachAssignmentTile(item: item),
              ],
              if (technique.isNotEmpty) ...[
                CoachSectionHeading(
                  title: 'Vídeos nuevos de técnica',
                  action: 'Ver vídeos',
                  onAction: () => context.push('/coach/videos'),
                ),
                for (final clip in technique.take(2))
                  CoachTechniqueTile(item: clip),
              ],
              if (scope.notifications case final notifications?) ...[
                const SizedBox(height: 12),
                ExpansionTile(
                  key: const PageStorageKey('coach-client-notices'),
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Avisos de mis alumnos'),
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    CoachNotificationSettings(repository: notifications),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CoachMetric extends StatelessWidget {
  const _CoachMetric({
    required this.label,
    required this.count,
    required this.icon,
    required this.onTap,
    required this.stacked,
  });
  final String label;
  final int count;
  final IconData icon;
  final VoidCallback onTap;
  final bool stacked;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final caption = Text(label, style: theme.textTheme.labelMedium);
    final number = Text('$count', style: theme.textTheme.titleLarge);
    return Semantics(
      label: '$label: $count pendientes',
      button: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: stacked
                ? Row(
                    children: [
                      Icon(icon, size: 20, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: caption),
                      number,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 20, color: theme.colorScheme.primary),
                      const SizedBox(height: 8),
                      number,
                      const SizedBox(height: 4),
                      caption,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class CoachAssignmentTile extends StatelessWidget {
  const CoachAssignmentTile({super.key, required this.item});
  final CoachAssignment item;
  @override
  Widget build(BuildContext context) => CoachNavigationCard(
    title: item.name,
    subtitle:
        '${item.clientName.isEmpty ? '' : '${item.clientName} · '}${coachDate(item.date)} · ${item.statusLabel}',
    icon: item.status == 'completed'
        ? Icons.task_alt
        : Icons.event_note_outlined,
    onTap: () => context.push(coachAssignmentRoute(item.id)),
  );
}

class CoachAgendaPage extends StatelessWidget {
  const CoachAgendaPage({super.key});
  @override
  Widget build(BuildContext context) => const CoachPlanningAgendaPage();
}

class CoachClientsPage extends StatefulWidget {
  const CoachClientsPage({super.key, this.messages = false});
  final bool messages;
  @override
  State<CoachClientsPage> createState() => _CoachClientsPageState();
}

class _CoachClientsPageState extends State<CoachClientsPage> {
  TrainerClientState _state = TrainerClientState.active;
  @override
  Widget build(BuildContext context) {
    final scope = CoachWorkspaceScope.of(context);
    return CoachPagedList<TrainerClient>(
      key: ValueKey((widget.messages, _state)),
      title: widget.messages ? 'Mensajes' : 'Tus alumnos',
      pageSize: 50,
      load: (before) =>
          scope.controller.repository.clients(state: _state, before: before),
      filter: (item, query) => item.name.toLowerCase().contains(query),
      empty: 'No hay alumnos en este estado.',
      header: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.messages && scope.contacts != null)
              CoachNavigationCard(
                title: 'Contactos y solicitudes',
                subtitle:
                    '${scope.controller.pendingContacts} pendientes · ${scope.controller.inbox?.contactUnread ?? 0} sin leer',
                icon: Icons.person_add_alt_1_outlined,
                onTap: () => context.push('/coach/messages/contacts'),
              ),
            Wrap(
              spacing: 8,
              children: [
                for (final state in TrainerClientState.values)
                  ChoiceChip(
                    label: Text(switch (state) {
                      TrainerClientState.active => 'Activos',
                      TrainerClientState.inactive => 'Inactivos',
                      TrainerClientState.archived => 'Archivados',
                    }),
                    selected: _state == state,
                    onSelected: (_) => setState(() => _state = state),
                  ),
              ],
            ),
          ],
        ),
      ),
      row: (context, item) {
        final unread = scope.controller.inbox?.clients[item.personId];
        return CoachNavigationCard(
          title: item.name,
          subtitle: (unread?.unreadCount ?? 0) > 0
              ? '${unread!.unreadCount} mensajes sin leer'
              : item.active
              ? 'Servicio activo'
              : 'Servicio inactivo',
          icon: widget.messages
              ? Icons.chat_bubble_outline
              : Icons.person_outline,
          initials: widget.messages
              ? null
              : item.name
                    .trim()
                    .split(RegExp(r'\s+'))
                    .where((part) => part.isNotEmpty)
                    .take(2)
                    .map((part) => part.characters.first)
                    .join()
                    .toUpperCase(),
          unread: unread?.unreadCount ?? 0,
          onTap: () {
            final relation = unread?.relationId ?? item.activeRelationId;
            if (widget.messages && relation != null) {
              context.push('/coach/messages/${Uri.encodeComponent(relation)}');
            } else {
              context.push(coachClientRoute(item.personId));
            }
          },
        );
      },
    );
  }
}

class CoachClientPage extends StatelessWidget {
  const CoachClientPage({super.key, required this.clientId});
  final String clientId;
  @override
  Widget build(BuildContext context) {
    final repo = CoachWorkspaceScope.of(context).controller.repository;
    return CoachLoad(
      load: () => repo.client(clientId),
      builder: (context, data, refresh) => CoachPagedList<CoachAssignment>(
        key: ObjectKey(data),
        title: data.client.name,
        pageSize: 50,
        load: (before) => repo.assignments(clientId, before: before),
        row: (_, item) => CoachAssignmentTile(item: item),
        empty: 'Todavía no hay sesiones de tu servicio.',
        refreshParent: refresh,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CoachActionGrid(
              actions: [
                if (CoachWorkspaceScope.of(context).planning != null &&
                    data.client.active)
                  FilledButton.icon(
                    icon: const Icon(Icons.add_task),
                    label: const Text('Asignar sesión'),
                    onPressed: () async {
                      final changed = await context.push<bool>(
                        coachPlanningRoute('assign', client: clientId),
                      );
                      if (changed == true && context.mounted) refresh();
                    },
                  ),
                if (data.client.activeRelationId case final relation?)
                  OutlinedButton.icon(
                    onPressed: () => context.push(
                      '/coach/messages/${Uri.encodeComponent(relation)}',
                    ),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Mensaje'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => context.push(
                    '/coach/calendar/${Uri.encodeComponent(clientId)}',
                  ),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Calendario'),
                ),
                if (CoachWorkspaceScope.of(context).planning != null)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.more_horiz),
                    label: const Text('Más'),
                    onPressed: () async {
                      final action = await showModalBottomSheet<String>(
                        context: context,
                        useSafeArea: true,
                        builder: (sheet) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (data.client.active)
                              ListTile(
                                leading: const Icon(Icons.event_available),
                                title: const Text('Crear cita'),
                                onTap: () =>
                                    Navigator.pop(sheet, 'new-appointment'),
                              ),
                            ListTile(
                              leading: const Icon(Icons.edit_note),
                              title: const Text('Notas privadas'),
                              onTap: () => Navigator.pop(sheet, 'notes'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.assignment_outlined),
                              title: const Text('Formularios'),
                              onTap: () => Navigator.pop(sheet, 'forms'),
                            ),
                          ],
                        ),
                      );
                      if (action == null || !context.mounted) return;
                      final path = action == 'new-appointment'
                          ? coachPlanningRoute(action, client: clientId)
                          : '/coach/$action/${Uri.encodeComponent(clientId)}';
                      final changed = await context.push<bool>(path);
                      if (changed == true && context.mounted) refresh();
                    },
                  ),
              ],
            ),
            const CoachSectionHeading(title: 'Objetivo de oposición'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.goal.title.isEmpty
                          ? 'Objetivo pendiente'
                          : data.goal.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (data.goal.targetDate != null)
                      Text(
                        'Fecha objetivo: ${coachDate(data.goal.targetDate!)}',
                      ),
                    if (data.goal.targets.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Configura el objetivo y las marcas desde Trainer web.',
                        ),
                      ),
                    for (final target in data.goal.targets)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              target.protocol.name,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              'Objetivo: ${_goalMark(target.value, target.protocol.unit)}',
                            ),
                            Text(
                              'Última: ${target.hasLatestEvidence && target.latest != null ? _goalMark(target.latest!, target.protocol.unit) : 'Sin marca compatible'}',
                            ),
                            if (target.reached != null)
                              Text(
                                target.reached!
                                    ? 'Objetivo alcanzado'
                                    : 'En progreso',
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => context.push(
                '/coach/client-history/${Uri.encodeComponent(clientId)}',
              ),
              icon: const Icon(Icons.history),
              label: const Text('Historial del servicio'),
            ),
            const CoachSectionHeading(title: 'Planificación y resultados'),
          ],
        ),
      ),
    );
  }
}

class CoachReviewsPage extends StatelessWidget {
  const CoachReviewsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = CoachWorkspaceScope.of(context).controller.repository;
    return CoachPagedList<CoachAssignment>(
      title: 'Resultados pendientes',
      pageSize: 100,
      load: (before) => repo.reviews(before: before),
      row: (_, item) => CoachAssignmentTile(item: item),
      empty: 'No hay resultados pendientes.',
    );
  }
}

String _goalMark(double value, ProfessionalMarkUnit unit) => switch (unit) {
  ProfessionalMarkUnit.seconds => formatPerformanceTime(value),
  ProfessionalMarkUnit.repetitions => '${value.toInt()} rep',
  ProfessionalMarkUnit.meters =>
    '${value.toString().replaceFirst(RegExp(r'\.0$'), '')} m',
};

class CoachTechniqueTile extends StatelessWidget {
  const CoachTechniqueTile({super.key, required this.item});
  final CoachTechniquePending item;
  @override
  Widget build(BuildContext context) => CoachNavigationCard(
    title: item.clientName,
    subtitle: '${item.name} · ${coachDate(item.createdAt.toLocal())}',
    icon: Icons.video_library_outlined,
    onTap: () => context.push(
      Uri(
        path: '/coach/technique/${item.assignmentId}',
        queryParameters: {'video': item.id},
      ).toString(),
    ),
  );
}

class CoachPendingTechniquePage extends StatelessWidget {
  const CoachPendingTechniquePage({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = CoachWorkspaceScope.of(context).controller.repository;
    return CoachPagedList<CoachTechniquePending>(
      title: 'Vídeos sin corrección',
      pageSize: 50,
      load: (before) => repo.pendingTechnique(before: before),
      row: (_, item) => CoachTechniqueTile(item: item),
      empty: 'No hay vídeos pendientes de una primera corrección.',
    );
  }
}

class CoachSharedCalendarPage extends StatefulWidget {
  const CoachSharedCalendarPage({super.key, required this.clientId});
  final String clientId;
  @override
  State<CoachSharedCalendarPage> createState() =>
      _CoachSharedCalendarPageState();
}

class _CoachSharedCalendarPageState extends State<CoachSharedCalendarPage> {
  int _reload = 0;
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  @override
  Widget build(BuildContext context) {
    final repo = CoachWorkspaceScope.of(context).controller.repository;
    final from = _day.subtract(Duration(days: _day.weekday - 1));
    final to = from.add(const Duration(days: 6));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario compartido'),
        actions: [
          const WorkspaceReturnAction(),
          IconButton(
            tooltip: 'Actualizar calendario',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _reload++),
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Semana anterior',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(
                  () => _day = _day.subtract(const Duration(days: 7)),
                ),
              ),
              Expanded(
                child: Text(
                  '${coachDate(from)} – ${coachDate(to)}',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'Semana siguiente',
                icon: const Icon(Icons.chevron_right),
                onPressed: () =>
                    setState(() => _day = _day.add(const Duration(days: 7))),
              ),
            ],
          ),
          Expanded(
            child: CoachLoad(
              key: ValueKey((widget.clientId, from, _reload)),
              load: () => repo.sharedCalendar(widget.clientId, from, to),
              builder: (context, page, refresh) => !page.shared
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'El alumno no tiene activada la compartición del calendario con este servicio.',
                        ),
                      ),
                    )
                  : CoachPagedList<SharedCalendarEntry>(
                      title: 'Semana del alumno',
                      embedded: true,
                      refreshParent: refresh,
                      pageSize: 50,
                      header: Column(
                        children: [
                          const Text(
                            'Solo consulta. El calendario compartido no permite acceder a resultados ni conversaciones de otros preparadores.',
                          ),
                          if (page.coaches.isNotEmpty)
                            Text(page.coaches.join(' · ')),
                        ],
                      ),
                      load: (after) async => after == null
                          ? page.entries
                          : (await repo.sharedCalendar(
                              widget.clientId,
                              from,
                              to,
                              after: after,
                            )).entries,
                      row: (_, item) => Card(
                        child: ListTile(
                          leading: Icon(
                            item.running
                                ? Icons.directions_run
                                : Icons.fitness_center,
                          ),
                          title: Text(item.name),
                          subtitle: Text(
                            '${coachDate(item.date)} · ${item.trainerName ?? 'Plan personal'}',
                          ),
                          trailing: item.own
                              ? const Icon(Icons.chevron_right)
                              : null,
                          onTap: item.own
                              ? () =>
                                    context.push(coachAssignmentRoute(item.id))
                              : null,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class CoachClientHistoryPage extends StatelessWidget {
  const CoachClientHistoryPage({super.key, required this.clientId});
  final String clientId;
  @override
  Widget build(BuildContext context) {
    final repo = CoachWorkspaceScope.of(context).controller.repository;
    return CoachPagedList<TrainerRelation>(
      title: 'Historial del servicio',
      pageSize: 50,
      load: (before) => repo.relations(clientId, before: before),
      row: (context, item) => Card(
        child: ListTile(
          leading: const Icon(Icons.chat_bubble_outline),
          title: Text('Desde ${coachDate(item.acceptedAt)}'),
          subtitle: Text(
            item.endedAt == null
                ? 'Etapa activa'
                : 'Finalizada el ${coachDate(item.endedAt!)}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              context.push('/coach/messages/${Uri.encodeComponent(item.id)}'),
        ),
      ),
    );
  }
}
