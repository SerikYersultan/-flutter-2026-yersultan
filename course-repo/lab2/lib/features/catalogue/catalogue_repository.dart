import 'product.dart';

typedef CatalogueResult = ({List<Product> items, bool fromCache});

abstract interface class CatalogueRepository {
  Future<CatalogueResult> getAll(String query);
}
