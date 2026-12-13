import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:flutter/material.dart';

class AdaptivePreparationExample extends StatefulWidget {
  const AdaptivePreparationExample({super.key});

  @override
  State<AdaptivePreparationExample> createState() =>
      _AdaptivePreparationExampleState();
}

class _AdaptivePreparationExampleState
    extends State<AdaptivePreparationExample> {
  bool _neededRecovery = false;

  @override
  Widget build(BuildContext context) => EntrenaCard(
    tone: EntrenaCardTone.accent,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Así se adapta tu plan',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Ejemplo de una preparación de carrera con tres días disponibles. El plan parte de tu objetivo, tus marcas y tu disponibilidad.',
        ),
        const SizedBox(height: 16),
        Text(
          '¿Cómo te fueron las series?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('Bien'),
              selected: !_neededRecovery,
              onSelected: (_) => setState(() => _neededRecovery = false),
            ),
            ChoiceChip(
              label: const Text('Me costó acabar'),
              selected: _neededRecovery,
              onSelected: (_) => setState(() => _neededRecovery = true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'La semana siguiente',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const _TrainingDay('Lunes', 'Rodaje suave'),
        _TrainingDay(
          'Miércoles',
          _neededRecovery ? 'Rodaje fácil para recuperar' : 'Series de carrera',
        ),
        const _TrainingDay('Sábado', 'Rodaje suave'),
        const SizedBox(height: 8),
        Text(
          _neededRecovery
              ? 'En este ejemplo baja la intensidad para darte margen de recuperación.'
              : 'En este ejemplo mantienes el día de series porque has asimilado el esfuerzo.',
        ),
      ],
    ),
  );
}

class _TrainingDay extends StatelessWidget {
  const _TrainingDay(this.day, this.session);

  final String day, session;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(session),
    subtitle: Text(day),
    leading: const Icon(Icons.event_note_outlined),
  );
}
