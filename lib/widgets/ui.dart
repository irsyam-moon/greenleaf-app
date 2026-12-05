import 'package:flutter/material.dart';

const kGreen = Color(0xFF047857);

/// SnackBar hijau (sukses) atau merah (gagal)
void showMsg(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: error ? Colors.red : kGreen),
  );
}

/// AppBar hijau seragam untuk semua halaman
PreferredSizeWidget greenBar(String title, {List<Widget>? actions}) => AppBar(
      title: Text(title),
      backgroundColor: kGreen,
      foregroundColor: Colors.white,
      actions: actions,
    );

/// Dialog konfirmasi hapus. Mengembalikan true bila pengguna menekan "Hapus".
Future<bool> confirmDelete(BuildContext context, String name) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus data?'),
      content: Text('"$name" akan dihapus permanen.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return yes == true;
}

/// Warna label status pesanan
Color statusColor(String s) =>
    s == 'Dikirim' ? kGreen : (s == 'Diproses' ? Colors.blue : Colors.orange);

/// Langkah status berikutnya (null bila sudah selesai)
String? nextStatus(String s) =>
    s == 'Pending' ? 'Diproses' : (s == 'Diproses' ? 'Dikirim' : null);