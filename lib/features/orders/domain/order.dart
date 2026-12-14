import 'package:equatable/equatable.dart';

import '../../cart/domain/cart_item.dart';

enum OrderStatus { pending, confirmed, readyForPickup, collected, failed }

final class Order extends Equatable {
  const Order({
    required this.id,
    required this.items,
    required this.totalPoints,
    required this.status,
    required this.createdAt,
    required this.pickupLocation,
    this.statusDate,
  });

  /// Display id without the leading `#`, e.g. `SW123456`.
  final String id;
  final List<CartItem> items;
  final int totalPoints;
  final OrderStatus status;
  final DateTime createdAt;
  final String pickupLocation;

  /// Pick-up date, estimate or cancellation date depending on [status].
  final DateTime? statusDate;

  int get itemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  @override
  List<Object?> get props => [
    id,
    items,
    totalPoints,
    status,
    createdAt,
    pickupLocation,
    statusDate,
  ];
}
