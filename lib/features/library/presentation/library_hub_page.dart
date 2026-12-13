import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_wordmark.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/workouts/presentation/widgets/session_creation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../guided_programs/domain/guided_program_repository.dart';
import '../../guided_programs/presentation/guided_catalog_panel.dart';

class LibraryHubPage extends StatelessWidget {
  const LibraryHubPage({
    super.key,
    this.guided,
    this.initialTab = 'sessions',
    this.guestLibrary,
    this.onGuestCreateExercise,
    this.onGuestCreateSession,
  });
  final GuidedProgramReader? guided;
  final String initialTab;
  final String? guestLibrary;
  final VoidCallback? onGuestCreateExercise, onGuestCreateSession;

  Future<void> _createSession(BuildContext context) async {
    final route = await chooseSessionEditor(context);
    if (route == null || !context.mounted) return;
    final created = await context.push<String>(route);
    if (created != null && context.mounted) {
      context.push('/plan/library?tab=personal');
    }
  }

  Future<void> _createExercise(BuildContext context) async {
    final created = await context.push<String>('/library/exercises/new');
    if (created != null && context.mounted) {
      context.push('/library/exercises?tab=personal');
    }
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    key: ValueKey(initialTab),
    length: guided == null ? 2 : 3,
    initialIndex: switch (initialTab) {
      'programs' when guided != null => 0,
      'exercises' => guided == null ? 1 : 2,
      _ => guided == null ? 0 : 1,
    },
    child: Scaffold(
      appBar: AppBar(title: const EntrenaWordmark(width: 148)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Biblioteca',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Todo para entrenar.',
                      style: TextStyle(color: context.visuals.textMuted),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _LibraryTabs(showPrograms: guided != null),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    if (guided case final repository?)
                      GuidedCatalogPanel(
                        repository: repository,
                        guestLibrary: guestLibrary,
                      ),
                    _LibraryGroup(
                      storageKey: 'library-sessions',
                      official: _CollectionCard(
                        title: 'Sesiones EntrenaOP',
                        description: 'Listas para entrenar.',
                        icon: Icons.layers_outlined,
                        primary: true,
                        onBrowse: () => context.push(
                          guestLibrary == null
                              ? '/plan/library'
                              : '$guestLibrary/sesiones',
                        ),
                        browseLabel: 'Explorar sesiones',
                      ),
                      personal: _CollectionCard(
                        title: guestLibrary == null
                            ? 'Mis sesiones'
                            : 'Tu propia sesión',
                        description: guestLibrary == null
                            ? 'Creadas por ti.'
                            : 'Monta una sesión de fuerza o de carrera.',
                        icon: Icons.edit_calendar_outlined,
                        onBrowse:
                            onGuestCreateSession ??
                            () => context.push('/plan/library?tab=personal'),
                        browseLabel: guestLibrary == null
                            ? 'Ver las mías'
                            : 'Crear sesión',
                        createLabel: 'Crear sesión',
                        onCreate: guestLibrary == null
                            ? () => _createSession(context)
                            : null,
                      ),
                    ),
                    _LibraryGroup(
                      storageKey: 'library-exercises',
                      official: _CollectionCard(
                        title: 'Ejercicios EntrenaOP',
                        description: 'Técnica y práctica.',
                        icon: Icons.fitness_center_outlined,
                        primary: true,
                        onBrowse: () => context.push(
                          guestLibrary == null
                              ? '/library/exercises'
                              : '$guestLibrary/ejercicios',
                        ),
                        browseLabel: 'Explorar ejercicios',
                      ),
                      personal: _CollectionCard(
                        title: guestLibrary == null
                            ? 'Mis ejercicios'
                            : 'Tu propio ejercicio',
                        description: guestLibrary == null
                            ? 'Creados por ti.'
                            : 'Añade tus ejercicios a la biblioteca.',
                        icon: Icons.fitness_center_outlined,
                        onBrowse:
                            onGuestCreateExercise ??
                            () =>
                                context.push('/library/exercises?tab=personal'),
                        browseLabel: guestLibrary == null
                            ? 'Ver los míos'
                            : 'Crear ejercicio',
                        createLabel: 'Crear ejercicio',
                        onCreate: guestLibrary == null
                            ? () => _createExercise(context)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LibraryTabs extends StatelessWidget {
  const _LibraryTabs({required this.showPrograms});

  final bool showPrograms;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final labels = [if (showPrograms) 'Programas', 'Sesiones', 'Ejercicios'];
      final theme = Theme.of(context);
      final tabTheme = TabBarTheme.of(context);
      final selected = theme.textTheme.titleSmall!.merge(tabTheme.labelStyle);
      final unselected = theme.textTheme.titleSmall!.merge(
        tabTheme.unselectedLabelStyle,
      );
      const padding = EdgeInsets.symmetric(horizontal: 8);
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      );
      // Medir ambos estados evita recortar una etiqueta al seleccionarla.
      final scrollable = labels.any(
        (label) => [selected, unselected].any((style) {
          painter.text = TextSpan(text: label, style: style);
          painter.layout();
          return painter.width + padding.horizontal + 1 >
              constraints.maxWidth / labels.length;
        }),
      );
      painter.dispose();
      return TabBar(
        isScrollable: scrollable,
        tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
        labelPadding: padding,
        labelStyle: selected,
        unselectedLabelStyle: unselected,
        tabs: [for (final label in labels) Tab(text: label)],
      );
    },
  );
}

class _LibraryGroup extends StatelessWidget {
  const _LibraryGroup({
    required this.storageKey,
    required this.official,
    required this.personal,
  });
  final String storageKey;
  final Widget official;
  final Widget personal;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final vertical =
          constraints.maxWidth < 680 ||
          MediaQuery.textScalerOf(context).scale(14) > 22;
      return CustomScrollView(
        key: PageStorageKey(storageKey),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                10 + MediaQuery.paddingOf(context).bottom,
              ),
              child: IntrinsicHeight(
                child: Flex(
                  direction: vertical ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: official),
                    vertical
                        ? const SizedBox(height: 12)
                        : const SizedBox(width: 14),
                    Expanded(child: personal),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onBrowse,
    required this.browseLabel,
    this.primary = false,
    this.onCreate,
    this.createLabel,
  });
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onBrowse;
  final String browseLabel;
  final bool primary;
  final VoidCallback? onCreate;
  final String? createLabel;

  @override
  Widget build(BuildContext context) => EntrenaCard(
    tone: primary ? EntrenaCardTone.accent : EntrenaCardTone.quiet,
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 10),
                Icon(icon, size: 21, color: context.visuals.textMuted),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(color: context.visuals.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (primary)
          FilledButton.icon(
            onPressed: onBrowse,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(browseLabel),
          )
        else if (onCreate == null)
          OutlinedButton.icon(
            onPressed: onBrowse,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(browseLabel),
          )
        else
          Builder(
            builder: (context) {
              final browse = OutlinedButton(
                onPressed: onBrowse,
                child: Text(browseLabel),
              );
              final create = OutlinedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(createLabel!),
              );
              if (MediaQuery.sizeOf(context).width < 900 ||
                  MediaQuery.textScalerOf(context).scale(14) > 20) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [browse, const SizedBox(height: 8), create],
                );
              }
              return Row(
                children: [
                  Expanded(child: browse),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: create),
                ],
              );
            },
          ),
      ],
    ),
  );
}
