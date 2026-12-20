import 'package:workout_core/exercise_draft.dart';
import 'package:workout_core/exercise_image.dart';

class TrainerExercise {
  TrainerExercise.fromJson(Map<String, dynamic> row, {this.official = false})
    : id = row['id'] as String,
      version = row['version'] as int,
      current = row['current'] == true,
      imagePath = row['image_path'] as String?,
      imageUrl = row['thumbnail_url'] as String?,
      draft = ExerciseDraft(
        name: row['name'] as String,
        description: row['description'] as String?,
        videoUrl: row['video_url'] as String?,
        muscleGroups: (row['muscle_groups'] as List).cast<String>(),
        equipment: (row['equipment'] as List).cast<String>(),
        difficulty: row['difficulty'] as String,
        exerciseType: row['exercise_type'] as String,
      );
  final String id;
  final int version;
  final bool current;
  final String? imagePath, imageUrl;
  final ExerciseDraft draft;
  final bool official;
}

class TrainerExerciseUsage {
  TrainerExerciseUsage.fromJson(Map<String, dynamic> row)
    : exercises = row['exercise_used'] as int,
      exerciseLimit = row['exercise_limit'] as int,
      images = row['image_used'] as int,
      imageLimit = row['image_limit'] as int;
  final int exercises, exerciseLimit, images, imageLimit;
}

abstract class TrainerExerciseRepository {
  Future<List<TrainerExercise>> list();
  Future<List<TrainerExercise>> officialCatalog();
  Future<TrainerExerciseUsage> usage();
  Future<String> save(
    String operationId,
    ExerciseFormSubmission<ExerciseDraft> submission, {
    TrainerExercise? previous,
  });
}
