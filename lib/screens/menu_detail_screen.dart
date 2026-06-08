import 'package:flutter/material.dart';
import '../models/menu_model.dart';
import '../services/cart_service.dart';

class MenuDetailScreen extends StatefulWidget {
  final MenuModel menu;

  const MenuDetailScreen({super.key, required this.menu});

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  int _qty = 1; // Batas minimal 1

  void _tambahQty() {
    setState(() {
      _qty++; // Tidak ada batas maksimal karena pre-order
    });
  }

  void _kurangiQty() {
    setState(() {
      if (_qty > 1) {
        _qty--;
      }
    });
  }

  void _masukkanKeranjang() {
    CartService.addToCart(widget.menu, _qty);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$_qty x ${widget.menu.nama} berhasil masuk keranjang!"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context); // Kembali ke beranda setelah sukses menambah
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Detail Menu"),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gambar Menu
          Container(
            height: 250,
            color: Colors.orange[50],
            child: const Icon(Icons.fastfood, size: 100, color: Colors.orange),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.menu.nama,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Rp ${widget.menu.harga}",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.orange),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Deskripsi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Menu katering lezat yang dimasak dengan bahan-bahan pilihan berkualitas tinggi. Cocok untuk menemani acara spesial Anda. Pemesanan pre-order menjamin makanan tiba dalam keadaan segar dan hangat.",
                    style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
                  ),
                ],
              ),
            ),
          ),

          // Area Bawah (Pengatur Qty & Tombol Add to Cart)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: Row(
              children: [
                // Pengatur Qty
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: _qty > 1 ? _kurangiQty : null,
                        color: Colors.orange,
                      ),
                      Text("$_qty", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _tambahQty,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                
                // Tombol Add to Cart
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.shopping_cart, color: Colors.white),
                    label: const Text("Tambah", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    onPressed: _masukkanKeranjang,
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}