import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'application/trainer_notifications.dart';
export 'application/trainer_notifications.dart';

class SupabaseCoachNotificationRepository
    implements CoachNotificationRepository {
  const SupabaseCoachNotificationRepository(this.client, this.owner);
  final SupabaseClient client;
  final String owner;
  Future<dynamic> _rpc(String name, Map<String, dynamic> params) =>
      authenticatedTrainerRpc(
        client,
        owner,
        name,
        params: {'p_expected_owner': owner, ...params},
      );
  @override
  Future<CoachPushPreferences> preferences() async =>
      CoachPushPreferences.fromJson(
        await _rpc('get_my_coach_push_preferences', {}) as Map,
      );
  @override
  Future<CoachPushPreferences> save(CoachPushPreferences value) async =>
      CoachPushPreferences.fromJson(
        await _rpc('save_my_coach_push_preferences', {
          'p_revision': value.revision,
          'p_enabled': value.enabled,
          'p_messages': value.messages,
          'p_videos': value.videos,
        }) as Map,
      );
  @override
  Future<void> videoRead(String assetId) async {
    await _rpc('read_my_coach_video', {'p_asset_id': assetId});
  }
}
