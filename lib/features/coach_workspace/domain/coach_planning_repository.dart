import 'coach_workspace_repository.dart';

import 'package:trainer_access/application/trainer_access.dart';
import 'package:trainer_access/application/trainer_assignment_changes.dart';
import 'package:trainer_access/application/trainer_appointments.dart';
import 'package:trainer_access/trainer_followup.dart';
import 'package:trainer_access/trainer_followup_codec.dart';
import 'package:workout_core/workout_template.dart';

class CoachLibrarySession {
  const CoachLibrarySession({
    required this.id,
    required this.name,
    required this.version,
    required this.isRunning,
    required this.createdAt,
  });
  final String id, name;
  final int version;
  final bool isRunning;
  final DateTime createdAt;
}

class CoachPrivateNotes {
  const CoachPrivateNotes({
    required this.notes,
    required this.goal,
    required this.revision,
    required this.canEdit,
  });
  final String notes, goal;
  final int revision;
  final bool canEdit;
}

class CoachExerciseReference {
  const CoachExerciseReference({
    required this.id,
    required this.name,
    required this.official,
    this.description = '',
    this.imageUrl,
    this.videoUrl,
    this.exerciseType,
    this.muscleGroups = const [],
    this.equipment = const [],
    this.current = true,
  });
  final String id, name, description;
  final bool official;
  final String? imageUrl, videoUrl;
  final String? exerciseType;
  final List<String> muscleGroups, equipment;
  final bool current;
}

/// Acciones móviles sobre los contratos profesionales de Trainer.
abstract interface class CoachPlanningRepository {
  Future<List<CoachExerciseReference>> exercises({required bool official});
  Future<List<WorkoutTemplate>> warmups();
  Future<String> saveSession(
    String operationId,
    CreatePersonalWorkoutInput input, {
    String? previousId,
  });
  Future<List<CoachLibrarySession>> sessions({CoachLibrarySession? before});
  Future<WorkoutTemplate> template(String id, {bool includeArchived = false});
  Future<TrainerClient> self();
  Future<void> assign({
    required String operationId,
    required String relationId,
    required String templateId,
    required DateTime date,
    required String note,
  });
  Future<List<Map<String, dynamic>>> schedule(String clientId, DateTime day);
  Future<void> withdraw(String assignmentId);
  Future<void> move(String operationId, CoachAssignment previous, DateTime day);
  Future<TrainerAssignmentChangeReview> previewAdaptation(
    CoachAssignment assignment,
    CreatePersonalWorkoutInput recipe,
  );
  Future<void> adapt(
    String operationId,
    CoachAssignment assignment,
    CreatePersonalWorkoutInput recipe,
    String fingerprint,
  );
  Future<CoachPrivateNotes> notes(String clientId);
  Future<void> saveNotes(
    String operationId,
    String clientId,
    CoachPrivateNotes previous,
    String notes,
    String goal,
  );
  TrainerAppointmentRepository get appointments;
  Future<List<TrainerFollowupFormVersion>> forms();
  Future<void> sendForm(
    String operationId,
    String relationId,
    String formId,
    DateTime dueDate,
  );
  Future<List<TrainerFormAssignment>> formAssignments(
    String clientId, {
    TrainerFormAssignment? before,
  });
  Future<TrainerFormAssignment> formSubmission(String id);
}
