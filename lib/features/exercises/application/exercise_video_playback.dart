import 'package:video_player/video_player.dart';

/// Puerto de reproducción para la interfaz, independiente del transporte.
abstract class ExerciseVideoPlayback {
  Future<VideoPlayerController> createController(Uri reference);
}
