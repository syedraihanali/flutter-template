import '../../../core/core.dart';

@immutable
final class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.oldPrice,
    this.text = '',
    this.image,
    this.stock,
  });

  factory Product.fromJson(Json json) {
    final currency = json.requireString('currency');
    final oldPrice = json.getIntOrNull('old_price');
    return Product(
      id: json.requireString('id'),
      name: json.getString('name'),
      price: Money(json.getInt('price'), currency),
      oldPrice: oldPrice == null ? null : Money(oldPrice, currency),
      text: json.getString('text'),
      image: json.getStringOrNull('image'),
      stock: json.getIntOrNull('stock'),
    );
  }

  final String id;
  final String name;
  final Money price;

  /// The price before a sale.
  final Money? oldPrice;
  final String text;
  final String? image;

  /// How many are left, or null when the server does not tell.
  final int? stock;

  bool get isSoldOut => stock == 0;
}
