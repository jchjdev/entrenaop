class FasPeriodicAssessmentEntry {
  const FasPeriodicAssessmentEntry({
    required this.id,
    required this.goalId,
    required this.scoringVersion,
    required this.completedAt,
    required this.category,
    required this.age,
    required this.isPreEffectiveReference,
    required this.marks,
    this.revisionId,
    this.scoringPolicy,
  });

  final String id;
  final String? revisionId;
  final String? scoringPolicy;
  final String? goalId;
  final String scoringVersion;
  final DateTime completedAt;
  final String category;
  final int age;
  final bool isPreEffectiveReference;
  final List<FasPeriodicAssessmentMark> marks;

  bool get meetsAllMinimums => marks.every((mark) => mark.meetsMinimum);
}

class FasPeriodicAssessmentMark {
  const FasPeriodicAssessmentMark({
    required this.testId,
    required this.testName,
    required this.unit,
    required this.value,
    required this.threshold,
    required this.meetsMinimum,
    this.points,
    this.scoredValue,
    this.betterDirection,
  });

  final String testId;
  final String testName;
  final String unit;
  final int value;
  final int threshold;
  final bool meetsMinimum;
  final int? points;
  final int? scoredValue;
  final String? betterDirection;
}

abstract class FasPeriodicAssessmentRepository {
  Future<List<FasPeriodicAssessmentEntry>> history({String? goalId});
  Future<String> save({
    String? goalId,
    required String category,
    required int age,
    required Map<String, int> marks,
    DateTime? completedAt,
  });
  Future<void> linkRecentToGoal({
    required String assessmentId,
    required String goalId,
  });
  Future<bool> deleteIndependent(String assessmentId);
}
