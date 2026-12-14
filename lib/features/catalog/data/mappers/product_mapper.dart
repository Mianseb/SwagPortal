import 'dart:ui' show Color;

import 'package:swagportal/features/catalog/data/dto/product_dto.dart';
import 'package:swagportal/features/catalog/domain/product.dart';

abstract final class ProductMapper {
  static Product toDomain(ProductDto dto) => Product(
    id: dto.id,
    name: dto.name,
    points: dto.points,
    stock: dto.stock,
    category: dto.category,
    description: dto.description,
    rating: dto.rating,
    reviewCount: dto.reviewCount,
    colors: dto.colors
        .map((c) => ProductColor(name: c.name, color: Color(c.argb)))
        .toList(growable: false),
    sizes: dto.sizes,
  );
}
