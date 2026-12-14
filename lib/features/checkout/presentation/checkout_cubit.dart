import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:swagportal/core/network/connectivity_service.dart';
import 'package:swagportal/features/cart/domain/cart_item.dart';
import 'package:swagportal/features/checkout/domain/checkout_result.dart';
import 'package:swagportal/features/checkout/domain/redeem_cart.dart';

sealed class CheckoutState extends Equatable {
  const CheckoutState();
  @override
  List<Object?> get props => [];
}

final class CheckoutIdle extends CheckoutState {}

final class CheckoutSubmitting extends CheckoutState {}

final class CheckoutSuccess extends CheckoutState {
  const CheckoutSuccess(this.result);
  final CheckoutResult result;
  @override
  List<Object?> get props => [result];
}

final class CheckoutFailure extends CheckoutState {
  const CheckoutFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._redeem, this._connectivity) : super(CheckoutIdle());

  final RedeemCart _redeem;
  final ConnectivityService _connectivity;
  bool _submitting = false;
  String? _idempotencyKey;

  Future<void> submit({
    required List<CartItem> items,
    required String pickupLocation,
  }) async {
    if (_submitting) return;
    if (!_connectivity.isOnline) {
      emit(
        const CheckoutFailure('Checkout is unavailable while you are offline.'),
      );
      return;
    }
    if (items.isEmpty) {
      emit(const CheckoutFailure('Your cart is empty.'));
      return;
    }

    _submitting = true;
    emit(CheckoutSubmitting());
    try {
      final request = CheckoutRequest(
        items: items
            .map(
              (item) => (
                productId: item.product.id,
                quantity: item.quantity,
                variant: item.variant,
              ),
            )
            .toList(growable: false),
        pickupLocation: pickupLocation,
        idempotencyKey: _idempotencyKey ??= DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        totalPoints: items.fold<int>(0, (sum, item) => sum + item.subtotal),
      );
      final result = await _redeem(request);
      result.fold((failure) => emit(CheckoutFailure(failure.message)), (
        success,
      ) {
        _idempotencyKey = null;
        emit(CheckoutSuccess(success));
      });
    } catch (_) {
      emit(
        const CheckoutFailure(
          'We could not complete the redemption. Please try again.',
        ),
      );
    } finally {
      _submitting = false;
    }
  }
}
