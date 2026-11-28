import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_store.dart';
import '../theme.dart';
import '../utils/date_format.dart';
import 'form_page.dart';

class DetailPage extends StatelessWidget {
  final String productId;
  const DetailPage({super.key, required this.productId});

  Future<void> _confirmDelete(BuildContext context, Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('${p.name} akan dihapus dari rak kamu.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.deepPink),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) {
      await ProductStore.delete(p.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.soft)),
            Flexible(
                child: Text(value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Product>>(
      valueListenable: ProductStore.products,
      builder: (_, __, ___) {
        final p = ProductStore.byId(productId);
        if (p == null) return const Scaffold(); // sudah dihapus
        final color = statusColor(p.status);
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Produk')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.blush, AppColors.peach]),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  children: [
                    Text(p.emoji, style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 8),
                    Text(p.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    if (p.brand.isNotEmpty)
                      Text(p.brand,
                          style: const TextStyle(color: AppColors.soft)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: p.remainingFraction,
                              strokeWidth: 12,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Colors.white,
                              color: color,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                  p.daysLeft < 0 ? '0' : '${p.daysLeft}',
                                  style: TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w800,
                                      color: color)),
                              const Text('hari lagi',
                                  style: TextStyle(color: AppColors.soft)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(p.statusLabel,
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: color)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24)),
                child: Column(
                  children: [
                    _row('Kategori', '${p.emoji} ${p.category}'),
                    const Divider(height: 1),
                    _row('Tanggal dibuka', formatDate(p.openedDate)),
                    const Divider(height: 1),
                    _row('Masa PAO', '${p.paoMonths} bulan'),
                    const Divider(height: 1),
                    _row('Estimasi habis', formatDate(p.expiryDate)),
                    const Divider(height: 1),
                    _row('Kecocokan kulit', p.skinMatch),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📝 Catatan',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(p.notes.isEmpty ? 'Belum ada catatan.' : p.notes,
                        style: const TextStyle(height: 1.5)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepPink,
                        side: const BorderSide(color: AppColors.deepPink),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => FormPage(product: p))),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepPink,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () => _confirmDelete(context, p),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}