import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widgets/ui.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});
  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  List _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _items = await Api.get('/categories') as List;
    } on ApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  // dialog tambah (item == null) atau ubah
  Future<void> _openForm([Map? item]) async {
    final name = TextEditingController(text: item?['name'] ?? '');
    final type = TextEditingController(text: item?['type'] ?? '');
    final key = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'Tambah Kategori' : 'Ubah Kategori'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama kategori'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama kategori wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: type,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (opsional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final body = {'name': name.text.trim(), 'type': type.text.trim()};
    try {
      if (item == null) {
        await Api.send('POST', '/categories', body);
      } else {
        await Api.send('PUT', '/categories/${item['id_category']}', body);
      }
      if (!mounted) return;
      showMsg(
        context,
        item == null ? 'Kategori ditambahkan' : 'Kategori diperbarui',
      );
      _load();
    } on ApiException catch (e) {
      if (mounted) showMsg(context, e.message, error: true);
    }
  }

  Future<void> _delete(Map item) async {
    if (!await confirmDelete(context, item['name'])) return;
    try {
      await Api.delete('/categories/${item['id_category']}');
      if (!mounted) return;
      showMsg(context, 'Kategori dihapus');
      _load();
    } on ApiException catch (e) {
      // contoh: 409 "Data masih dipakai data lain..."
      if (mounted) showMsg(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: greenBar('Kelola Kategori'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(onPressed: _load, child: const Text('Coba lagi')),
                ],
              ),
            )
          : _items.isEmpty
          ? const Center(child: Text('Belum ada kategori'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                itemCount: _items.length,
                itemBuilder: (_, i) {
                  final c = _items[i];
                  return Card(
                    child: ListTile(
                      title: Text(
                        c['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text((c['type'] ?? '').toString()),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: kGreen),
                            onPressed: () => _openForm(c),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _delete(c),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
