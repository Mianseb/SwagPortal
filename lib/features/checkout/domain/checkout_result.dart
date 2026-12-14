import 'package:equatable/equatable.dart';

import '../../orders/domain/order.dart';

final class CheckoutRequest extends Equatable {
  const CheckoutRequest({
    required this.items,
    required this.pickupLocation,
    required this.idempotencyKey,
    required this.totalPoints,
  });

  final List<({String productId, int quantity, String? variant})> items;
  final String pickupLocation;
  final String idempotencyKey;
  final int totalPoints;

  @override
  List<Object?> get props => [
    items,
    pickupLocation,
    idempotencyKey,
    totalPoints,
  ];
}

final class CheckoutResult extends Equatable {
  const CheckoutResult({required this.order});

  final Order order;

  @override
  List<Object?> get props => [order];
}
