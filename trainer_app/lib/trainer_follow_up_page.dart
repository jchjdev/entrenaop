import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/trainer_technique_inbox.dart';

import 'trainer_follow_up_repository.dart';
import 'trainer_follow_up_scope.dart';

class TrainerFollowUpPage extends StatelessWidget {
  const TrainerFollowUpPage({super.key, this.clientId, this.kind});

  final String? clientId;
  final String? kind;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(switch (kind) {
        'video' => 'Vídeos nuevos de alumnos',
        'result' => 'Resultados nuevos de alumnos',
        _ => 'Avisos de alumnos',
      }),
      actions: [
        IconButton(
          tooltip: 'Actualizar avisos',
          onPressed: TrainerFollowUpScope.of(context)?.refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: ProfessionalWorkspaceScope.pageConstraints(
          context,
          maxWidth: 1100,
        ),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TrainerFollowUpPanel(clientId: clientId, kind: kind),
            if (clientId != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => context.go('/alerts'),
                  child: const Text('Ver avisos de todos los alumnos'),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class TrainerFollowUpPanel extends StatelessWidget {
  const TrainerFollowUpPanel({
    super.key,
    this.preview = false,
    this.clientId,
    this.kind,
  });

  final bool preview;
  final String? clientId;
  final String? kind;

  @override
  Widget build(BuildContext context) {
    final scope = TrainerFollowUpScope.of(context);
    if (scope == null) return const SizedBox.shrink();
    final all = scope.alerts;
    final alerts = clientId == null ? all : all?.forClient(clientId!);
    final reviews = kind == 'video'
        ? const <Never>[]
        : alerts?.reviews ?? const [];
    final videos = kind == 'result'
        ? const <Never>[]
        : alerts?.videos ?? const [];
    final hasAlerts = reviews.isNotEmpty || videos.isNotEmpty;
    final videoPreview = preview && kind == 'video';
    final theme = Theme.of(context);
    return EntrenaCard(
      key: const ValueKey('trainer-follow-up-panel'),
      tone: preview && hasAlerts
          ? EntrenaCardTone.accent
          : EntrenaCardTone.quiet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (preview)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 4,
              children: [
                Text(
                  videoPreview
                      ? switch (videos.length) {
                          0 => 'Vídeos nuevos de alumnos',
                          1 => '1 vídeo nuevo',
                          final count =>
                            '$count${count == TrainerTechniquePending.pageSize ? '+' : ''} vídeos nuevos',
                        }
                      : 'Avisos de alumnos',
                  style: theme.textTheme.titleLarge,
                ),
                if (hasAlerts)
                  TextButton.icon(
                    onPressed: () => kind == 'video'
                        ? context.push('/alerts?kind=video')
                        : context.go('/alerts'),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(
                      kind == 'video'
                          ? 'Ver todos los vídeos nuevos'
                          : 'Ver todos los avisos',
                    ),
                  ),
              ],
            ),
          if (scope.failed)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: scope.refresh,
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'No se pudieron actualizar los avisos. Reintentar',
                ),
              ),
            )
          else if (!hasAlerts)
            Padding(
              padding: EdgeInsets.only(top: preview ? 8 : 0),
              child: Text(
                all == null ? 'Cargando avisos…' : 'No hay avisos nuevos.',
              ),
            ),
          if (hasAlerts) ...[
            if (preview) const SizedBox(height: 8),
            ProfessionalCatalogGrid(
              uniformHeight: false,
              minCardWidth: 310,
              maxColumns: kind == null ? 2 : 1,
              children: [
                if (reviews.isNotEmpty)
                  _AlertCategory(
                    title:
                        '${reviews.length}${reviews.length == TrainerFollowUpAlerts.reviewLimit ? '+' : ''} ${reviews.length == 1 ? 'resultado nuevo' : 'resultados nuevos'}',
                    icon: Icons.fact_check_outlined,
                    rows: [
                      for (final item in preview ? reviews.take(3) : reviews)
                        (
                          item.clientName,
                          item.assignment.name,
                          trainerPendingResultPath(item),
                        ),
                    ],
                  ),
                if (videos.isNotEmpty)
                  _AlertCategory(
                    showHeading: !videoPreview,
                    title:
                        '${videos.length}${videos.length == TrainerTechniquePending.pageSize ? '+' : ''} ${videos.length == 1 ? 'vídeo de técnica nuevo' : 'vídeos de técnica nuevos'}',
                    icon: Icons.video_library_outlined,
                    rows: [
                      for (final item in preview ? videos.take(3) : videos)
                        (
                          item.clientName,
                          item.name,
                          trainerPendingVideoPath(item),
                        ),
                    ],
                  ),
              ],
            ),
          ],
          if (!preview && all?.partial == true)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Se muestran los avisos más recientes. Al abrirlos, se cargarán los siguientes.',
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertCategory extends StatelessWidget {
  const _AlertCategory({
    required this.title,
    required this.icon,
    required this.rows,
    this.showHeading = true,
  });

  final String title;
  final IconData icon;
  final List<(String, String, String)> rows;
  final bool showHeading;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (showHeading)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      for (final (name, session, path) in rows)
        ListTile(
          title: Text(name),
          subtitle: Text(session),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(path),
        ),
    ],
  );
}

class TrainerStudentAlertActions extends StatelessWidget {
  const TrainerStudentAlertActions({
    super.key,
    required this.clientId,
    this.enabled = true,
  });

  final String clientId;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final alerts = TrainerFollowUpScope.of(context)?.alerts
        ?.forClient(clientId);
    if (alerts == null || alerts.count == 0) return const SizedBox.shrink();

    String group(String kind) => Uri(
      path: '/alerts',
      queryParameters: {'client': clientId, 'kind': kind},
    ).toString();

    final reviews = alerts.reviews;
    final videos = alerts.videos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          if (reviews.isNotEmpty)
            FilledButton.tonalIcon(
              key: ValueKey('trainer-alert-results-$clientId'),
              onPressed: enabled
                  ? () => context.push(
                      reviews.length == 1
                          ? trainerPendingResultPath(reviews.single)
                          : group('result'),
                    )
                  : null,
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(
                reviews.length == 1
                    ? '1 resultado nuevo'
                    : '${reviews.length} resultados nuevos',
              ),
            ),
          if (videos.isNotEmpty)
            FilledButton.tonalIcon(
              key: ValueKey('trainer-alert-video-$clientId'),
              onPressed: enabled
                  ? () => context.push(
                      videos.length == 1
                          ? trainerPendingVideoPath(videos.single)
                          : group('video'),
                    )
                  : null,
              icon: const Icon(Icons.video_library_outlined),
              label: Text(
                videos.length == 1
                    ? '1 vídeo de técnica nuevo'
                    : '${videos.length} vídeos de técnica nuevos',
              ),
            ),
        ],
      ),
    );
  }
}
