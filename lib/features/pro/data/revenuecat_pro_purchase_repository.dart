import 'dart:async';

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/pro_access.dart';
import '../domain/pro_offer.dart';
import '../domain/pro_purchases.dart';

/// Frontera pequeña para probar los cambios de identidad y los errores del SDK.
abstract class ProStoreGateway {
  Future<void> identify(String userId);
  Future<List<ProStoreProduct>> products();
  Future<bool> hasActivePro();
  Future<void> purchase(ProBillingPeriod period);
  Future<void> restore();
}

class RevenueCatStoreGateway implements ProStoreGateway {
  RevenueCatStoreGateway(
    this.configuration, {
    Future<bool> Function(Uri)? openManagementUrl,
  }) : _openManagementUrl =
           openManagementUrl ??
           ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication));
  final ProPurchaseConfiguration configuration;
  final Future<bool> Function(Uri) _openManagementUrl;
  bool _configured = false;
  final _packages = <ProBillingPeriod, Package>{};

  @override
  Future<void> identify(String userId) async {
    if (configuration.requiresAppleSandboxVerification) {
      bool sandbox = false;
      try {
        sandbox =
            await const MethodChannel('es.entrenaop/subscriptions')
                .invokeMethod<bool>('isVerifiedSandbox')
                .timeout(const Duration(seconds: 10)) ??
            false;
      } on PlatformException {
        // Sin una transacción de aplicación verificada no se abre el SDK de pago.
      } on MissingPluginException {
        // Una compilación sin el canal nativo tampoco puede comprar.
      } on TimeoutException {
        // La confirmación de Apple es imprescindible, incluso sin conexión.
      }
      if (!sandbox) {
        throw const ProPurchaseException(
          'Apple no ha confirmado el entorno de compras de prueba.',
        );
      }
    }
    if (!_configured) {
      await Purchases.setLogLevel(LogLevel.warn);
      await Purchases.configure(
        PurchasesConfiguration(configuration.key)..appUserID = userId,
      );
      _configured = true;
    } else if (await Purchases.appUserID != userId) {
      await Purchases.logIn(userId);
      _packages.clear();
    }
  }

  @override
  Future<List<ProStoreProduct>> products() async {
    final offering = (await Purchases.getOfferings()).all['default'];
    if (offering == null) {
      throw const ProPurchaseException(
        'No se han podido cargar las modalidades de Pro.',
      );
    }
    final result = <ProStoreProduct>[];
    _packages.clear();
    for (final period in ProBillingPeriod.values) {
      final package = period == ProBillingPeriod.annual
          ? offering.annual
          : offering.monthly;
      final expected = configuration.productIdentifier(period);
      if (package == null ||
          package.storeProduct.identifier != expected ||
          package.storeProduct.price <= 0) {
        throw const ProPurchaseException(
          'Las modalidades de Pro todavía no están disponibles.',
        );
      }
      _packages[period] = package;
      final product = package.storeProduct;
      result.add(
        ProStoreProduct(
          period: period,
          identifier: product.identifier,
          price: product.price,
          priceLabel: product.priceString,
          currencyCode: product.currencyCode,
        ),
      );
    }
    return result;
  }

  @override
  Future<void> purchase(ProBillingPeriod period) async {
    if (!_packages.containsKey(period)) await products();
    if (configuration.nativeStore == ProNativeStore.google) {
      final options = _packages[period]!.storeProduct.subscriptionOptions ?? [];
      final base = options.where((option) => option.isBasePlan);
      if (base.length != 1) {
        throw const ProPurchaseException(
          'El plan habitual no está disponible.',
        );
      }
      await Purchases.purchase(PurchaseParams.subscriptionOption(base.single));
      return;
    }
    await Purchases.purchase(PurchaseParams.package(_packages[period]!));
  }

  Future<Package> _militaryPackage() async {
    const unavailable = ProPurchaseException(
      'La tarifa militar recurrente de 34,95 € aún no está disponible.',
    );
    final package = (await Purchases.getOfferings()).all['military']?.annual;
    final product = package?.storeProduct;
    if (package == null ||
        product == null ||
        product.identifier != configuration.militaryProductIdentifier ||
        product.currencyCode != 'EUR' ||
        (product.price * 100).round() != 3495) {
      throw unavailable;
    }

    if (configuration.nativeStore == ProNativeStore.google) {
      final options = product.subscriptionOptions ?? [];
      final eligible = options.where((option) {
        if (!option.isBasePlan ||
            option.id != 'annual' ||
            option.pricingPhases.length != 1) {
          return false;
        }
        final phase = option.pricingPhases.single;
        return phase.price.currencyCode == 'EUR' &&
            phase.price.amountMicros == 34950000 &&
            ['P1Y', 'P12M'].contains(phase.billingPeriod?.iso8601) &&
            phase.recurrenceMode == RecurrenceMode.infiniteRecurring;
      });
      if (eligible.length != 1) throw unavailable;
      return package;
    }
    if (configuration.nativeStore != ProNativeStore.apple ||
        !['P1Y', 'P12M'].contains(product.subscriptionPeriod) ||
        product.introductoryPrice != null) {
      throw unavailable;
    }
    return package;
  }

  Future<ProStoreProduct> militaryProduct() async {
    final product = (await _militaryPackage()).storeProduct;
    return ProStoreProduct(
      period: ProBillingPeriod.annual,
      identifier: product.identifier,
      price: product.price,
      priceLabel: product.priceString,
      currencyCode: product.currencyCode,
      isMilitary: true,
    );
  }

  Future<void> buyMilitaryOffer() async {
    final package = await _militaryPackage();
    if (configuration.nativeStore == ProNativeStore.google) {
      final base = package.storeProduct.subscriptionOptions!.singleWhere(
        (option) => option.isBasePlan && option.id == 'annual',
      );
      await Purchases.purchase(PurchaseParams.subscriptionOption(base));
    } else {
      await Purchases.purchase(PurchaseParams.package(package));
    }
  }

  Future<void> buyCampaign(ProCampaignRedemption redemption) async {
    const unavailable = ProPurchaseException(
      'La oferta de tienda no coincide con esta campaña. No se ha iniciado la compra.',
    );
    final package = (await Purchases.getOfferings()).all['default']?.annual;
    final product = package?.storeProduct;
    if (product == null ||
        product.identifier !=
            configuration.productIdentifier(ProBillingPeriod.annual) ||
        product.currencyCode != 'EUR' ||
        (product.price * 100).round() != redemption.renewalPriceCents) {
      throw unavailable;
    }
    if (configuration.nativeStore == ProNativeStore.apple) {
      if (redemption.appleCode == null ||
          !['P1Y', 'P12M'].contains(product.subscriptionPeriod)) {
        throw unavailable;
      }
      // Apple muestra el precio y pide el consentimiento final al canjear.
      await Clipboard.setData(ClipboardData(text: redemption.appleCode!));
      await Purchases.presentCodeRedemptionSheet();
      return;
    }
    final options = (product.subscriptionOptions ?? []).where((option) {
      if (option.isBasePlan ||
          option.isPrepaid ||
          option.installmentsInfo != null ||
          ![
            'annual:${redemption.googleOffer}',
            redemption.googleOffer,
          ].contains(option.id) ||
          option.pricingPhases.length != 2) {
        return false;
      }
      final first = option.pricingPhases.first;
      final renewal = option.pricingPhases.last;
      return ['P1Y', 'P12M'].contains(first.billingPeriod?.iso8601) &&
          ['P1Y', 'P12M'].contains(renewal.billingPeriod?.iso8601) &&
          (first.recurrenceMode == RecurrenceMode.nonRecurring ||
              (first.recurrenceMode == RecurrenceMode.finiteRecurring &&
                  first.billingCycleCount == 1)) &&
          renewal.recurrenceMode == RecurrenceMode.infiniteRecurring &&
          first.price.currencyCode == 'EUR' &&
          renewal.price.currencyCode == 'EUR' &&
          first.price.amountMicros == redemption.firstPriceCents! * 10000 &&
          renewal.price.amountMicros == redemption.renewalPriceCents! * 10000;
    });
    if (configuration.nativeStore != ProNativeStore.google ||
        options.length != 1) {
      throw unavailable;
    }
    await Purchases.purchase(PurchaseParams.subscriptionOption(options.single));
  }

  Future<CustomerInfo> _currentCustomerInfo() async {
    // Tras una caducidad, la caché del SDK puede seguir indicando la compra
    // anterior. Consultar de nuevo antes de decidir si hay que abrir la tienda.
    await Purchases.invalidateCustomerInfoCache();
    return Purchases.getCustomerInfo();
  }

  Future<void> ensureNoAppleSubscription() async {
    if (configuration.nativeStore != ProNativeStore.apple) return;
    bool? active;
    try {
      active = await const MethodChannel('es.entrenaop/subscriptions')
          .invokeMethod<bool>(
            'hasActiveAppleSubscription',
            ProPurchaseConfiguration.appleProProductIdentifiers,
          )
          .timeout(const Duration(seconds: 10));
    } on PlatformException {
      // Si no conocemos las compras de la cuenta de Apple, no arriesgamos otro cobro.
    } on MissingPluginException {
      // La comprobación nativa es necesaria para abrir una compra de Apple.
    } on TimeoutException {
      // Se puede volver a intentar cuando StoreKit responda.
    }
    if (active == null) {
      throw const ProPurchaseException(
        'No se han podido comprobar tus suscripciones de Apple. Inténtalo de nuevo.',
      );
    }
    if (active) {
      throw const ProPurchaseException(
        'Ya existe una suscripción de EntrenaOP activa en tu cuenta de Apple. Restaura tus compras o gestiona esa suscripción antes de contratar otra.',
      );
    }
  }

  @override
  Future<bool> hasActivePro() async =>
      (await _currentCustomerInfo()).entitlements.active.containsKey('pro');

  Future<String?> activeProProductIdentifier() async =>
      (await _currentCustomerInfo())
          .entitlements
          .active['pro']
          ?.productIdentifier;

  Future<bool> requestSandboxRefund(void Function() checkOwner) async {
    final entitlement =
        (await _currentCustomerInfo()).entitlements.active['pro'];
    if (!configuration.enabled ||
        configuration.nativeStore != ProNativeStore.apple ||
        entitlement == null ||
        !entitlement.isSandbox ||
        entitlement.store != Store.appStore) {
      throw const ProPurchaseException(
        'No hay una compra de prueba de Apple vigente.',
      );
    }
    checkOwner();
    final status = await Purchases.beginRefundRequestForEntitlement(
      entitlement,
    );
    if (status == RefundRequestStatus.error) {
      throw const ProPurchaseException(
        'Apple no ha podido recibir la solicitud de devolución.',
      );
    }
    return status == RefundRequestStatus.success;
  }

  Future<void> manageSubscription(void Function() checkOwner) async {
    final customer = await Purchases.getCustomerInfo();
    final entitlement =
        customer.entitlements.active['pro'] ?? customer.entitlements.all['pro'];
    final purchaseStore =
        entitlement?.store ??
        switch (configuration.nativeStore) {
          ProNativeStore.apple => Store.appStore,
          ProNativeStore.google => Store.playStore,
          null => null,
        };
    final subscription = entitlement == null
        ? null
        : customer.subscriptionsByProductIdentifier[entitlement
              .productIdentifier];
    checkOwner();
    if (configuration.nativeStore == ProNativeStore.apple &&
        purchaseStore == Store.appStore) {
      try {
        // Apple decide qué cuenta muestra la hoja nativa. En Sandbox puede
        // ser necesario gestionar la suscripción desde Ajustes del iPhone.
        await const MethodChannel('es.entrenaop/subscriptions')
            .invokeMethod<void>('manage');
        return;
      } on PlatformException {
        if (entitlement?.isSandbox ?? configuration.debug) {
          throw const ProPurchaseException(
            'No se pudo abrir la suscripción. En el iPhone, entra en Ajustes → Desarrollador → cuenta Sandbox → Gestionar.',
          );
        }
      }
    }
    checkOwner();
    final link = Uri.tryParse(
      subscription?.managementURL ?? customer.managementURL ?? '',
    );
    final fallback = switch (purchaseStore) {
      Store.appStore => Uri.https('apps.apple.com', '/account/subscriptions'),
      Store.playStore => Uri.https(
        'play.google.com',
        '/store/account/subscriptions',
        {'package': 'com.entrenaOp.entrenaop'},
      ),
      _ => null,
    };
    final uri =
        link != null &&
            link.scheme == 'https' &&
            fallback != null &&
            link.host == fallback.host
        ? link
        : fallback;
    if (uri == null || !await _openManagementUrl(uri)) {
      throw const ProPurchaseException(
        'No se pudo abrir la gestión de tu suscripción. Consulta las suscripciones en la tienda donde la contrataste.',
      );
    }
  }

  @override
  Future<void> restore() async {
    await Purchases.restorePurchases();
  }
}

