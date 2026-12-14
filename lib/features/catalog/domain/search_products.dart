import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import 'catalog_repository.dart';
import 'product.dart';

final class SearchProducts {
  const SearchProducts(this._repository);
  final CatalogRepository _repository;
  Future<Either<Failure, List<Product>>> call({
    required String query,
    String? category,
  }) => _repository.search(query: query, category: category);
}
