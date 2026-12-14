final class ProductColorDto {
  const ProductColorDto({required this.name, required this.argb});

  factory ProductColorDto.fromMap(Map<String, Object?> map) =>
      ProductColorDto(name: map['name']! as String, argb: map['argb']! as int);

  final String name;
  final int argb;
}

final class ProductDto {
  const ProductDto({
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

  factory ProductDto.fromMap(Map<String, Object?> map) => ProductDto(
    id: map['id']! as String,
    name: map['name']! as String,
    points: map['points']! as int,
    stock: map['stock']! as int,
    category: map['category']! as String,
    description: (map['description'] as String?) ?? '',
    rating: ((map['rating'] as num?) ?? 0).toDouble(),
    reviewCount: (map['reviewCount'] as int?) ?? 0,
    colors: ((map['colors'] as List<Object?>?) ?? const [])
        .cast<Map<String, Object?>>()
        .map(ProductColorDto.fromMap)
        .toList(growable: false),
    sizes: ((map['sizes'] as List<Object?>?) ?? const []).cast<String>().toList(
      growable: false,
    ),
  );

  final String id;
  final String name;
  final int points;
  final int stock;
  final String category;
  final String description;
  final double rating;
  final int reviewCount;
  final List<ProductColorDto> colors;
  final List<String> sizes;
}
