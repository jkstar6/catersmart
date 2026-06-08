import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../services/api_service.dart';
import '../models/menu_model.dart';
import 'cart_screen.dart';
import 'chat_screen.dart';
import 'game_screen.dart';
import 'menu_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<MenuModel> _daftarMenuAsli = [];
  List<MenuModel> _menuDitampilkan = [];
  bool isLoading = true;

  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<AccelerometerEvent>? _shakeSubscription;
  bool _isPromoTampil = false;

  @override
  void initState() {
    super.initState();
    _ambilData();
    _aktifkanSensorKocok();
  }

  @override
  void dispose() {
    _shakeSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _ambilData() async {
    final dataMentah = await ApiService.getMenus();
    if (mounted) {
      setState(() {
        _daftarMenuAsli = dataMentah
            .map((json) => MenuModel.fromJson(json))
            .toList();
        _menuDitampilkan = List.from(_daftarMenuAsli);
        isLoading = false;
      });
    }
  }

  void _cariMenu(String kataKunci) {
    setState(() {
      if (kataKunci.isEmpty) {
        _menuDitampilkan = List.from(_daftarMenuAsli);
      } else {
        _menuDitampilkan = _daftarMenuAsli
            .where(
              (menu) =>
                  menu.nama.toLowerCase().contains(kataKunci.toLowerCase()),
            )
            .toList();
      }
    });
  }

  void _aktifkanSensorKocok() {
    _shakeSubscription = accelerometerEventStream().listen((
      AccelerometerEvent event,
    ) {
      double gX = event.x / 9.80665;
      double gY = event.y / 9.80665;
      double gZ = event.z / 9.80665;
      double gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

      if (gForce > 2.5 && !_isPromoTampil && mounted) {
        _tampilkanPromoRahasia();
      }
    });
  }

  void _tampilkanPromoRahasia() {
    setState(() => _isPromoTampil = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("🎉 PROMO RAHASIA!", textAlign: TextAlign.center),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.card_giftcard, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text("Selamat! Kamu menemukan diskon tersembunyi."),
              SizedBox(height: 8),
              Text(
                "Gunakan kode: KOCOK20",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () {
                  Navigator.pop(context);
                  Future.delayed(const Duration(seconds: 3), () {
                    if (mounted) setState(() => _isPromoTampil = false);
                  });
                },
                child: const Text(
                  "Klaim Sekarang",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Komponen GridView agar kode tidak berulang untuk Tab 1 dan Tab 2
  Widget _buildMenuGrid(List<MenuModel> daftarMenu) {
    if (daftarMenu.isEmpty) {
      return const Center(child: Text("Menu tidak ditemukan :("));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75, // Disesuaikan karena tombol tambah dihapus
      ),
      itemCount: daftarMenu.length,
      itemBuilder: (context, index) {
        final menu = daftarMenu[index];
        return GestureDetector(
          onTap: () {
            // PERBAIKAN: Klik menu masuk ke Detail Screen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MenuDetailScreen(menu: menu),
              ),
            );
          },
          child: Card(
            elevation: 4,
            shadowColor: Colors.orange.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                    child: // KOTAK GAMBAR KATAOG MENU
                    Container(
                      width: 100, // Sesuaikan dengan ukuran layout kamu
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          // Pastikan nama key ['gambar_url'] sesuai dengan kolom di MySQL
                          menu.gambar ??
                              'https://picsum.photos/seed/default/400/300',
                          fit: BoxFit.cover,
                          // Indikator loading saat gambar sedang diunduh
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Colors.orange,
                                strokeWidth: 2,
                              ),
                            );
                          },
                          // Pemicu jika internet putus atau URL rusak, otomatis diganti icon
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.orange[50],
                              child: const Icon(
                                Icons.fastfood,
                                color: Colors.orange,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Rp ${menu.harga}",
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Memfilter data berdasarkan nama untuk memisahkan Tab Satuan dan Paket
    final menuSatuan = _menuDitampilkan
        .where(
          (m) =>
              !m.nama.toLowerCase().contains('paket') &&
              !m.nama.toLowerCase().contains('prasmanan'),
        )
        .toList();
    final menuPaket = _menuDitampilkan
        .where(
          (m) =>
              m.nama.toLowerCase().contains('paket') ||
              m.nama.toLowerCase().contains('prasmanan'),
        )
        .toList();

    return DefaultTabController(
      length: 2, // 2 Tab
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text(
            "Katalog CaterSmart",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.orange,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GameScreen()),
                );
              },
              icon: const Icon(Icons.sports_esports),
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                );
              },
              icon: const Icon(Icons.shopping_cart),
            ),
          ],
          // TAMBAHAN: Tab Bar di bawah AppBar
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 4,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal),
            tabs: [
              Tab(text: "Menu Satuan"),
              Tab(text: "Paket Prasmanan"),
            ],
          ),
        ),
        body: Column(
          children: [
            // Area Pencarian
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _cariMenu,
                decoration: InputDecoration(
                  hintText: "Cari menu...",
                  prefixIcon: const Icon(Icons.search, color: Colors.orange),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Area Grid Menu (TabBarView)
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.orange),
                    )
                  : TabBarView(
                      children: [
                        _buildMenuGrid(menuSatuan), // Isi Tab 1
                        _buildMenuGrid(menuPaket), // Isi Tab 2
                      ],
                    ),
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatScreen()),
            );
          },
          backgroundColor: Colors.orange,
          child: const Icon(Icons.support_agent, color: Colors.white),
        ),
      ),
    );
  }
}
