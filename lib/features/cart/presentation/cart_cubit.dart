import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:swagportal/features/cart/domain/cart_item.dart';
import 'package:swagportal/features/catalog/domain/product.dart';

final class CartState extends Equatable {
  const CartState({this.items = const []});

  final List<CartItem> items;

  int get totalPoints => items.fold<int>(0, (sum, item) => sum + item.subtotal);
  int get itemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);
  int get count => itemCount;

  CartState copyWith({List<CartItem>? items}) =>
      CartState(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}

final class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void add(Product product, {String? variant}) {
    if (product.stock <= 0) return;
    final line = CartItem(product: product, quantity: 1, variant: variant);
    final exists = state.items.any((item) => item.lineId == line.lineId);
    if (!exists) {
      emit(state.copyWith(items: [...state.items, line]));
      return;
    }
    increment(line.lineId);
  }

  void increment(String lineId) => _mapLine(lineId, (item) {
    if (item.quantity >= item.product.stock) return item;
    return item.copyWith(quantity: item.quantity + 1);
  });

  /// Never drops below one; use [remove] to delete a line.
  void decrement(String lineId) => _mapLine(lineId, (item) {
    if (item.quantity <= 1) return item;
    return item.copyWith(quantity: item.quantity - 1);
  });

  CartItem? remove(String lineId) {
    final removed = state.items
        .where((item) => item.lineId == lineId)
        .firstOrNull;
    if (removed == null) return null;
    emit(
      state.copyWith(
        items: state.items
            .where((item) => item.lineId != lineId)
            .toList(growable: false),
      ),
    );
    return removed;
  }

  void restore(CartItem item) {
    if (state.items.any((current) => current.lineId == item.lineId)) {
      increment(item.lineId);
      return;
    }
    emit(state.copyWith(items: [...state.items, item]));
  }

  void clear() => emit(const CartState());

  void _mapLine(String lineId, CartItem Function(CartItem item) update) {
    emit(
      state.copyWith(
        items: state.items
            .map((item) => item.lineId == lineId ? update(item) : item)
            .toList(growable: false),
      ),
    );
  }
}
