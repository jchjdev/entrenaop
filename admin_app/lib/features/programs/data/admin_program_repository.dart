import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workout_core/strength_exercise_catalog_codec.dart';

import '../application/admin_program_repository.dart';
export '../application/admin_program_repository.dart';

class SupabaseAdminProgramRepository implements AdminProgramRepository {
  SupabaseAdminProgramRepository(this._client);

  final SupabaseClient _client;
  @override
  Future<AdminPerformanceSetup> loadPerformanceSetup(String programId) async {
    final profiles = await _client
        .from('exercise_training_profiles')
        .select('definition_version,definition');
    final bindings = await _client
        .from('program_test_training_bindings')
        .select()
        .eq('program_id', programId);
    return AdminPerformanceSetup(
      profiles
          .map(
            (p) => StrengthExerciseCatalogCodec.decodeDefinition(
              Map<String, dynamic>.from(p['definition'] as Map),
              definitionVersion: p['definition_version'] as int,
            ),
          )
          .toList(),
      bindings.map((r) => Map<String, dynamic>.from(r)).toList(),
    );
  }

  @override
  Future<void> savePerformanceStrategy(
    String testId,
    Map<String, dynamic>? strategy,
  ) async {
    await _client.rpc(
      'set_admin_performance_strategy',
      params: {
        'p_test_id': testId,
        'p_code': strategy?['profile_code'],
        'p_version': strategy?['profile_version'],
        'p_measurement': strategy?['measurement_mode'],
        'p_review_note': strategy?['review_note'] ?? '',
        'p_parameters': strategy?['training_parameters'] ?? <String, dynamic>{},
      },
    );
  }

  @override
  Future<bool> hasAccess() async =>
      await _client.rpc('is_admin') as bool? ?? false;

  @override
  Future<List<AdminProgram>> listPrograms() async {
    final rows = await _client
        .from('preparation_programs')
        .select('id,name,kind,enabled')
        .order('name');
    return rows.map(AdminProgram.fromJson).toList();
  }

  @override
  Future<void> renameProgram(
    String programId, {
    required String expectedName,
    required String name,
  }) async {
    await _client.rpc(
      'admin_rename_preparation_program',
      params: {
        'p_program_id': programId,
        'p_expected_name': expectedName,
        'p_name': name,
      },
    );
  }

  @override
  Future<void> createDraft({required String name, required String kind}) async {
    await _client.rpc(
      'create_admin_preparation_program',
      params: {'p_name': name, 'p_kind': kind},
    );
  }

  @override
  Future<List<String>> assessmentIssues(String programId) async {
    final result = await _client.rpc(
      'admin_program_assessment_issues_v3',
      params: {'p_program_id': programId},
    );
    return [for (final item in result as List<dynamic>) item as String];
  }

  @override
  Future<void> publishAssessment(String programId) async {
    await _client.rpc(
      'publish_admin_program_assessment',
      params: {'p_program_id': programId},
    );
  }

  @override
  Future<void> cloneAssessmentVersion(
    String programId,
    String name,
    String version,
  ) async {
    await _client.rpc(
      'clone_admin_program_assessment_version_v2',
      params: {
        'p_source_program_id': programId,
        'p_name': name,
        'p_scoring_version': version,
      },
    );
  }

  @override
  Future<List<AdminProgramTest>> listTests(String programId) async {
    final rows = await _client
        .from('program_assessment_tests')
        .select(
          'id,code,name,unit,better_direction,protocol_notes,definition_version,category,group_code,display_order,mark_step,min_age,max_age,max_attempts,retry_policy,distance_meters,measurement_protocol',
        )
        .eq('program_id', programId)
        .order('display_order')
        .order('category');
    return rows.map(AdminProgramTest.fromJson).toList();
  }

