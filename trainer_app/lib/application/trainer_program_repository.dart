import 'package:workout_core/guided_program.dart';
import 'package:workout_core/guided_program_codec.dart';
import 'package:workout_core/guided_program_composition.dart';
import 'package:workout_editor_ui/program_session_catalog.dart';
import 'package:workout_core/workout_template.dart';

import 'trainer_workout_repository.dart';

class TrainerProgram {
  TrainerProgram.fromJson(Map<String, dynamic> row)
    : program = guidedProgramFromJson(row),
      createdAt = DateTime.parse(row['created_at'] as String);
  final GuidedProgram program;
  final DateTime createdAt;
}

class TrainerProgramEntry {
  const TrainerProgramEntry(this.phase, this.session, this.date);
  final int phase, session;
  final DateTime date;
  Map<String, dynamic> toJson() => {
    'phase': phase,
    'session': session,
    'date':
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
  };
}

abstract class TrainerProgramRepository {
  Future<List<TrainerProgram>> programs({
    TrainerProgram? before,
    String query = '',
  });
  Future<GuidedProgram> program(String id);
  Future<String> save(
    String operationId,
    GuidedProgram program, {
    String? previousId,
  });
  Future<void> assign({
    required String id,
    required String relationId,
    required String programId,
    required List<TrainerProgramEntry> entries,
    String? note,
  });
}

abstract interface class TrainerProgramUpdates {
  Future<List<TrainerProgramUpdate>> previewUpdates(String programId);
  Future<({int updated, int skipped})> applyUpdates(
    String operationId,
    String programId,
    List<TrainerProgramUpdate> sessions,
  );
}

class TrainerProgramUpdate {
  TrainerProgramUpdate.fromJson(Map row)
    : id = row['id'] as String,
      clientId = row['client_id'] as String,
      clientName = row['client_name'] as String,
      date = DateTime.parse(row['scheduled_date'] as String),
      name = row['session_name'] as String,
      revision = row['revision'] as int,
      fromVersion = row['from_version'] as int,
      templateId = row['template_id'] as String?,
      toVersion = row['to_version'] as int?,
      reason = row['reason'] as String;

  final String id, clientId, clientName, name, reason;
  final DateTime date;
  final int revision, fromVersion;
  final String? templateId;
  final int? toVersion;
  bool get eligible => reason == 'eligible';

  Map<String, Object?> get selection => {
    'id': id,
    'revision': revision,
    'template_id': templateId,
  };
}

/// Adapta únicamente la biblioteca profesional al creador único de programas.
class TrainerProgramComposition
    implements GuidedProgramCompositionRepository, ProgramSessionCatalog {
  TrainerProgramComposition(this.repository, this.workouts, {this.original});
  final TrainerProgramRepository repository;
  final TrainerWorkoutRepository workouts;
  final GuidedProgram? original;
  final operationId = trainerOperationId();
  @override
  Future<List<GuidedProgramCategory>> categories() async => [];
  @override
  Future<List<GuidedWarmup>> warmups() async => [];
  @override
  Future<String> save(GuidedProgram program, {String? id}) =>
      repository.save(operationId, program, previousId: id);
  @override
  Future<WorkoutTemplate?> getTemplateById(String id) => workouts.template(id);
  @override
  Future<void> setLibraryVisibility(
    String id,
    bool value, {
    required bool expected,
  }) async => throw UnsupportedError('La biblioteca profesional es privada.');
  @override
  Future<List<ProgramSessionSummary>> listGeneral() async {
    final rows = <TrainerWorkout>[];
    while (true) {
      final next = await workouts.workouts(
        before: rows.isEmpty ? null : rows.last,
      );
      rows.addAll(next);
      if (next.length < 50) break;
    }
    final result = <String, ProgramSessionSummary>{
      for (final row in rows)
        row.id: ProgramSessionSummary(
          id: row.id,
          name: row.name,
          status: 'published',
          version: row.version,
          isRunning: row.isRunning,
          catalogScope: 'private',
          supportsAdjustableRest: false,
          showInLibrary: false,
        ),
    };
    // Una revisión mantiene las referencias antiguas aunque se haya revisado la
    // sesión suelta. No se cambia de versión por tener el mismo nombre/familia.
    for (final session
        in original?.phases.expand((p) => p.sessions) ?? <GuidedSession>[]) {
      if (result.containsKey(session.templateId)) continue;
      final template = await workouts.template(session.templateId);
      if (template != null) {
        result[template.id] = ProgramSessionSummary(
          id: template.id,
          name: template.name,
          status: 'published',
          version: template.version,
          isRunning: false,
          catalogScope: 'private',
          supportsAdjustableRest: false,
          showInLibrary: false,
        );
      }
    }
    return result.values.toList();
  }
}
