class OrderItem {
  const OrderItem({
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String name;
  final double price;
  final int quantity;

  double get lineTotal => price * quantity;

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
        'quantity': quantity,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
        quantity: json['quantity'] as int,
      );
}

class Order {
  const Order({
    required this.id,
    required this.dateTime,
    required this.items,
    required this.subtotal,
    required this.delivery,
    required this.total,
    required this.customerName,
    required this.address,
    required this.paymentMethod,
  });

  final String id;
  final DateTime dateTime;
  final List<OrderItem> items;
  final double subtotal;
  final double delivery;
  final double total;
  final String customerName;
  final String address;
  final String paymentMethod;

  String get shortId =>
      '#SE-${id.substring(id.length >= 6 ? id.length - 6 : 0).toUpperCase()}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTime': dateTime.millisecondsSinceEpoch,
        'items': [for (final item in items) item.toJson()],
        'subtotal': subtotal,
        'delivery': delivery,
        'total': total,
        'customerName': customerName,
        'address': address,
        'paymentMethod': paymentMethod,
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        dateTime:
            DateTime.fromMillisecondsSinceEpoch(json['dateTime'] as int),
        items: [
          for (final item in json['items'] as List)
            OrderItem.fromJson(Map<String, dynamic>.from(item as Map)),
        ],
        subtotal: (json['subtotal'] as num).toDouble(),
        delivery: (json['delivery'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        customerName: json['customerName'] as String,
        address: json['address'] as String,
        paymentMethod: json['paymentMethod'] as String,
      );
}
