import 'package:flutter/foundation.dart';

import '../models/product.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem._(this.product, this.quantity);

  int get unitPriceMinorUnits => (product.price * 100).round();

  int get subtotalMinorUnits => unitPriceMinorUnits * quantity;
}

class CartService extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  int get itemCount =>
      _items.values.fold(0, (total, item) => total + item.quantity);

  int get subtotalMinorUnits =>
      _items.values.fold(0, (total, item) => total + item.subtotalMinorUnits);

  int quantityOf(String productId) {
    return _items[productId]?.quantity ?? 0;
  }

  void add(Product product) {
    if (!product.price.isFinite || product.price < 0) {
      throw ArgumentError('Product price must be finite and non-negative.');
    }

    final existing = _items[product.id];

    _items[product.id] = CartItem._(
      existing?.product ?? product,
      (existing?.quantity ?? 0) + 1,
    );

    notifyListeners();
  }

  void decrement(String productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity == 1) {
      _items.remove(productId);
    } else {
      _items[productId] = CartItem._(item.product, item.quantity - 1);
    }

    notifyListeners();
  }

  void remove(String productId) {
    if (_items.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;

    _items.clear();
    notifyListeners();
  }
}
