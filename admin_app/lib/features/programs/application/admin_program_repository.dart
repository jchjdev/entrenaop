import 'package:workout_core/strength_exercise_catalog.dart';

class AdminPerformanceSetup {
  const AdminPerformanceSetup(this.profiles, this.bindings);
  final List<StrengthExerciseDefinition> profiles;
  final List<Map<String, dynamic>> bindings;
}

class AdminProgram {
  const AdminProgram({
    required this.id,
    required this.name,
    required this.kind,
    required this.enabled,
  });

  final String id;
  final String name;
  final String kind;
  final bool enabled;

  factory AdminProgram.fromJson(Map<String, dynamic> json) => AdminProgram(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: json['kind'] as String,
    enabled: json['enabled'] as bool,
  );
}

class AdminProgramTest {
  const AdminProgramTest({
    this.id = '',
    required this.code,
    required this.name,
    required this.unit,
    required this.betterDirection,
    required this.protocolNotes,
    required this.definitionVersion,
    this.category = 'both',
    this.groupCode = '',
    this.displayOrder = 1,
    this.markStep = 1,
    this.minAge = 0,
    this.maxAge = 120,
    this.maxAttempts = 1,
    this.retryPolicy = 'none',
    this.distanceMeters,
    this.measurementProtocol,
  });

  final String id;
  final String code;
  final String name;
  final String unit;
  final String betterDirection;
  final String protocolNotes;
  final int definitionVersion;
  final String category;
  final String groupCode;
  final int displayOrder;
  final double markStep;
  final int minAge;
  final int maxAge;
  final int maxAttempts;
  final String retryPolicy;
  final int? distanceMeters;
  final String? measurementProtocol;

  factory AdminProgramTest.fromJson(Map<String, dynamic> json) =>
      AdminProgramTest(
        id: json['id'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        unit: json['unit'] as String,
        betterDirection: json['better_direction'] as String,
        protocolNotes: json['protocol_notes'] as String,
        definitionVersion: json['definition_version'] as int,
        category: json['category'] as String,
        groupCode: json['group_code'] as String,
        displayOrder: json['display_order'] as int,
        markStep: (json['mark_step'] as num).toDouble(),
        minAge: json['min_age'] as int? ?? 0,
        maxAge: json['max_age'] as int? ?? 120,
        maxAttempts: json['max_attempts'] as int? ?? 1,
        retryPolicy: json['retry_policy'] as String? ?? 'none',
        distanceMeters: json['distance_meters'] as int?,
        measurementProtocol: json['measurement_protocol'] as String?,
      );
}

class AdminProgramTrainingModule {
  const AdminProgramTrainingModule({
    required this.testId,
    required this.moduleKey,
  });

  final String testId;
  final String moduleKey;

  factory AdminProgramTrainingModule.fromJson(Map<String, dynamic> json) =>
      AdminProgramTrainingModule(
        testId: json['test_id'] as String,
        moduleKey: json['module_key'] as String,
      );
}

class AdminProgramScoringRule {
  const AdminProgramScoringRule({
    required this.version,
    required this.sourceUrl,
    required this.sourceLabel,
    required this.aggregation,
    required this.maxPoints,
    required this.minEachPoints,
    required this.minAggregatePoints,
    this.scoringMode = 'points',
    this.ageReference = 'assessment_date',
    this.ageReferenceOn,
    this.stageLabel = 'Ingreso',
    this.effectiveOn,
    this.expiresOn,
  });

  final String version;
  final String sourceUrl;
  final String sourceLabel;
  final String aggregation;
  final double maxPoints;
  final double minEachPoints;
  final double minAggregatePoints;
  final String scoringMode;
  final String ageReference;
  final String? ageReferenceOn;
  final String stageLabel;
  final String? effectiveOn;
  final String? expiresOn;

