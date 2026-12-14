import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart' show Color;

final class ProductColor extends Equatable {
  const ProductColor({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  List<Object?> get props => [name, color];
}

final class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.points,
    required this.stock,
    required this.category,
    this.description = '',
    this.rating = 0,
    this.reviewCount = 0,
    this.colors = const [],
    this.sizes = const [],
  });

  final String id;
  final String name;
  final int points;
  final int stock;
  final String category;
  final String description;
  final double rating;
  final int reviewCount;
  final List<ProductColor> colors;

  /// Empty for one-size items such as backpacks and bottles.
  final List<String> sizes;

  bool get inStock => stock > 0;

  @override
  List<Object?> get props => [
    id,
    name,
    points,
    stock,
    category,
    description,
    rating,
    reviewCount,
    colors,
    sizes,
  ];
}
