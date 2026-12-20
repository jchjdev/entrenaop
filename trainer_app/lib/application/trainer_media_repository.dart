import 'package:workout_editor_ui/exercise_video_source.dart';

typedef TrainerMediaRow = Map<String, dynamic>;

abstract class TrainerMediaRepository {
  Future<List<TrainerMediaRow>> usage();
  Future<List<TrainerMediaRow>> list({TrainerMediaRow? before});
  ExerciseVideoSource source({TrainerMediaRow? resume});
  Future<List<TrainerMediaRow>> technique(String assignmentId);
  Future<void> feedback(
    String operation,
    String assetId,
    double second,
    String body,
  );
}
