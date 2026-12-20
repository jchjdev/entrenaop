import 'package:workout_core/workout_result_review.dart';

import 'dart:math';

import 'package:workout_core/workout_template.dart';
import 'package:workout_editor_ui/workout_editor_exercise.dart';

import '../domain/trainer_assignment.dart';
export '../domain/trainer_assignment.dart';

typedef WorkoutJson = Map<String, dynamic>;

String trainerOperationId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class TrainerWorkout {
  TrainerWorkout.fromJson(WorkoutJson row)
    : id = row['id'] as String,
      name = row['name'] as String,
      version = row['version'] as int,
      isRunning = row['is_running'] == true,
      formats = List<String>.unmodifiable(
        (row['formats'] as List? ?? const []).cast<String>(),
      ),
      searchContent = List<String>.unmodifiable(
        (row['search_content'] as List? ?? const []).cast<String>(),
      ),
      createdAt = DateTime.parse(row['created_at'] as String);
  final String id, name;
  final int version;
  final bool isRunning;
  final List<String> formats, searchContent;
  final DateTime createdAt;
}

abstract class TrainerWorkoutRepository {
  Future<List<WorkoutTemplate>> warmups() async => [];
  Future<List<WorkoutTemplate>> privateWarmups() async => [];
  Future<List<TrainerWorkout>> workouts({
    TrainerWorkout? before,
    String query = '',
    bool? running,
    String? format,
  });
  Future<WorkoutTemplate?> template(String id);
  Future<List<WorkoutEditorExercise>> exercises({
    Set<String> retainedIds = const {},
  });
  Future<String> save(
    String operationId,
    CreatePersonalWorkoutInput input, {
    String? previousId,
  });
  Future<void> assign({
    required String id,
    required String relationId,
    required String templateId,
    required DateTime date,
    String? note,
  });
  Future<List<TrainerAssignment>> assignments(
    String clientId, {
    TrainerAssignment? before,
    TrainerAssignmentVisibility visibility = TrainerAssignmentVisibility.all,
  });
  Future<WorkoutJson?> result(String assignmentId);
  Future<void> cancel(String assignmentId);
  Future<void> changeLifecycle({
    required String operationId,
    required TrainerAssignment assignment,
    required TrainerAssignmentLifecycleAction action,
  });
}

/// Solo consulta pautas del alumno accesibles mediante el contrato profesional.
Future<ReviewHistoryPage> loadTrainerComparisonPage(
  TrainerWorkoutRepository repository,
  WorkoutJson current,
  Object? cursor,
) async {
  final clientId = current['user_id'] as String?;
  if (clientId == null) throw StateError('Falta la identidad del alumno.');
  final rows = await repository.assignments(
    clientId,
    before: cursor as TrainerAssignment?,
  );
  final snapshot = reviewSessionFromJson(current);
  final sessions = <ReviewSession>[];
  for (final assignment in rows) {
    if (assignment.templateId != snapshot.templateId ||
        assignment.version != snapshot.version ||
        assignment.executionId == snapshot.id ||
        !['completed', 'abandoned'].contains(assignment.status)) {
      continue;
    }
    final result = await repository.result(assignment.id);
    if (result == null || result['user_id'] != clientId) continue;
    final session = reviewSessionFromJson(result);
    if (snapshot.canCompare(session)) sessions.add(session);
  }
  return ReviewHistoryPage(
    sessions,
    nextCursor: rows.length == 50 ? rows.last : null,
  );
}
