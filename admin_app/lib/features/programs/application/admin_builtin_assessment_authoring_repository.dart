import 'dart:convert';

Map<String, dynamic> copyBuiltinDefinition(Map<String, dynamic> value) =>
    Map<String, dynamic>.from(jsonDecode(jsonEncode(value)) as Map);

class AdminBuiltinAssessmentRevision {
  const AdminBuiltinAssessmentRevision({
    required this.id,
    required this.programId,
    required this.revision,
    required this.status,
    required this.definition,
    required this.catalogVersion,
    required this.scoringVersion,
    required this.editVersion,
    required this.changeReason,
    this.baseId,
    this.createdAt,
    this.publishedAt,
  });

  final String id, programId, status, catalogVersion, scoringVersion;
  final String changeReason;
  final String? baseId, createdAt, publishedAt;
  final int revision, editVersion;
  final Map<String, dynamic> definition;
  bool get isDraft => status == 'draft';
  bool get isFas => programId == 'fas_periodic_assessment';

  factory AdminBuiltinAssessmentRevision.fromJson(Map<String, dynamic> row) =>
      AdminBuiltinAssessmentRevision(
        id: row['id'] as String,
        programId: row['program_id'] as String,
        revision: (row['revision'] as num).toInt(),
        status: row['status'] as String,
        definition: copyBuiltinDefinition(
          Map<String, dynamic>.from(row['definition'] as Map),
        ),
        catalogVersion: row['catalog_version'] as String,
        scoringVersion: row['scoring_version'] as String,
        editVersion: (row['edit_version'] as num).toInt(),
        changeReason: row['change_reason'] as String? ?? '',
        baseId: row['base_id'] as String?,
        createdAt: row['created_at'] as String?,
        publishedAt: row['published_at'] as String?,
      );
}

class AdminBuiltinAssessmentWorkspace {
  const AdminBuiltinAssessmentWorkspace({
    required this.revisions,
    this.currentRevisionId,
  });
  final List<AdminBuiltinAssessmentRevision> revisions;
  final String? currentRevisionId;
  factory AdminBuiltinAssessmentWorkspace.fromJson(Map<String, dynamic> row) =>
      AdminBuiltinAssessmentWorkspace(
        revisions: (row['revisions'] as List)
            .map(
              (item) => AdminBuiltinAssessmentRevision.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        currentRevisionId: row['current_revision_id'] as String?,
      );
}

class AdminBuiltinAssessmentReview {
  const AdminBuiltinAssessmentReview({
    required this.issues,
    required this.warnings,
    required this.changeCount,
    required this.existingGoalsPreserved,
  });
  final List<String> issues, warnings;
  final int changeCount, existingGoalsPreserved;
  factory AdminBuiltinAssessmentReview.fromJson(Map<String, dynamic> row) =>
      AdminBuiltinAssessmentReview(
        issues: (row['issues'] as List).cast<String>(),
        warnings: (row['warnings'] as List).cast<String>(),
        changeCount: (row['change_count'] as num).toInt(),
        existingGoalsPreserved: (row['existing_goals_preserved'] as num)
            .toInt(),
      );
}

abstract interface class AdminBuiltinAssessmentAuthoringRepository {
  Future<AdminBuiltinAssessmentWorkspace> workspace(String programId);
  Future<AdminBuiltinAssessmentRevision> createRevision({
    required String programId,
    required String baseId,
    required String requestId,
  });
  Future<AdminBuiltinAssessmentRevision> save({
    required AdminBuiltinAssessmentRevision revision,
    required Map<String, dynamic> definition,
    required String changeReason,
  });
  Future<AdminBuiltinAssessmentReview> review(String revisionId);
  Future<Map<String, dynamic>> preview({
    required String revisionId,
    required String category,
    required List<Map<String, dynamic>> marks,
    int? age,
    String? milestone,
  });
  Future<AdminBuiltinAssessmentRevision> publish(
    AdminBuiltinAssessmentRevision revision,
  );
  Future<AdminBuiltinAssessmentRevision> withdraw(
    AdminBuiltinAssessmentRevision revision,
  );
}
