import 'package:entrenaop/core/presentation/images/editorial_cover_provider.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_wordmark.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/preparation_goal.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/preparation_program.dart';
import 'package:entrenaop/features/preparation_goal/presentation/bloc/preparation_goal_cubit.dart';
import 'package:entrenaop/features/preparation_goal/presentation/bloc/preparation_goal_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

typedef PreparationProCallback = void Function(
  BuildContext context,
  PreparationProgram program,
);

class PreparationGoalPage extends StatelessWidget {
  const PreparationGoalPage({this.trainingWeek, super.key});
  final DateTime? trainingWeek;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Volver',
          onPressed: context.pop,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Explorar preparaciones'),
      ),
      body: BlocConsumer<PreparationGoalCubit, PreparationGoalState>(
        listener: (context, state) {
          if (state.status == PreparationGoalStatus.saved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Preparaciones actualizadas.')),
            );
          } else if (state.status == PreparationGoalStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Ha ocurrido un error.'),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == PreparationGoalStatus.initial ||
              state.status == PreparationGoalStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return _CatalogContent(state: state, trainingWeek: trainingWeek);
        },
      ),
    );
  }
}

class PublicPreparationCatalogPage extends StatefulWidget {
  const PublicPreparationCatalogPage({
    required this.load,
    required this.onSeePro,
    required this.example,
    super.key,
  });

  final Future<List<PreparationProgram>> Function() load;
  final PreparationProCallback onSeePro;
  final Widget example;

  @override
  State<PublicPreparationCatalogPage> createState() =>
      _PublicPreparationCatalogPageState();
}

class _PublicPreparationCatalogPageState
    extends State<PublicPreparationCatalogPage> {
  late Future<List<PreparationProgram>> _programs = widget.load();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const EntrenaWordmark(width: 148),
    ),
    body: FutureBuilder<List<PreparationProgram>>(
      future: _programs,
      builder: (context, snapshot) => _CatalogContent(
        state: PreparationGoalState(programs: snapshot.data ?? const []),
        onSeePro: widget.onSeePro,
        example: widget.example,
        loading: snapshot.connectionState != ConnectionState.done,
        onRetry: snapshot.hasError
            ? () => setState(() => _programs = widget.load())
            : null,
      ),
    ),
  );
}

class _CatalogContent extends StatelessWidget {
  const _CatalogContent({
    required this.state,
    this.trainingWeek,
    this.onSeePro,
    this.example,
    this.loading = false,
    this.onRetry,
  });

  final PreparationGoalState state;
  final DateTime? trainingWeek;
  final PreparationProCallback? onSeePro;
  final Widget? example;
  final bool loading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final saving = state.status == PreparationGoalStatus.saving;
    final guest = onSeePro != null;
    return SafeArea(
      bottom: !guest,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          32 + (guest ? MediaQuery.paddingOf(context).bottom : 0),
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    guest
                        ? 'Preparaciones adaptativas'
                        : trainingWeek == null
                        ? 'Elige lo que estás preparando'
                        : 'Tus programas de preparación',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    guest
                        ? 'Consulta las pruebas disponibles y prueba un ejemplo. Seguir un plan adaptativo requiere EntrenaOP Pro.'
                        : 'Puedes seguir varias preparaciones al mismo tiempo. Solo publicaremos programas con pruebas y baremos verificados.',
                    style: const TextStyle(color: Colors.white60, height: 1.45),
                  ),
                  const SizedBox(height: 22),
                  if (loading)
                    const LinearProgressIndicator()
                  else if (onRetry case final retry?) ...[
                    const Text('No hemos podido cargar las preparaciones.'),
                    OutlinedButton(
                      onPressed: retry,
                      child: const Text('Reintentar cargar las preparaciones'),
                    ),
                  ] else if (state.programs.isEmpty)
                    const _EmptyCatalog()
                  else
                    for (final program in state.programs) ...[
                      _ProgramCard(
                        program: program,
                        activeGoal: _goalFor(program, state.goals),
                        saving: saving,
                        trainingWeek: trainingWeek,
                        onSeePro: onSeePro,
                      ),
                      const SizedBox(height: 12),
                    ],
                  if (example case final demo?) ...[
                    const SizedBox(height: 12),
                    demo,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

PreparationGoal? _goalFor(
  PreparationProgram program,
  List<PreparationGoal> goals,
) {
  for (final goal in goals) {
    if (goal.programId == program.id) return goal;
  }
  return null;
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.program,
    required this.activeGoal,
    required this.saving,
    this.trainingWeek,
    this.onSeePro,
  });

