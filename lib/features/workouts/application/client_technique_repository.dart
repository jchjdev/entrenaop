import 'package:workout_editor_ui/exercise_video_source.dart';

typedef ClientTechniqueClip = Map<String, dynamic>;

class ClientTechniqueContext {
  const ClientTechniqueContext({
    required this.assignmentId,
    required this.executionId,
    required this.canUpload,
    required this.sourceLimit,
    required this.durationLimit,
  });

  final String assignmentId, executionId;
  final bool canUpload;
  final int sourceLimit, durationLimit;
}

abstract class ClientTechniqueRepository {
  Future<ClientTechniqueContext?> context(String executionId);
  Future<List<ClientTechniqueClip>> clips(String assignmentId);
  ExerciseVideoSource uploader(
    ClientTechniqueContext context, {
    String? executionSetId,
    ClientTechniqueClip? resume,
  });
  Future<void> setShared(String operation, String clipId, bool shared);
  Future<void> check(String clipId);
}
