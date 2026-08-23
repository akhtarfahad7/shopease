import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../data/catalog.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  CartProvider(this._box) {
    _load();
  }

  final Box _box;
  final Map<String, int> _quantities = {};

  void _load() {
    final raw = _box.get('cart');
    if (raw is Map) {
      raw.forEach((key, value) {
        if (key is String && productById(key) != null && value is int) {
          _quantities[key] = value;
        }
      });
    }
  }

  void _save() => _box.put('cart', Map<String, int>.from(_quantities));

  List<CartItem> get items => [
        for (final entry in _quantities.entries)
          CartItem(product: productById(entry.key)!, quantity: entry.value),
      ];

  int get itemCount => _quantities.values.fold(0, (sum, q) => sum + q);

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get delivery => _quantities.isEmpty || subtotal >= 50 ? 0 : 4.99;

  double get total => subtotal + delivery;

  int quantityOf(String productId) => _quantities[productId] ?? 0;

  bool contains(String productId) => _quantities.containsKey(productId);

  void add(Product product) {
    _quantities[product.id] = (_quantities[product.id] ?? 0) + 1;
    _save();
    notifyListeners();
  }

  void setQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      _quantities.remove(productId);
    } else {
      _quantities[productId] = quantity;
    }
    _save();
    notifyListeners();
  }

  void clear() {
    _quantities.clear();
    _save();
    notifyListeners();
  }
}
