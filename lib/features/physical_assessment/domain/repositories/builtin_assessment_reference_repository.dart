import '../catalogs/fas_periodic_2027_reference.dart';
import '../catalogs/troop_assessment_reference.dart';

class BuiltinAssessmentReference {
  const BuiltinAssessmentReference({
    required this.id,
    required this.programId,
    required this.catalogVersion,
    required this.scoringVersion,
    required this.definition,
  });
  final String id, programId, catalogVersion, scoringVersion;
  final Map<String, dynamic> definition;

  FasPeriodic2027Reference asFas() {
    if (programId != 'fas_periodic_assessment' ||
        definition['version'] != scoringVersion) {
      throw const FormatException('Referencia FAS incompatible.');
    }
    return FasPeriodic2027Reference.fromPublished(
      definition,
      revisionId: id,
      catalogVersion: catalogVersion,
    );
  }

  TroopAssessmentReference asTroop() {
    if (programId != 'armed_forces_troop_entry') {
      throw const FormatException('Referencia de Tropa incompatible.');
    }
    return TroopAssessmentReference.fromPublished(
      revisionId: id,
      catalogVersion: catalogVersion,
      definition: definition,
    );
  }
}

abstract interface class BuiltinAssessmentReferenceRepository {
  Future<BuiltinAssessmentReference> load({
    required String programId,
    String? goalId,
    String? revisionId,
    String? scoringVersion,
  });

  Future<String> record({
    required String revisionId,
    String? goalId,
    required String category,
    int? age,
    String? milestone,
    required Map<String, int> marks,
    DateTime? completedAt,
  });
}
