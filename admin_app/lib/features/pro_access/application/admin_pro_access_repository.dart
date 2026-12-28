class WithdrawalRequest {
  const WithdrawalRequest({
    required this.reference,
    required this.order,
    required this.email,
    required this.name,
    required this.date,
  });
  final String reference, order, email, name;
  final DateTime date;
}

abstract interface class AdminWithdrawalRepository {
  Future<List<WithdrawalRequest>> withdrawals({String? review});
}

class AdminAccountDeletionRequest {
  const AdminAccountDeletionRequest({
    required this.id,
    required this.email,
    required this.state,
    required this.requestedAt,
    this.reviewReason,
  });

  final String id, email, state;
  final DateTime requestedAt;
  final String? reviewReason;

  factory AdminAccountDeletionRequest.fromJson(Map<String, dynamic> json) =>
      AdminAccountDeletionRequest(
        id: json['id'] as String,
        email: json['email'] as String,
        state: json['state'] as String,
        requestedAt: DateTime.parse(json['requested_at'] as String),
        reviewReason: json['review_reason'] as String?,
      );
}

abstract interface class AdminAccountDeletionRepository {
  Future<List<AdminAccountDeletionRequest>> deletionRequests();
  Future<String> retryDeletion(String requestId);
}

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
    this.trainerProValidUntil,
    this.trainerProSource,
  });
  final String userId;
  final bool isPro;
  final int exercises, sessions;
  final DateTime? validUntil;
  final String? source, subscriptionEnvironment, subscriptionProduct;
  final bool freeProActive, giftManagementEnabled, subscriptionActive;
  final DateTime? freeProValidUntil, subscriptionValidUntil;
  final DateTime? trainerProValidUntil;
  final String? trainerProSource;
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
        trainerProValidUntil: DateTime.tryParse(
          json['trainer_pro_valid_until'] as String? ?? '',
        ),
        trainerProSource: json['trainer_pro_source'] as String?,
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

enum AdminTrainerStatus { none, active, suspended, inactive }

class AdminAccountSummary {
  const AdminAccountSummary({
    required this.userId,
    required this.email,
    required this.isPro,
    this.freeProActive = false,
    this.subscriptionActive = false,
    this.subscriptionEnvironment,
    this.trainerStatus = AdminTrainerStatus.none,
    this.militaryEligible = false,
    this.trainerProActive = false,
  });
  final String userId, email;
  final bool isPro, freeProActive, subscriptionActive;
  final String? subscriptionEnvironment;
  final AdminTrainerStatus trainerStatus;
  final bool militaryEligible;
  final bool trainerProActive;
  String get description {
    if (!isPro) return 'Free';
    final sources = [
      if (freeProActive) 'Pro gratuito',
      if (trainerProActive) 'Pro incluido en Trainer',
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
        trainerStatus: AdminTrainerStatus.values.firstWhere(
          (status) => status.name == json['trainer_status'],
          orElse: () => AdminTrainerStatus.none,
        ),
        militaryEligible: json['military_eligible'] == true,
        trainerProActive: json['trainer_pro_active'] == true,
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
