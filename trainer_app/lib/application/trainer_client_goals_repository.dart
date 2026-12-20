import 'package:workout_core/professional_assessment.dart';
import 'package:workout_core/professional_opposition_goal.dart';

abstract class TrainerClientGoalsRepository {
  /// Un adaptador reconstruido para la misma cuenta no invalida un envío incierto.
  Object get scope => this;
  Future<ProfessionalOppositionGoal> get(String clientId);
  Future<List<ProfessionalAssessmentTest>> protocols();
  Future<int> save(
    String operationId,
    String clientId,
    int expectedRevision,
    ProfessionalOppositionGoalDraft draft,
  );
}
