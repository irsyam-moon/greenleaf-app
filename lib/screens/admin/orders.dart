import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../services/api.dart';
import '../../widgets/ui.dart';
import '../user/catalog.dart' show rupiah;

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  List<OrderItem> _all = [];
  String _filter = 'Semua';
  bool _loading = true;
  String? _error;

  static const _filters = ['Semua', 'Pending', 'Diproses', 'Dikirim'];

  List<OrderItem> get _shown => _filter == 'Semua'
      ? _all
      : _all.where((o) => o.status == _filter).toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final d = await Api.get('/orders') as List;
      _all = d.map((e) => OrderItem.fromJson(e)).toList();
    } on ApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _changeStatus(OrderItem o) async {
    final next = nextStatus(o.status);
    if (next == null) return;
    try {
      await Api.send('PUT', '/orders/${o.id}/status', {'status': next});
      if (!mounted) return;
      showMsg(context, 'Status pesanan diubah menjadi $next');
      _load(silent: true);
    } on ApiException catch (e) {
      if (mounted) showMsg(context, e.message, error: true);
    }
  }

  void _showProof(String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  errorBuilder: (_, __, ___) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Gambar gagal dimuat'),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(OrderItem o) {
    final next = nextStatus(o.status);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${o.productName} × ${o.quantity}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    o.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: statusColor(o.status),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            Text('Pemesan: ${o.userName}'),
            Text(
              'Total: ${rupiah.format(o.totalPrice)}',
              style: const TextStyle(
                color: kGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Alamat: ${o.address}',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _showProof(o.paymentProof),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      o.paymentProof,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(Icons.broken_image),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Bukti transfer\nKetuk untuk memperbesar',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (next != null)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _changeStatus(o),
                  child: Text(
                    o.status == 'Pending' ? 'Proses Pesanan' : 'Tandai Dikirim',
                  ),
                ),
              )
            else
              const Text(
                'Pesanan sudah dikirim',
                style: TextStyle(color: kGreen, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: greenBar('Verifikasi Pesanan'),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: _filters
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        TextButton(
                          onPressed: _load,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                : _shown.isEmpty
                ? const Center(child: Text('Tidak ada pesanan'))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      itemCount: _shown.length,
                      itemBuilder: (_, i) => _card(_shown[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
