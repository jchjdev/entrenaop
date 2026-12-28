import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/pro_purchases.dart';

class SupabaseProContracts implements ProContracts {
  SupabaseProContracts(this.client, this.store);
  final SupabaseClient client;
  @override
  final ProNativeStore? store;
  @override
  String? get account => client.auth.currentUser?.id;

  @override
  Future<DateTime?> acceptedAt(
    String owner,
    ProNativeStore? channel, {
    required bool accept,
  }) async {
    if (account != owner || (accept && channel != store)) {
      throw StateError('Cuenta o tienda cambiada');
    }
    final value = await client
        .rpc(
          'my_pro_terms',
          params: {
            'p_expected_user': owner,
            'p_store': channel?.name ?? 'test',
            'p_version': ProContracts.version,
            'p_accept': accept,
          },
        )
        .timeout(const Duration(seconds: 15));
    if (account != owner) throw StateError('Cuenta cambiada');
    return value == null ? null : DateTime.parse(value as String);
  }

  @override
  Future<bool> open(Uri destination) =>
      launchUrl(destination, mode: LaunchMode.externalApplication);
}
