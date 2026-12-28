import 'package:supabase_flutter/supabase_flutter.dart';

import '../authenticated_rpc.dart';
import 'domain.dart';

class SupabaseAccountDeletionRepository implements AccountDeletionRepository {
  const SupabaseAccountDeletionRepository(this.client, this.ownerId);

  final SupabaseClient client;
  final String ownerId;

  Future<dynamic> _call(
    String function,
    Map<String, dynamic> parameters,
  ) async {
    try {
      return await authenticatedTrainerRpc(
        client,
        ownerId,
        function,
        params: {'p_expected_user': ownerId, ...parameters},
      );
    } on PostgrestException catch (error) {
      throw AccountDeletionException(switch (error.message) {
        'account_deletion_mfa_required' => AccountDeletionFailure.secondFactor,
        'account_deletion_identity_required' => AccountDeletionFailure.identity,
        'account_deletion_confirmation_required' =>
          AccountDeletionFailure.confirmation,
        _ => AccountDeletionFailure.unavailable,
      });
    } on StateError {
      throw const AccountDeletionException(AccountDeletionFailure.identity);
    } catch (_) {
      throw const AccountDeletionException(AccountDeletionFailure.unavailable);
    }
  }

  AccountDeletionRequest _decode(dynamic value) {
    if (value is! Map) {
      throw const AccountDeletionException(AccountDeletionFailure.unavailable);
    }
    try {
      return AccountDeletionRequest(
        id: value['id'] as String,
        state: AccountDeletionState.values.byName(value['state'] as String),
        requestedAt: DateTime.parse(value['requested_at'] as String),
      );
    } catch (_) {
      throw const AccountDeletionException(AccountDeletionFailure.unavailable);
    }
  }

  @override
  Future<AccountDeletionRequest?> current() async {
    final value = await _call('get_my_account_deletion', {});
    return value == null ? null : _decode(value);
  }

  @override
  Future<AccountDeletionRequest> request(String confirmation) async => _decode(
    await _call('request_my_account_deletion', {
      'p_confirmation': confirmation,
    }),
  );
}

class SupabaseAccountDeletionReceiptRepository
    implements AccountDeletionReceiptRepository {
  const SupabaseAccountDeletionReceiptRepository(this.client);
  final SupabaseClient client;

  @override
  Future<AccountDeletionReceipt?> find(String reference) async {
    if (!RegExp(r'^[a-fA-F0-9]{8}(?:-[a-fA-F0-9]{4}){3}-[a-fA-F0-9]{12}$')
        .hasMatch(reference)) {
      throw const FormatException('Referencia incorrecta');
    }
    final value = await client.rpc(
      'get_account_deletion_receipt',
      params: {'p_reference': reference},
    );
    if (value == null) return null;
    if (value is! Map || !['pending', 'completed'].contains(value['state'])) {
      throw const AccountDeletionException(AccountDeletionFailure.unavailable);
    }
    return AccountDeletionReceipt(
      completed: value['state'] == 'completed',
      accountRemoved: value['account_removed'] == true,
    );
  }
}
