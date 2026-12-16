import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';

/// Composición de las secciones de gestión con un listado y acciones propias.
class TrainerCatalogPage extends StatelessWidget {
  const TrainerCatalogPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.refresh,
    required this.children,
    this.refreshLabel = 'Actualizar',
    this.actions = const [],
  });

  final String title, subtitle, refreshLabel;
  final VoidCallback? refresh;
  final List<Widget> children, actions;

  @override
  Widget build(BuildContext context) {
    final desktop = ProfessionalWorkspaceScope.isDesktop(context);
    final refreshButton = IconButton(
      tooltip: refreshLabel,
      onPressed: refresh,
      icon: const Icon(Icons.refresh),
    );
    return Scaffold(
      appBar: desktop
          ? null
          : AppBar(title: Text(title), actions: [refreshButton]),
      body: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (desktop)
                ProfessionalSectionHeader(
                  title: title,
                  subtitle: subtitle,
                  alignActionsEnd: true,
                  actions: [...actions, refreshButton],
                )
              else ...[
                Text(subtitle),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
                ],
              ],
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
