import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_core/guided_program.dart';
import 'package:entrena_ui/entrena_ui.dart';

import '../../../core/presentation/images/editorial_cover_provider.dart';

import 'guided_program_cubits.dart';
import '../../pro/presentation/widgets/pro_access_widgets.dart';

class GuidedProgramPage extends StatefulWidget {
  const GuidedProgramPage({super.key, this.guestLibrary, this.onGuestFollow});

  final String? guestLibrary;
  final ValueChanged<BuildContext>? onGuestFollow;
  @override
  State<GuidedProgramPage> createState() => _GuidedProgramPageState();
}

class _GuidedProgramPageState extends State<GuidedProgramPage> {
  int? _selectedPhase;
  Future<void> _keepFreeProgram(GuidedDetailCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => EntrenaDialog(
        title: const Text('¿Continuar solo con este programa?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Los demás programas quedarán en pausa. Conservarás sus fases y entrenamientos y podrás alternarlos usando tu plaza Free.',
            ),
            const SizedBox(height: 20),
            EntrenaDialogActions(
              primaryLabel: 'Elegir este programa',
              onPrimary: () => ctx.pop(true),
              secondary: [
                OutlinedButton(
                  onPressed: () => ctx.pop(false),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ],
        ),
        actions: const [],
      ),
    );
    if (confirmed == true && mounted) await cubit.keepFreeProgram();
  }

