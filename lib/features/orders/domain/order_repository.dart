import 'package:fpdart/fpdart.dart' hide Order;

import 'package:swagportal/core/error/failure.dart';
import 'package:swagportal/features/checkout/domain/checkout_result.dart';
import 'package:swagportal/features/orders/domain/order.dart';

abstract interface class OrderRepository {
  Future<Either<Failure, List<Order>>> orders();
  Future<Either<Failure, CheckoutResult>> redeem(CheckoutRequest request);
}
