import 'package:fpdart/fpdart.dart' hide Order;

import 'package:swagportal/core/error/failure.dart';
import 'package:swagportal/features/cart/domain/cart_item.dart';
import 'package:swagportal/features/catalog/data/mock_catalog_repository.dart';
import 'package:swagportal/features/catalog/domain/product.dart';
import 'package:swagportal/features/checkout/domain/checkout_result.dart';
import 'package:swagportal/features/orders/domain/order.dart';
import 'package:swagportal/features/orders/domain/order_repository.dart';

final class MockOrderRepository implements OrderRepository {
  MockOrderRepository(this._catalog);

  final MockCatalogRepository _catalog;
  final List<Order> _orders = [];
  bool _seeded = false;

  Future<Product?> _product(String id) async =>
      (await _catalog.getProduct(id))
          .fold<Product?>((failure) => null, (value) => value);

  Future<void> _seed() async {
    if (_seeded) return;
    _seeded = true;
    final hoodie = await _product('hoodie');
    final backpack = await _product('backpack');
    final bottle = await _product('bottle');
    final cap = await _product('cap');
    if (hoodie == null || backpack == null || bottle == null || cap == null) {
      return;
    }
    const main = 'SNN5 - FC (Dublin, IE)';
    _orders.addAll([
      Order(
        id: 'SW123456',
        items: [
          CartItem(product: hoodie, quantity: 1, variant: 'Black · M'),
          CartItem(product: backpack, quantity: 1, variant: 'Olive'),
        ],
        totalPoints: hoodie.points + backpack.points,
        status: OrderStatus.readyForPickup,
        createdAt: DateTime(2026, 9, 11, 10, 24),
        pickupLocation: main,
      ),
      Order(
        id: 'SW123455',
        items: [CartItem(product: backpack, quantity: 1, variant: 'Olive')],
        totalPoints: backpack.points,
        status: OrderStatus.collected,
        createdAt: DateTime(2026, 9, 6, 9, 5),
        pickupLocation: main,
        statusDate: DateTime(2026, 9, 8),
      ),
      Order(
        id: 'SW123454',
        items: [CartItem(product: bottle, quantity: 1, variant: 'Black')],
        totalPoints: bottle.points,
        status: OrderStatus.pending,
        createdAt: DateTime(2026, 9, 12, 14, 40),
        pickupLocation: 'SNN5 - FC (Dublin, IE)',
        statusDate: DateTime(2026, 9, 15),
      ),
      Order(
        id: 'SW123453',
        items: [CartItem(product: cap, quantity: 1, variant: 'Black')],
        totalPoints: cap.points,
        status: OrderStatus.failed,
        createdAt: DateTime(2024, 10, 27, 16, 2),
        pickupLocation: main,
        statusDate: DateTime(2024, 10, 28),
      ),
    ]);
  }

  @override
  Future<Either<Failure, List<Order>>> orders() async {
    await _seed();
    return Right(List.unmodifiable(_orders));
  }

  @override
  Future<Either<Failure, CheckoutResult>> redeem(
    CheckoutRequest request,
  ) async {
    await _seed();
    final items = <CartItem>[];
    for (final requestItem in request.items) {
      final product = await _product(requestItem.productId);
      if (product == null) {
        return const Left(UnexpectedFailure('Product unavailable.'));
      }
      if (requestItem.quantity <= 0 || requestItem.quantity > product.stock) {
        return const Left(
          ValidationFailure('One or more quantities are unavailable.'),
        );
      }
      items.add(
        CartItem(
          product: product,
          quantity: requestItem.quantity,
          variant: requestItem.variant,
        ),
      );
    }

    final total = items.fold<int>(0, (sum, item) => sum + item.subtotal);
    if (total != request.totalPoints) {
      return const Left(
        ValidationFailure(
          'The order total has changed. Please review your cart.',
        ),
      );
    }

    final now = DateTime.now();
    final suffix = (now.microsecondsSinceEpoch % 1000000).toString().padLeft(
      6,
      '0',
    );
    final order = Order(
      id: 'SW$suffix',
      items: items,
      totalPoints: total,
      status: OrderStatus.pending,
      createdAt: now,
      pickupLocation: request.pickupLocation,
    );
    _orders.insert(0, order);
    return Right(CheckoutResult(order: order));
  }
}
