import 'package:flutter/foundation.dart';

import '../models/product.dart';

class FavouritesService extends ChangeNotifier {
  final Map<String, Product> _products = {};

  List<Product> get products => List.unmodifiable(_products.values);

  int get count => _products.length;

  bool get isEmpty => _products.isEmpty;

  bool contains(String productId) {
    return _products.containsKey(productId);
  }

  void toggle(Product product) {
    if (_products.containsKey(product.id)) {
      _products.remove(product.id);
    } else {
      _products[product.id] = product;
    }

    notifyListeners();
  }

  void remove(String productId) {
    if (_products.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_products.isEmpty) return;

    _products.clear();
    notifyListeners();
  }
}
