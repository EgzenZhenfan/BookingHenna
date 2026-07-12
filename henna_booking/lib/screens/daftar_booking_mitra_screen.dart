import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class DaftarBookingMitraScreen extends StatefulWidget {
  const DaftarBookingMitraScreen({super.key});

  @override
  State<DaftarBookingMitraScreen> createState() => _DaftarBookingMitraScreenState();
}

class _DaftarBookingMitraScreenState extends State<DaftarBookingMitraScreen> {
  List<dynamic> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    setState(() => _isLoading = true);
    final token = await ApiService.getToken();
    
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/booking/mitra'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _bookings = jsonDecode(response.body);
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(int idBooking, String status) async {
    final token = await ApiService.getToken();
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/booking/$idBooking/status'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode == 200) {
        fetchBookings();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pesanan $status')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Color _getStatusColor(String status) {
    if (status == 'Disetujui' || status == 'Diterima' || status == 'Selesai') return Colors.green;
    if (status == 'Ditolak') return Colors.red;
    return Colors.orange; // Pending
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6), // Slightly pink background
      appBar: AppBar(
        title: const Text('Pesanan Masuk (Mitra)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: const Color(0xFFF5EFE6),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? const Center(child: Text('Belum ada pesanan masuk.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _bookings.length,
                  itemBuilder: (context, index) {
                    final b = _bookings[index];
                    String statusStr = b['status'] ?? 'Pending';
                    return Card(
                      color: const Color(0xFFFFFFFF),
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Title & Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    b['nama_produk'] ?? 'Paket Henna',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold, 
                                      fontSize: 16, 
                                      color: Color(0xFF5D4037),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  statusStr,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: _getStatusColor(statusStr),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Divider(color: Colors.grey),
                            const SizedBox(height: 8),
                            
                            // Info Rows
                            Row(
                              children: [
                                const Icon(Icons.calendar_month, size: 18, color: Colors.redAccent),
                                const SizedBox(width: 8),
                                Expanded(child: Text('Tanggal: ${b['tanggal']} (${b['jam']})', style: TextStyle(color: Colors.grey.shade800))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 18, color: Colors.redAccent),
                                const SizedBox(width: 8),
                                Expanded(child: Text('Lokasi: ${b['alamat']}', style: TextStyle(color: Colors.grey.shade800))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.edit_note, size: 18, color: Colors.orangeAccent),
                                const SizedBox(width: 8),
                                Expanded(child: Text('Catatan: ${b['catatan']}', style: TextStyle(color: Colors.grey.shade800))),
                              ],
                            ),
                            
                            // Action Buttons (Only for Pending)
                            if (statusStr == 'Pending') ...[
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _updateStatus(b['id_booking'], 'Ditolak'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side: const BorderSide(color: Colors.red),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Tolak'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _updateStatus(b['id_booking'], 'Diterima'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Terima'),
                                    ),
                                  ),
                                ],
                              ),
                            ] else if (statusStr == 'Diterima' || statusStr == 'Disetujui') ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _updateStatus(b['id_booking'], 'Selesai'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Tandai Selesai'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
