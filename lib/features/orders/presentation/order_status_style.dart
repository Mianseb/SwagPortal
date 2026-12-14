import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/utils/formatters.dart';
import 'package:swagportal/features/orders/domain/order.dart';

/// Presentation helpers for [OrderStatus].
extension OrderStatusStyle on OrderStatus {
  String get label => switch (this) {
    OrderStatus.readyForPickup => 'Ready for pickup',
    OrderStatus.collected => 'Delivered',
    OrderStatus.pending || OrderStatus.confirmed => 'Processing',
    OrderStatus.failed => 'Cancelled',
  };

  Color get color => switch (this) {
    OrderStatus.readyForPickup || OrderStatus.collected => AppColors.green,
    OrderStatus.pending || OrderStatus.confirmed => AppColors.blue,
    OrderStatus.failed => AppColors.red,
  };

  IconData get icon => switch (this) {
    OrderStatus.readyForPickup ||
    OrderStatus.collected => Icons.check_circle_rounded,
    OrderStatus.pending || OrderStatus.confirmed => Icons.schedule_rounded,
    OrderStatus.failed => Icons.cancel_rounded,
  };
}

extension OrderStatusCaption on Order {
  /// Secondary line under the status chip, or `null` when there is none.
  String? get statusCaption {
    final date = statusDate;
    if (date == null) return null;
    return switch (status) {
      OrderStatus.collected => 'Picked up ${AppFormat.date(date)}',
      OrderStatus.pending ||
      OrderStatus.confirmed => 'Estimated ${AppFormat.date(date)}',
      OrderStatus.failed => AppFormat.date(date),
      OrderStatus.readyForPickup => null,
    };
  }
}
