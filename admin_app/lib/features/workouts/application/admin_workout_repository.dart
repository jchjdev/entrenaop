import 'package:workout_core/workout_template.dart';
import 'package:workout_editor_ui/program_session_catalog.dart';
export 'package:workout_editor_ui/program_session_catalog.dart'
    show ProgramSessionSummary, ProgramSessionUsage;

typedef AdminWorkoutSummary = ProgramSessionSummary;
typedef AdminWorkoutProgramUsage = ProgramSessionUsage;

class AdminExercise {
  const AdminExercise({
    required this.id,
    required this.name,
    this.muscleGroups = const [],
    this.equipment = const [],
    this.thumbnailUrl,
    this.exerciseType,
  });

  final String id;
  final String name;
  final List<String> muscleGroups;
  final List<String> equipment;
  final String? thumbnailUrl;
  final String? exerciseType;
}

abstract class AdminWorkoutRepository implements ProgramSessionCatalog {
  Future<List<WorkoutTemplate>> warmups() async => [];
  Future<List<AdminWorkoutSummary>> listForProgram(String programId);
  @override
  Future<List<AdminWorkoutSummary>> listGeneral();
  Future<List<AdminExercise>> listPublicExercises();
  @override
  Future<WorkoutTemplate?> getTemplateById(String templateId);
  Future<String> createDraft(
    String? programId,
    CreatePersonalWorkoutInput input, {
    bool showInLibrary = true,
  });
  @override
  Future<void> setLibraryVisibility(
    String templateId,
    bool value, {
    required bool expected,
  });
  Future<void> publishDraft(String templateId);
  Future<void> remove(String templateId);
  Future<String> revise(String templateId, CreatePersonalWorkoutInput input);
}

/// Consulta los metadatos ya usados por un trabajo sin ofrecerlos como nuevos.
abstract interface class AdminRetainedExerciseRepository {
  Future<List<AdminExercise>> listRetainedExercises(Set<String> ids);
}
