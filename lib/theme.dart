import 'package:flutter/material.dart';
import 'models/product.dart';

class AppColors {
  static const bg = Color(0xFFFFF7F5);
  static const pink = Color(0xFFF4A6B8);
  static const deepPink = Color(0xFFD9577A);
  static const peach = Color(0xFFFFD3B6);
  static const blush = Color(0xFFFFE4E8);
  static const ink = Color(0xFF5A3A3F);
  static const soft = Color(0xFF9C7B80);
}

Color statusColor(ProductStatus s) {
  switch (s) {
    case ProductStatus.safe:
      return const Color(0xFF58B88A);
    case ProductStatus.soon:
      return const Color(0xFFF59E42);
    case ProductStatus.expired:
      return const Color(0xFFE05555);
  }
}