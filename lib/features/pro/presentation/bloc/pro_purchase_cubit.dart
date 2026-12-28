import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/pro_access.dart';
import '../../domain/pro_offer.dart';
import '../../domain/pro_purchases.dart';

enum ProPurchasePhase {
  unavailable,
  loading,
  ready,
  working,
  pending,
  error,
  active,
}

class ProPurchaseState {
  const ProPurchaseState(
    this.phase, {
    this.products = const [],
    this.message,
    this.access,
  });
  final ProPurchasePhase phase;
  final List<ProStoreProduct> products;
  final String? message;
  final ProAccess? access;
}

class ProPurchaseCubit extends Cubit<ProPurchaseState> {
  ProPurchaseCubit(this.repository)
    : super(const ProPurchaseState(ProPurchasePhase.loading));
  final ProPurchaseRepository repository;
  bool _busy = false;
  ProMilitaryPromotion? get _military =>
      repository is ProMilitaryPromotion &&
          (repository as ProMilitaryPromotion).militaryEnabled
      ? repository as ProMilitaryPromotion
      : null;

  Future<List<ProStoreProduct>> _products() async {
    final ordinary = await repository.products();
    final promotion = _military;
    if (promotion == null || !await promotion.hasMilitaryPromotion()) {
      return ordinary;
    }
    final military = await promotion.militaryProduct();
    return [
      for (final product in ordinary)
        if (product.period == ProBillingPeriod.annual) military else product,
    ];
  }

  Future<void> refreshMilitaryEligibility() async {
    final promotion = _military;
    if (_busy ||
        isClosed ||
        promotion == null ||
        state.phase != ProPurchasePhase.ready) {
      return;
    }
    _busy = true;
    try {
      final eligible = await promotion.hasMilitaryPromotion();
      final shown = state.products.any((product) => product.isMilitary);
      if (eligible == shown || isClosed) return;
      emit(const ProPurchaseState(ProPurchasePhase.loading));
      final products = await _products();
      if (!isClosed) {
        emit(ProPurchaseState(ProPurchasePhase.ready, products: products));
      }
    } catch (_) {
      if (!isClosed && state.phase == ProPurchasePhase.loading) {
        emit(
          const ProPurchaseState(
            ProPurchasePhase.error,
            message: 'No se pudo actualizar la tarifa. Vuelve a intentarlo.',
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> load() async {
    if (_busy || isClosed) return;
    if (!repository.enabled) {
      emit(
        ProPurchaseState(
          ProPurchasePhase.unavailable,
          message: repository.unavailableMessage,
        ),
      );
      return;
    }
    _busy = true;
    emit(const ProPurchaseState(ProPurchasePhase.loading));
    try {
      final products = await _products();
      if (!isClosed) {
        emit(ProPurchaseState(ProPurchasePhase.ready, products: products));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const ProPurchaseState(
            ProPurchasePhase.error,
            message:
                'No se han podido cargar las modalidades. Vuelve a intentarlo.',
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> buy(
    ProBillingPeriod period, {
    required String acceptedBy,
  }) async {
    if (state.phase != ProPurchasePhase.ready ||
        !state.products.any((product) => product.period == period)) {
      return;
    }
    final product = state.products.firstWhere(
      (product) => product.period == period,
    );
    await _operate(() async {
      final promotion = _military;
      if (period == ProBillingPeriod.annual &&
          promotion != null &&
          await promotion.hasMilitaryPromotion() != product.isMilitary) {
        throw const _PriceChanged();
      }
      if (repository.contracts.account != acceptedBy) {
        throw const ProPurchaseException(
          'La cuenta ha cambiado. Revisa la oferta.',
        );
      }
      return product.isMilitary
          ? (repository as ProMilitaryPromotion).buyMilitaryOffer()
          : repository.purchase(period);
    }, freeIsPending: true);
  }

  Future<void> restore() => _operate(repository.restore);
  Future<void> synchronize() => _operate(repository.synchronize);
  Future<void> _operate(
    Future<ProAccess> Function() action, {
    bool freeIsPending = false,
  }) async {
    if (_busy || isClosed || !repository.enabled) return;
    final products = state.products;
    final wasPending = state.phase == ProPurchasePhase.pending;
    _busy = true;
    emit(ProPurchaseState(ProPurchasePhase.working, products: products));
    try {
      final access = await action();
      if (isClosed) return;
      final verifyingPurchase = freeIsPending || wasPending;
      final confirmed = verifyingPurchase
          ? access.hasPersonalSubscription
          : access.isPro;
      emit(
        ProPurchaseState(
          confirmed
              ? ProPurchasePhase.active
              : verifyingPurchase
              ? ProPurchasePhase.pending
              : ProPurchasePhase.ready,
          products: products,
          access: access,
          message: confirmed
              ? null
              : verifyingPurchase
              ? 'Todavía no se ha confirmado la compra personal. Comprueba de nuevo en unos segundos.'
              : 'No se han encontrado compras con acceso Pro vigente para esta cuenta.',
        ),
      );
    } on _PriceChanged {
      try {
        final changed = await _products();
        if (!isClosed) {
          emit(
            ProPurchaseState(
              ProPurchasePhase.ready,
              products: changed,
              message: 'Tu tarifa ha cambiado. Revisa el nuevo precio antes de comprar.',
            ),
          );
        }
      } catch (_) {
        if (!isClosed) {
          emit(
            const ProPurchaseState(
              ProPurchasePhase.error,
              message: 'No se pudo actualizar la tarifa. Vuelve a intentarlo.',
            ),
          );
        }
      }
    } on ProPurchaseException catch (error) {
      if (!isClosed) {
        emit(
          ProPurchaseState(
            error.pending || wasPending
                ? ProPurchasePhase.pending
                : ProPurchasePhase.ready,
            products: products,
            message: error.cancelled ? null : error.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          ProPurchaseState(
            wasPending ? ProPurchasePhase.pending : ProPurchasePhase.ready,
            products: products,
            message:
                'No se ha podido completar la operación. Vuelve a intentarlo.',
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }
}

class _PriceChanged implements Exception {
  const _PriceChanged();
}
