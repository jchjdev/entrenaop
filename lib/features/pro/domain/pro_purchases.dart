import 'pro_access.dart';
import 'pro_offer.dart';

class ProStoreProduct {
  const ProStoreProduct({
    required this.period,
    required this.identifier,
    required this.price,
    required this.priceLabel,
    required this.currencyCode,
  });
  final ProBillingPeriod period;
  final String identifier, priceLabel, currencyCode;
  final double price;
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

abstract class ProPurchaseRepository {
  bool get enabled;
  String get unavailableMessage;
  Future<List<ProStoreProduct>> products();
  Future<ProAccess> purchase(ProBillingPeriod period);
  Future<ProAccess> restore();
  Future<ProAccess> synchronize();
}

enum ProNativeStore { apple, google }

abstract interface class ProMilitaryPromotion {
  bool get militaryEnabled;
  ProNativeStore? get nativeStore;
  Future<bool> hasMilitaryPromotion();
  Future<bool> redeemMilitaryPromotion(String code);
  Future<String?> appleOfferCode();
  Future<void> presentAppleOffer();
  Future<ProAccess> buyMilitaryOffer();
  Future<ProAccess> synchronize();
}

/// Las pruebas de compras requieren una compilación móvil debug de Dev.
class ProPurchaseConfiguration {
  const ProPurchaseConfiguration({
    required this.key,
    required this.development,
    required this.debug,
    required this.mobile,
    this.nativeStore,
  });
  final String key;
  final bool development, debug, mobile;
  final ProNativeStore? nativeStore;
  String get _expectedPrefix => switch (nativeStore) {
    ProNativeStore.apple => 'appl_',
    ProNativeStore.google => 'goog_',
    null => 'test_',
  };
  bool get enabled =>
      development &&
      debug &&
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

  String get unavailableMessage => !mobile
      ? 'Las compras de prueba se realizan desde la app móvil.'
      : !development || !debug
      ? 'Las compras de prueba están disponibles en la versión de desarrollo debug.'
      : 'Las compras de prueba están pendientes de configurar.';
}
