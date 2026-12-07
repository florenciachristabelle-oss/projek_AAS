class DrinkModel {
  final int id;
  final int categoryId;
  final String name;
  final int price;
  final int stock;
  final String? imageUrl;
  final String? categoryName;

  DrinkModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.stock,
    this.imageUrl,
    this.categoryName,
  });

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();

    final cleaned = value.toString().trim();
    if (cleaned.isEmpty || cleaned.toLowerCase() == 'null') {
      return fallback;
    }

    final parsedInt = int.tryParse(cleaned);
    if (parsedInt != null) return parsedInt;

    final parsedDouble = double.tryParse(cleaned);
    if (parsedDouble != null) return parsedDouble.toInt();

    return fallback;
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    if (value is Map) {
      final dynamic nestedName = value['name'] ?? value['title'];
      return nestedName?.toString();
    }
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }

  factory DrinkModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawCategory = json['category'];
    final dynamic rawCategoryId = json['category_id'] ??
        json['categoryId'] ??
        (rawCategory is Map ? rawCategory['id'] : null);

    final dynamic rawImage = json['image_url'] ??
        json['imageUrl'] ??
        json['image'] ??
        json['thumbnail'];

    final dynamic rawCategoryName = json['category_name'] ??
        json['categoryName'] ??
        rawCategory;

    return DrinkModel(
      id: _parseInt(json['id'] ?? json['product_id'] ?? json['productId']),
      categoryId: _parseInt(rawCategoryId),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      price: _parseInt(json['price']),
      stock: _parseInt(json['stock']),
      imageUrl: _parseNullableString(rawImage),
      categoryName: _parseNullableString(rawCategoryName),
    );
  }
}