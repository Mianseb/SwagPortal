import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:swagportal/features/points/domain/calculate_balance.dart';
import 'package:swagportal/features/points/domain/ledger_entry.dart';

sealed class PointsState extends Equatable {
  const PointsState();
  @override
  List<Object?> get props => [];
}

final class PointsLoading extends PointsState {}

final class PointsSuccess extends PointsState {
  const PointsSuccess({
    required this.ledger,
    required this.balance,
    required this.earned,
    required this.spent,
    required this.orders,
    required this.logins,
  });
  final List<LedgerEntry> ledger;
  final int balance;
  final int earned;
  final int spent;
  final int orders;
  final int logins;
  @override
  List<Object?> get props => [ledger, balance, earned, spent, orders, logins];
}

final class PointsFailure extends PointsState {
  const PointsFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class PointsCubit extends Cubit<PointsState> {
  PointsCubit(this._calculateBalance) : super(PointsLoading());
  final CalculateBalance _calculateBalance;

  Future<void> load() async {
    emit(PointsLoading());
    try {
      final result = await _calculateBalance();
      result.fold(
        (failure) => emit(PointsFailure(failure.message)),
        (s) => emit(
          PointsSuccess(
            ledger: s.ledger,
            balance: s.balance,
            earned: s.earned,
            spent: s.spent,
            orders: s.orders,
            logins: s.logins,
          ),
        ),
      );
    } catch (_) {
      emit(const PointsFailure('Rewards balance could not be loaded.'));
    }
  }
}
