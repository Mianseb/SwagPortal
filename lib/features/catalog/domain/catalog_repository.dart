import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import 'product.dart';

abstract interface class CatalogRepository {
  Future<Either<Failure, List<Product>>> search({
    required String query,
    String? category,
  });
  Future<Either<Failure, Product>> getProduct(String id);
}
