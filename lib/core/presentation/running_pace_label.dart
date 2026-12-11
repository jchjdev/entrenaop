import 'package:workout_editor_ui/running_speed_label.dart';

String? runningPaceAndSpeedLabel(
  num? fastestSecondsPerKm, [
  num? slowestSecondsPerKm,
]) {
  if (fastestSecondsPerKm == null || fastestSecondsPerKm <= 0) return null;

  final fastestPace = _pace(fastestSecondsPerKm);
  final fastestSpeed = runningSpeedLabel(fastestSecondsPerKm);
  if (slowestSecondsPerKm == null ||
      slowestSecondsPerKm <= fastestSecondsPerKm) {
    return '$fastestPace min/km · $fastestSpeed km/h';
  }

  final slowestPace = _pace(slowestSecondsPerKm);
  final slowestSpeed = runningSpeedLabel(slowestSecondsPerKm);
  final speedRange = slowestSpeed == fastestSpeed
      ? fastestSpeed
      : '$slowestSpeed–$fastestSpeed';
  return '$fastestPace–$slowestPace min/km · $speedRange km/h';
}

String _pace(num secondsPerKm) {
  final seconds = secondsPerKm.round();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
