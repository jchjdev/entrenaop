import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/repository_rpc.dart';

import '../application/admin_builtin_assessment_authoring_repository.dart';
export '../application/admin_builtin_assessment_authoring_repository.dart';

class SupabaseAdminBuiltinAssessmentAuthoringRepository
    implements AdminBuiltinAssessmentAuthoringRepository {
  const SupabaseAdminBuiltinAssessmentAuthoringRepository(this.client);
  final SupabaseClient client;

  Future<Map<String, dynamic>> _call(
    String operation,
    Map<String, dynamic> parameters,
  ) async => Map<String, dynamic>.from(
    await repositoryRpc(
      client,
      'admin_builtin_assessment_$operation',
      params: parameters,
    ) as Map,
  );

  @override
  Future<AdminBuiltinAssessmentWorkspace> workspace(String programId) async =>
      AdminBuiltinAssessmentWorkspace.fromJson(
        await _call('workspace', {'p_program_id': programId}),
      );

  @override
  Future<AdminBuiltinAssessmentRevision> createRevision({
    required String programId,
    required String baseId,
    required String requestId,
  }) async => AdminBuiltinAssessmentRevision.fromJson(
    await _call('create_revision', {
      'p_program_id': programId,
      'p_base_id': baseId,
      'p_request_id': requestId,
    }),
  );

  @override
  Future<AdminBuiltinAssessmentRevision> save({
    required AdminBuiltinAssessmentRevision revision,
    required Map<String, dynamic> definition,
    required String changeReason,
  }) async => AdminBuiltinAssessmentRevision.fromJson(
    await _call('save', {
      'p_revision_id': revision.id,
      'p_expected_edit_version': revision.editVersion,
      'p_definition': definition,
      'p_change_reason': changeReason,
    }),
  );

  @override
  Future<AdminBuiltinAssessmentReview> review(String revisionId) async =>
      AdminBuiltinAssessmentReview.fromJson(
        await _call('review', {'p_revision_id': revisionId}),
      );

  @override
  Future<Map<String, dynamic>> preview({
    required String revisionId,
    required String category,
    required List<Map<String, dynamic>> marks,
    int? age,
    String? milestone,
  }) => _call('preview', {
    'p_revision_id': revisionId,
    'p_category': category,
    'p_age': age,
    'p_milestone': milestone,
    'p_marks': marks,
  });

  Future<AdminBuiltinAssessmentRevision> _transition(
    String operation,
    AdminBuiltinAssessmentRevision revision,
  ) async => AdminBuiltinAssessmentRevision.fromJson(
    await _call(operation, {
      'p_revision_id': revision.id,
      'p_expected_edit_version': revision.editVersion,
    }),
  );

  @override
  Future<AdminBuiltinAssessmentRevision> publish(
    AdminBuiltinAssessmentRevision revision,
  ) => _transition('publish', revision);

  @override
  Future<AdminBuiltinAssessmentRevision> withdraw(
    AdminBuiltinAssessmentRevision revision,
  ) => _transition('withdraw', revision);
}
