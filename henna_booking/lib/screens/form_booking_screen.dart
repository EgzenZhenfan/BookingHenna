import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../utils/currency_format.dart';

class FormBookingScreen extends StatefulWidget {
  final Map<String, dynamic> produk;
  const FormBookingScreen({super.key, required this.produk});

  @override
  State<FormBookingScreen> createState() => _FormBookingScreenState();
}

class _FormBookingScreenState extends State<FormBookingScreen> {
  final _tanggalController = TextEditingController();
  final _jamController = TextEditingController();
  final _alamatController = TextEditingController();
  final _catatanController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitBooking() async {
    if (_tanggalController.text.isEmpty || _jamController.text.isEmpty || _alamatController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tanggal, Jam, dan Alamat wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);
    final token = await ApiService.getToken();

    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/booking'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({
          'id_produk': widget.produk['id_produk'],
          'tanggal': _tanggalController.text,
          'jam': _jamController.text,
          'alamat': _alamatController.text,
          'catatan': _catatanController.text,
        }),
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking berhasil dibuat!')));
        Navigator.popUntil(context, (route) => route.isFirst); // safely return to home screen
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuat booking')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _tanggalController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) {
      if (!mounted) return;
      setState(() {
        _jamController.text = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Layanan: ${widget.produk['nama_produk']}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Total: ${formatRupiah(widget.produk['harga'])}',
              style: const TextStyle(fontSize: 16, color: Color(0xFF795548), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _tanggalController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Tanggal Acara',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              onTap: _selectDate,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _jamController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Jam Acara',
                prefixIcon: Icon(Icons.access_time),
              ),
              onTap: _selectTime,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _alamatController,
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap',
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _catatanController,
              decoration: const InputDecoration(
                labelText: 'Catatan Tambahan (Opsional)',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitBooking,
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Pesan Sekarang', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
