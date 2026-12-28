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
  Future<TrainerContracts> contracts({
    String? withdrawOrder,
    String? claimant,
  }) async {
    _identity();
    final result = await authenticatedTrainerRpc(
      client,
      owner,
      'trainer_contracts',
      params: {
        'p_expected_owner': owner,
        'p_withdraw': ?withdrawOrder,
        'p_claimant': ?claimant,
      },
    ) as Map;
    _identity();
    final d = result['documents'] as Map;
    return TrainerContracts(
      (
        terms: d['terms_version'] as String,
        processing: d['processing_version'] as String,
      ),
      d['terms'] as String,
      d['processing'] as String,
      (result['orders'] as List).cast<SubscriptionJson>(),
    );
  }

  @override
  Future<SubscriptionJson> checkout(
    String offerId,
    ContractVersions accepted,
  ) => _send({
    'action': 'checkout',
    'offer_id': offerId,
    'terms_version': accepted.terms,
    'processing_version': accepted.processing,
  });
  @override
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  }) {
    if (action == 'checkout') throw StateError('Faltan las condiciones.');
    return _send({
      'action': action,
      'offer_id': ?offerId,
      'change_id': ?changeId,
    });
  }

  Future<SubscriptionJson> _send(SubscriptionJson body) async {
    _identity();
    final result = await client.functions.invoke(
      'trainer-commerce',
      body: body,
    );
    _identity();
    if (result.status != 200) {
      throw StateError('La contratación no está disponible.');
    }
    return SubscriptionJson.from(result.data as Map);
  }
}
