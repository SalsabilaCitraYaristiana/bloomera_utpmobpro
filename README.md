# Bloomera 

Aplikasi mobile **Flutter** untuk mencatat koleksi skincare sekaligus melacak masa pakai produk setelah dibuka (**PAO / Period After Opening**), supaya tidak ada produk yang terpakai melewati tanggal kedaluwarsanya.

> Proyek Ujian Tengah Praktikum (UTP) - Praktikum Mobile Programming
> Opsi data: **Opsi 1 (Local Storage - Hive)**

## Fitur
- Daftar produk dengan sisa hari dan progress bar berwarna (aman, segera habis, kedaluwarsa)
- Filter berdasarkan kategori (Cleanser, Toner, Serum, Moisturizer, Sunscreen, Masker, Lainnya)
- Tambah, edit, dan hapus produk
- Estimasi tanggal habis dihitung otomatis dari tanggal buka dan masa PAO
- Halaman detail dengan indikator sisa hari, kecocokan kulit, dan catatan
- Data tersimpan permanen di perangkat (Hive)

## Halaman
1. **Beranda** - daftar produk dan filter kategori
2. **Detail Produk** - informasi lengkap, tombol edit dan hapus
3. **Form Tambah / Edit Produk**

## Package
- `hive` dan `hive_flutter` - Local Storage
- `google_fonts` - font Quicksand

## Cara Menjalankan
```
flutter pub get
flutter run
```

## Struktur Folder
```
lib/
├── main.dart
├── theme.dart
├── models/product.dart
├── services/product_store.dart
├── pages/ (home_page, detail_page, form_page)
├── widgets/ (product_card, pill_chip)
└── utils/date_format.dart
```