import 'package:flutter/widgets.dart';
import 'package:trainer_access/trainer_technique_inbox.dart';

import 'trainer_follow_up_repository.dart';
import 'application/trainer_operations_repository.dart';

class TrainerFollowUpScope extends InheritedWidget {
  const TrainerFollowUpScope({
    super.key,
    required this.alerts,
    required this.failed,
    required this.refresh,
    required this.readResult,
    required this.readVideo,
    required super.child,
  });

  final TrainerFollowUpAlerts? alerts;
  final bool failed;
  final VoidCallback refresh;
  final Future<void> Function(String assignmentId, int revision)? readResult;
  final Future<void> Function(String videoId)? readVideo;

  static TrainerFollowUpScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TrainerFollowUpScope>();

  @override
  bool updateShouldNotify(TrainerFollowUpScope oldWidget) =>
      alerts != oldWidget.alerts || failed != oldWidget.failed;
}

String trainerPendingResultPath(TrainerReviewItem item) =>
    '/clients/${Uri.encodeComponent(item.clientId)}/workouts/${Uri.encodeComponent(item.assignment.id)}/result';

String trainerPendingVideoPath(TrainerTechniquePending item) => Uri(
  pathSegments: ['', 'assignments', item.assignmentId, 'technique'],
  queryParameters: {'video': item.id},
).toString();
