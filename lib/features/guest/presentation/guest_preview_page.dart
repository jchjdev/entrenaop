import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/features/exercises/presentation/widgets/exercise_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _exercises = [
  ('Flexiones', 'Mantén el cuerpo alineado y controla la bajada y la subida.'),
  (
    'Plancha frontal sobre antebrazos',
    'Mantén pelvis, tronco y cabeza alineados y respira con normalidad.',
  ),
  (
    'Sentadilla con peso corporal',
    'Desciende con control, con los pies firmes y las rodillas estables.',
  ),
];

class GuestPreviewPage extends StatelessWidget {
  const GuestPreviewPage({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => GuestPage(
    title: 'Explora EntrenaOP',
    children: [
      _Group(
        title: 'Biblioteca',
        children: [
          _link(
            context,
            'Sesiones de ejemplo',
            Icons.fitness_center_outlined,
            'sesiones',
          ),
          _link(
            context,
            'Ejercicios EntrenaOP',
            Icons.accessibility_new_rounded,
            'ejercicios',
          ),
        ],
      ),
      _Group(
        title: 'Herramientas',
        children: [
          _link(context, 'Reloj', Icons.timer_outlined, 'reloj'),
          _link(context, 'Ritmos de carrera', Icons.speed_outlined, 'ritmos'),
          _link(context, 'Calculadora TGCF', Icons.calculate_outlined, 'tgcf'),
        ],
      ),
      _Group(
        title: 'Preparador',
        children: [
          _link(
            context,
            'Buscar preparador',
            Icons.person_search_outlined,
            'preparadores',
          ),
        ],
      ),
      OutlinedButton(onPressed: onSignIn, child: const Text('Iniciar sesión')),
    ],
  );

  Widget _link(
    BuildContext context,
    String title,
    IconData icon,
    String path,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push('/explorar/$path'),
  );
}

class GuestExercisePreviewPage extends StatelessWidget {
  const GuestExercisePreviewPage({super.key, required this.onCreate});

  final ValueChanged<BuildContext> onCreate;

  @override
  Widget build(BuildContext context) => GuestPage(
    title: 'Ejercicios EntrenaOP',
    children: [
      _Group(
        title: 'Con peso corporal',
        children: [
          for (final (name, description) in _exercises)
            ListTile(
              title: Text(name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) =>
                    ExerciseDetailSheet(name: name, description: description),
              ),
            ),
        ],
      ),
      OutlinedButton(
        onPressed: () => onCreate(context),
        child: const Text('Crear ejercicio'),
      ),
    ],
  );
}

class GuestSessionPreviewPage extends StatelessWidget {
  const GuestSessionPreviewPage({
    super.key,
    required this.running,
    required this.onContinue,
  });

  final bool running;
  final ValueChanged<BuildContext> onContinue;

  @override
  Widget build(BuildContext context) => GuestPage(
    title: running ? 'Ejemplo de carrera' : 'Primera sesión · Fuerza base',
    children: [
      if (running) ...[
        const _Group(
          title: 'Rodaje suave · 20 min',
          children: [
            ListTile(
              title: Text('Calentamiento'),
              subtitle: Text('5 min a ritmo cómodo'),
            ),
            ListTile(
              title: Text('Rodaje'),
              subtitle: Text('10 min de carrera suave'),
            ),
            ListTile(
              title: Text('Vuelta a la calma'),
              subtitle: Text('5 min caminando o a trote suave'),
            ),
          ],
        ),
        FilledButton(
          onPressed: () => onContinue(context),
          child: const Text('Crear sesión de carrera'),
        ),
      ] else ...[
        const _Group(
          title: 'Fuerza · 20 min',
          children: [
            ListTile(
              title: Text('Sentadilla con peso corporal'),
              subtitle: Text('2 series de 10 repeticiones'),
            ),
            ListTile(
              title: Text('Flexiones'),
              subtitle: Text('3 series de 8 repeticiones'),
            ),
            ListTile(
              title: Text('Plancha frontal sobre antebrazos'),
              subtitle: Text('3 series de 20 segundos'),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: () => onContinue(context),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Entrenar'),
        ),
      ],
    ],
  );
}

class GuestPage extends StatelessWidget {
  const GuestPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      leading: BackButton(
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final child in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: child,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => EntrenaCard(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ...children,
      ],
    ),
  );
}
