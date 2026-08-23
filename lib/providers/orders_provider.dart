import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/cart_item.dart';
import '../models/order.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._box) {
    _load();
  }

  final Box _box;
  final List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders.reversed);

  void _load() {
    final raw = _box.get('orders');
    if (raw is List) {
      for (final entry in raw) {
        try {
          _orders.add(Order.fromJson(Map<String, dynamic>.from(entry as Map)));
        } catch (_) {}
      }
    }
  }

  void _save() => _box.put('orders', [for (final o in _orders) o.toJson()]);

  Order placeOrder({
    required String customerName,
    required String address,
    required String paymentMethod,
    required List<CartItem> items,
    required double subtotal,
    required double delivery,
    required double total,
  }) {
    final order = Order(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      dateTime: DateTime.now(),
      items: [
        for (final item in items)
          OrderItem(
            name: item.product.name,
            price: item.product.price,
            quantity: item.quantity,
          ),
      ],
      subtotal: subtotal,
      delivery: delivery,
      total: total,
      customerName: customerName,
      address: address,
      paymentMethod: paymentMethod,
    );
    _orders.add(order);
    _save();
    notifyListeners();
    return order;
  }
}
