import 'package:trainer_access/published_warmup_catalog.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/repository_rpc.dart';
import 'package:workout_core/workout_draft_codec.dart';
import 'package:workout_core/workout_draft_validator.dart';
import 'package:workout_core/workout_template.dart';
import 'package:workout_core/workout_template_model.dart';
import 'package:workout_core/workout_template_query.dart';
import 'package:workout_editor_ui/exercise_catalog_filters.dart';
import 'package:workout_editor_ui/workout_editor_exercise.dart';

import 'trainer_exercise_repository.dart';
export 'domain/trainer_assignment.dart';
import 'application/trainer_workout_repository.dart';
export 'application/trainer_workout_repository.dart';

class SupabaseTrainerWorkoutRepository implements TrainerWorkoutRepository {
  const SupabaseTrainerWorkoutRepository(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  @override
  Future<List<WorkoutTemplate>> warmups() async {
    final catalogs = await Future.wait([
      privateWarmups(),
      SupabasePublishedWarmupCatalog(client, userId).load(),
    ]);
    return [...catalogs.first, ...catalogs.last];
  }

  @override
  Future<List<WorkoutTemplate>> privateWarmups() async {
    _identity();
    final result = <WorkoutTemplate>[];
    const pageSize = 50;
    for (var offset = 0; ; offset += pageSize) {
      final rows = await client
          .from('workout_templates')
          .select(workoutTemplateSelect)
          .eq('owner_user_id', userId)
          .eq('origin', 'coach')
          .eq('status', 'published')
          .eq('is_private_warmup', true)
          .isFilter('trashed_at', null)
          .order('id')
          .range(offset, offset + pageSize - 1);
      _identity();
      result.addAll(rows.map(WorkoutTemplateModel.fromJson));
      if (rows.length < pageSize) break;
    }
    return result
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  void _identity() {
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  Future<dynamic> _rpc(String name, WorkoutJson params) async {
    _identity();
    final value = await repositoryTrainerRpc(
      client,
      userId,
      name,
      params: params,
    );
    _identity();
    return value;
  }

  @override
  Future<List<TrainerWorkout>> workouts({
    TrainerWorkout? before,
    String query = '',
    bool? running,
    String? format,
  }) async {
    if (query.trim().isNotEmpty || running != null || format != null) {
      return (await _rpc('search_trainer_workouts', {
            'p_query': query.trim(),
            'p_running': running,
            'p_format': format,
            'p_before_at': before?.createdAt.toUtc().toIso8601String(),
            'p_before_id': before?.id,
          }) as List)
          .map((row) => TrainerWorkout.fromJson(WorkoutJson.from(row as Map)))
          .toList();
    }
    final rows = await _rpc('list_trainer_workouts', {
      'p_before_at': before?.createdAt.toUtc().toIso8601String(),
      'p_before_id': before?.id,
    }) as List;
    if (rows.isEmpty) return [];
    _identity();
    // Una sola lectura para la página autorizada, sin descargar las series ni
    // hacer una petición adicional por cada sesión para poder filtrarla.
    final details = await client
        .from('workout_templates')
        .select(
          'id,description,workout_blocks(name,format,workout_items(exercises(name)))',
        )
        .eq('owner_user_id', userId)
        .eq('origin', 'coach')
        .inFilter(
          'id',
          rows.map((row) => (row as Map)['id'] as String).toList(),
        );
    _identity();
    final byId = {for (final detail in details) detail['id']: detail};
    return rows.map((value) {
      final row = WorkoutJson.from(value as Map);
      final detail = byId[row['id']];
      if (detail == null) {
        throw StateError(
          'No se pudo leer el contenido de la sesión. Actualiza la biblioteca.',
        );
      }
      final blocks = (detail['workout_blocks'] as List).cast<Map>();
      return TrainerWorkout.fromJson({
        ...row,
        'formats': blocks.map((b) => b['format'] as String).toSet().toList(),
        'search_content': [
          if (detail['description'] case final String description) description,
          for (final block in blocks) ...[
            if (block['name'] case final String name) name,
            for (final item in (block['workout_items'] as List? ?? const []))
              if ((item as Map)['exercises'] case final Map exercise)
                if (exercise['name'] case final String name) name,
          ],
        ],
      });
    }).toList();
  }

  @override
  Future<WorkoutTemplate?> template(String id) async {
    _identity();
    final row = await client
        .from('workout_templates')
        .select(workoutTemplateSelect)
        .eq('id', id)
        .maybeSingle();
    _identity();
    return row == null ? null : WorkoutTemplateModel.fromJson(row);
  }

  @override
  Future<List<WorkoutEditorExercise>> exercises({
    Set<String> retainedIds = const {},
  }) async {
    final result = <WorkoutEditorExercise>[];
    final repository = SupabaseTrainerExerciseRepository(client, userId);
    final official = await repository.officialCatalog();
    result.addAll(
      official
          .where((e) => e.id != runningExerciseId)
          .map(
            (e) => WorkoutEditorExercise(
              id: e.id,
              name: e.draft.name,
              exerciseType: e.draft.exerciseType,
              muscleGroups: exerciseMuscleLabels(e.draft.muscleGroups),
              equipment: e.draft.equipment,
              thumbnailUrl: e.imageUrl,
              catalogScope: 'EntrenaOP',
            ),
          ),
    );
    final own = await repository.list();
    result.addAll(
      own
          .where((e) => e.current || retainedIds.contains(e.id))
          .map(
            (e) => WorkoutEditorExercise(
              id: e.id,
              name: e.current
                  ? e.draft.name
                  : '${e.draft.name} (versión ${e.version})',
              exerciseType: e.draft.exerciseType,
              muscleGroups: exerciseMuscleLabels(e.draft.muscleGroups),
              equipment: e.draft.equipment,
              thumbnailUrl: e.imageUrl,
              catalogScope: 'Míos',
            ),
          ),
    );
    final missing = retainedIds.difference(result.map((e) => e.id).toSet())
      ..remove(runningExerciseId);
    result.addAll(await repository.retainedForEditor(missing));
    return result;
  }

  @override
  Future<String> save(
    String operationId,
    CreatePersonalWorkoutInput input, {
    String? previousId,
  }) async {
    validateWorkoutDraft(input);
    return await _rpc('save_trainer_workout', {
      'p_operation_id': operationId,
      'p_payload': workoutDraftToJson(input),
      'p_previous_id': previousId,
    }) as String;
  }

  @override
  Future<void> assign({
    required String id,
    required String relationId,
    required String templateId,
    required DateTime date,
    String? note,
  }) async {
    await _rpc('assign_trainer_workout', {
      'p_id': id,
      'p_relation_id': relationId,
      'p_template_id': templateId,
      'p_date':
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'p_note': note,
    });
  }

  @override
  Future<List<TrainerAssignment>> assignments(
    String clientId, {
    TrainerAssignment? before,
    TrainerAssignmentVisibility visibility = TrainerAssignmentVisibility.all,
  }) async =>
      (await _rpc('list_trainer_assignments_filtered', {
            'p_expected_owner': userId,
            'p_visibility': visibility.name,
            'p_client_id': clientId,
            'p_before_at': before?.createdAt.toUtc().toIso8601String(),
            'p_before_id': before?.id,
          }) as List)
          .map((v) => TrainerAssignment.fromJson(WorkoutJson.from(v as Map)))
          .toList();
  @override
  Future<WorkoutJson?> result(String assignmentId) async {
    final row = await _rpc('get_trainer_assignment_result', {
      'p_id': assignmentId,
    });
    return row == null ? null : WorkoutJson.from(row as Map);
  }

  @override
  Future<void> cancel(String assignmentId) async {
    await _rpc('cancel_trainer_assignment', {'p_id': assignmentId});
  }

  @override
  Future<void> changeLifecycle({
    required String operationId,
    required TrainerAssignment assignment,
    required TrainerAssignmentLifecycleAction action,
  }) async {
    await _rpc('change_trainer_assignment_lifecycle', {
      'p_expected_owner': userId,
      'p_operation_id': operationId,
      'p_id': assignment.id,
      'p_revision': assignment.archiveRevision,
      'p_action': action.name,
    });
  }
}
