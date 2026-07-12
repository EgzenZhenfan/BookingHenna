import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../utils/currency_format.dart';
import 'package:intl/intl.dart';

class EditProdukScreen extends StatefulWidget {
  final Map<String, dynamic> produk;
  const EditProdukScreen({super.key, required this.produk});

  @override
  State<EditProdukScreen> createState() => _EditProdukScreenState();
}

class _EditProdukScreenState extends State<EditProdukScreen> {
  late TextEditingController _namaController;
  late TextEditingController _hargaController;
  late TextEditingController _deskripsiController;
  late int _kategoriId;
  bool _isLoading = false;
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  final List<Map<String, dynamic>> _kategoris = [
    {'id': 1, 'nama': 'Jasa Henna'},
    {'id': 2, 'nama': 'Bridal Henna'},
    {'id': 3, 'nama': 'Arabic Henna'},
    {'id': 4, 'nama': 'White Henna'},
    {'id': 5, 'nama': 'Kids Henna'},
  ];

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.produk['nama_produk']);
    _hargaController = TextEditingController(text: widget.produk['harga'].toString());
    _deskripsiController = TextEditingController(text: widget.produk['deskripsi']);
    _kategoriId = widget.produk['id_kategori'] ?? 1;
    
    // format initial value
    _hargaController.text = NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0).format(double.parse(_hargaController.text));
  }

  Future<void> _submit() async {
    if (_namaController.text.isEmpty || _hargaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama dan Harga wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);
    final token = await ApiService.getToken();

    try {
      var request = http.MultipartRequest('POST', Uri.parse('${ApiService.baseUrl}/produk/${widget.produk['id_produk']}'));
      // In Laravel, PUT requests via multipart form data require _method=PUT
      request.fields['_method'] = 'PUT';
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';
      request.fields['nama_produk'] = _namaController.text;
      request.fields['id_kategori'] = _kategoriId.toString();
      request.fields['harga'] = _hargaController.text.replaceAll(RegExp(r'[^0-9]'), '');
      request.fields['deskripsi'] = _deskripsiController.text;

      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath('foto', _image!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil diperbarui!')));
        Navigator.pop(context, true); // true indicates success
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: ${response.body}')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String currentTime = DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text('Edit Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFFF5EFE6),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Alert box for System Time
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFEBE9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Color(0xFF795548), size: 18),
                  const SizedBox(width: 8),
                  Text('Waktu Sistem: $currentTime WIB', style: const TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            const Text('Foto Produk Henna', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                  image: _image != null
                      ? DecorationImage(
                          image: FileImage(_image!),
                          fit: BoxFit.cover,
                        )
                      : (widget.produk['foto'] != null
                          ? DecorationImage(
                              image: NetworkImage('${ApiService.baseUrl.replaceAll('/api', '')}/storage/${widget.produk['foto']}'),
                              fit: BoxFit.cover,
                            )
                          : null),
                ),
                child: (_image == null && widget.produk['foto'] == null)
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey.shade400),
                          const SizedBox(height: 8),
                          Text('Klik untuk Mengubah Foto', style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk / Model Jasa',
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              inputFormatters: [CurrencyInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Harga Jual (Rp)',
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<int>(
              initialValue: _kategoriId,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
              items: _kategoris.map((kat) {
                return DropdownMenuItem<int>(
                  value: kat['id'],
                  child: Text(kat['nama']),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _kategoriId = val);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _deskripsiController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Detail',
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF795548),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
