import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfilMitraScreen extends StatefulWidget {
  const ProfilMitraScreen({super.key});

  @override
  State<ProfilMitraScreen> createState() => _ProfilMitraScreenState();
}

class _ProfilMitraScreenState extends State<ProfilMitraScreen> {
  final _namaUsahaController = TextEditingController();
  final _pemilikController = TextEditingController();
  final _emailController = TextEditingController();
  final _alamatController = TextEditingController();
  final _kotaController = TextEditingController();
  final _jamController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _noHpController = TextEditingController();
  
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  File? _image;
  String? _networkFoto;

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
          final data = jsonDecode(response.body);
          if (mounted) {
            setState(() {
              _namaUsahaController.text = data['nama_usaha'] ?? '';
              _pemilikController.text = user['nama'] ?? '';
              _emailController.text = user['email'] ?? '';
              _alamatController.text = data['alamat'] ?? '';
              _kotaController.text = data['kota'] ?? '';
              _jamController.text = data['jam_operasional'] ?? '';
              _deskripsiController.text = data['deskripsi'] ?? '';
              if (data['user'] != null) {
                _noHpController.text = data['user']['no_hp'] ?? '';
              }
              _networkFoto = data['foto_profil'] != null ? '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${data['foto_profil']}' : null;
              _isLoading = false;
            });
          }
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _simpanProfil() async {
    setState(() => _isSaving = true);
    final token = await ApiService.getToken();

    try {
      var request = http.MultipartRequest('POST', Uri.parse('${ApiService.baseUrl}/mitra/profile'));
      request.fields['_method'] = 'PUT';
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['nama_usaha'] = _namaUsahaController.text;
      request.fields['nama_pemilik'] = _pemilikController.text;
      request.fields['email'] = _emailController.text;
      request.fields['alamat'] = _alamatController.text;
      request.fields['kota'] = _kotaController.text;
      request.fields['jam_operasional'] = _jamController.text;
      request.fields['deskripsi'] = _deskripsiController.text;
      request.fields['no_hp'] = _noHpController.text;

      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath('foto_profil', _image!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal memperbarui profil')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terjadi kesalahan')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showPasswordDialog() {
    _oldPasswordController.clear();
    _newPasswordController.clear();
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ubah Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _oldPasswordController,
                    decoration: const InputDecoration(labelText: 'Kata Sandi Lama', prefixIcon: Icon(Icons.lock_outline)),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _newPasswordController,
                    decoration: const InputDecoration(labelText: 'Kata Sandi Baru (min 6 karakter)', prefixIcon: Icon(Icons.lock)),
                    obscureText: true,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  TextButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Hapus Akun', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                          content: const Text('Apakah Anda yakin ingin menghapus akun Mitra secara permanen? Semua data toko dan pesanan akan hilang.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Batal'),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                Navigator.pop(ctx); 
                                setDialogState(() => _isSaving = true);
                                final success = await ApiService.deleteAccount();
                                if (success && context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context, 
                                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                                    (route) => false,
                                  );
                                } else {
                                  setDialogState(() => _isSaving = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Gagal menghapus akun')),
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                              child: const Text('Ya, Hapus'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    label: const Text('Hapus Akun Permanen', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.only(bottom: 24, right: 24, left: 24, top: 12),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade400,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (_newPasswordController.text.length < 6) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Kata sandi baru minimal 6 karakter')),
                                  );
                                  return;
                                }

                                setDialogState(() => _isSaving = true);
                                
                                final success = await ApiService.updateUserPassword(
                                  _oldPasswordController.text,
                                  _newPasswordController.text
                                );
                                
                                setDialogState(() => _isSaving = false);
                                
                                if (context.mounted) {
                                  if (success) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Kata sandi berhasil diubah')),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Gagal! Pastikan kata sandi lama benar')),
                                    );
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _isSaving 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text('Profil Mitra', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
        backgroundColor: const Color(0xFFF5EFE6),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                children: [
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: const Color(0xFFEFEBE9),
                          backgroundImage: _image != null 
                              ? FileImage(_image!) 
                              : (_networkFoto != null ? NetworkImage(_networkFoto!) : null) as ImageProvider?,
                          child: _image == null && _networkFoto == null 
                              ? const Icon(Icons.store, size: 50, color: Color(0xFF795548)) 
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: _pickImage,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFF795548),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _namaUsahaController,
                    decoration: const InputDecoration(labelText: 'Nama Usaha / Toko', prefixIcon: Icon(Icons.storefront)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pemilikController,
                    decoration: const InputDecoration(labelText: 'Nama Pemilik', prefixIcon: Icon(Icons.person)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email Akun', prefixIcon: Icon(Icons.email)),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noHpController,
                    decoration: const InputDecoration(labelText: 'Nomor WhatsApp / HP', prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _alamatController,
                    decoration: const InputDecoration(labelText: 'Alamat Lengkap', prefixIcon: Icon(Icons.location_on)),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _kotaController,
                    decoration: const InputDecoration(labelText: 'Kota', prefixIcon: Icon(Icons.location_city)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _jamController,
                    decoration: const InputDecoration(labelText: 'Jam Operasional (misal: 09:00 - 17:00)', prefixIcon: Icon(Icons.access_time)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _deskripsiController,
                    decoration: const InputDecoration(labelText: 'Deskripsi Toko', prefixIcon: Icon(Icons.description)),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _simpanProfil,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF795548),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5)),
                ],
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.security, color: Colors.green),
                ),
                title: const Text('Keamanan Akun', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _showPasswordDialog,
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () async {
                await ApiService.logout();
                if (context.mounted) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                }
              },
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text('Keluar dari Akun', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.red.shade100, width: 2)
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
