typedef SubscriptionJson = Map<String, dynamic>;

abstract class TrainerSubscriptionRepository {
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
