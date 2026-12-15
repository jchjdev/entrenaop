import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';

/// Cuenta y facturación también se abren antes de habilitar el panel.
class TrainerSettingsFrame extends StatelessWidget {
  const TrainerSettingsFrame({
    super.key,
    required this.sections,
    this.controller,
    this.onBack,
    this.headerActions = const [],
  });

  final List<Widget> Function(BuildContext context) sections;
  final ScrollController? controller;
  final VoidCallback? onBack;
  final List<Widget> headerActions;

  static const _contentWidth = 1200.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final desktop =
          constraints.maxWidth >= 900 &&
          MediaQuery.textScalerOf(context).scale(16) <= 24;
      final inset = desktop ? 32.0 : 20.0;
      return ProfessionalWorkspaceScope(
        desktop: desktop,
        child: ProfessionalAppearance(
          enabled: desktop,
          child: Builder(
            builder: (context) => Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _contentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: inset),
                          child: SizedBox(
                            height: 56,
                            child: Row(
                              children: [
                                if (onBack != null)
                                  IconButton(
                                    tooltip: 'Volver a mi cuenta',
                                    onPressed: onBack,
                                    icon: const Icon(Icons.arrow_back),
                                  ),
                                const EntrenaWordmark.adaptive(width: 132),
                                const Spacer(),
                                ...headerActions,
                                if (desktop) const ProfessionalThemeButton(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentWidth,
                          ),
                          child: ListView(
                            controller: controller,
                            padding: EdgeInsets.fromLTRB(inset, 28, inset, 32),
                            children: sections(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
