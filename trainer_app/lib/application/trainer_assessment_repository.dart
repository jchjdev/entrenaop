import 'package:workout_core/professional_assessment.dart';

abstract class TrainerAssessmentRepository {
  Future<List<ProfessionalAssessmentVersion>> list();
  Future<ProfessionalAssessmentVersion> get(String id);
  Future<List<ProfessionalAssessmentTest>> catalog();
  Future<String> save(
    String operationId,
    ProfessionalAssessmentVersion form, {
    String? previousId,
    int expectedRevision = 0,
  });
  Future<void> assign(
    String operationId,
    String relationId,
    String assessmentId,
    DateTime date,
  );
  Future<List<ProfessionalAssessmentDelivery>> deliveries(
    String clientId, {
    ProfessionalAssessmentDelivery? before,
  });
  Future<ProfessionalAssessmentDelivery> delivery(String id);
}
