import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_wordmark.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/home_tools_section.dart';
import 'package:flutter/material.dart';

class GuestHomePage extends StatelessWidget {
  const GuestHomePage({
    required this.toolsBase,
    required this.onExploreLibrary,
    required this.onSeePlan,
    super.key,
  });

  final String toolsBase;
  final VoidCallback onExploreLibrary, onSeePlan;

  @override
  Widget build(BuildContext context) => GuestPage(
    title: 'Inicio',
    children: [
      EntrenaCard(
        tone: EntrenaCardTone.accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Prepara tu objetivo',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'EntrenaOP tiene en cuenta tus marcas, los días disponibles y lo que vas entrenando para ajustar tu plan.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onSeePlan,
              child: const Text('Así se adapta tu plan'),
            ),
          ],
        ),
      ),
      OutlinedButton.icon(
        onPressed: onExploreLibrary,
        icon: const Icon(Icons.library_books_outlined),
        label: const Text('Explorar Biblioteca'),
      ),
      HomeToolsSection(guestBase: toolsBase),
    ],
  );
}

class GuestTrainingPage extends StatefulWidget {
  const GuestTrainingPage({
    required this.onCreatePlan,
    required this.onBrowsePrograms,
    super.key,
  });

  final ValueChanged<BuildContext> onCreatePlan;
  final VoidCallback onBrowsePrograms;

  @override
  State<GuestTrainingPage> createState() => _GuestTrainingPageState();
}

class _GuestTrainingPageState extends State<GuestTrainingPage> {
  bool _neededRecovery = false;

  @override
  Widget build(BuildContext context) => GuestPage(
    title: 'Entrena',
    children: [
      EntrenaCard(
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
              _neededRecovery
                  ? 'Rodaje fácil para recuperar'
                  : 'Series de carrera',
            ),
            const _TrainingDay('Sábado', 'Rodaje suave'),
            const SizedBox(height: 8),
            Text(
              _neededRecovery
                  ? 'En este ejemplo baja la intensidad para darte margen de recuperación.'
                  : 'En este ejemplo mantienes el día de series porque has asimilado el esfuerzo.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => widget.onCreatePlan(context),
              child: const Text('Crear mi plan'),
            ),
          ],
        ),
      ),
      OutlinedButton(
        onPressed: widget.onBrowsePrograms,
        child: const Text('Ver programas EntrenaOP'),
      ),
    ],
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

class GuestPage extends StatelessWidget {
  const GuestPage({
    required this.title,
    required this.children,
    this.showBack = false,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      title: const EntrenaWordmark(width: 148),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            for (final child in children)
              Padding(padding: const EdgeInsets.only(bottom: 14), child: child),
          ],
        ),
      ),
    ),
  );
}
