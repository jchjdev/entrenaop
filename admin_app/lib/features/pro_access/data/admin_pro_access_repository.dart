import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAccountAccess {
  const AdminAccountAccess({
    required this.userId,
    required this.isPro,
    required this.exercises,
    required this.sessions,
    this.validUntil,
    this.source,
    this.freeProActive = false,
    this.freeProValidUntil,
    this.giftManagementEnabled = false,
    this.subscriptionActive = false,
    this.subscriptionValidUntil,
    this.subscriptionEnvironment,
    this.subscriptionProduct,
  });
  final String userId;
  final bool isPro;
  final int exercises, sessions;
  final DateTime? validUntil;
  final String? source, subscriptionEnvironment, subscriptionProduct;
  final bool freeProActive, giftManagementEnabled, subscriptionActive;
  final DateTime? freeProValidUntil, subscriptionValidUntil;
  factory AdminAccountAccess.fromJson(Map<String, dynamic> json) =>
      AdminAccountAccess(
        userId: json['user_id'] as String,
        isPro: json['tier'] == 'pro',
        exercises: (json['personal_exercises'] as num).toInt(),
        sessions: (json['personal_sessions'] as num).toInt(),
        validUntil: DateTime.tryParse(json['valid_until'] as String? ?? ''),
        source: json['source'] as String?,
        freeProActive: json['free_pro_active'] == true,
        freeProValidUntil: DateTime.tryParse(
          json['free_pro_valid_until'] as String? ?? '',
        ),
        giftManagementEnabled: json['gift_management_enabled'] == true,
        subscriptionActive: json['subscription_active'] == true,
        subscriptionValidUntil: DateTime.tryParse(
          json['subscription_valid_until'] as String? ?? '',
        ),
        subscriptionEnvironment: json['subscription_environment'] as String?,
        subscriptionProduct: json['subscription_product_identifier'] as String?,
      );
}

abstract class AdminProAccessRepository {
  Future<bool> canManageAccounts();
  Future<AdminAccountDirectory> list({String search = '', String? afterId});
  Future<AdminAccountAccess> find(String email);
  Future<AdminAccountAccess> setAccess(
    String userId, {
    required bool enabled,
    DateTime? validUntil,
    required String reason,
  });
}

abstract interface class AdminMilitaryPromotionRepository {
  Future<Map<String, dynamic>> militaryStatus(String userId);
  Future<void> authorizeMilitaryAccount(String userId, String method);
  Future<void> revokeMilitaryApproval(String userId);
  Future<AdminMilitaryRequestDirectory> militaryRequests();
  Future<int> reviewMilitaryRequests(
    List<String> ids, {
    required bool approve,
    String? method,
  });
}

class AdminProCampaign {
  const AdminProCampaign({
    required this.id,
    required this.name,
    required this.maxUses,
    required this.assigned,
    required this.confirmed,
    required this.personalCodes,
    required this.appleAvailable,
    required this.firstPriceCents,
    required this.renewalPriceCents,
    required this.appleOffer,
    required this.googleOffer,
    required this.startsAt,
    required this.endsAt,
    required this.enabled,
    this.sharedCode,
  });

  final String id, name, appleOffer, googleOffer;
  final String? sharedCode;
  final int maxUses,
      assigned,
      confirmed,
      personalCodes,
      appleAvailable,
      firstPriceCents,
      renewalPriceCents;
  final DateTime startsAt, endsAt;
  final bool enabled;

  factory AdminProCampaign.fromJson(Map<String, dynamic> json) =>
      AdminProCampaign(
        id: json['id'] as String,
        name: json['name'] as String,
        maxUses: (json['max_uses'] as num).toInt(),
        assigned: (json['assigned'] as num).toInt(),
        confirmed: (json['confirmed'] as num).toInt(),
        personalCodes: (json['personal_codes'] as num).toInt(),
        appleAvailable: (json['apple_available'] as num).toInt(),
        firstPriceCents: json['first_price_cents'] as int,
        renewalPriceCents: json['renewal_price_cents'] as int,
        appleOffer: json['apple_offer'] as String,
        googleOffer: json['google_offer'] as String,
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        enabled: json['enabled'] == true,
        sharedCode: json['shared_code'] as String?,
      );
}

abstract interface class AdminProCampaignRepository {
  Future<List<AdminProCampaign>> campaigns();
  Future<void> createCampaign({
    required String name,
    String? code,
    required int maxUses,
    required DateTime endsAt,
    required int firstPriceCents,
    required int renewalPriceCents,
    required String appleOffer,
    required String googleOffer,
  });
  Future<void> setCampaignEnabled(String id, bool enabled);
  Future<List<String>> issueCampaignCodes(String id, int count);
  Future<int> importCampaignAppleCodes(
    String id,
    List<String> codes,
    DateTime expiresAt,
  );
}

class AdminMilitaryRequest {
  const AdminMilitaryRequest({
    required this.id,
    required this.email,
    required this.requestedAt,
  });
  final String id, email;
  final DateTime requestedAt;
  factory AdminMilitaryRequest.fromJson(Map<String, dynamic> json) =>
      AdminMilitaryRequest(
        id: json['id'] as String,
        email: json['email'] as String,
        requestedAt: DateTime.parse(json['requested_at'] as String),
      );
}

