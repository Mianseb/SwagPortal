import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/load_orders.dart';
import '../domain/order.dart';

enum OrdersFilter { all, readyForPickup }

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();
  @override
  List<Object?> get props => [];
}

final class OrdersStarted extends OrdersEvent {}

final class OrdersRetryRequested extends OrdersEvent {}

final class OrdersFilterChanged extends OrdersEvent {
  const OrdersFilterChanged(this.filter);
  final OrdersFilter filter;
  @override
  List<Object?> get props => [filter];
}

sealed class OrdersState extends Equatable {
  const OrdersState();
  @override
  List<Object?> get props => [];
}

final class OrdersLoading extends OrdersState {}

final class OrdersSuccess extends OrdersState {
  const OrdersSuccess(this.orders, {this.filter = OrdersFilter.all});
  final List<Order> orders;
  final OrdersFilter filter;

  List<Order> get visible => switch (filter) {
    OrdersFilter.all => orders,
    OrdersFilter.readyForPickup =>
      orders
          .where((order) => order.status == OrderStatus.readyForPickup)
          .toList(growable: false),
  };

  @override
  List<Object?> get props => [orders, filter];
}

final class OrdersFailure extends OrdersState {
  const OrdersFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._loadOrders) : super(OrdersLoading()) {
    on<OrdersStarted>(_load);
    on<OrdersRetryRequested>(_load);
    on<OrdersFilterChanged>(_onFilterChanged);
  }

  final LoadOrders _loadOrders;

  Future<void> _load(OrdersEvent event, Emitter<OrdersState> emit) async {
    final filter = switch (state) {
      OrdersSuccess(:final filter) => filter,
      _ => OrdersFilter.all,
    };
    emit(OrdersLoading());
    try {
      final result = await _loadOrders();
      result.fold(
        (failure) => emit(OrdersFailure(failure.message)),
        (orders) => emit(OrdersSuccess(orders, filter: filter)),
      );
    } catch (_) {
      emit(
        const OrdersFailure('Orders could not be loaded. Please try again.'),
      );
    }
  }

  void _onFilterChanged(OrdersFilterChanged event, Emitter<OrdersState> emit) {
    final current = state;
    if (current is OrdersSuccess) {
      emit(OrdersSuccess(current.orders, filter: event.filter));
    }
  }
}
