import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import '../domain/catalog_repository.dart';
import '../domain/product.dart';
import 'mappers/product_mapper.dart';
import 'mock_catalog_data_source.dart';

final class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository(this._dataSource);

  final CatalogDataSource _dataSource;

  Future<List<Product>> _products() async {
    final dtos = await _dataSource.fetchProducts();
    return dtos.map(ProductMapper.toDomain).toList(growable: false);
  }

  @override
  Future<Either<Failure, Product>> getProduct(String id) async {
    try {
      final product = (await _products())
          .where((item) => item.id == id)
          .firstOrNull;
      return product == null
          ? const Left(UnexpectedFailure('Product not found.'))
          : Right(product);
    } on Object {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<Product>>> search({
    required String query,
    String? category,
  }) async {
    try {
      final normalized = query.trim().toLowerCase();
      final result = (await _products())
          .where((product) {
            final matchesQuery =
                normalized.isEmpty ||
                product.name.toLowerCase().contains(normalized);
            final matchesCategory =
                category == null || product.category == category;
            return matchesQuery && matchesCategory;
          })
          .toList(growable: false);
      return Right(result);
    } on Object {
      return const Left(UnexpectedFailure());
    }
  }
}
