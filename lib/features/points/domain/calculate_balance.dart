import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import 'ledger_entry.dart';
import 'points_repository.dart';

typedef BalanceSummary = ({
  List<LedgerEntry> ledger,
  int balance,
  int earned,
  int spent,
  int orders,
  int logins,
});

final class CalculateBalance {
  const CalculateBalance(this._repository);
  final PointsRepository _repository;

  /// Demo value until authenticated login events are persisted by an API.
  static const _mockLoginCount = 9;

  Future<Either<Failure, BalanceSummary>> call() async {
    final result = await _repository.ledger();
    return result.map((entries) {
      final earned = entries
          .where((entry) => !entry.isSpend)
          .fold<int>(0, (sum, entry) => sum + entry.points);
      final spent = entries
          .where((entry) => entry.isSpend)
          .fold<int>(0, (sum, entry) => sum + entry.points.abs());
      return (
        ledger: entries,
        balance: earned - spent,
        earned: earned,
        spent: spent,
        orders: entries.where((entry) => entry.isSpend).length,
        logins: _mockLoginCount,
      );
    });
  }
}
