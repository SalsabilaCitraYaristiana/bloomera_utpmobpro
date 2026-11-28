import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_store.dart';
import '../theme.dart';
import '../utils/date_format.dart';
import '../widgets/pill_chip.dart';

class FormPage extends StatefulWidget {
  final Product? product;
  const FormPage({super.key, this.product});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _notes;
  late String _category;
  late DateTime _opened;
  late int _pao;
  late String _skinMatch;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _brand = TextEditingController(text: p?.brand ?? '');
    _notes = TextEditingController(text: p?.notes ?? '');
    _category = p?.category ?? kCategories.keys.first;
    _opened = p?.openedDate ?? DateTime.now();
    _pao = p?.paoMonths ?? 12;
    _skinMatch = p?.skinMatch ?? kSkinMatch[1];
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime get _expiry => DateTime(_opened.year, _opened.month + _pao, _opened.day);

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _opened,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _opened = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final product = Product(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      brand: _brand.text.trim(),
      category: _category,
      openedDate: _opened,
      paoMonths: _pao,
      skinMatch: _skinMatch,
      notes: _notes.text.trim(),
    );
    await ProductStore.save(product);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_isEdit ? 'Produk diperbarui' : 'Produk ditambahkan'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _choice(String text, bool selected, VoidCallback onTap) =>
      PillChip(label: text, selected: selected, onTap: onTap);

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            _label('Nama produk *'),
            TextFormField(
              controller: _name,
              decoration: _dec(''),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            _label('Brand'),
            TextFormField(controller: _brand, decoration: _dec('')),
            _label('Kategori'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategories.entries
                  .map((e) => _choice('${e.value} ${e.key}', _category == e.key,
                      () => setState(() => _category = e.key)))
                  .toList(),
            ),
            _label('Tanggal dibuka'),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, color: AppColors.deepPink),
                    const SizedBox(width: 12),
                    Text(formatDate(_opened),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            _label('Masa PAO (bulan setelah dibuka)'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kPaoOptions
                  .map((m) => _choice('$m bln', _pao == m, () => setState(() => _pao = m)))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.blush, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  const Text('⏳', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Estimasi habis: ${formatDate(_expiry)}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            _label('Kecocokan di kulit'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kSkinMatch
                  .map((s) => _choice(s, _skinMatch == s, () => setState(() => _skinMatch = s)))
                  .toList(),
            ),
            _label('Catatan'),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: _dec(''),
            ),
            const SizedBox(height: 28),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepPink,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: _save,
              child: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Produk',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}