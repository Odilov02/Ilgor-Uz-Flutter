import '../core/json.dart';

/// Ma'lumotnoma yozuvi: turkum, o'lchov birligi, xarajat turi.
class ReferenceItem {
  const ReferenceItem({required this.id, required this.name});

  factory ReferenceItem.fromJson(Map<String, dynamic> json) =>
      ReferenceItem(id: json['id'] as String, name: asString(json['name']));

  final String id;
  final String name;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.categoryName,
    required this.unitName,
    required this.price,
    required this.wholesalePrice,
    required this.workRate,
    required this.minStock,
    required this.imageUrl,
    required this.isActive,
    required this.stock,
    required this.isLowStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: asString(json['name']),
        sku: asString(json['sku']),
        categoryName: asString(json['categoryName']),
        unitName: asString(json['unitName']),
        price: asDouble(json['price']),
        wholesalePrice: asDouble(json['wholesalePrice']),
        workRate: asDouble(json['workRate']),
        minStock: asDouble(json['minStock']),
        imageUrl: asString(json['imageUrl']),
        isActive: json['isActive'] as bool? ?? true,
        stock: asDouble(json['stock']),
        isLowStock: json['isLowStock'] as bool? ?? false,
      );

  final String id;
  final String name;
  final String sku;
  final String categoryName;
  final String unitName;

  /// Chakana narx.
  final double price;

  /// Ulgurji (hamkorlar uchun) narx.
  final double wholesalePrice;

  /// Bir dona tayyorlash uchun ishchiga to'lanadigan haq.
  final double workRate;
  final double minStock;
  final String imageUrl;
  final bool isActive;
  final double stock;
  final bool isLowStock;
}

class Company {
  const Company({required this.name, required this.address, required this.phone, required this.allowNegativeStock});

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        name: asString(json['name']),
        address: asString(json['address']),
        phone: asString(json['phone']),
        allowNegativeStock: json['allowNegativeStock'] as bool? ?? false,
      );

  final String name;
  final String address;
  final String phone;
  final bool allowNegativeStock;
}