  @override
  Future<void> createTest(String programId, AdminProgramTest test) async {
    await _client.rpc(
      'create_admin_program_assessment_test_v5',
      params: {
        'p_program_id': programId,
        'p_code': test.code,
        'p_name': test.name,
        'p_unit': test.unit,
        'p_better_direction': test.betterDirection,
        'p_protocol_notes': test.protocolNotes,
        'p_category': test.category,
        'p_group_code': test.groupCode,
        'p_display_order': test.displayOrder,
        'p_mark_step': test.markStep,
        'p_min_age': test.minAge,
        'p_max_age': test.maxAge,
        'p_max_attempts': test.maxAttempts,
        'p_retry_policy': test.retryPolicy,
        'p_distance_meters': test.distanceMeters,
        'p_measurement_protocol': test.measurementProtocol,
      },
    );
  }

  @override
  Future<void> updateTest(
    AdminProgramTest test, {
    bool resetBands = false,
  }) async {
    await _client.rpc(
      'update_admin_program_assessment_test_v5',
      params: {
        'p_test_id': test.id,
        'p_name': test.name,
        'p_unit': test.unit,
        'p_better_direction': test.betterDirection,
        'p_protocol_notes': test.protocolNotes,
        'p_category': test.category,
        'p_display_order': test.displayOrder,
        'p_mark_step': test.markStep,
        'p_min_age': test.minAge,
        'p_max_age': test.maxAge,
        'p_max_attempts': test.maxAttempts,
        'p_retry_policy': test.retryPolicy,
        'p_distance_meters': test.distanceMeters,
        'p_measurement_protocol': test.measurementProtocol,
        'p_reset_bands': resetBands,
      },
    );
  }

  @override
  Future<void> deleteTest(String testId) async {
    await _client.rpc(
      'delete_admin_program_assessment_test',
      params: {'p_test_id': testId},
    );
  }

  @override
  Future<List<AdminProgramTrainingModule>> listTrainingModules(
    String programId,
  ) async {
    final rows = await _client
        .from('program_training_modules')
        .select('test_id,module_key')
        .eq('program_id', programId);
    return rows.map(AdminProgramTrainingModule.fromJson).toList();
  }

  @override
  Future<void> setRunningTwoKilometreModule(
    String testId, {
    required bool enabled,
  }) async {
    await _client.rpc(
      'set_admin_program_training_module',
      params: {
        'p_test_id': testId,
        'p_module_key': enabled ? 'running_2000m_v1' : null,
      },
    );
  }

  @override
  Future<AdminProgramScoringRule?> getScoringRule(String programId) async {
    final row = await _client
        .from('program_assessment_scoring_rules')
        .select(
          'scoring_version,source_url,source_label,aggregation,max_points,min_each_points,min_aggregate_points,scoring_mode,age_reference,age_reference_on,stage_label,effective_on,expires_on',
        )
        .eq('program_id', programId)
        .maybeSingle();
    return row == null ? null : AdminProgramScoringRule.fromJson(row);
  }

  @override
  Future<void> saveScoringRule(
    String programId,
    AdminProgramScoringRule rule,
  ) async {
    await _client.rpc(
      'save_admin_program_scoring_rule_v3',
      params: {
        'p_program_id': programId,
        'p_scoring_version': rule.version,
        'p_source_url': rule.sourceUrl,
        'p_source_label': rule.sourceLabel,
        'p_aggregation': rule.aggregation,
        'p_max_points': rule.maxPoints,
        'p_min_each_points': rule.minEachPoints,
        'p_min_aggregate_points': rule.minAggregatePoints,
        'p_scoring_mode': rule.scoringMode,
        'p_age_reference': rule.ageReference,
        'p_age_reference_on': rule.ageReferenceOn,
        'p_stage_label': rule.stageLabel,
        'p_effective_on': rule.effectiveOn,
        'p_expires_on': rule.expiresOn,
      },
    );
  }

  @override
  Future<List<AdminScoreBand>> listScoreBands(String testId) async {
    final rows = await _client
        .from('program_assessment_score_bands')
        .select('id,category,min_mark,max_mark,points,min_age,max_age')
        .eq('test_id', testId)
        .order('category')
        .order('points');
    return rows.map(AdminScoreBand.fromJson).toList();
  }

