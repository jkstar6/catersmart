import 'dart:async';
import 'package:flutter/material.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _skor = 0;
  int _waktuTersisa = 10; // Waktu mundur dari 10 detik
  bool _isMain = false;
  bool _isSelesai = false;
  Timer? _timer;

  // Fungsi untuk memulai timer dan mereset skor
  void _mulaiGame() {
    setState(() {
      _skor = 0;
      _waktuTersisa = 10;
      _isMain = true;
      _isSelesai = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_waktuTersisa > 0) {
            _waktuTersisa--;
          } else {
            _akhiriGame(menang: false); // Waktu habis sebelum 50 ketukan
          }
        });
      }
    });
  }

  // Fungsi yang dipanggil setiap kali gambar diketuk
  void _ketukMangkok() {
    if (_isMain && !_isSelesai) {
      setState(() {
        _skor++;
        if (_skor >= 50) {
          _akhiriGame(menang: true); // Berhasil 50 ketukan!
        }
      });
    }
  }

  // Fungsi untuk menghentikan permainan dan menampilkan hasil
  void _akhiriGame({required bool menang}) {
    _timer?.cancel();
    setState(() {
      _isMain = false;
      _isSelesai = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            menang ? "🎉 LUAR BIASA!" : "⏳ WAKTU HABIS!",
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                menang
                    ? "Kamu mengetuk dengan kecepatan kilat!"
                    : "Jari kamu kurang cepat, coba lagi!",
              ),
              const SizedBox(height: 16),
              Text(
                "Skor Akhir: $_skor",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (menang) ...[
                const Text("Ini voucher diskon kateringmu:"),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "CEPAT50",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _skor = 0); // Reset UI ke awal
                },
                child: const Text(
                  "Tutup",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _timer
        ?.cancel(); // Mencegah kebocoran memori (memory leak) jika halaman ditutup paksa
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Katering Clicker"),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Indikator Waktu & Skor
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const Text(
                      "Waktu",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    Text(
                      "00:$_waktuTersisa",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: _waktuTersisa <= 3 ? Colors.red : Colors.black,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text(
                      "Skor",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    Text(
                      "$_skor/50",
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 60),

            // Tombol Objek Ketuk
            GestureDetector(
              onTap: _isMain
                  ? _ketukMangkok
                  : null, // Hanya bisa diketuk kalau game sudah mulai
              child: AnimatedScale(
                scale: _isMain ? 1.05 : 1.0, // Efek membesar sedikit saat aktif
                duration: const Duration(milliseconds: 100),
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: _isMain ? Colors.orange[50] : Colors.grey[100],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isMain ? Colors.orange : Colors.grey,
                      width: 4,
                    ),
                  ),
                  child: Icon(
                    Icons.ramen_dining,
                    size: 120,
                    color: _isMain ? Colors.orange : Colors.grey,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 60),

            // Tombol Mulai
            if (!_isMain)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                icon: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 28,
                ),
                label: const Text(
                  "MULAI GAME",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                onPressed: _mulaiGame,
              ),
          ],
        ),
      ),
    );
  }
}
