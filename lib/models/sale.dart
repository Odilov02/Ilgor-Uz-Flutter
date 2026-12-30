import '../core/json.dart';
import 'enums.dart';

class SaleItem {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.unitName,
    required this.quantity,
    required this.price,
    required this.amount,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) => SaleItem(
        productId: json['productId'] as String,
        productName: asString(json['productName']),
        unitName: asString(json['unitName']),
        quantity: asDouble(json['quantity']),
        price: asDouble(json['price']),
        amount: asDouble(json['amount']),
      );

  final String productId;
  final String productName;
  final String unitName;
  final double quantity;
  final double price;
  final double amount;
}

/// Savdo: chakana chek yoki hamkorga jo'natma. Ro'yxatda [items] bo'sh, to'liq ko'rinishda to'ldirilgan.
class Sale {
  const Sale({
    required this.id,
    required this.number,
    required this.date,
    required this.createdAt,
    required this.type,
    required this.partnerId,
    required this.partnerName,
    required this.account,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.quantity,
    required this.sellerName,
    required this.note,
    required this.items,
    required this.paidWithSale,
  });

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
        id: json['id'] as String,
        number: asInt(json['number']),
        date: asDate(json['date']),
        createdAt: asDate(json['createdAt']),
        type: SaleType.parse(json['type']),
        partnerId: json['partnerId'] as String?,
        partnerName: asString(json['partnerName']),
        account: AccountType.tryParse(json['account']),
        subtotal: asDouble(json['subtotal']),
        discount: asDouble(json['discount']),
        total: asDouble(json['total']),
        quantity: asDouble(json['quantity']),
        sellerName: asString(json['sellerName']),
        note: asString(json['note']),
        items: asList(json['items'], SaleItem.fromJson),
        paidWithSale: asDouble(json['paidWithSale']),
      );

  final String id;
  final int number;
  final DateTime date;
  final DateTime createdAt;
  final SaleType type;
  final String? partnerId;
  final String partnerName;

  /// Chakana savdoda pul tushgan hisob; jo'natmada `null`.
  final AccountType? account;
  final double subtotal;
  final double discount;
  final double total;
  final double quantity;
  final String sellerName;
  final String note;
  final List<SaleItem> items;

  /// Jo'natma bilan birga to'langan summa.
  final double paidWithSale;

  bool get isShipment => type == SaleType.partner;

  String get title => isShipment ? partnerName : 'Chakana savdo';
}

/// Yangi savdo qatori.
class SaleLine {
  const SaleLine({required this.productId, required this.quantity, required this.price});

  final String productId;
  final double quantity;
  final double price;

  Map<String, dynamic> toJson() => {'productId': productId, 'quantity': quantity, 'price': price};
}