class AdminMilitaryRequestDirectory {
  const AdminMilitaryRequestDirectory(this.requests, this.count);
  final List<AdminMilitaryRequest> requests;
  final int count;
  factory AdminMilitaryRequestDirectory.fromJson(Map<String, dynamic> json) =>
      AdminMilitaryRequestDirectory(
        (json['requests'] as List)
            .map(
              (value) => AdminMilitaryRequest.fromJson(
                Map<String, dynamic>.from(value as Map),
              ),
            )
            .toList(),
        (json['count'] as num).toInt(),
      );
}

class SupabaseAdminProAccessRepository
    implements
        AdminProAccessRepository,
        AdminMilitaryPromotionRepository,
        AdminProCampaignRepository {
  const SupabaseAdminProAccessRepository(this.client);
  final SupabaseClient client;
  @override
  Future<List<AdminProCampaign>> campaigns() async =>
      (await client.rpc('admin_list_pro_campaigns') as List)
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
    await client.rpc(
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
    await client.rpc(
      'admin_set_pro_campaign_enabled',
      params: {'p_campaign_id': id, 'p_enabled': enabled},
    );
  }

  @override
  Future<List<String>> issueCampaignCodes(String id, int count) async =>
      List<String>.from(
        await client.rpc(
          'admin_issue_pro_campaign_codes',
          params: {'p_campaign_id': id, 'p_count': count},
        ) as List,
      );
  @override
  Future<int> importCampaignAppleCodes(
    String id,
    List<String> codes,
    DateTime expiresAt,
  ) async => (await client.rpc(
    'admin_import_pro_campaign_apple_codes',
    params: {
      'p_campaign_id': id,
      'p_codes': codes,
      'p_expires_at': expiresAt.toUtc().toIso8601String(),
    },
  ) as num).toInt();
  @override
  Future<void> authorizeMilitaryAccount(String userId, String method) async {
    await client.rpc(
      'admin_authorize_military_account',
      params: {'p_user_id': userId, 'p_method': method},
    );
  }

  @override
  Future<Map<String, dynamic>> militaryStatus(String userId) async =>
      Map<String, dynamic>.from(
        await client.rpc(
          'admin_military_promotion_status',
          params: {'p_user_id': userId},
        ) as Map,
      );
  @override
  Future<void> revokeMilitaryApproval(String userId) async {
    await client.rpc(
      'admin_revoke_military_promotion',
      params: {'p_user_id': userId},
    );
  }

  @override
  Future<AdminMilitaryRequestDirectory> militaryRequests() async =>
      AdminMilitaryRequestDirectory.fromJson(
        Map<String, dynamic>.from(
          await client.rpc('admin_list_military_requests') as Map,
        ),
      );
  @override
  Future<int> reviewMilitaryRequests(
    List<String> ids, {
    required bool approve,
    String? method,
  }) async => (await client.rpc(
    'admin_review_military_requests',
    params: {'p_ids': ids, 'p_approve': approve, 'p_method': method},
  ) as num).toInt();
  @override
  Future<bool> canManageAccounts() async =>
      await client.rpc('can_manage_pro_accounts') == true;
  @override
  Future<AdminAccountDirectory> list({
    String search = '',
    String? afterId,
  }) async {
    final result = await client.rpc(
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
    final result = await client.rpc(name, params: params);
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

class AdminAccountSummary {
  const AdminAccountSummary({
    required this.userId,
    required this.email,
    required this.isPro,
    this.freeProActive = false,
    this.subscriptionActive = false,
    this.subscriptionEnvironment,
  });
  final String userId, email;
  final bool isPro, freeProActive, subscriptionActive;
  final String? subscriptionEnvironment;
  String get description {
    if (!isPro) return 'Free';
    final sources = [
      if (freeProActive) 'Pro gratuito',
      if (subscriptionActive)
        subscriptionEnvironment == 'SANDBOX'
            ? 'Suscripción de prueba'
            : 'Suscripción',
    ];
    return sources.isEmpty ? 'Pro' : sources.join(' · ');
  }

  factory AdminAccountSummary.fromJson(Map<String, dynamic> json) =>
      AdminAccountSummary(
        userId: json['user_id'] as String,
        email: json['email'] as String,
        isPro: json['tier'] == 'pro',
        freeProActive: json['free_pro_active'] == true,
        subscriptionActive: json['subscription_active'] == true,
        subscriptionEnvironment: json['subscription_environment'] as String?,
      );
}

class AdminAccountDirectory {
  const AdminAccountDirectory(this.accounts, {this.nextCursor});
  final List<AdminAccountSummary> accounts;
  final String? nextCursor;
  factory AdminAccountDirectory.fromJson(Map<String, dynamic> json) =>
      AdminAccountDirectory(
        (json['accounts'] as List)
            .map(
              (item) => AdminAccountSummary.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        nextCursor: json['next_cursor'] as String?,
      );
}