  factory AdminProgramScoringRule.fromJson(Map<String, dynamic> json) =>
      AdminProgramScoringRule(
        version: json['scoring_version'] as String,
        sourceUrl: json['source_url'] as String,
        sourceLabel: json['source_label'] as String,
        aggregation: json['aggregation'] as String,
        maxPoints: (json['max_points'] as num).toDouble(),
        minEachPoints: (json['min_each_points'] as num).toDouble(),
        minAggregatePoints: (json['min_aggregate_points'] as num).toDouble(),
        scoringMode: json['scoring_mode'] as String? ?? 'points',
        ageReference: json['age_reference'] as String? ?? 'assessment_date',
        ageReferenceOn: json['age_reference_on'] as String?,
        stageLabel: json['stage_label'] as String? ?? 'Ingreso',
        effectiveOn: json['effective_on'] as String?,
        expiresOn: json['expires_on'] as String?,
      );
}

class AdminScoreBand {
  const AdminScoreBand({
    this.id = '',
    required this.category,
    this.minMark,
    this.maxMark,
    required this.points,
    this.minAge = 0,
    this.maxAge = 120,
  });

  final String id;
  final String category;
  final double? minMark;
  final double? maxMark;
  final double points;
  final int minAge;
  final int maxAge;

  factory AdminScoreBand.fromJson(Map<String, dynamic> json) => AdminScoreBand(
    id: json['id'] as String,
    category: json['category'] as String,
    minMark: (json['min_mark'] as num?)?.toDouble(),
    maxMark: (json['max_mark'] as num?)?.toDouble(),
    points: (json['points'] as num).toDouble(),
    minAge: json['min_age'] as int? ?? 0,
    maxAge: json['max_age'] as int? ?? 120,
  );
}

class AdminPassStandard {
  const AdminPassStandard({
    this.id = '',
    required this.category,
    required this.minAge,
    required this.maxAge,
    required this.threshold,
  });

  final String id;
  final String category;
  final int minAge;
  final int maxAge;
  final double threshold;

  factory AdminPassStandard.fromJson(Map<String, dynamic> json) =>
      AdminPassStandard(
        id: json['id'] as String,
        category: json['category'] as String,
        minAge: json['min_age'] as int,
        maxAge: json['max_age'] as int,
        threshold: (json['threshold'] as num).toDouble(),
      );
}

class AdminContextualResult {
  const AdminContextualResult({
    required this.passed,
    required this.age,
    required this.mode,
    required this.total,
    required this.details,
  });
  final bool passed;
  final int age;
  final String mode;
  final double? total;
  final List<AdminContextualDetail> details;

  factory AdminContextualResult.fromJson(Map<String, dynamic> json) =>
      AdminContextualResult(
        passed: json['passed'] as bool,
        age: json['age'] as int,
        mode: json['scoring_mode'] as String,
        total: (json['total'] as num?)?.toDouble(),
        details: [
          for (final row in json['details'] as List<dynamic>)
            AdminContextualDetail.fromJson(
              Map<String, dynamic>.from(row as Map),
            ),
        ],
      );
}

class AdminContextualDetail {
  const AdminContextualDetail({
    required this.name,
    required this.passed,
    required this.mark,
    this.points,
    this.minimumMark,
    this.margin,
  });
  final String name;
  final bool passed;
  final double? mark;
  final double? points;
  final double? minimumMark;
  final double? margin;

  factory AdminContextualDetail.fromJson(Map<String, dynamic> json) =>
      AdminContextualDetail(
        name: json['name'] as String,
        passed: json['passed'] as bool,
        mark: (json['mark'] as num?)?.toDouble(),
        points: (json['points'] as num?)?.toDouble(),
        minimumMark: (json['minimum_mark'] as num?)?.toDouble(),
        margin: (json['margin'] as num?)?.toDouble(),
      );
}

class AdminAttemptMark {
  const AdminAttemptMark({required this.testId, this.mark, this.attempts});

  final String testId;
  final double? mark;
  final List<AdminExerciseAttempt>? attempts;

