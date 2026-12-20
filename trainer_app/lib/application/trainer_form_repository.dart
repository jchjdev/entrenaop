import 'package:trainer_access/trainer_followup.dart';
import 'package:trainer_access/trainer_followup_codec.dart';

abstract class TrainerFormRepository {
  Future<List<TrainerFollowupFormVersion>> list();
  Future<TrainerFollowupFormVersion> get(String id);
  Future<String> save(
    String operationId,
    TrainerFollowupFormVersion form, {
    String? previousId,
  });
  Future<void> assign(
    String operationId, {
    required String relationId,
    required String formId,
    required DateTime dueDate,
  });
  Future<List<TrainerFormAssignment>> assignments(
    String clientId, {
    TrainerFormAssignment? before,
  });
  Future<TrainerFormAssignment> assignment(String id);
}
