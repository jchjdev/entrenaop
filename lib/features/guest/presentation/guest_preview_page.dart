import 'package:entrenaop/core/presentation/widgets/entrena_card.dart';
import 'package:entrenaop/core/presentation/widgets/entrena_wordmark.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/home_tools_section.dart';
import 'package:entrenaop/features/dashboard/presentation/widgets/preparation_next_step_card.dart';
import 'package:flutter/material.dart';

class GuestHomePage extends StatefulWidget {
  const GuestHomePage({
    required this.onExploreLibrary,
    required this.onSeePlan,
    required this.toolsPath,
    required this.onSignIn,
    required this.showWelcome,
    required this.hideWelcome,
    super.key,
  });

  final VoidCallback onExploreLibrary, onSeePlan;
  final String toolsPath;
  final VoidCallback onSignIn;
  final bool showWelcome;
  final Future<bool> Function() hideWelcome;

  @override
  State<GuestHomePage> createState() => _GuestHomePageState();
}

class _GuestHomePageState extends State<GuestHomePage> {
  late bool _showWelcome = widget.showWelcome;
  bool _savingWelcome = false;

  Future<void> _hideWelcome() async {
    setState(() => _savingWelcome = true);
    final saved = await widget.hideWelcome().onError((_, _) => false);
    if (!mounted) return;
    setState(() {
      _showWelcome = !saved;
      _savingWelcome = false;
    });
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hemos podido guardar tu preferencia.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => GuestPage(
    title: 'Inicio',
    children: [
      if (_showWelcome)
        EntrenaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bienvenido a EntrenaOP',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Estás explorando una versión reducida. Puedes consultar la Biblioteca y usar las herramientas sin cuenta.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Con una cuenta gratis puedes seguir un programa guiado a la vez y crear tus propios ejercicios y sesiones con los límites del plan.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Seguir una preparación con un plan adaptativo requiere EntrenaOP Pro.',
              ),
              TextButton(
                onPressed: _savingWelcome ? null : _hideWelcome,
                child: const Text('No volver a mostrar'),
              ),
            ],
          ),
        ),
      PreparationNextStepCard.preview(onExplore: widget.onSeePlan),
      OutlinedButton.icon(
        onPressed: widget.onExploreLibrary,
        icon: const Icon(Icons.library_books_outlined),
        label: const Text('Explorar Biblioteca'),
      ),
      HomeToolsSection(guestBase: widget.toolsPath),
      TextButton(
        onPressed: widget.onSignIn,
        child: const Text('Iniciar sesión'),
      ),
    ],
  );
}

class GuestPage extends StatelessWidget {
  const GuestPage({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const EntrenaWordmark(width: 148),
    ),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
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
