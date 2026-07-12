import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'daftar_booking_mitra_screen.dart';

class BerandaMitraScreen extends StatefulWidget {
  final Function(int) onNavigateToTab;

  const BerandaMitraScreen({super.key, required this.onNavigateToTab});

  @override
  State<BerandaMitraScreen> createState() => _BerandaMitraScreenState();
}

class _BerandaMitraScreenState extends State<BerandaMitraScreen> {
  Map<String, dynamic>? _mitra;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final user = await ApiService.getUser();
    if (user != null && user['id_mitra'] != null) {
      try {
        final response = await http.get(Uri.parse('${ApiService.baseUrl}/mitra/${user['id_mitra']}'));
        if (response.statusCode == 200) {
          if (mounted) {
            setState(() {
              _mitra = jsonDecode(response.body);
              _mitra!['nama_pemilik'] = user['nama']; // from user account
              _isLoading = false;
            });
          }
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text('Dashboard Toko Mitra', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: const Color(0xFFF5EFE6),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: () {
              widget.onNavigateToTab(3); // go to profile tab
            },
            icon: const Icon(Icons.edit, color: Color(0xFF795548), size: 18),
            label: const Text('Edit Profil', style: TextStyle(color: Color(0xFF795548), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Store Info Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _mitra?['nama_usaha'] ?? 'Nama Toko',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF795548)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Terverifikasi', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Pemilik: ${_mitra?['nama_pemilik'] ?? 'User'}', style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: Colors.blue, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _mitra?['alamat'] ?? 'Belum ada alamat',
                            style: const TextStyle(color: Colors.blue),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.phone_android, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            (_mitra?['user'] != null && _mitra!['user']['no_hp'] != null) 
                                ? '${_mitra!['user']['no_hp']} (WhatsApp)' 
                                : 'Belum ada nomor telepon',
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Kinerja Keuangan
            const Text('Ringkasan Kinerja Keuangan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Estimasi Pendapatan', style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(_mitra?['estimasi_pendapatan'] ?? 0),
                          style: TextStyle(color: Colors.green.shade800, fontSize: 16, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pesanan Disetujui', style: TextStyle(color: Colors.blue.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          '${_mitra?['pesanan_disetujui'] ?? 0} Transaksi',
                          style: TextStyle(color: Colors.blue.shade800, fontSize: 16, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Menu Manajemen
            const Text('Menu Manajemen Jasa & Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFEFEBE9),
                  child: const Icon(Icons.layers, color: Color(0xFF795548)),
                ),
                title: const Text('Kelola Galeri & Produk Henna', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Tambah, ubah, atau hapus gambar katalog Anda', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  widget.onNavigateToTab(2); // go to gallery
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade50,
                  child: const Icon(Icons.receipt_long, color: Colors.blue),
                ),
                title: const Text('Daftar Booking Pemesan', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Lihat pesanan boking masuk dari pelanggan', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const DaftarBookingMitraScreen()));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
