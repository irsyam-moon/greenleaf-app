import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product.dart';
import '../../services/api.dart';
import '../../widgets/ui.dart';

/// Dipakai untuk tambah (product == null) dan ubah produk.
class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _desc = TextEditingController();
  final _care = TextEditingController();

  List _cats = [];
  int? _idCategory;
  File? _image;
  bool _saving = false, _catLoading = true;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p != null) {
      _name.text = p.name;
      _price.text = '${p.price}';
      _stock.text = '${p.stock}';
      _desc.text = p.description;
      _care.text = p.careGuide;
      _idCategory = p.idCategory;
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _desc.dispose();
    _care.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      _cats = await Api.get('/categories') as List;
    } on ApiException catch (e) {
      if (mounted) showMsg(context, e.message, error: true);
    }
    if (mounted) setState(() => _catLoading = false);
  }

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (x == null) return;

    final path = x.path.toLowerCase();
    if (!(path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png'))) {
      if (mounted)
        showMsg(
          context,
          'Format gambar harus JPG, JPEG, atau PNG',
          error: true,
        );
      return;
    }
    final f = File(x.path);
    if (await f.length() > 2 * 1024 * 1024) {
      if (mounted) showMsg(context, 'Ukuran gambar maksimal 2MB', error: true);
      return;
    }
    setState(() => _image = f);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (!_isEdit && _image == null) {
      showMsg(context, 'Foto tanaman wajib diunggah', error: true);
      return;
    }

    setState(() => _saving = true);
    try {
      await Api.multipart(
        _isEdit ? 'PUT' : 'POST',
        _isEdit ? '/products/${widget.product!.id}' : '/products',
        {
          'id_category': '$_idCategory',
          'name': _name.text.trim(),
          'price': _price.text.trim(),
          'stock': _stock.text.trim(),
          'description': _desc.text.trim(),
          'care_guide': _care.text.trim(),
        },
        file: _image,
        fileField: 'image',
      );
      if (!mounted) return;
      showMsg(context, _isEdit ? 'Produk diperbarui' : 'Produk ditambahkan');
      Navigator.pop(context, true); // true = ada perubahan, daftar dimuat ulang
    } on ApiException catch (e) {
      if (mounted) showMsg(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _preview() {
    Widget child;
    if (_image != null) {
      child = Image.file(_image!, fit: BoxFit.cover);
    } else if (widget.product?.imageUrl != null) {
      child = Image.network(widget.product!.imageUrl!, fit: BoxFit.cover);
    } else {
      child = const Center(
        child: Icon(Icons.add_photo_alternate, size: 48, color: kGreen),
      );
    }
    return InkWell(
      onTap: _pick,
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          color: const Color(0xFFD1FAE5),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: greenBar(_isEdit ? 'Ubah Tanaman' : 'Tambah Tanaman'),
      body: _catLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _preview(),
                  TextButton.icon(
                    onPressed: _pick,
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      _image == null && !_isEdit
                          ? 'Pilih foto tanaman (JPG/PNG, maks 2MB)'
                          : 'Ganti foto',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _cats.any((c) => c['id_category'] == _idCategory)
                        ? _idCategory
                        : null,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: _cats
                        .map<DropdownMenuItem<int>>(
                          (c) => DropdownMenuItem(
                            value: c['id_category'] as int,
                            child: Text(c['name']),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _idCategory = v),
                    validator: (v) =>
                        v == null ? 'Kategori wajib dipilih' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Nama tanaman',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama tanaman wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _price,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga (Rp)',
                          ),
                          validator: (v) {
                            final n = int.tryParse((v ?? '').trim());
                            return (n == null || n <= 0)
                                ? 'Harga harus lebih dari 0'
                                : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _stock,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Stok'),
                          validator: (v) {
                            final n = int.tryParse((v ?? '').trim());
                            return (n == null || n < 0)
                                ? 'Stok wajib diisi'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _desc,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _care,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Cara perawatan',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
