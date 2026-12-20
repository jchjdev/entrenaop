enum ProRestriction { exercises, sessions, adaptiveProgram, guidedPrograms }

class ProAccessDenied implements Exception {
  const ProAccessDenied(this.restriction, this.message);
  final ProRestriction restriction;
  final String message;

  static ProAccessDenied? fromDetails(Object? details) => switch (details) {
    'free_exercise_limit' => const ProAccessDenied(
      ProRestriction.exercises,
      'Has alcanzado los 8 ejercicios propios incluidos en Free. Con Pro puedes crear más.',
    ),
    'free_session_limit' => const ProAccessDenied(
      ProRestriction.sessions,
      'Has alcanzado las 4 sesiones propias incluidas en Free. Con Pro puedes guardar más.',
    ),
    'pro_required' => const ProAccessDenied(
      ProRestriction.adaptiveProgram,
      'Los programas adaptativos requieren Pro.',
    ),
    'free_guided_program_limit' => const ProAccessDenied(
      ProRestriction.guidedPrograms,
      'Free incluye un programa activo. Pausa el actual para iniciar o retomar otro, o accede a Pro para mantener varios a la vez.',
    ),
    'free_guided_program_selection' => const ProAccessDenied(
      ProRestriction.guidedPrograms,
      'Free incluye un programa activo. Elige en su ficha cuál quieres mantener; los demás quedarán en pausa sin perder tu progreso.',
    ),
    _ => null,
  };
}

/// Información de una compra vigente, independiente de otras concesiones Pro.
class ProSubscriptionDetails {
  const ProSubscriptionDetails({
    required this.productIdentifier,
    required this.store,
    required this.validUntil,
    this.lastPriceAmount,
    this.lastPriceCurrency,
  });

  final String productIdentifier, store;
  final DateTime validUntil;
  final double? lastPriceAmount;
  final String? lastPriceCurrency;

  static ProSubscriptionDetails? fromJson(Object? value) {
    if (value is! Map) return null;
    final identifier = value['product_identifier'];
    final store = value['store'];
    final expiry = DateTime.tryParse(value['valid_until']?.toString() ?? '');
    if (identifier is! String || store is! String || expiry == null) {
      return null;
    }
    final amount = value['last_price_amount'];
    final currency = value['last_price_currency'];
    final hasPrice =
        amount is num &&
        amount.isFinite &&
        amount >= 0 &&
        currency is String &&
        RegExp(r'^[A-Z]{3}$').hasMatch(currency);
    return ProSubscriptionDetails(
      productIdentifier: identifier,
      store: store,
      validUntil: expiry,
      lastPriceAmount: hasPrice ? amount.toDouble() : null,
      lastPriceCurrency: hasPrice ? currency : null,
    );
  }
}

/// Instantánea del servidor. El rol administrativo no concede acceso comercial.
class ProAccess {
  const ProAccess({
    required this.userId,
    required this.isPro,
    required this.checkedAt,
    required this.personalExercises,
    required this.personalSessions,
    this.validUntil,
    this.source,
    this.billingEnvironment,
    this.subscription,
  });
  final String userId;
  final bool isPro;
  final DateTime checkedAt;
  final DateTime? validUntil;
  final String? source;
  final String? billingEnvironment;
  final ProSubscriptionDetails? subscription;
  final int personalExercises, personalSessions;
  int? get exerciseLimit => isPro ? null : 8;
  int? get sessionLimit => isPro ? null : 4;

  bool followsExpiredSubscription(ProAccess? previous) =>
      !isPro &&
      previous != null &&
      previous.userId == userId &&
      previous.isPro &&
      previous.source == 'revenuecat' &&
      previous.validUntil != null &&
      !previous.validUntil!.isAfter(checkedAt);

  factory ProAccess.fromJson(Map<String, dynamic> json) {
    final tier = json['tier'];
    if (tier != 'free' && tier != 'pro') {
      throw const FormatException('Acceso no válido.');
    }
    final expiry = json['valid_until'] == null
        ? null
        : DateTime.parse(json['valid_until'] as String);
    final checked = DateTime.parse(json['checked_at'] as String);
    final indefiniteGift =
        json['source'] == 'administrative_gift' && expiry == null;
    if (tier == 'pro' &&
        !indefiniteGift &&
        (expiry == null || !expiry.isAfter(checked))) {
      throw const FormatException('Vigencia Pro no válida.');
    }
    return ProAccess(
      userId: json['user_id'] as String,
      isPro: tier == 'pro',
      checkedAt: checked,
      validUntil: expiry,
      source: json['source'] as String?,
      billingEnvironment: json['billing_environment'] as String?,
      subscription: tier == 'pro'
          ? ProSubscriptionDetails.fromJson(json['subscription'])
          : null,
      personalExercises: (json['personal_exercises'] as num).toInt(),
      personalSessions: (json['personal_sessions'] as num).toInt(),
    );
  }
}

abstract class ProAccessRepository {
  Future<ProAccess> load();
}