  @override
  Future<void> addScoreBand(String testId, AdminScoreBand band) async {
    await _client.rpc(
      'save_admin_program_score_band_v2',
      params: {
        'p_test_id': testId,
        'p_category': band.category,
        'p_min_mark': band.minMark,
        'p_max_mark': band.maxMark,
        'p_points': band.points,
        'p_band_id': null,
        'p_min_age': band.minAge,
        'p_max_age': band.maxAge,
      },
    );
  }

  @override
  Future<void> updateScoreBand(String testId, AdminScoreBand band) async {
    await _client.rpc(
      'save_admin_program_score_band_v2',
      params: {
        'p_test_id': testId,
        'p_band_id': band.id,
        'p_category': band.category,
        'p_min_mark': band.minMark,
        'p_max_mark': band.maxMark,
        'p_points': band.points,
        'p_min_age': band.minAge,
        'p_max_age': band.maxAge,
      },
    );
  }

  @override
  Future<void> deleteScoreBand(String bandId) async {
    await _client.rpc(
      'delete_admin_program_score_band',
      params: {'p_band_id': bandId},
    );
  }

  @override
  Future<void> importScoreBands(
    String testId,
    List<AdminScoreBand> bands, {
    required bool replace,
  }) async {
    await _client.rpc(
      'import_admin_program_score_bands',
      params: {
        'p_test_id': testId,
        'p_replace': replace,
        'p_rows': [
          for (final band in bands)
            {
              'category': band.category,
              'min_age': band.minAge,
              'max_age': band.maxAge,
              'min_mark': band.minMark,
              'max_mark': band.maxMark,
              'points': band.points,
            },
        ],
      },
    );
  }

  @override
  Future<List<AdminPassStandard>> listPassStandards(String testId) async {
    final rows = await _client
        .from('program_assessment_pass_standards')
        .select('id,category,min_age,max_age,threshold')
        .eq('test_id', testId)
        .order('category')
        .order('min_age');
    return rows.map(AdminPassStandard.fromJson).toList();
  }

  @override
  Future<void> savePassStandard(
    String testId,
    AdminPassStandard standard,
  ) async {
    await _client.rpc(
      'save_admin_program_pass_standard',
      params: {
        'p_test_id': testId,
        'p_standard_id': standard.id.isEmpty ? null : standard.id,
        'p_category': standard.category,
        'p_min_age': standard.minAge,
        'p_max_age': standard.maxAge,
        'p_threshold': standard.threshold,
      },
    );
  }

  @override
  Future<void> deletePassStandard(String standardId) async {
    await _client.rpc(
      'delete_admin_program_pass_standard',
      params: {'p_standard_id': standardId},
    );
  }

  @override
  Future<AdminContextualResult> previewContextualAttempt(
    String programId,
    String category,
    DateTime birthDate,
    DateTime assessedOn,
    DateTime? referenceOn,
    List<AdminAttemptMark> marks,
  ) async {
    String date(DateTime value) =>
        '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
    final result = await _client.rpc(
      'preview_program_assessment_attempt_v3',
      params: {
        'p_program_id': programId,
        'p_category': category,
        'p_birth_date': date(birthDate),
        'p_assessed_on': date(assessedOn),
        'p_reference_on': referenceOn == null ? null : date(referenceOn),
        'p_marks': [for (final mark in marks) mark.toJson()],
      },
    );
    return AdminContextualResult.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  @override
  Future<AdminAttemptPreview> previewAttempt(
    String programId,
    String category,
    List<AdminAttemptMark> marks,
  ) async {
    final result = await _client.rpc(
      'preview_program_assessment_attempt',
      params: {
        'p_program_id': programId,
        'p_category': category,
        'p_marks': [
          for (final mark in marks) {'test_id': mark.testId, 'mark': mark.mark},
        ],
      },
    );
    return AdminAttemptPreview.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }
}
