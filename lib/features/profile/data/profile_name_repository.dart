import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/authenticated_rpc.dart';

import '../domain/profile_name_repository.dart';
export '../domain/profile_name_repository.dart';

class SupabaseProfileNameRepository implements ProfileNameRepository {
  const SupabaseProfileNameRepository(this.client);
  final SupabaseClient client;

  @override
  Future<String> save(String ownerId, String name) async {
    final error = validateProfileName(name);
    if (error != null) throw FormatException(error);
    return await authenticatedTrainerRpc(
      client,
      ownerId,
      'update_my_profile_name',
      params: {
        'p_expected_owner': ownerId,
        'p_name': normalizeProfileName(name),
      },
    ) as String;
  }
}
