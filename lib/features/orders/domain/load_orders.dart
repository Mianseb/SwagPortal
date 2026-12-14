import 'package:fpdart/fpdart.dart' hide Order;

import 'package:swagportal/core/error/failure.dart';
import 'package:swagportal/features/orders/domain/order.dart';
import 'package:swagportal/features/orders/domain/order_repository.dart';

final class LoadOrders {
  const LoadOrders(this._repository);
  final OrderRepository _repository;
  Future<Either<Failure, List<Order>>> call() => _repository.orders();
}
