import 'package:workout_core/exercise_draft.dart';
import 'package:workout_core/exercise_image.dart';
import 'package:workout_core/strength_exercise_catalog.dart';
import 'package:workout_core/strength_exercise_catalog_codec.dart';

class AdminCatalogExercise {
  const AdminCatalogExercise({
    required this.id,
    required this.name,
    required this.muscleGroups,
    required this.equipment,
    required this.difficulty,
    required this.exerciseType,
    this.description,
    this.videoUrl,
    this.imagePath,
    this.imageUrl,
    this.trainingProfile,
    this.isPublic = true,
  });

  final String id;
  final String name;
  final String? description;
  final String? videoUrl;
  final String? imagePath;
  final String? imageUrl;
  final List<String> muscleGroups;
  final List<String> equipment;
  final String difficulty;
  final String exerciseType;
  final StrengthExerciseDefinition? trainingProfile;
  final bool isPublic;

  ExerciseDraft toDraft() => ExerciseDraft(
    name: name,
    description: description,
    videoUrl: videoUrl,
    muscleGroups: muscleGroups,
    equipment: equipment,
    difficulty: difficulty,
    exerciseType: exerciseType,
  );

  factory AdminCatalogExercise.fromJson(Map<String, dynamic> json) =>
      AdminCatalogExercise(
        id: json['id'] as String,
        name: json['name'] as String,
        isPublic: json['is_public'] != false,
        description: json['description'] as String?,
        videoUrl: json['video_url'] as String?,
        imagePath: json['image_path'] as String?,
        muscleGroups: (json['muscle_groups'] as List? ?? const [])
            .cast<String>(),
        equipment: (json['equipment'] as List? ?? const []).cast<String>(),
        difficulty: json['difficulty'] as String,
        exerciseType: json['exercise_type'] as String,
        trainingProfile: json['training_profile'] == null
            ? null
            : StrengthExerciseCatalogCodec.decodeDefinition(
                Map<String, dynamic>.from(
                  json['training_profile']['definition'] as Map,
                ),
                definitionVersion:
                    json['training_profile']['definition_version'] as int,
              ),
      );
}

abstract class AdminExerciseRepository {
  Future<List<AdminCatalogExercise>> listOfficial();
  Future<String> createOfficial(
    ExerciseDraft draft, {
    ExerciseImageUpload? image,
  });
  Future<void> updateOfficial(
    String id,
    ExerciseDraft draft, {
    ExerciseImageUpload? image,
    bool removeImage = false,
  });
}
