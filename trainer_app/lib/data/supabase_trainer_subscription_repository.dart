import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';
import 'package:trainer_access/trainer_security.dart';

import '../domain/trainer_subscription_repository.dart';

class SupabaseTrainerSubscriptionRepository
    implements TrainerSubscriptionRepository {
  const SupabaseTrainerSubscriptionRepository(this.client, this.owner);
  final SupabaseClient client;
  final String owner;
  void _identity() {
    if (client.auth.currentUser?.id != owner) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  @override
  Future<SubscriptionJson> status() async {
    _identity();
    final value = await authenticatedTrainerRpc(
      client,
      owner,
      'get_my_trainer_subscription',
      params: {'p_expected_owner': owner},
    );
    _identity();
    return SubscriptionJson.from(value as Map);
  }

  @override
  Future<bool> assured() => SupabaseTrainerSecurity(client, owner).assured();
  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) async {
    _identity();
    final result = await client.functions.invoke(
      'trainer-commerce',
      body: {'action': action, 'offer_id': ?offerId, 'change_id': ?changeId},
    );
    _identity();
    if (result.status != 200) {
      throw StateError('La contratación no está disponible.');
    }
    return SubscriptionJson.from(result.data as Map);
  }
}
