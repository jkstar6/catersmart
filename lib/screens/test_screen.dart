import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../services/cart_services.dart';
import '../models/menu_model.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  List<MenuModel> daftarMenu = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataDariXampp();
  }

  // Fungsi untuk menarik data dari API buatanmu
  Future<void> _ambilDataDariXampp() async {
    final dataMentah = await ApiService.getMenus();
    setState(() {
      // Mengubah JSON mentah menjadi cetakan MenuModel
      daftarMenu = dataMentah.map((json) => MenuModel.fromJson(json)).toList();
      isLoading = false;
    });
  }

  // Fungsi untuk melihat isi Hive (Database Lokal)
  void _cekIsiKeranjang() {
    final isiKeranjang = CartService.getCartItems();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Isi Keranjang (Hive)"),
        content: Text(isiKeranjang.isEmpty 
            ? "Keranjang Kosong" 
            : isiKeranjang.toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Halaman Test Orang A"),
        backgroundColor: Colors.orange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator()) // Loading muter-muter
          : ListView.builder(
              itemCount: daftarMenu.length,
              itemBuilder: (context, index) {
                final menu = daftarMenu[index];
                return ListTile(
                  title: Text(menu.nama),
                  subtitle: Text("Rp ${menu.harga}"),
                  trailing: ElevatedButton(
                    onPressed: () {
                      // Test simpan ke Hive (Default jumlah 1)
                      CartService.addToCart(menu, 1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("${menu.nama} masuk keranjang!")),
                      );
                    },
                    child: const Text("Tambah"),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _cekIsiKeranjang,
        child: const Icon(Icons.shopping_cart),
      ),
    );
  }
}