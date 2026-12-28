import 'package:flutter/material.dart';

import '../../domain/services/workout_rest_plan.dart';
import 'duration_input_formatter.dart';
import 'workout_execution_labels.dart';

String _restName(WorkoutRestGroup group) => switch (group.transition) {
  RestTransition.series => 'Entre series de ${group.sets.first.exerciseName}',
  RestTransition.exercise => 'Entre ejercicios',
  RestTransition.round => 'Entre rondas',
  RestTransition.block => 'Entre bloques',
};

String _describe(Set<int> times) {
  if (times.length == 1) {
    return times.single == 0 ? 'Sin descanso' : workoutClock(times.single);
  }
  final sorted = times.toList()..sort();
  return '${workoutClock(sorted.first)} – ${workoutClock(sorted.last)}';
}

class WorkoutRestEditor extends StatelessWidget {
  const WorkoutRestEditor({
    required this.groups,
    required this.overrides,
    required this.onChange,
    super.key,
  });
  final List<WorkoutRestGroup> groups;
  final Map<String, int> overrides;
  final void Function(WorkoutRestGroup, int?) onChange;

  Future<void> _edit(BuildContext context, WorkoutRestGroup group) async {
    final current = group.durations(overrides);
    final original = group.durations(const {});
    final result = await showDialog<({int? seconds})>(
      context: context,
      builder: (context) => _DurationDialog(
        title: _restName(group),
        original: _describe(original),
        initial: current.singleOrNull,
        count: group.sets.length,
      ),
    );
    if (context.mounted && result != null) onChange(group, result.seconds);
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 14),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Descansos', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Los cambios solo se aplican a este entrenamiento.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          for (final group in groups) ...[
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => _edit(context, group),
              title: Text(_restName(group)),
              subtitle: Text(
                _describe(group.durations(overrides)),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: group.sets.any((s) => overrides.containsKey(s.id))
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
              ),
              trailing: const Icon(Icons.edit_outlined, size: 20),
            ),
          ],
        ],
      ),
    ),
  );
}

class _DurationDialog extends StatefulWidget {
  const _DurationDialog({
    required this.title,
    required this.original,
    required this.initial,
    required this.count,
  });
  final String title, original;
  final int? initial;
  final int count;
  @override
  State<_DurationDialog> createState() => _DurationDialogState();
}

class _DurationDialogState extends State<_DurationDialog> {
  late final _input = TextEditingController(
    text: widget.initial == null ? '' : workoutClock(widget.initial!),
  );
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _apply() {
    final seconds = parseDurationInput(_input.text);
    if (seconds == null || seconds > 3600) {
      setState(() => _error = 'Usa un tiempo de 00:00 a 60:00.');
      return;
    }
    Navigator.pop(context, (seconds: seconds));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tiempo original · ${widget.original}'),
        if (widget.count > 1)
          Text('Se aplicará a las ${widget.count} pausas de este tipo.'),
        const SizedBox(height: 16),
        TextField(
          controller: _input,
          keyboardType: TextInputType.number,
          inputFormatters: const [DurationInputFormatter()],
          onTap: () => _input.selection = TextSelection(
            baseOffset: 0,
            extentOffset: _input.text.length,
          ),
          onSubmitted: (_) => _apply(),
          decoration: InputDecoration(
            labelText: 'Minutos y segundos',
            hintText: '00:00',
            helperText: '00:00 para continuar sin pausa',
            helperMaxLines: 2,
            errorText: _error,
            errorMaxLines: 2,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final seconds in [30, 60, 90, 120])
              ActionChip(
                label: Text(workoutClock(seconds)),
                onPressed: () => setState(() {
                  _input.text = workoutClock(seconds);
                  _error = null;
                }),
              ),
          ],
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, (seconds: null)),
        child: const Text('Restaurar original'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _apply, child: const Text('Aplicar')),
    ],
  );
}
