typedef SubscriptionJson = Map<String, dynamic>;
typedef ContractVersions = ({String terms, String processing});

class TrainerContracts {
  const TrainerContracts(
    this.versions,
    this.terms,
    this.processing,
    this.orders,
  );
  final ContractVersions versions;
  final String terms, processing;
  final List<SubscriptionJson> orders;
  ContractVersions? confirm({
    required bool acceptsTerms,
    required bool acceptsProcessing,
  }) => acceptsTerms && acceptsProcessing ? versions : null;
}

abstract class TrainerSubscriptionRepository {
  Future<TrainerContracts> contracts({String? withdrawOrder, String? claimant});
  Future<SubscriptionJson> checkout(String offerId, ContractVersions accepted);
  Future<SubscriptionJson> status();
  Future<bool> assured();
  Future<SubscriptionJson> act(
    String action, {
    String? offerId,
    String? changeId,
  });
}

Uri trainerPaymentDestination(Object? value, {required bool portal}) {
  final uri = Uri.tryParse(value is String ? value : '');
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host != (portal ? 'billing.stripe.com' : 'checkout.stripe.com') ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort) {
    throw StateError('Destino de pago inválido.');
  }
  return uri;
}
