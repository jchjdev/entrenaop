import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/repository_rpc.dart';

import '../application/admin_pro_access_repository.dart';
export '../application/admin_pro_access_repository.dart';

class SupabaseAdminProAccessRepository
    implements
        AdminProAccessRepository,
        AdminWithdrawalRepository,
        AdminAccountDeletionRepository,
        AdminMilitaryPromotionRepository,
        AdminProCampaignRepository {
  const SupabaseAdminProAccessRepository(this.client);
  final SupabaseClient client;
  @override
  Future<List<WithdrawalRequest>> withdrawals({String? review}) async =>
      (await repositoryRpc(
            client,
            'admin_trainer_withdrawals',
            params: {'p_review': review},
          ) as List)
          .map(
            (v) => WithdrawalRequest(
              reference: v['reference'] as String,
              order: v['order_id'] as String,
              email: v['email'] as String,
              name: v['claimant'] as String,
              date: DateTime.parse(v['submitted_at'] as String),
            ),
          )
          .toList();
  @override
  Future<List<AdminAccountDeletionRequest>> deletionRequests() async =>
      (await repositoryRpc(client, 'admin_list_account_deletion_requests')
              as List)
          .map(
            (item) => AdminAccountDeletionRequest.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();

  @override
  Future<String> retryDeletion(String requestId) async => await repositoryRpc(
    client,
    'admin_retry_account_deletion',
    params: {'p_id': requestId},
  ) as String;

  @override
  Future<List<AdminProCampaign>> campaigns() async =>
      (await repositoryRpc(client, 'admin_list_pro_campaigns') as List)
          .map(
            (item) => AdminProCampaign.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
  @override
  Future<void> createCampaign({
    required String name,
    String? code,
    required int maxUses,
    required DateTime endsAt,
    required int firstPriceCents,
    required int renewalPriceCents,
    required String appleOffer,
    required String googleOffer,
  }) async {
    await repositoryRpc(
      client,
      'admin_create_pro_campaign',
      params: {
        'p_name': name,
        'p_code': code,
        'p_max_uses': maxUses,
        'p_starts_at': DateTime.now().toUtc().toIso8601String(),
        'p_ends_at': endsAt.toUtc().toIso8601String(),
        'p_first_price_cents': firstPriceCents,
        'p_renewal_price_cents': renewalPriceCents,
        'p_apple_offer': appleOffer,
        'p_google_offer': googleOffer,
      },
    );
  }

  @override
  Future<void> setCampaignEnabled(String id, bool enabled) async {
    await repositoryRpc(
      client,
      'admin_set_pro_campaign_enabled',
      params: {'p_campaign_id': id, 'p_enabled': enabled},
    );
  }

  @override
  Future<List<String>> issueCampaignCodes(String id, int count) async =>
      List<String>.from(
        await repositoryRpc(
          client,
          'admin_issue_pro_campaign_codes',
          params: {'p_campaign_id': id, 'p_count': count},
        ) as List,
      );
  @override
  Future<int> importCampaignAppleCodes(
    String id,
    List<String> codes,
    DateTime expiresAt,
  ) async => (await repositoryRpc(
    client,
    'admin_import_pro_campaign_apple_codes',
    params: {
      'p_campaign_id': id,
      'p_codes': codes,
      'p_expires_at': expiresAt.toUtc().toIso8601String(),
    },
  ) as num).toInt();
  @override
  Future<void> authorizeMilitaryAccount(String userId, String method) async {
    await repositoryRpc(
      client,
      'admin_authorize_military_account',
      params: {'p_user_id': userId, 'p_method': method},
    );
  }

  @override
  Future<Map<String, dynamic>> militaryStatus(String userId) async =>
      Map<String, dynamic>.from(
        await repositoryRpc(
          client,
          'admin_military_promotion_status',
          params: {'p_user_id': userId},
        ) as Map,
      );
  @override
  Future<void> revokeMilitaryApproval(String userId) async {
    await repositoryRpc(
      client,
      'admin_revoke_military_promotion',
      params: {'p_user_id': userId},
    );
  }

  @override
  Future<AdminMilitaryRequestDirectory> militaryRequests() async =>
      AdminMilitaryRequestDirectory.fromJson(
        Map<String, dynamic>.from(
          await repositoryRpc(client, 'admin_list_military_requests') as Map,
        ),
      );
  @override
  Future<int> reviewMilitaryRequests(
    List<String> ids, {
    required bool approve,
    String? method,
  }) async => (await repositoryRpc(
    client,
    'admin_review_military_requests',
    params: {'p_ids': ids, 'p_approve': approve, 'p_method': method},
  ) as num).toInt();
  @override
  Future<bool> canManageAccounts() async =>
      await repositoryRpc(client, 'can_manage_pro_accounts') == true;
  @override
  Future<AdminAccountDirectory> list({
    String search = '',
    String? afterId,
  }) async {
    final result = await repositoryRpc(
      client,
      'admin_list_pro_accounts',
      params: {'p_search': search, 'p_after_id': afterId, 'p_limit': 25},
    );
    return AdminAccountDirectory.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  Future<AdminAccountAccess> _call(
    String name,
    Map<String, dynamic> params,
  ) async {
    final result = await repositoryRpc(client, name, params: params);
    return AdminAccountAccess.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  @override
  Future<AdminAccountAccess> find(String email) =>
      _call('admin_find_pro_account', {'p_email': email});
  @override
  Future<AdminAccountAccess> setAccess(
    String userId, {
    required bool enabled,
    DateTime? validUntil,
    required String reason,
  }) => _call('admin_set_free_pro_access', {
    'p_user_id': userId,
    'p_enabled': enabled,
    'p_valid_until': validUntil?.toUtc().toIso8601String(),
    'p_reason': reason,
  });
}