  final PreparationProgram program;
  final PreparationGoal? activeGoal;
  final bool saving;
  final DateTime? trainingWeek;
  final PreparationProCallback? onSeePro;

  @override
  Widget build(BuildContext context) {
    final goal = activeGoal;
    return EntrenaCard(
      tone: goal == null ? EntrenaCardTone.neutral : EntrenaCardTone.progress,
      coverImage: editorialCoverProvider(program.cover?.cardUrl),
      focalX: program.cover?.focalX ?? 0.5,
      focalY: program.cover?.focalY ?? 0.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                program.kind == PreparationProgramKind.access
                    ? Icons.military_tech_outlined
                    : Icons.fact_check_outlined,
                color: const Color(0xFFFF8A50),
                size: 32,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      program.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      goal == null
                          ? _kindLabel(program.kind)
                          : goal.targetDate == null
                          ? 'Añadida · Fecha todavía no indicada'
                          : 'Añadida · ${DateFormat('dd-MM-yyyy').format(goal.targetDate!)}',
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),
              if (goal != null)
                const Icon(Icons.check_circle_rounded, color: Colors.green),
            ],
          ),
          const SizedBox(height: 18),
          if (onSeePro case final seePro?)
            OutlinedButton.icon(
              onPressed: () => seePro(context, program),
              icon: const Icon(Icons.lock_outline),
              label: const Text('Ver acceso Pro'),
            )
          else if (goal == null)
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () => context.read<PreparationGoalCubit>().add(program),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Añadir preparación'),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => context.push(
                    trainingWeek == null
                        ? '/plan/goal/${goal.id}'
                        : '/plan/goal/${goal.id}/training',
                  ),
                  icon: const Icon(Icons.dashboard_customize_outlined),
                  label: Text(
                    trainingWeek == null
                        ? 'Abrir preparación'
                        : 'Ver mi programa',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: saving ? null : () => _changeDate(context, goal),
                  icon: const Icon(Icons.event_outlined),
                  label: Text(
                    goal.targetDate == null ? 'Añadir fecha' : 'Cambiar fecha',
                  ),
                ),
                TextButton(
                  onPressed: saving
                      ? null
                      : () => _confirmArchive(context, goal),
                  child: const Text('Dejar de seguir'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _changeDate(BuildContext context, PreparationGoal goal) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: goal.targetDate?.isAfter(today) == true
          ? goal.targetDate!
          : today.add(const Duration(days: 90)),
      firstDate: today,
      lastDate: DateTime(today.year + 10),
      helpText: 'Fecha prevista de las pruebas',
    );
    if (selected == null || !context.mounted) return;
    await context.read<PreparationGoalCubit>().updateTargetDate(goal, selected);
  }

  Future<void> _confirmArchive(
    BuildContext context,
    PreparationGoal goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Dejar de seguir esta preparación'),
        content: const Text(
          'Dejarás de seguir esta preparación personal y conservarás su historial. '
          'El programa del catálogo, sus pruebas y baremos seguirán disponibles. '
          'Podrás volver a añadirla más adelante.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Dejar de seguir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<PreparationGoalCubit>().archive(goal);
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    return const Card(
      color: Color(0xFF151515),
      child: Padding(
        padding: EdgeInsets.all(22),
        child: Text(
          'Todavía no hay preparaciones verificadas disponibles.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

String _kindLabel(PreparationProgramKind kind) => switch (kind) {
  PreparationProgramKind.access => 'Prueba de acceso',
  PreparationProgramKind.internalAssessment => 'Evaluación interna',
};
