import 'package:flutter/material.dart';
import 'form_booking_screen.dart';
import '../utils/currency_format.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'detail_mitra_screen.dart';

class DetailProdukScreen extends StatelessWidget {
  final Map<String, dynamic> produk;
  final String mitraName;

  const DetailProdukScreen({super.key, required this.produk, required this.mitraName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Layanan'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 250,
                      width: double.infinity,
                      color: const Color(0xFFEFEBE9),
                      child: produk['foto'] != null
                          ? Image.network(
                              '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${produk['foto']}',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(child: Icon(Icons.broken_image, size: 100, color: Color(0xFF795548))),
                            )
                          : const Center(
                              child: Icon(Icons.brush, size: 100, color: Color(0xFF795548)),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF795548).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              produk['nama_kategori'] ?? '',
                              style: const TextStyle(
                                color: Color(0xFF795548),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            produk['nama_produk'],
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.store, color: Colors.grey, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(mitraName, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on, color: Colors.grey, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(produk['alamat_mitra'] ?? 'Alamat belum tersedia', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            formatRupiah(produk['harga']),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF795548)),
                          ),
                          const SizedBox(height: 32),
                          const Text(
                            'Deskripsi Layanan',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            produk['deskripsi'] ?? 'Tidak ada deskripsi',
                            style: const TextStyle(fontSize: 16, height: 1.5),
                          ),
                          const SizedBox(height: 32),
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 24,
                                backgroundColor: Color(0xFFEFEBE9),
                                child: Icon(Icons.store, color: Color(0xFF795548)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      mitraName, 
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Text('Mitra Henna', style: TextStyle(color: Colors.grey, fontSize: 13)),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () async {
                                  if (produk['id_mitra'] != null) {
                                    // Show loading indicator
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (ctx) => const Center(child: CircularProgressIndicator()),
                                    );
                                    
                                    final mitraInfo = await ApiService.getMitraById(produk['id_mitra']);
                                    
                                    if (context.mounted) {
                                      Navigator.pop(context); // hide loading
                                      if (mitraInfo != null) {
                                        Navigator.push(context, MaterialPageRoute(
                                          builder: (_) => DetailMitraScreen(mitra: mitraInfo)
                                        ));
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat profil toko')));
                                      }
                                    }
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFF795548)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                                child: const Text('Kunjungi Toko', style: TextStyle(color: Color(0xFF795548))),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => FormBookingScreen(produk: produk)
                      ));
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Booking Sekarang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final noHp = produk['no_hp_mitra'];
                      if (noHp != null && noHp.toString().isNotEmpty) {
                        String phone = noHp.toString();
                        if (phone.startsWith('0')) {
                          phone = '62${phone.substring(1)}';
                        }
                        final message = Uri.encodeComponent('Halo $mitraName, saya ingin bertanya tentang layanan ${produk['nama_produk']}.');
                        final url = Uri.parse('https://wa.me/$phone?text=$message');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak dapat membuka WhatsApp')));
                          }
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor WhatsApp Mitra belum tersedia')));
                        }
                      }
                    },
                    icon: const Icon(Icons.chat, color: Colors.green),
                    label: const Text('Chat via WhatsApp', style: TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: Colors.green, width: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
