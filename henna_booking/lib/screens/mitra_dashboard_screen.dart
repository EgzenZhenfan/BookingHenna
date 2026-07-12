import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../services/api_service.dart';
import 'tambah_produk_screen.dart';
import 'produk_saya_screen.dart';
import 'profil_mitra_screen.dart';
import 'beranda_mitra_screen.dart';

class MitraDashboardScreen extends StatefulWidget {
  const MitraDashboardScreen({super.key});

  @override
  State<MitraDashboardScreen> createState() => _MitraDashboardScreenState();
}

class _MitraDashboardScreenState extends State<MitraDashboardScreen> {
  int _selectedIndex = 0;

  final GlobalKey<ProdukSayaScreenState> _produkSayaKey = GlobalKey();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      BerandaMitraScreen(
        onNavigateToTab: (index) {
          setState(() {
            _selectedIndex = index;
          });
        }
      ),
      TambahProdukScreen(
        onProductAdded: () {
          // Switch to Produk Saya tab and refresh
          setState(() {
            _selectedIndex = 2;
          });
          _produkSayaKey.currentState?.fetchProduks();
        },
      ),
      ProdukSayaScreen(key: _produkSayaKey),
      const ProfilMitraScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF795548),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Tambah',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Galeri',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
