import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workout_core/workout_draft_codec.dart';
import 'package:workout_core/workout_draft_validator.dart';
import 'package:workout_core/workout_template.dart';

import 'authenticated_rpc.dart';
import 'trainer_appointments.dart';
import 'application/trainer_assignment_changes.dart';
export 'application/trainer_assignment_changes.dart';

class SupabaseTrainerAssignmentChanges {
  const SupabaseTrainerAssignmentChanges(this.client, this.owner);

  final SupabaseClient client;
  final String owner;

  Map<String, dynamic> _payload({
    required String id,
    required int revision,
    required DateTime date,
    String? note,
    CreatePersonalWorkoutInput? recipe,
  }) {
    if (recipe != null) validateWorkoutDraft(recipe);
    return {
      'p_id': id,
      'p_expected_revision': revision,
      'p_date': appointmentDay(date),
      'p_note': note,
      'p_recipe': recipe == null ? null : workoutDraftToJson(recipe),
    };
  }

  Future<TrainerAssignmentChangeReview> preview({
    required String id,
    required int revision,
    required DateTime date,
    String? note,
    CreatePersonalWorkoutInput? recipe,
  }) async {
    final result = await authenticatedTrainerRpc(
      client,
      owner,
      'preview_trainer_assignment_change',
      params: _payload(
        id: id,
        revision: revision,
        date: date,
        note: note,
        recipe: recipe,
      ),
    ) as Map;
    return (
      fingerprint: result['fingerprint'] as String,
      hasDateCoincidence: result['has_date_coincidence'] as bool,
    );
  }

  Future<void> apply({
    required String operationId,
    required String id,
    required int revision,
    required DateTime date,
    required String fingerprint,
    String? note,
    CreatePersonalWorkoutInput? recipe,
  }) async {
    await authenticatedTrainerRpc(
      client,
      owner,
      'change_trainer_assignment_reviewed',
      params: {
        ..._payload(
          id: id,
          revision: revision,
          date: date,
          note: note,
          recipe: recipe,
        ),
        'p_fingerprint': fingerprint,
        'p_operation_id': operationId,
      },
    );
  }
}
