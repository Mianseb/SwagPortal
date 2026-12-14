import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import '../../orders/domain/order_repository.dart';
import '../../points/domain/calculate_balance.dart';
import 'checkout_result.dart';

final class RedeemCart {
  const RedeemCart(this._orders, this._balance);

  final OrderRepository _orders;
  final CalculateBalance _balance;

  Future<Either<Failure, CheckoutResult>> call(CheckoutRequest request) async {
    if (request.items.isEmpty)
      return const Left(ValidationFailure('Your cart is empty.'));
    if (request.totalPoints <= 0)
      return const Left(
        ValidationFailure('The order total must be greater than zero.'),
      );

    final balanceResult = await _balance();
    return balanceResult.fold(Left.new, (summary) {
      if (request.totalPoints > summary.balance) {
        return const Left(
          InsufficientPointsFailure(
            'You do not have enough points for this order.',
          ),
        );
      }
      return _orders.redeem(request);
    });
  }
}
