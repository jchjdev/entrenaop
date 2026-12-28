import 'package:entrenaop/features/workout_schedule/domain/entities/scheduled_workout_preview.dart';
import 'package:entrenaop/features/workout_schedule/domain/entities/scheduled_workout.dart';
import 'package:entrenaop/features/workouts/domain/entities/workout_template.dart';

ScheduledWorkoutPreview assignedPreview(ScheduledWorkout item) =>
    ScheduledWorkoutPreview(
      scheduled: item,
      revision: 'fixture',
      workout: WorkoutTemplate(
        id: item.templateId,
        name: item.templateName,
        version: item.templateVersion,
        description: null,
        estimatedDurationMinutes: 15,
        blocks: const [
          WorkoutBlock(
            id: 'force',
            name: 'Fuerza',
            format: WorkoutBlockFormat.straightSets,
            rounds: 1,
            restAfterSeconds: 0,
            items: [
              WorkoutItem(
                id: 'bench',
                exerciseId: 'press',
                exerciseName: 'Press banca',
                sets: [
                  WorkoutSet(
                    id: 'one',
                    order: 0,
                    targetReps: 10,
                    restAfterSeconds: 0,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
