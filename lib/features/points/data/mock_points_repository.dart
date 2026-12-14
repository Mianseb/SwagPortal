import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import '../domain/ledger_entry.dart';
import '../domain/points_repository.dart';

final class MockPointsRepository implements PointsRepository {
  @override
  Future<Either<Failure, List<LedgerEntry>>> ledger() async => Right([
    LedgerEntry(
      id: '4',
      points: -43,
      createdAt: DateTime(2026, 9, 11, 10, 24),
      title: 'Order delivered',
      description: 'Backpack - #SW123456',
      kind: LedgerKind.orderDelivered,
    ),
    LedgerEntry(
      id: '3',
      points: 5,
      createdAt: DateTime(2026, 9, 7),
      title: 'Points awarded',
      description: 'Safety Milestone',
      kind: LedgerKind.pointsAwarded,
    ),
    LedgerEntry(
      id: '2',
      points: 3,
      createdAt: DateTime(2026, 9, 1),
      title: 'Points awarded',
      description: 'Team Recognition',
      kind: LedgerKind.recognition,
    ),
    LedgerEntry(
      id: '1',
      points: 73,
      createdAt: DateTime(2026, 8, 31),
      title: 'Points awarded',
      description: 'Monthly allocation',
      kind: LedgerKind.pointsAwarded,
    ),
  ]);
}
