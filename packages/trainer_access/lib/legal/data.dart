import 'package:supabase_flutter/supabase_flutter.dart';

import 'domain.dart';

class SupabaseTermsRepository implements TermsRepository {
  const SupabaseTermsRepository(this._client, this._owner);
  final SupabaseClient _client;
  final String _owner;

  Future<DateTime?> _request(bool accept) async {
    void checkIdentity() {
      if (_client.auth.currentUser?.id != _owner) {
        throw StateError('La cuenta ha cambiado');
      }
    }

    checkIdentity();
    final value = await _client.rpc<String?>(
      'my_trial_terms',
      params: {
        'p_expected_user': _owner,
        'p_version': termsVersion,
        'p_accept': accept,
      },
    );
    checkIdentity();
    return value == null ? null : DateTime.parse(value);
  }

  @override
  Future<DateTime?> acceptedAt() => _request(false);
  @override
  Future<DateTime> accept() async => (await _request(true))!;
}
