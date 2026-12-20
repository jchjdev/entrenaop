import 'package:workout_core/workout_template.dart';

import 'trainer_workout_repository.dart';

class TrainerAssignmentContext {
  TrainerAssignmentContext.fromJson(WorkoutJson row)
    : assignment = TrainerAssignment.fromJson(row),
      clientId = row['client_id'] as String,
      clientName = row['client_name'] as String,
      relationId = row['relation_id'] as String;
  final TrainerAssignment assignment;
  final String clientId, clientName, relationId;
}

class TrainerReviewItem {
  TrainerReviewItem.fromJson(WorkoutJson row)
    : assignment = TrainerAssignment.fromJson(row),
      clientId = row['client_id'] as String,
      clientName = row['client_name'] as String,
      changedAt = DateTime.parse(row['result_changed_at'] as String);
  final TrainerAssignment assignment;
  final String clientId, clientName;
  final DateTime changedAt;
}

class TrainerAssignmentChangePreview {
  const TrainerAssignmentChangePreview({
    required this.fingerprint,
    required this.hasDateCoincidence,
  });
  final String fingerprint;
  final bool hasDateCoincidence;
}

abstract class TrainerOperationsRepository {
  Future<TrainerAssignmentContext> assignment(String id);
  Future<void> change({
    required String operationId,
    required TrainerAssignment assignment,
    required DateTime date,
    required String fingerprint,
    String? note,
    CreatePersonalWorkoutInput? recipe,
  });
  Future<TrainerAssignmentChangePreview> previewChange({
    required TrainerAssignment assignment,
    required DateTime date,
    String? note,
    CreatePersonalWorkoutInput? recipe,
  });
  Future<List<TrainerReviewItem>> reviews({TrainerReviewItem? before});
  Future<void> markReviewed({
    required String operationId,
    required String assignmentId,
    required int resultRevision,
    String? privateNote,
  });
}
