import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<dynamic, dynamic>> _isiKeranjang = [];
  int _totalHargaSeluruhnya = 0;

  @override
  void initState() {
    super.initState();
    _muatDataKeranjang();
  }

  // Fungsi untuk menarik data dari laci Hive dan menghitung duitnya
  void _muatDataKeranjang() {
    final data = CartService.getCartItems();
    int hitungTotal = 0;

    for (var item in data) {
      hitungTotal += (item['total_harga'] as int);
    }

    setState(() {
      _isiKeranjang = data;
      _totalHargaSeluruhnya = hitungTotal;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang Pesanan"),
        backgroundColor: Colors.orange,
      ),
      body: _isiKeranjang.isEmpty
          ? const Center(
              child: Text("Keranjangmu masih kosong, ayo pesan katering!"),
            )
          : ListView.builder(
              itemCount: _isiKeranjang.length,
              itemBuilder: (context, index) {
                final item = _isiKeranjang[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text(
                      item['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Jumlah: ${item['jumlah']} porsi\nTotal: Rp ${item['total_harga']}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        // Menghapus item dari memori Hive
                        CartService.removeFromCart(item['menu_id']);
                        // Segarkan layar agar itemnya hilang dari daftar
                        _muatDataKeranjang();
                      },
                    ),
                  ),
                );
              },
            ),
      // Memunculkan area bawah (Checkout) HANYA JIKA keranjang tidak kosong
      bottomNavigationBar: _isiKeranjang.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total Pembayaran:",
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        "Rp $_totalHargaSeluruhnya",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    // Ganti seluruh isi onPressed pada tombol Checkout milikmu menjadi ini:
                    onPressed: () {
                      if (_isiKeranjang.isEmpty) return;

                      // Langsung pindah ke halaman Checkout membawa data keranjang
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutScreen(
                            cartItems: _isiKeranjang,
                            totalHarga: _totalHargaSeluruhnya,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Checkout",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
