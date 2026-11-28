const Map<String, String> kCategories = {
  'Cleanser': '🫧',
  'Toner': '💧',
  'Serum': '✨',
  'Moisturizer': '🧴',
  'Sunscreen': '☀️',
  'Masker': '🎭',
  'Lainnya': '🌸',
};

const List<String> kSkinMatch = ['Cocok 🤍', 'Biasa aja 😐', 'Kurang cocok 😣'];
const List<int> kPaoOptions = [3, 6, 9, 12, 18, 24];

enum ProductStatus { safe, soon, expired }

class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final DateTime openedDate;
  final int paoMonths;
  final String skinMatch;
  final String notes;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.openedDate,
    required this.paoMonths,
    required this.skinMatch,
    required this.notes,
  });

  String get emoji => kCategories[category] ?? '🌸';

  /// Tanggal estimasi habis = tanggal buka + masa PAO (bulan).
  DateTime get expiryDate =>
      DateTime(openedDate.year, openedDate.month + paoMonths, openedDate.day);

  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return expiryDate.difference(today).inDays;
  }

  int get totalDays => expiryDate.difference(openedDate).inDays;

  /// Sisa masa pakai, 0.0 - 1.0
  double get remainingFraction =>
      totalDays <= 0 ? 0 : (daysLeft / totalDays).clamp(0.0, 1.0);

  ProductStatus get status {
    if (daysLeft < 0) return ProductStatus.expired;
    if (daysLeft <= 30) return ProductStatus.soon;
    return ProductStatus.safe;
  }

  String get statusLabel {
    if (daysLeft < 0) return 'Kedaluwarsa ${-daysLeft} hari lalu';
    if (daysLeft == 0) return 'Habis hari ini';
    return '$daysLeft hari lagi';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'brand': brand,
        'category': category,
        'openedDate': openedDate.toIso8601String(),
        'paoMonths': paoMonths,
        'skinMatch': skinMatch,
        'notes': notes,
      };

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'],
        name: m['name'],
        brand: m['brand'] ?? '',
        category: m['category'],
        openedDate: DateTime.parse(m['openedDate']),
        paoMonths: m['paoMonths'],
        skinMatch: m['skinMatch'] ?? kSkinMatch[1],
        notes: m['notes'] ?? '',
      );
}