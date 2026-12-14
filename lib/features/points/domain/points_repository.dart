import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import 'ledger_entry.dart';

abstract interface class PointsRepository {
  Future<Either<Failure, List<LedgerEntry>>> ledger();
}