  Map<String, dynamic> toJson() => {
    'test_id': testId,
    if (attempts == null) 'mark': mark,
    if (attempts != null)
      'attempts': [for (final attempt in attempts!) attempt.toJson()],
  };
}

class AdminExerciseAttempt {
  const AdminExerciseAttempt({required this.valid, this.mark});
  final bool valid;
  final double? mark;
  Map<String, dynamic> toJson() => {'valid': valid, if (valid) 'mark': mark};
}

class AdminAttemptPreview {
  const AdminAttemptPreview({
    required this.total,
    required this.passed,
    required this.eachPassed,
    required this.version,
    required this.details,
  });

  final double total;
  final bool passed;
  final bool eachPassed;
  final String version;
  final List<AdminAttemptDetail> details;

  factory AdminAttemptPreview.fromJson(Map<String, dynamic> json) =>
      AdminAttemptPreview(
        total: (json['total'] as num).toDouble(),
        passed: json['passed'] as bool,
        eachPassed: json['each_passed'] as bool,
        version: json['scoring_version'] as String,
        details: [
          for (final row in json['details'] as List<dynamic>)
            AdminAttemptDetail.fromJson(Map<String, dynamic>.from(row as Map)),
        ],
      );
}

class AdminAttemptDetail {
  const AdminAttemptDetail({
    required this.testId,
    required this.mark,
    required this.points,
  });

  final String testId;
  final double mark;
  final double points;

  factory AdminAttemptDetail.fromJson(Map<String, dynamic> json) =>
      AdminAttemptDetail(
        testId: json['test_id'] as String,
        mark: (json['mark'] as num).toDouble(),
        points: (json['points'] as num).toDouble(),
      );
}

abstract class AdminProgramRepository {
  Future<AdminPerformanceSetup> loadPerformanceSetup(String programId);
  Future<void> savePerformanceStrategy(
    String testId,
    Map<String, dynamic>? strategy,
  );
  Future<bool> hasAccess();
  Future<List<AdminProgram>> listPrograms();
  Future<void> renameProgram(
    String programId, {
    required String expectedName,
    required String name,
  });
  Future<void> createDraft({required String name, required String kind});
  Future<List<String>> assessmentIssues(String programId);
  Future<void> publishAssessment(String programId);
  Future<void> cloneAssessmentVersion(
    String programId,
    String name,
    String version,
  );
  Future<List<AdminProgramTest>> listTests(String programId);
  Future<void> createTest(String programId, AdminProgramTest test);
  Future<void> updateTest(AdminProgramTest test, {bool resetBands = false});
  Future<void> deleteTest(String testId);
  Future<List<AdminProgramTrainingModule>> listTrainingModules(
    String programId,
  );
  Future<void> setRunningTwoKilometreModule(
    String testId, {
    required bool enabled,
  });
  Future<AdminProgramScoringRule?> getScoringRule(String programId);
  Future<void> saveScoringRule(String programId, AdminProgramScoringRule rule);
  Future<List<AdminScoreBand>> listScoreBands(String testId);
  Future<void> addScoreBand(String testId, AdminScoreBand band);
  Future<void> updateScoreBand(String testId, AdminScoreBand band);
  Future<void> deleteScoreBand(String bandId);
  Future<void> importScoreBands(
    String testId,
    List<AdminScoreBand> bands, {
    required bool replace,
  });
  Future<List<AdminPassStandard>> listPassStandards(String testId);
  Future<void> savePassStandard(String testId, AdminPassStandard standard);
  Future<void> deletePassStandard(String standardId);
  Future<AdminContextualResult> previewContextualAttempt(
    String programId,
    String category,
    DateTime birthDate,
    DateTime assessedOn,
    DateTime? referenceOn,
    List<AdminAttemptMark> marks,
  );
  Future<AdminAttemptPreview> previewAttempt(
    String programId,
    String category,
    List<AdminAttemptMark> marks,
  );
}
