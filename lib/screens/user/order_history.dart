import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../services/api.dart';
import 'catalog.dart' show rupiah;

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<OrderItem> _items = [];
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _load(silent: true));
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final d = await Api.get('/orders/my') as List;
      _items = d.map((e) => OrderItem.fromJson(e)).toList();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Color _color(String s) => s == 'Dikirim' ? const Color(0xFF047857) : s == 'Diproses' ? Colors.blue : Colors.orange;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan'),
        backgroundColor: const Color(0xFF047857), foregroundColor: Colors.white),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _items.isEmpty ? const Center(child: Text('Belum ada pesanan'))
        : RefreshIndicator(onRefresh: _load, child: ListView.builder(
            padding: const EdgeInsets.all(12), itemCount: _items.length,
            itemBuilder: (_, i) {
              final o = _items[i];
              return Card(child: ListTile(
                leading: o.productImage == null ? const Icon(Icons.eco)
                  : ClipRRect(borderRadius: BorderRadius.circular(8),
                      child: Image.network(o.productImage!, width: 48, height: 48, fit: BoxFit.cover)),
                title: Text(o.productName),
                subtitle: Text('${o.quantity} x  •  ${rupiah.format(o.totalPrice)}'),
                trailing: Chip(label: Text(o.status, style: const TextStyle(color: Colors.white, fontSize: 12)),
                  backgroundColor: _color(o.status)),
              ));
            })),
    );
  }
}