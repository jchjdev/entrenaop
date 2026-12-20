import 'package:supabase_flutter/supabase_flutter.dart';

import '../application/program_assessment_repository.dart';
export '../application/program_assessment_repository.dart';

class SupabaseProgramAssessmentRepository
    implements ProgramAssessmentRepository {
  const SupabaseProgramAssessmentRepository(this._client);
  final SupabaseClient _client;

  String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Future<ProgramAssessmentRule> rule(String programId) async {
    final row = await _client
        .from('program_assessment_scoring_rules')
        .select(
          'scoring_mode,scoring_version,stage_label,age_reference,age_reference_on',
        )
        .eq('program_id', programId)
        .single();
    return ProgramAssessmentRule.fromJson(row);
  }

  @override
  Future<ProgramAssessmentContext> contextFor(
    String programId,
    String category,
    DateTime birthDate,
    DateTime assessedOn,
    DateTime? referenceOn,
  ) async {
    final result = await _client.rpc(
      'resolve_program_assessment_tests_v3',
      params: {
        'p_program_id': programId,
        'p_category': category,
        'p_birth_date': _date(birthDate),
        'p_assessed_on': _date(assessedOn),
        'p_reference_on': referenceOn == null ? null : _date(referenceOn),
      },
    );
    return ProgramAssessmentContext.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  @override
  Future<ProgramAssessmentResult> preview(
    String programId,
    String category,
    DateTime birthDate,
    DateTime assessedOn,
    DateTime? referenceOn,
    List<AssessmentMarkInput> marks,
  ) async {
    final result = await _client.rpc(
      'preview_program_assessment_attempt_v3',
      params: {
        'p_program_id': programId,
        'p_category': category,
        'p_birth_date': _date(birthDate),
        'p_assessed_on': _date(assessedOn),
        'p_reference_on': referenceOn == null ? null : _date(referenceOn),
        'p_marks': [for (final mark in marks) mark.toJson()],
      },
    );
    return ProgramAssessmentResult.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  @override
  Future<void> save(
    String goalId,
    String category,
    DateTime birthDate,
    DateTime assessedOn,
    List<AssessmentMarkInput> marks,
  ) async {
    await _client.rpc(
      'save_program_assessment_attempt',
      params: {
        'p_goal_id': goalId,
        'p_category': category,
        'p_birth_date': _date(birthDate),
        'p_assessed_on': _date(assessedOn),
        'p_marks': [for (final mark in marks) mark.toJson()],
      },
    );
  }

  @override
  Future<List<ProgramAssessmentAttempt>> history(String goalId) async {
    final rows = await _client
        .from('program_assessment_attempts')
        .select('id,assessed_on,category,marks,result')
        .eq('preparation_goal_id', goalId)
        .order('assessed_on', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(ProgramAssessmentAttempt.fromJson).toList();
  }
}
