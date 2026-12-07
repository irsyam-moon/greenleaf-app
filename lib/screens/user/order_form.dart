import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product.dart';
import '../../services/api.dart';
import 'catalog.dart' show rupiah;

// ====== GANTI DENGAN DATA REKENING TOKO YANG ASLI ======
const String kBank = 'Bank BCA';
const String kNoRek = '1234567890';
const String kAtasNama = 'Nama Pemilik Toko';
// ========================================================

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
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1280);
    if (x == null) return;
    final f = File(x.path);
    if (await f.length() > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Ukuran gambar maksimal 2MB'),
            backgroundColor: Colors.red));
      }
      return;
    }
    setState(() => _proof = f);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_proof == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Bukti transfer wajib diunggah'),
          backgroundColor: Colors.red));
      return;
    }
    setState(() => _loading = true);
    try {
      await Api.multipart('POST', '/orders', {
        'id_product': '${widget.product.id}',
        'quantity': '$_qty',
        'shipping_address': _address.text.trim(),
      }, file: _proof, fileField: 'payment_proof');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pesanan berhasil dibuat'),
          backgroundColor: Color(0xFF047857)));
      Navigator.popUntil(context, (r) => r.isFirst);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _rekeningCard(int total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF047857)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Transfer ke rekening berikut',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(kBank),
          Row(children: [
            const Expanded(
              child: Text(kNoRek,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(const ClipboardData(text: kNoRek));
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nomor rekening disalin')));
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Salin'),
            ),
          ]),
          const Text('a.n. $kAtasNama'),
          const SizedBox(height: 6),
          Text('Nominal: ${rupiah.format(total)}',
              style: const TextStyle(
                  color: Color(0xFF047857), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final total = p.price * _qty;
    return Scaffold(
      appBar: AppBar(
          title: const Text('Form Pemesanan'),
          backgroundColor: const Color(0xFF047857),
          foregroundColor: Colors.white),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          ListTile(
              title: Text(p.name), subtitle: Text(rupiah.format(p.price))),
          Row(children: [
            const Text('Jumlah'),
            const Spacer(),
            IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null),
            Text('$_qty', style: const TextStyle(fontSize: 18)),
            IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed:
                    _qty < p.stock ? () => setState(() => _qty++) : null),
          ]),
          TextFormField(
              controller: _address,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Alamat pengiriman'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Alamat wajib diisi'
                  : null),
          const SizedBox(height: 12),
          _rekeningCard(total),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.upload_file),
              label: Text(_proof == null
                  ? 'Unggah bukti transfer'
                  : 'Ganti bukti transfer')),
          if (_proof != null)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(_proof!, height: 160, fit: BoxFit.cover))),
          const SizedBox(height: 16),
          Text('Total: ${rupiah.format(total)}',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          SizedBox(
              height: 48,
              child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Pesan Sekarang'))),
        ]),
      ),
    );
  }
}