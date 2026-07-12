import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../utils/currency_format.dart';
import 'detail_produk_screen.dart';

class DetailMitraScreen extends StatefulWidget {
  final Map<String, dynamic> mitra;
  const DetailMitraScreen({super.key, required this.mitra});

  @override
  State<DetailMitraScreen> createState() => _DetailMitraScreenState();
}

class _DetailMitraScreenState extends State<DetailMitraScreen> {
  List<dynamic> _produks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProduks();
  }

  Future<void> _fetchProduks() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/produk/mitra/${widget.mitra['id']}'));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.mitra['nama_usaha'] ?? 'Detail Mitra'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color(0xFFEFEBE9),
                    backgroundImage: widget.mitra['foto_profil'] != null 
                        ? NetworkImage('${ApiService.baseUrl.replaceAll('/api', '')}/storage/${widget.mitra['foto_profil']}')
                        : null,
                    child: widget.mitra['foto_profil'] == null 
                        ? const Icon(Icons.store, size: 50, color: Color(0xFF795548))
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.mitra['nama_usaha'] ?? '',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.mitra['alamat'] ?? 'Alamat belum diatur',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jam Operasional: ${widget.mitra['jam_operasional'] ?? '-'}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Deskripsi',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(widget.mitra['deskripsi'] ?? 'Tidak ada deskripsi.'),
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Layanan Henna',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _isLoading
            ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
            : _produks.isEmpty
              ? const SliverToBoxAdapter(child: Center(child: Text('Belum ada layanan produk')))
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.7,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final p = _produks[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => DetailProdukScreen(produk: p, mitraName: widget.mitra['nama_usaha'])
                              ));
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Container(
                                    color: const Color(0xFFEFEBE9),
                                    width: double.infinity,
                                    child: p['foto'] != null 
                                        ? Image.network(
                                            '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${p['foto']}',
                                            fit: BoxFit.cover,
                                          )
                                        : const Icon(Icons.image, size: 50, color: Color(0xFF795548)),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['nama_kategori'] ?? 'Kategori',
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        p['nama_produk'],
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatRupiah(p['harga']),
                                        style: const TextStyle(color: Color(0xFF795548), fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: _produks.length,
                    ),
                  ),
                ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}
