import 'drink_model.dart';

class CartModel {
  final int id;
  final int quantity;
  final DrinkModel product;

  CartModel({
    required this.id,
    required this.quantity,
    required this.product,
  });

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim()) ?? fallback;
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawProduct = json['product'];
    final Map<String, dynamic> productData = rawProduct is Map
        ? Map<String, dynamic>.from(rawProduct)
        : Map<String, dynamic>.from(json);

    final dynamic rawId = json['id'] ?? json['cart_id'] ?? json['cartId'];
    final dynamic rawQty = json['quantity'] ?? json['qty'];

    return CartModel(
      id: _parseInt(rawId, fallback: 0),
      quantity: _parseInt(rawQty, fallback: 1),
      product: DrinkModel.fromJson(productData),
    );
  }

  int get subtotal => product.price * quantity;
}