import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product.dart';
import '../../services/api.dart';
import 'catalog.dart' show rupiah;

class OrderFormScreen extends StatefulWidget {
  final Product product;
  const OrderFormScreen({super.key, required this.product});
  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  int _qty = 1;
  File? _proof;
  bool _loading = false;

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (x == null) return;
    final f = File(x.path);
    if (await f.length() > 2 * 1024 * 1024) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran gambar maksimal 2MB'),
            backgroundColor: Colors.red,
          ),
        );
      return;
    }
    setState(() => _proof = f);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_proof == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bukti transfer wajib diunggah'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await Api.multipart(
        'POST',
        '/orders',
        {
          'id_product': '${widget.product.id}',
          'quantity': '$_qty',
          'shipping_address': _address.text.trim(),
        },
        file: _proof,
        fileField: 'payment_proof',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dibuat'),
          backgroundColor: Color(0xFF047857),
        ),
      );
      Navigator.popUntil(context, (r) => r.isFirst);
    } on ApiException catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pemesanan'),
        backgroundColor: const Color(0xFF047857),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: Text(p.name),
              subtitle: Text(rupiah.format(p.price)),
            ),
            Row(
              children: [
                const Text('Jumlah'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                ),
                Text('$_qty', style: const TextStyle(fontSize: 18)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _qty < p.stock
                      ? () => setState(() => _qty++)
                      : null,
                ),
              ],
            ),
            TextFormField(
              controller: _address,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Alamat pengiriman'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Alamat wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.upload_file),
              label: Text(
                _proof == null
                    ? 'Unggah bukti transfer'
                    : 'Ganti bukti transfer',
              ),
            ),
            if (_proof != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(_proof!, height: 160, fit: BoxFit.cover),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Total: ${rupiah.format(p.price * _qty)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pesan Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
