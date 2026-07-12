import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../utils/currency_format.dart';
import 'detail_produk_screen.dart';
import 'form_booking_screen.dart';

class BerandaUser extends StatefulWidget {
  const BerandaUser({super.key});

  @override
  State<BerandaUser> createState() => _BerandaUserState();
}

class _BerandaUserState extends State<BerandaUser> {
  List<dynamic> _produks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchKatalog();
  }

  Future<void> _fetchKatalog() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/produk/all'));
      if (mounted) {
        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          setState(() {
            _produks = decoded is List ? decoded : [];
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text(
          'Katalog Jasa Henna',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: const Color(0xFFF5EFE6),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _produks.isEmpty
              ? const Center(child: Text('Belum ada layanan Henna.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _produks.length,
                  itemBuilder: (context, index) {
                    final p = _produks[index];
                    final String? fotoPath = p['foto']?.toString();

                    return Card(
                      color: const Color(0xFFFFFFFF),
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DetailProdukScreen(
                              produk: p,
                              mitraName: p['nama_usaha'] ?? 'Mitra Henna',
                            )),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // === IMAGE ===
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 180,
                                  width: double.infinity,
                                  color: const Color(0xFFEFEBE9),
                                  child: fotoPath != null && fotoPath.isNotEmpty
                                      ? Image.network(
                                          '${ApiService.baseUrl.replaceAll('/api', '')}/storage/$fotoPath',
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: 180,
                                          errorBuilder: (_, __, ___) => const Center(
                                            child: Icon(Icons.broken_image, size: 50, color: Color(0xFF795548)),
                                          ),
                                        )
                                      : const Center(
                                          child: Icon(Icons.image, size: 50, color: Color(0xFF795548)),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // === TITLE + BADGE ===
                              Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${p['nama_produk'] ?? ''}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Color(0xFF5D4037),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD7CCC8),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${p['nama_usaha'] ?? 'Mitra Henna'}',
                                    style: const TextStyle(
                                      color: Color(0xFF4E342E),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // === DESCRIPTION ===
                            Text(
                              '${p['deskripsi'] ?? ''}',
                              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 14),

                            // === PRICE + BOOKING ===
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    formatRupiah(p['harga']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF795548),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(24),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => FormBookingScreen(produk: p)),
                                        );
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.calendar_month, size: 16, color: Colors.white),
                                            SizedBox(width: 6),
                                            Text(
                                              'Booking',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    );
                  },
                ),
    );
  }
}
