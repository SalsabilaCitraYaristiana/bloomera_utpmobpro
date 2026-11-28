import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import '../services/product_store.dart';
import '../theme.dart';
import '../widgets/pill_chip.dart';
import '../widgets/product_card.dart';
import 'form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _filter = 'Semua';

  void _openForm() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const FormPage()));

  Widget _header(int total) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(14)),
                    child: const Text('Skincare Tracker ✨',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppColors.deepPink)),
                  ),
                  const SizedBox(height: 10),
                  Text('Bloomera',
                      style: GoogleFonts.quicksand(
                          fontSize: 36,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text('$total produk di rakmu',
                      style: const TextStyle(color: AppColors.soft)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _chips() {
    final items = ['Semua', ...kCategories.keys];
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final c = items[i];
          return Center(
            child: PillChip(
              label: c == 'Semua' ? 'Semua' : '${kCategories[c]} $c',
              selected: _filter == c,
              onTap: () => setState(() => _filter = c),
            ),
          );
        },
      ),
    );
  }

  Widget _summary(int attention) {
    final warn = attention > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: warn
                  ? [AppColors.peach, AppColors.blush]
                  : [AppColors.blush, const Color(0xFFFFEFE5)]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Text(warn ? '⚠️' : '🌷', style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                warn
                    ? '$attention produk segera / sudah kedaluwarsa. Cek raknya ya!'
                    : 'Semua produkmu masih aman. Glowing terus! ✨',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(bool noProducts) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 130,
                height: 130,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.blush, AppColors.peach],
                  ),
                ),
                child: const Text('🧴', style: TextStyle(fontSize: 60)),
              ),
              const SizedBox(height: 20),
              Text(
                  noProducts
                      ? 'Rak kamu masih kosong'
                      : 'Belum ada produk di kategori ini',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                  noProducts
                      ? 'Catat skincare-mu dan jangan lewatkan\ntanggal kedaluwarsanya.'
                      : 'Coba pilih kategori lain atau tambah produk baru.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.soft, height: 1.5)),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepPink,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: _openForm,
                icon: const Icon(Icons.add),
                label: Text(
                    noProducts ? 'Tambah produk pertama' : 'Tambah produk',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.deepPink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah',
            style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: _openForm,
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<Product>>(
          valueListenable: ProductStore.products,
          builder: (_, all, __) {
            final shown = _filter == 'Semua'
                ? all
                : all.where((p) => p.category == _filter).toList();
            final attention =
                all.where((p) => p.status != ProductStatus.safe).length;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _header(all.length)),
                if (all.isNotEmpty)
                  SliverToBoxAdapter(child: _summary(attention)),
                SliverToBoxAdapter(child: _chips()),
                if (shown.isEmpty)
                  SliverFillRemaining(
                      hasScrollBody: false, child: _empty(all.isEmpty))
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => ProductCard(product: shown[i]),
                        childCount: shown.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}