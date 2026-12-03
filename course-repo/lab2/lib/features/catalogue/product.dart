import '../../core/api/json_object.dart';
import 'dimensions.dart';

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.dimensions,
    this.brand,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final Dimensions dimensions;
  final String? brand;

  factory Product.fromJson(Map<String, dynamic> fields) {
    final json = JsonObject(fields);
    return Product(
      id: json.read<num>('id').toInt(),
      title: json.read<String>('title'),
      description: json.read<String>('description'),
      category: json.read<String>('category'),
      price: json.read<num>('price').toDouble(),
      dimensions: Dimensions.fromObject(json.object('dimensions')),
      brand: json.read<String?>('brand'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'dimensions': dimensions.toJson(),
    'brand': brand,
  };

  Product copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? price,
    Dimensions? dimensions,
    String? brand,
    bool clearBrand = false,
  }) => Product(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    price: price ?? this.price,
    dimensions: dimensions ?? this.dimensions,
    brand: clearBrand ? null : brand ?? this.brand,
  );
}