class RevenueCatProPurchaseRepository
    implements
        ProPurchaseRepository,
        ProSubscriptionManagement,
        ProSandboxRefund,
        ProMilitaryPromotion,
        ProCampaignPromotion {
  @override
  final ProContracts contracts;
  RevenueCatProPurchaseRepository({
    required this.contracts,
    required this.configuration,
    required this.store,
    required this.owner,
    required this.confirm,
    this.promotionClient,
    Future<void> Function()? waitBeforeConfirmationRetry,
  }) : _waitBeforeConfirmationRetry =
           waitBeforeConfirmationRetry ?? _waitForConfirmation;
  final ProPurchaseConfiguration configuration;
  final ProStoreGateway store;
  final String? Function() owner;
  final Future<ProAccess> Function(String userId) confirm;
  final SupabaseClient? promotionClient;
  @override
  ProNativeStore? get nativeStore => configuration.nativeStore;
  @override
  bool get militaryEnabled =>
      enabled &&
      nativeStore != null &&
      promotionClient != null &&
      store is RevenueCatStoreGateway;

  @override
  bool get managementEnabled =>
      enabled && nativeStore != null && store is RevenueCatStoreGateway;

  @override
  bool get sandboxRefundEnabled =>
      managementEnabled && nativeStore == ProNativeStore.apple;

  @override
  Future<bool> requestSandboxRefund() => _run((userId) async {
    if (!sandboxRefundEnabled) {
      throw const ProPurchaseException('Devolución de prueba no disponible.');
    }
    return (store as RevenueCatStoreGateway).requestSandboxRefund(
      () => _checkOwner(userId),
    );
  });

  @override
  Future<void> manageSubscription() => _run((userId) async {
    if (!managementEnabled) {
      throw const ProPurchaseException('Gestión de suscripción no disponible.');
    }
    await (store as RevenueCatStoreGateway).manageSubscription(
      () => _checkOwner(userId),
    );
  });

  Future<dynamic> _promotionRpc(
    String function, [
    Map<String, dynamic>? params,
  ]) async {
    if (!militaryEnabled) {
      throw const ProPurchaseException('Oferta de prueba no disponible.');
    }
    try {
      return await promotionClient!.rpc(function, params: params);
    } on PostgrestException {
      throw const ProPurchaseException(
        'No se pudo validar la promoción. Vuelve a intentarlo.',
      );
    }
  }

  @override
  Future<bool> hasMilitaryPromotion() =>
      _run((_) async => await _promotionRpc('has_military_promotion') == true);
  @override
  Future<MilitaryPromotionRequest> militaryRequest() => _run(
    (_) async => MilitaryPromotionRequest.fromJson(
      Map<String, dynamic>.from(
        await _promotionRpc('get_my_military_request') as Map,
      ),
    ),
  );
  @override
  Future<MilitaryPromotionRequest> submitMilitaryRequest() => _run(
    (_) async => MilitaryPromotionRequest.fromJson(
      Map<String, dynamic>.from(
        await _promotionRpc('submit_military_request', {
          'p_declared_active': true,
        }) as Map,
      ),
    ),
  );
  @override
  Future<ProStoreProduct> militaryProduct() => _run((userId) async {
    if (await _promotionRpc('has_military_promotion') != true) {
      throw const ProPurchaseException('La tarifa militar no está autorizada.');
    }
    _checkOwner(userId);
    return (store as RevenueCatStoreGateway).militaryProduct();
  });
  @override
  Future<ProAccess> buyMilitaryOffer() => _run((userId) async {
    if (nativeStore == null ||
        await _promotionRpc('has_military_promotion') != true) {
      throw const ProPurchaseException(
        'La autorización de la tarifa ya no está vigente.',
      );
    }
    final gateway = store as RevenueCatStoreGateway;
    final active = await gateway.activeProProductIdentifier();
    if (ProPurchaseConfiguration.isMilitaryProduct(active)) {
      return _confirmPurchase(userId);
    }
    if (active != null) {
      throw const ProPurchaseException(
        'Tu suscripción actual sigue activa. Podrás contratar la tarifa militar al terminar ese periodo.',
      );
    }
    await gateway.ensureNoAppleSubscription();
    _checkOwner(userId);
    await gateway.buyMilitaryOffer();
    return _confirmPurchase(userId);
  });

  String get _campaignStore =>
      nativeStore == ProNativeStore.apple ? 'apple' : 'google';

  @override
  Future<List<ProCampaignRedemption>> campaignRedemptions() => _run((_) async {
    final result = await _promotionRpc('get_my_pro_campaigns') as List;
    return result
        .map(
          (item) => ProCampaignRedemption.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  });

  @override
  Future<ProCampaignRedemption> redeemCampaign(String code) => _run(
    (_) async => ProCampaignRedemption.fromJson(
      Map<String, dynamic>.from(
        await _promotionRpc('redeem_pro_campaign', {
          'p_code': code,
          'p_store': _campaignStore,
        }) as Map,
      ),
    ),
  );

  @override
  Future<ProAccess> buyCampaign(String redemptionId) => _run((userId) async {
    final redemption = ProCampaignRedemption.fromJson(
      Map<String, dynamic>.from(
        await _promotionRpc('get_my_pro_campaign_purchase', {
          'p_redemption_id': redemptionId,
          'p_store': _campaignStore,
        }) as Map,
      ),
    );
    final gateway = store as RevenueCatStoreGateway;
    if (await gateway.hasActivePro()) return _confirmPurchase(userId);
    if (redemption.status != 'assigned') {
      throw const ProPurchaseException('La promoción ya no está disponible.');
    }
    await gateway.ensureNoAppleSubscription();
    _checkOwner(userId);
    await gateway.buyCampaign(redemption);
    return _confirmPurchase(userId);
  });
  final Future<void> Function() _waitBeforeConfirmationRetry;
  static Future<void> _waitForConfirmation() =>
      Future<void>.delayed(const Duration(seconds: 6));
  Future<void> _queue = Future.value();
  @override
  bool get enabled => configuration.enabled;
  @override
  String get unavailableMessage => configuration.unavailableMessage;

  Future<T> _run<T>(Future<T> Function(String userId) action) {
    final current = owner();
    if (!enabled) return Future.error(ProPurchaseException(unavailableMessage));
    if (current == null) {
      return Future.error(
        const ProPurchaseException('Inicia sesión para continuar.'),
      );
    }
    // El SDK comparte identidad global: no se solapan logIn/compra/restauración.
    final result = _queue.then((_) async {
      _checkOwner(current);
      try {
        await store.identify(current);
        _checkOwner(current);
        final value = await action(current);
        _checkOwner(current);
        return value;
      } on PlatformException catch (error) {
        final code = int.tryParse(error.code);
        if (code == PurchasesErrorCode.purchaseCancelledError.index) {
          throw const ProPurchaseException(
            'Has cancelado la compra.',
            cancelled: true,
          );
        }
        if (code == PurchasesErrorCode.paymentPendingError.index) {
          throw const ProPurchaseException(
            'La compra está pendiente. Comprobaremos el acceso cuando se confirme.',
            pending: true,
          );
        }
        throw const ProPurchaseException(
          'No se ha podido completar la operación. Vuelve a intentarlo.',
        );
      }
    });
    _queue = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  void _checkOwner(String userId) {
    if (owner() != userId) {
      throw const ProPurchaseException(
        'La cuenta ha cambiado. Vuelve a abrir Mi suscripción.',
      );
    }
  }

  Future<ProAccess> _confirm(String userId) async {
    _checkOwner(userId);
    try {
      final access = await confirm(userId).timeout(const Duration(seconds: 12));
      _checkOwner(userId);
      if (access.userId != userId) {
        throw const ProPurchaseException('La cuenta ha cambiado.');
      }
      return access;
    } on ProPurchaseException {
      rethrow;
    } catch (_) {
      throw const ProPurchaseException(
        'La operación se ha registrado. Falta confirmar el acceso; no repitas la compra.',
        pending: true,
      );
    }
  }

  Future<ProAccess> _confirmPurchase(String userId) async {
    // El proveedor y el webhook pueden llegar después de cerrar el diálogo.
    // Se supera la ventana de 5 s del servidor sin emitir otra compra.
    ProAccess? lastAccess;
    for (var attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        await _waitBeforeConfirmationRetry();
        _checkOwner(userId);
      }
      try {
        lastAccess = await _confirm(userId);
        if (lastAccess.hasPersonalSubscription) return lastAccess;
      } on ProPurchaseException catch (error) {
        if (!error.pending || attempt == 2) rethrow;
      }
    }
    if (lastAccess!.isPro) {
      throw const ProPurchaseException(
        'Tu acceso Pro incluido está activo. Aún falta confirmar la compra personal.',
        pending: true,
      );
    }
    return lastAccess;
  }

  @override
  Future<List<ProStoreProduct>> products() => _run((_) => store.products());
  @override
  Future<ProAccess> purchase(ProBillingPeriod period) => _run((userId) async {
    // Un recibo ya activo debe conciliarse, no comprarse de nuevo.
    final active = await store.hasActivePro();
    _checkOwner(userId);
    if (active) return _confirmPurchase(userId);
    if (period == ProBillingPeriod.annual &&
        militaryEnabled &&
        await _promotionRpc('has_military_promotion') == true) {
      throw const ProPurchaseException(
        'Tu tarifa ha cambiado. Actualiza las modalidades antes de comprar.',
      );
    }
    if (store case final RevenueCatStoreGateway gateway) {
      await gateway.ensureNoAppleSubscription();
    }
    _checkOwner(userId);
    await store.purchase(period);
    return _confirmPurchase(userId);
  });
  @override
  Future<ProAccess> restore() => _run((userId) async {
    await store.restore();
    return _confirm(userId);
  });
  @override
  Future<ProAccess> synchronize() => _run(_confirm);

  static Future<ProAccess> confirmWithSupabase(
    SupabaseClient client,
    String userId,
  ) async {
    final response = await client.functions.invoke(
      'revenuecat-sync',
      body: {'expected_user_id': userId},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return ProAccess.fromJson(Map<String, dynamic>.from(data['access'] as Map));
  }
}
