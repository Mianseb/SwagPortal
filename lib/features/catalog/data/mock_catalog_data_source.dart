import 'dto/product_dto.dart';

abstract interface class CatalogDataSource {
  Future<List<ProductDto>> fetchProducts();
}

final class MockCatalogDataSource implements CatalogDataSource {
  @override
  Future<List<ProductDto>> fetchProducts() async => const [
    ProductDto(
      id: 'hoodie',
      name: 'Amazon Hoodie',
      points: 32,
      stock: 14,
      category: 'Apparel',
      description:
          'Stay comfortable and show your Amazon pride with this premium '
          'hoodie. Soft, durable, and perfect for any season.',
      rating: 4.8,
      reviewCount: 320,
      colors: [
        ProductColorDto(name: 'Black', argb: 0xFF111820),
        ProductColorDto(name: 'Gray', argb: 0xFF8A8F98),
        ProductColorDto(name: 'Navy', argb: 0xFF1F3A68),
      ],
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
    ),
    ProductDto(
      id: 'backpack',
      name: 'Backpack',
      points: 43,
      stock: 8,
      category: 'Accessories',
      description:
          'A durable everyday backpack with padded straps and room for a '
          'laptop, lunch and everything in between.',
      rating: 4.7,
      reviewCount: 188,
      colors: [
        ProductColorDto(name: 'Olive', argb: 0xFF6B7241),
        ProductColorDto(name: 'Black', argb: 0xFF111820),
      ],
    ),
    ProductDto(
      id: 'bottle',
      name: 'Insulated Bottle',
      points: 18,
      stock: 31,
      category: 'Home & Living',
      description:
          'Double-wall insulated bottle that keeps drinks cold for 24 hours '
          'or hot for 12.',
      rating: 4.6,
      reviewCount: 241,
      colors: [
        ProductColorDto(name: 'Black', argb: 0xFF111820),
        ProductColorDto(name: 'Silver', argb: 0xFFB8BEC8),
      ],
    ),
    ProductDto(
      id: 'cap',
      name: 'Amazon Cap',
      points: 18,
      stock: 22,
      category: 'Apparel',
      description: 'Classic adjustable cap with an embroidered Amazon smile.',
      rating: 4.5,
      reviewCount: 97,
      colors: [
        ProductColorDto(name: 'Black', argb: 0xFF111820),
        ProductColorDto(name: 'Navy', argb: 0xFF1F3A68),
      ],
    ),
  ];
}
