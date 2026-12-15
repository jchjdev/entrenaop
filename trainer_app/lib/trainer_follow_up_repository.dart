import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';
import 'package:trainer_access/trainer_technique_inbox.dart';

import 'trainer_operations_repository.dart';

class TrainerFollowUpAlerts {
  const TrainerFollowUpAlerts({
    this.reviews = const [],
    this.videos = const [],
  });

  static const reviewLimit = 100;
  final List<TrainerReviewItem> reviews;
  final List<TrainerTechniquePending> videos;

  int get count => reviews.length + videos.length;
  bool get partial =>
      reviews.length == reviewLimit ||
      videos.length == TrainerTechniquePending.pageSize;

  TrainerFollowUpAlerts forClient(String clientId) => TrainerFollowUpAlerts(
    reviews: reviews.where((item) => item.clientId == clientId).toList(),
    videos: videos.where((item) => item.clientId == clientId).toList(),
  );
}

class SupabaseTrainerFollowUpRepository {
  const SupabaseTrainerFollowUpRepository(this.client, this.owner);

  final SupabaseClient client;
  final String owner;

  Future<TrainerFollowUpAlerts> load() async {
    final response = await authenticatedTrainerRpc(
      client,
      owner,
      'get_trainer_follow_up_alerts',
      params: {'p_expected_owner': owner},
    ) as Map;
    return TrainerFollowUpAlerts(
      reviews: [
        for (final row in response['reviews'] as List)
          TrainerReviewItem.fromJson(Map<String, dynamic>.from(row as Map)),
      ],
      videos: [
        for (final row in response['videos'] as List)
          TrainerTechniquePending.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
      ],
    );
  }

  Future<void> readResult(String assignmentId, int revision) async {
    await authenticatedTrainerRpc(
      client,
      owner,
      'read_trainer_assignment_result',
      params: {
        'p_expected_owner': owner,
        'p_id': assignmentId,
        'p_seen_revision': revision,
      },
    );
  }
}
