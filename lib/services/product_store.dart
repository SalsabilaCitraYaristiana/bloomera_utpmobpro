import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

/// Local Storage pake Hive
/// Key = id produk, value = JSON string dari Product.toMap()
class ProductStore {
  static const _boxName = 'bloomera_products';
  static late Box<String> _box;

  /// Daftar produk (diurutin dari yang paling cepat habis)
  static final ValueNotifier<List<Product>> products = ValueNotifier([]);

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
    _refresh();
  }

  static void _refresh() {
    final list = _box.values
        .map((s) => Product.fromMap(jsonDecode(s) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    products.value = list;
  }

  /// Tambah baru atau perbarui
  static Future<void> save(Product p) async {
    await _box.put(p.id, jsonEncode(p.toMap()));
    _refresh();
  }

  static Future<void> delete(String id) async {
    await _box.delete(id);
    _refresh();
  }

  static Product? byId(String id) {
    for (final p in products.value) {
      if (p.id == id) return p;
    }
    return null;
  }
}