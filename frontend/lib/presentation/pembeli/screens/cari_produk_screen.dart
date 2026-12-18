import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CariProdukScreen extends StatefulWidget {
  final int initialTab;
  const CariProdukScreen({super.key, this.initialTab = 0});

  @override
  State<CariProdukScreen> createState() => _CariProdukScreenState();
}

class _CariProdukScreenState extends State<CariProdukScreen>
    with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  late TabController _tabController;

  // Form Permintaan Produk
  final _namaProdukCtrl = TextEditingController();
  final _kategoriCtrl = TextEditingController();
  final _jumlahCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _anggaranCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _namaProdukCtrl.dispose();
    _kategoriCtrl.dispose();
    _jumlahCtrl.dispose();
    _lokasiCtrl.dispose();
    _anggaranCtrl.dispose();
    super.dispose();
  }

  Future<void> _kirimPermintaan() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    if (_namaProdukCtrl.text.trim().isEmpty || _jumlahCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama produk dan jumlah wajib diisi.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _supabase.from('buyer_requests').insert({
        'buyer_id': user.id,
        'product_name': _namaProdukCtrl.text.trim(),
        'category': _kategoriCtrl.text.trim(),
        'quantity': int.tryParse(_jumlahCtrl.text.trim()) ?? 1,
        'location': _lokasiCtrl.text.trim(),
        'budget': num.tryParse(_anggaranCtrl.text.trim()) ?? 0,
        'status': 'OPEN',
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permintaan dikirim! AI akan mencari penjual.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim permintaan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk & Permintaan'),
        backgroundColor: const Color(0xFF0F4C81),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Cari Produk'),
            Tab(text: 'Buat Permintaan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Daftar Produk dari Supabase
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _supabase
                .from('products')
                .select()
                .order('created_at', ascending: false),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Center(child: Text('Belum ada produk aktif.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final p = items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(p['name'] ?? 'Produk'),
                      subtitle: Text('Lokasi: ${p['location'] ?? '-'}'),
                      trailing: Text('Rp ${p['price'] ?? 0}'),
                    ),
                  );
                },
              );
            },
          ),

          // Tab 2: Form Permintaan Pembeli
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _namaProdukCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Produk (contoh: Beras / Ikan)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _kategoriCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kategori (Pertanian, Perikanan, UMKM, dll)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _jumlahCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Kebutuhan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _lokasiCtrl,
                decoration: const InputDecoration(
                  labelText: 'Lokasi / Wilayah (contoh: Bangka Tengah)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _anggaranCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Anggaran Maksimal (Rp)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F4C81),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _isSubmitting ? null : _kirimPermintaan,
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Kirim Permintaan ke AI'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}