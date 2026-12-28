import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/platform/screen_awake.dart';
import '../../domain/entities/workout_template.dart';
import '../../domain/services/workout_cue_service.dart';
import '../../domain/services/workout_start_plan.dart';
import '../widgets/workout_block_overview.dart';
import '../widgets/workout_cue_settings_button.dart';

/// La preparación es una ruta temporal. Volver o cerrar la app solo pierde
/// esta selección en memoria. El llamante inicia la sesión al recibir el plan.
Future<WorkoutStartPlan?> prepareWorkout(
  BuildContext context,
  WorkoutTemplate template, {
  bool withPhone = false,
  WorkoutCueService? cues,
  bool omitWarmup = false,
  int? restSeconds,
}) async {
  final sets = preparationSets(
    template,
    omitWarmup: omitWarmup,
    restSeconds: restSeconds,
  );
  if (sets.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Esta sesión no tiene ejercicios disponibles.'),
      ),
    );
    return null;
  }
  final cueService = cues ?? context.read<WorkoutCueService?>();
  var keepScreenAwake = false;
  var submitted = false;
  return Navigator.of(context).push<WorkoutStartPlan>(
    MaterialPageRoute(
      settings: const RouteSettings(name: 'workout-preparation'),
      builder: (page) => Scaffold(
        appBar: AppBar(
          title: const Text('Antes de empezar'),
          leading: BackButton(onPressed: () => Navigator.of(page).maybePop()),
        ),
        body: SafeArea(
          child: WorkoutPreparation(
            name: template.name,
            sets: sets,
            settings: Column(
              children: [
                if (cueService != null)
                  WorkoutCueSettingsButton(
                    cueService: cueService,
                    showLabel: true,
                  ),
                if (ScreenAwake.supported &&
                    sets.first.blockFormat != WorkoutBlockFormat.running)
                  StatefulBuilder(
                    builder: (_, update) => SwitchListTile(
                      title: const Text('Mantener pantalla encendida'),
                      value: keepScreenAwake,
                      onChanged: (value) =>
                          update(() => keepScreenAwake = value),
                    ),
                  ),
              ],
            ),
            onStart: (manual, {rests = const {}}) {
              if (submitted || ModalRoute.isCurrentOf(page) != true) return;
              submitted = true;
              Navigator.of(page).pop(
                WorkoutStartPlan(
                  sets: sets,
                  manualBlocks: manual,
                  rests: rests,
                  screenAwake: keepScreenAwake,
                  withPhone: withPhone,
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
