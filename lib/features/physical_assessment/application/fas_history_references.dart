import '../domain/catalogs/fas_periodic_2027_reference.dart';
import '../domain/repositories/builtin_assessment_reference_repository.dart';

/// Solo el asset exacto conocido puede sustituir una lectura histórica.
/// Los fallos de otras versiones dejan su tarjeta sin puntos, nunca recalculada.
Future<Map<String, FasPeriodic2027Reference>> loadFasHistoryReferences({
  required Iterable<String> versions,
  required Future<FasPeriodic2027Reference> Function() loadLegacyReference,
  BuiltinAssessmentReferenceRepository? repository,
  FasPeriodic2027Reference? explicitReference,
}) async {
  final result = <String, FasPeriodic2027Reference>{};
  if (explicitReference != null) {
    result[explicitReference.scoringVersion] = explicitReference;
  }
  await Future.wait(
    versions.toSet().map((version) async {
      if (result.containsKey(version)) return;
      if (version == FasPeriodic2027Reference.version) {
        result[version] = await loadLegacyReference();
      } else if (repository != null) {
        try {
          result[version] = (await repository.load(
            programId: 'fas_periodic_assessment',
            scoringVersion: version,
          )).asFas();
        } catch (_) {
          // Se conserva la medición y su versión aunque no se puedan leer puntos.
        }
      }
    }),
  );
  return result;
}
