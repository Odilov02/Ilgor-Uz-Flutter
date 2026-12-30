import 'package:flutter/foundation.dart';

import '../../models/catalog.dart';
import '../../models/sale.dart';

class CartLine {
  CartLine(this.product, this.price) : quantity = 1;

  final Product product;
  double price;
  double quantity;

  double get amount => quantity * price;
}

/// Savatcha: tanlangan mahsulotlar, miqdori va narxi.
class Cart extends ChangeNotifier {
  final List<CartLine> lines = [];

  bool get isEmpty => lines.isEmpty;
  double get subtotal => lines.fold(0, (sum, line) => sum + line.amount);
  double get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  double quantityOf(Product product) =>
      lines.where((line) => line.product.id == product.id).fold(0, (sum, line) => sum + line.quantity);

  /// Mahsulot savatchada bo'lsa, miqdorini bittaga oshiradi; aks holda yangi qator qo'shadi.
  void add(Product product, double price) {
    final existing = lines.where((line) => line.product.id == product.id).firstOrNull;
    if (existing == null) {
      lines.add(CartLine(product, price));
    } else {
      existing.quantity += 1;
    }
    notifyListeners();
  }

  /// Miqdorni o'zgartiradi; nol yoki undan kam bo'lsa, qator olib tashlanadi.
  void setQuantity(CartLine line, double quantity) {
    if (quantity <= 0) {
      lines.remove(line);
    } else {
      line.quantity = quantity;
    }
    notifyListeners();
  }

  void setPrice(CartLine line, double price) {
    line.price = price;
    notifyListeners();
  }

  void clear() {
    lines.clear();
    notifyListeners();
  }

  List<SaleLine> toSaleLines() => [
        for (final line in lines) SaleLine(productId: line.product.id, quantity: line.quantity, price: line.price),
      ];
}
