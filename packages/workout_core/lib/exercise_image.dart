import 'dart:typed_data';

class ExerciseImageUpload {
  const ExerciseImageUpload({required this.bytes});

  final Uint8List bytes;
  String get contentType => 'image/jpeg';
  String get extension => 'jpg';
}

class ExerciseFormSubmission<T> {
  const ExerciseFormSubmission({
    required this.draft,
    this.image,
    this.removeExistingImage = false,
  });

  final T draft;
  final ExerciseImageUpload? image;
  final bool removeExistingImage;
}
