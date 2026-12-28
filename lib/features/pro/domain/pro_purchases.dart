import 'pro_access.dart';
import 'pro_offer.dart';

class ProStoreProduct {
  const ProStoreProduct({
    required this.period,
    required this.identifier,
    required this.price,
    required this.priceLabel,
    required this.currencyCode,
    this.isMilitary = false,
  });
  final ProBillingPeriod period;
  final String identifier, priceLabel, currencyCode;
  final double price;
  final bool isMilitary;
}

class ProPurchaseException implements Exception {
  const ProPurchaseException(
    this.message, {
    this.cancelled = false,
    this.pending = false,
  });
  final String message;
  final bool cancelled, pending;
}

abstract interface class ProContracts {
  static const version = 'pro-dev-1';
  String? get account;
  ProNativeStore? get store;
  Future<DateTime?> acceptedAt(
    String owner,
    ProNativeStore? channel, {
    required bool accept,
  });
  Future<bool> open(Uri destination);
}

abstract class ProPurchaseRepository {
  ProContracts get contracts;
  bool get enabled;
  String get unavailableMessage;
  Future<List<ProStoreProduct>> products();
  Future<ProAccess> purchase(ProBillingPeriod period);
  Future<ProAccess> restore();
  Future<ProAccess> synchronize();
}

abstract interface class ProSubscriptionManagement {
  bool get managementEnabled;
  Future<void> manageSubscription();
}

abstract interface class ProSandboxRefund {
  bool get sandboxRefundEnabled;
  Future<bool> requestSandboxRefund();
}

enum ProNativeStore { apple, google }

class MilitaryPromotionRequest {
  const MilitaryPromotionRequest({
    required this.status,
    required this.eligible,
    this.id,
    this.verifiedUntil,
  });

  final String status;
  final bool eligible;
  final String? id;
  final DateTime? verifiedUntil;

  factory MilitaryPromotionRequest.fromJson(Map<String, dynamic> json) =>
      MilitaryPromotionRequest(
        status: json['status'] as String,
        eligible: json['eligible'] == true,
        id: json['id'] as String?,
        verifiedUntil: DateTime.tryParse(
          json['verified_until'] as String? ?? '',
        ),
      );
}

abstract interface class ProMilitaryPromotion {
  ProContracts get contracts;
  bool get militaryEnabled;
  ProNativeStore? get nativeStore;
  Future<bool> hasMilitaryPromotion();
  Future<MilitaryPromotionRequest> militaryRequest();
  Future<MilitaryPromotionRequest> submitMilitaryRequest();
  Future<ProStoreProduct> militaryProduct();
  Future<ProAccess> buyMilitaryOffer();
  Future<ProAccess> synchronize();
}

class ProCampaignRedemption {
  const ProCampaignRedemption({
    required this.status,
    this.id,
    this.name,
    this.store,
    this.endsAt,
    this.firstPriceCents,
    this.renewalPriceCents,
    this.appleCode,
    this.googleOffer,
  });

  final String status;
  final String? id, name, store, appleCode, googleOffer;
  final DateTime? endsAt;
  final int? firstPriceCents, renewalPriceCents;

  factory ProCampaignRedemption.fromJson(Map<String, dynamic> json) =>
      ProCampaignRedemption(
        status: json['status'] as String,
        id: json['id'] as String?,
        name: json['name'] as String?,
        store: json['store'] as String?,
        endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
        firstPriceCents: json['first_price_cents'] as int?,
        renewalPriceCents: json['renewal_price_cents'] as int?,
        appleCode: json['apple_code'] as String?,
        googleOffer: json['google_offer'] as String?,
      );
}

abstract interface class ProCampaignPromotion {
  Future<List<ProCampaignRedemption>> campaignRedemptions();
  Future<ProCampaignRedemption> redeemCampaign(String code);
  Future<ProAccess> buyCampaign(String redemptionId);
}

/// Las pruebas de compras requieren una compilación móvil debug de Dev.
class ProPurchaseConfiguration {
  static const militaryAnnualProduct = 'entrenaop_pro_military_annual';
  static const appleMilitaryAnnualProduct =
      'entrenaop_pro_military_annual_apple';

  const ProPurchaseConfiguration({
    required this.key,
    required this.development,
    required this.debug,
    required this.mobile,
    this.nativeStore,
    this.appleSandboxDistribution = false,
  });
  final String key;
  final bool development, debug, mobile;
  final ProNativeStore? nativeStore;
  final bool appleSandboxDistribution;
  bool get requiresAppleSandboxVerification =>
      !debug && appleSandboxDistribution && nativeStore == ProNativeStore.apple;
  String get _expectedPrefix => switch (nativeStore) {
    ProNativeStore.apple => 'appl_',
    ProNativeStore.google => 'goog_',
    null => 'test_',
  };
  bool get enabled =>
      development &&
      (debug || requiresAppleSandboxVerification) &&
      mobile &&
      key.startsWith(_expectedPrefix) &&
      key.length > 5;

  String productIdentifier(ProBillingPeriod period) {
    final identifier = period == ProBillingPeriod.annual
        ? 'entrenaop_pro_annual'
        : 'entrenaop_pro_monthly';
    return nativeStore == ProNativeStore.google
        ? '$identifier:${period == ProBillingPeriod.annual ? 'annual' : 'monthly'}'
        : identifier;
  }

  String get militaryProductIdentifier => switch (nativeStore) {
    ProNativeStore.apple => appleMilitaryAnnualProduct,
    ProNativeStore.google => '$militaryAnnualProduct:annual',
    null => militaryAnnualProduct,
  };

  static bool isMilitaryProduct(String? identifier) =>
      identifier == militaryAnnualProduct ||
      identifier == appleMilitaryAnnualProduct ||
      identifier == '$militaryAnnualProduct:annual';

  static const appleProProductIdentifiers = [
    'entrenaop_pro_monthly',
    'entrenaop_pro_annual',
    militaryAnnualProduct,
    appleMilitaryAnnualProduct,
  ];

  String get unavailableMessage => !mobile
      ? 'Las compras de prueba se realizan desde la app móvil.'
      : !development || (!debug && !requiresAppleSandboxVerification)
      ? 'Las compras de prueba requieren una compilación de pruebas autorizada.'
      : 'Las compras de prueba están pendientes de configurar.';
}
