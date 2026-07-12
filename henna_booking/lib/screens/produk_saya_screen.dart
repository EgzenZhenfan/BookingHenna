import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../utils/currency_format.dart';
import 'edit_produk_screen.dart';

class ProdukSayaScreen extends StatefulWidget {
  const ProdukSayaScreen({super.key});

  @override
  State<ProdukSayaScreen> createState() => ProdukSayaScreenState();
}

class ProdukSayaScreenState extends State<ProdukSayaScreen> {
  List<dynamic> _produks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProduks();
  }

  Future<void> fetchProduks() async {
    setState(() => _isLoading = true);
    final user = await ApiService.getUser();
    if (user != null && user['id_mitra'] != null) {
      try {
        final response = await http.get(Uri.parse('${ApiService.baseUrl}/produk/mitra/${user['id_mitra']}'));
        if (response.statusCode == 200) {
          if (mounted) {
            setState(() {
              _produks = jsonDecode(response.body);
              _isLoading = false;
            });
          }
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _hapusProduk(int idProduk) async {
    final token = await ApiService.getToken();
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/produk/$idProduk'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil dihapus')));
        fetchProduks();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showMenuOptions(Map<String, dynamic> produk) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Edit Produk'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => EditProdukScreen(produk: produk))
                  ).then((value) {
                    if (value == true) fetchProduks();
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Hapus Produk', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Konfirmasi'),
                      content: const Text('Yakin ingin menghapus produk ini dari katalog?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _hapusProduk(produk['id_produk']);
                          },
                          child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text('Produk Saya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: const Color(0xFFF5EFE6),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Icon(Icons.grid_view_rounded, color: const Color(0xFF795548)),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _produks.isEmpty
              ? const Center(child: Text('Belum ada produk di Galeri.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: _produks.length,
                  itemBuilder: (context, index) {
                    final p = _produks[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image section
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                  child: p['foto'] != null
                                      ? Image.network(
                                          '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${p['foto']}',
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: Colors.grey.shade200,
                                          width: double.infinity,
                                          child: const Icon(Icons.image, size: 50, color: Colors.grey),
                                        ),
                                ),
                              ),
                              // Info section
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (p['nama_kategori'] ?? 'JASA HENNA').toUpperCase(),
                                      style: const TextStyle(
                                        color: Color(0xFF795548),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      p['nama_produk'] ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatRupiah(p['harga']),
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // Status Badge
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFEBE9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                (p['status'] ?? 'AKTIF').toUpperCase(),
                                style: const TextStyle(color: Color(0xFF4E342E), fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          // 3-Dots Menu
                          Positioned(
                            top: 8,
                            right: 8,
                            child: InkWell(
                              onTap: () => _showMenuOptions(p),
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: Colors.white.withOpacity(0.9),
                                child: const Icon(Icons.more_vert, size: 18, color: Colors.black87),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
