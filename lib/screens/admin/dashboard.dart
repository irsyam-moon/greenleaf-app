import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../services/session.dart';
import '../../widgets/ui.dart';
import '../login.dart';
import 'categories.dart';
import 'products.dart';
import 'orders.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _name = 'Admin';
  int _products = 0, _pending = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await Session.name();
    try {
      final r = await Future.wait([Api.get('/products'), Api.get('/orders')]);
      _products = (r[0] as List).length;
      _pending = (r[1] as List).where((o) => o['status'] == 'Pending').length;
    } on ApiException catch (e) {
      if (mounted) showMsg(context, e.message, error: true);
    }
    if (mounted) {
      setState(() {
        _name = name ?? 'Admin';
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await Session.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  // buka halaman lalu muat ulang ringkasan saat kembali
  void _go(Widget page) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => page),
  ).then((_) => _load());

  Widget _stat(String value, String label, IconData icon) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFD1FAE5),
              child: Icon(icon, color: kGreen),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: kGreen,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _menu(IconData icon, String label, String sub, Widget page) => Card(
    child: ListTile(
      leading: Icon(icon, color: kGreen),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(sub),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _go(page),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: greenBar(
        'Dashboard Admin',
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Halo, $_name',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Row(
                children: [
                  _stat('$_products', 'Produk', Icons.eco),
                  const SizedBox(width: 10),
                  // Diubah dari 'Pesanan Pending' menjadi 'Pesanan' agar tidak overflow
                  _stat('$_pending', 'Pesanan', Icons.hourglass_top),
                ],
              ),
            const SizedBox(height: 12),
            _menu(
              Icons.category,
              'Kelola Kategori',
              'Tambah, ubah, hapus kategori',
              const AdminCategoriesScreen(),
            ),
            _menu(
              Icons.local_florist,
              'Kelola Produk',
              'Tanaman, harga, stok, foto',
              const AdminProductsScreen(),
            ),
            _menu(
              Icons.fact_check,
              'Verifikasi Pesanan',
              'Cek bukti transfer, ubah status',
              const AdminOrdersScreen(),
            ),
          ],
        ),
      ),
    );
  }
}
