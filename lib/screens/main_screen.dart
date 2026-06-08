import 'package:flutter/material.dart';
import 'home_screen.dart'; // Halaman utamamu yang sudah jadi
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Menandakan tab mana yang sedang aktif (0 = Beranda)

  // Daftar halaman yang akan ditampilkan sesuai tab yang diklik
  final List<Widget> _halaman = [
    const HomeScreen(),
    const OrdersScreen(),
    const ProfileScreen(),
  ];

  // Fungsi untuk memindahkan tab
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Body akan berubah-ubah sesuai index tab yang dipilih
      body: _halaman[_selectedIndex],

      // Navigasi bawah
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
