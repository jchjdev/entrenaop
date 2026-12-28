import 'package:flutter/material.dart';

import '../../workouts/domain/services/workout_start_plan.dart';
import '../../workouts/presentation/pages/workout_preparation_page.dart';
import '../domain/entities/scheduled_workout.dart';
import '../domain/entities/scheduled_workout_preview.dart';

typedef SchedulePreviewLoader = Future<ScheduledWorkoutPreview> Function(
  String id,
);

/// El atajo de la semana y la repetición leen la versión asignada, incluso
/// si la plantilla ya ha sido revisada por el preparador.
Future<WorkoutStartPlan?> prepareScheduledWorkout(
  BuildContext context,
  ScheduledWorkout item,
  SchedulePreviewLoader? getPreview,
) async {
  try {
    final preview = await getPreview?.call(item.id);
    if (!context.mounted || ModalRoute.isCurrentOf(context) == false) {
      return null;
    }
    if (preview != null &&
        preview.scheduled.id == item.id &&
        preview.scheduled.templateVersion == item.templateVersion &&
        !preview.proRequired) {
      return await prepareWorkout(context, preview.workout);
    }
  } catch (_) {
    if (!context.mounted) return null;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Vuelve a consultar la pauta antes de empezar.'),
    ),
  );
  return null;
}
