import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'dimensions.dart';
import 'product.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({this.fail = false});

  bool fail;

  static const products = [
    Product(
      id: 1,
      title: 'Essence Mascara Lash Princess',
      description: 'A mascara for added volume.',
      category: 'beauty',
      price: 9.99,
      dimensions: Dimensions(width: 15, height: 13.08, depth: 22.35),
      brand: 'Essence',
    ),
    Product(
      id: 2,
      title: 'Eyeshadow Palette with Mirror',
      description: 'A palette with a built-in mirror.',
      category: 'beauty',
      price: 19.99,
      dimensions: Dimensions(width: 12, height: 12.43, depth: 29.6),
    ),
  ];

  @override
  Future<CatalogueResult> getAll(String query) async {
    if (fail) throw const NoConnectionException();
    return (
      items: products
          .where(
            (product) =>
                product.title.toLowerCase().contains(query.toLowerCase()),
          )
          .toList(),
      fromCache: false,
    );
  }
}
