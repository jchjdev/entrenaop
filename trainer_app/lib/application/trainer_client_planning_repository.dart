import 'package:workout_core/device_training_progress.dart';

import 'trainer_workout_repository.dart';

class TrainerClientAgendaPage {
  const TrainerClientAgendaPage({required this.items, required this.hasMore});
  factory TrainerClientAgendaPage.fromJson(Map<String, dynamic> json) =>
      TrainerClientAgendaPage(
        items: (json['items'] as List)
            .map(
              (row) => TrainerClientAgendaItem.fromJson(
                Map<String, dynamic>.from(row as Map),
              ),
            )
            .toList(),
        hasMore: json['has_more'] == true,
      );
  final List<TrainerClientAgendaItem> items;
  final bool hasMore;
}

class TrainerClientAgendaItem {
  TrainerClientAgendaItem.fromJson(Map<String, dynamic> json)
    : assignment = TrainerAssignment.fromJson(json),
      running = json['is_running'] == true,
      deviceTraining = json['device_training'] == null
          ? null
          : DeviceTrainingProgress.fromJson(
              Map<String, dynamic>.from(json['device_training'] as Map),
            ) {
    if (deviceTraining != null && deviceTraining!.id != assignment.id) {
      throw const FormatException(
        'El estado de Garmin no corresponde a esta pauta.',
      );
    }
  }
  final TrainerAssignment assignment;
  final bool running;
  final DeviceTrainingProgress? deviceTraining;
}

abstract class TrainerClientPlanningRepository {
  Future<TrainerClientAgendaPage> week(
    String clientId,
    DateTime from,
    DateTime to, {
    TrainerClientAgendaItem? after,
    TrainerAssignmentVisibility visibility =
        TrainerAssignmentVisibility.current,
  });
}
