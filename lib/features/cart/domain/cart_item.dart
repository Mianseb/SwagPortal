import 'package:equatable/equatable.dart';

import '../../catalog/domain/product.dart';

final class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity, this.variant});

  final Product product;
  final int quantity;

  /// Human-readable selection, e.g. `Black · M`.
  final String? variant;

  /// Same product in a different colour/size is a different cart line.
  String get lineId => '${product.id}|${variant ?? ''}';

  int get subtotal => product.points * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    quantity: quantity ?? this.quantity,
    variant: variant,
  );

  @override
  List<Object?> get props => [product, quantity, variant];
}
