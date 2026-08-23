import 'package:flutter/material.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.category,
    required this.description,
    required this.gradient,
    required this.icon,
  });

  final String id;
  final String name;
  final String brand;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviews;
  final String category;
  final String description;
  final List<Color> gradient;
  final IconData icon;

  int get discountPercent {
    if (oldPrice == null || oldPrice! <= price) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }
}