  Future<void> _pause(GuidedDetailCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => EntrenaDialog(
        title: const Text('¿Pausar este programa?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Conservarás la fase actual y tus entrenamientos. Podrás iniciar otro programa y retomar este más adelante.',
            ),
            const SizedBox(height: 20),
            EntrenaDialogActions(
              primaryLabel: 'Pausar',
              onPrimary: () => Navigator.pop(ctx, true),
              secondary: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ],
        ),
        actions: const [],
      ),
    );
    if (confirmed == true && mounted) await cubit.setPaused(true);
  }

  Future<void> _abandon(GuidedDetailCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => EntrenaDialog(
        title: const Text('¿Dejar este programa?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Dejará de aparecer en Inicio y en tus programas iniciados. Tus entrenamientos y registros se conservan. Si vuelves a iniciarlo, empezarás desde el principio.',
            ),
            const SizedBox(height: 20),
            EntrenaDialogActions(
              primaryLabel: 'Cancelar',
              onPrimary: () => Navigator.pop(ctx, false),
              secondary: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: EntrenaButtonStyles.destructive(ctx),
                  child: const Text(
                    'Dejar programa',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: const [],
      ),
    );
    if (confirmed == true && mounted) await cubit.abandon();
  }

  Future<void> _advance(GuidedDetailCubit cubit) async {
    final d = cubit.state.detail!;
    final last = d.currentPhase == d.program.phases.length - 1;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => EntrenaDialog(
        title: Text(last ? 'Completar programa' : 'Pasar a la siguiente fase'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(d.program.phases[d.currentPhase].instructions),
            const SizedBox(height: 16),
            const Text(
              'Confirma que has revisado estas condiciones y quieres avanzar. El tiempo transcurrido no cambia la fase por sí solo.',
            ),
            const SizedBox(height: 20),
            EntrenaDialogActions(
              primaryLabel: last ? 'Completar programa' : 'Confirmar avance',
              onPrimary: () => Navigator.pop(ctx, true),
              secondary: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text(
                    'Continuar en esta fase',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: const [],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _selectedPhase = null);
      await cubit.advance();
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<GuidedDetailCubit, GuidedDetailState>(
    listenWhen: (_, next) => next.restriction != null,
    listener: (context, state) async {
      final cubit = context.read<GuidedDetailCubit>();
      await showProRestriction(context, state.restriction!);
      if (context.mounted) await cubit.load();
    },
    builder: (context, state) {
      final cubit = context.read<GuidedDetailCubit>(), d = state.detail;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Programa EntrenaOP'),
          leading: BackButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(widget.guestLibrary ?? '/library');
              }
            },
          ),
        ),
        body: d == null
            ? Center(
                child: state.loading
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.error ?? 'Programa no disponible.'),
                          TextButton(
                            onPressed: cubit.load,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      EntrenaCard(
                        coverImage: editorialCoverProvider(
                          d.program.cover?.headerUrl,
                        ),
                        focalX: d.program.cover?.headerFocalX ?? 0.5,
                        focalY: d.program.cover?.headerFocalY ?? 0.5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.program.modeLabel,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              d.program.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (d.program.categories.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final c in d.program.categories)
                              Chip(
                                label: Text(c.name),
                                avatar: c.id == d.program.primaryCategoryId
                                    ? const Icon(Icons.star_outline, size: 16)
                                    : null,
                              ),
                          ],
                        ),
                      if (d.program.description.isNotEmpty)
                        Text(d.program.description),
                      ExpansionTile(
                        key: const PageStorageKey('guided-program-information'),
                        tilePadding: EdgeInsets.zero,
                        title: const Text('Información y material'),
                        children: [
                          ListTile(
                            title: const Text('Destinatarios y requisitos'),
                            subtitle: Text(
                              d.program.audience.isEmpty
                                  ? 'Consulta las indicaciones del programa.'
                                  : d.program.audience,
                            ),
                          ),
                          ListTile(
                            title: const Text('Material'),
                            subtitle: Text(
                              d.program.equipment.isEmpty
                                  ? 'Consulta cada sesión.'
                                  : d.program.equipment,
                            ),
                          ),
                          Text(
                            'Versión ${d.program.version}. Tus entrenamientos conservan la pauta utilizada.',
                          ),
                        ],
                      ),
                      if (state.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(state.error!),
                        ),
                      if (d.access case final access?) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Programas activos: ${access.activePrograms}${access.isPro ? '' : '/1'}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          access.isPro
                              ? 'Con Pro puedes mantener varios programas activos.'
                              : 'Free incluye un programa activo. Puedes pausar y retomar sin perder tu avance.',
                        ),
                        if (access.requiresSelection) ...[
                          const Text(
                            'Tu cuenta Free permite un programa activo. Elige cuál mantener para continuar; los demás quedarán en pausa conservando tu progreso.',
                          ),
                          if (d.follow?.active == true)
                            FilledButton(
                              onPressed: state.busy
                                  ? null
                                  : () => _keepFreeProgram(cubit),
                              child: const Text(
                                'Continuar solo con este programa',
                              ),
                            ),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (d.follow == null)
                        FilledButton(
                          onPressed: state.busy
                              ? null
                              : () {
                                  if (widget.onGuestFollow case final follow?) {
                                    follow(context);
                                  } else {
                                    cubit.follow();
                                  }
                                },
                          child: Text(
                            widget.onGuestFollow != null
                                ? 'Seguir programa'
                                : state.busy
                                ? 'Guardando…'
                                : 'Iniciar programa',
                          ),
                        ),
                      if (d.follow?.resumable == true) ...[
                        const ListTile(
                          leading: Icon(Icons.pause_circle_outline),
                          title: Text('Programa en pausa'),
                          subtitle: Text(
                            'Tu fase y tus entrenamientos se conservan.',
                          ),
                        ),
                        FilledButton(
                          onPressed: state.busy
                              ? null
                              : () => cubit.setPaused(false),
                          child: const Text('Retomar programa'),
                        ),
                      ],
                      if (d.follow != null &&
                          !d.follow!.active &&
                          !d.follow!.paused) ...[
                        ListTile(
                          leading: Icon(
                            d.follow!.abandoned
                                ? Icons.stop_circle_outlined
                                : Icons.check_circle_outline,
                          ),
                          title: Text(
                            d.follow!.abandoned
                                ? 'Has dejado este programa'
                                : 'Programa completado',
                          ),
                          subtitle: const Text(
                            'Tus entrenamientos siguen en el historial.',
                          ),
                        ),
                        if (d.program.status == 'published')
                          FilledButton(
                            onPressed: state.busy
                                ? null
                                : () async {
                                    setState(() => _selectedPhase = null);
                                    await cubit.follow();
                                  },
                            child: Text(
                              d.follow!.abandoned
                                  ? 'Volver a iniciar programa'
                                  : 'Repetir programa',
                            ),
                          ),
                      ],
                      if (d.program.mode == GuidedProgramMode.phased) ...[
                        const SizedBox(height: 18),
                        DropdownButtonFormField<int>(
                          key: ValueKey(
                            'phase-${_selectedPhase ?? d.currentPhase}',
                          ),
                          initialValue: _selectedPhase ?? d.currentPhase,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Fase'),
                          items: [
                            for (var i = 0; i < d.program.phases.length; i++)
                              DropdownMenuItem(
                                value: i,
                                child: Text(
                                  '${i + 1}. ${d.program.phases[i].name}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() => _selectedPhase = v),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${d.program.phases[_selectedPhase ?? d.currentPhase].durationWeeks} semanas orientativas',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          d
                              .program
                              .phases[_selectedPhase ?? d.currentPhase]
                              .instructions,
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Sesiones',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      for (
                        var i = 0;
                        i <
                            d
                                .program
                                .phases[_selectedPhase ?? d.currentPhase]
                                .sessions
                                .length;
                        i++
                      )
                        Builder(
                          builder: (context) {
                            final phase = _selectedPhase ?? d.currentPhase;
                            final session = d.program.phases[phase].sessions[i];
                            final guided =
                                d.follow?.active == true &&
                                !d.requiresSelection &&
                                phase == d.currentPhase;
                            final recent = d.runs
                                .where(
                                  (r) =>
                                      r.phaseIndex == phase &&
                                      r.sessionIndex == i,
                                )
                                .firstOrNull;
                            final status = recent?.status == 'in_progress'
                                ? 'En curso'
                                : recent?.status == 'completed'
                                ? 'Realizada'
                                : null;
                            return Card(
                              child: ListTile(
                                title: Text(session.name),
                                subtitle: Text(
                                  [
                                    if (guided && i == d.nextSession)
                                      'Siguiente en la secuencia',
                                    ?status,
                                    if (session.warmupId != null)
                                      'Calentamiento opcional',
                                    if (!guided) 'Vista previa de la sesión',
                                  ].join(' · '),
                                ),
                                trailing: Icon(
                                  guided
                                      ? Icons.play_arrow_rounded
                                      : Icons.chevron_right,
                                ),
                                onTap: () async {
                                  final path =
                                      '${widget.guestLibrary ?? '/library'}/programs/${d.program.id}/session/$phase/$i';
                                  await context.push(path);
                                  if (mounted) await cubit.load();
                                },
                              ),
                            );
                          },
                        ),
                      if (d.follow?.active == true &&
                          !d.requiresSelection &&
                          d.program.mode == GuidedProgramMode.phased &&
                          (_selectedPhase == null ||
                              _selectedPhase == d.currentPhase)) ...[
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: state.busy ? null : () => _advance(cubit),
                          child: Text(
                            d.currentPhase == d.program.phases.length - 1
                                ? 'Completar programa'
                                : 'Revisar paso de fase',
                          ),
                        ),
                      ],
                      if (d.follow?.active == true) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed:
                              state.busy ||
                                  d.runs.any((r) => r.status == 'in_progress')
                              ? null
                              : () => _pause(cubit),
                          icon: const Icon(Icons.pause_circle_outline),
                          label: const Text('Pausar programa'),
                        ),
                        if (d.runs.any((r) => r.status == 'in_progress'))
                          const Text(
                            'Termina o abandona la sesión en curso para pausar el programa.',
                          ),
                      ],
                      if (d.follow != null &&
                          !d.follow!.completed &&
                          !d.follow!.abandoned) ...[
                        const SizedBox(height: 20),
                        if (d.runs.any((r) => r.status == 'in_progress'))
                          const Text(
                            'Termina o abandona la sesión en curso para dejar el programa.',
                          ),
                        TextButton.icon(
                          onPressed:
                              state.busy ||
                                  d.runs.any((r) => r.status == 'in_progress')
                              ? null
                              : () => _abandon(cubit),
                          icon: const Icon(Icons.exit_to_app),
                          label: const Text('Dejar programa'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      );
    },
  );
}
