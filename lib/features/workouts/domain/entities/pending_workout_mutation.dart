import 'package:equatable/equatable.dart';

enum WorkoutMutationType {
  completeSet,
  correctSet,
  completeAmrap,
  skipSet,
  finish,
  finishWithoutFullRecording,
  abandon,
}

enum WorkoutMutationDisposition { synced, queued }

class PendingWorkoutMutation extends Equatable {
  const PendingWorkoutMutation({
    required this.userId,
    this.executionId,
    required this.operationId,
    required this.type,
    required this.resourceId,
    required this.values,
    required this.createdAt,
  });

  final String? executionId;
  bool get closesSession =>
      type == WorkoutMutationType.finish ||
      type == WorkoutMutationType.finishWithoutFullRecording ||
      type == WorkoutMutationType.abandon;
  final String operationId;
  final String userId;
  final WorkoutMutationType type;
  final String resourceId;
  final Map<String, dynamic> values;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    userId,
    executionId,
    operationId,
    type,
    resourceId,
    values,
    createdAt,
  ];
}
