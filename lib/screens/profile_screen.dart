import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  double _xOffset = 0.0;
  double _yOffset = 0.0;
  // Menggunakan Gyroscope
  StreamSubscription<GyroscopeEvent>? _gyroSubscription;
  final TextEditingController _saranController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _gyroSubscription = gyroscopeEventStream().listen((GyroscopeEvent event) {
      if (mounted) {
        setState(() {
          // Gyroscope mengukur 'kecepatan rotasi', jadi nilainya harus diakumulasikan (-=)
          // event.y (putaran vertikal) menggeser gambar ke kiri/kanan
          _xOffset -= event.y * 2.5;

          // event.x (putaran horizontal) menggeser gambar ke atas/bawah
          _yOffset -= event.x * 2.5;

          // Kunci pergeseran maksimal (+- 60 piksel) agar gambar tidak "tergelincir" keluar layar
          _xOffset = _xOffset.clamp(-60.0, 60.0);
          _yOffset = _yOffset.clamp(-60.0, 60.0);
        });
      }
    });
  }

  @override
  void dispose() {
    _gyroSubscription?.cancel();
    _saranController.dispose();
    super.dispose();
  }

  void _logout() async {
    await AuthService.hapusSesi();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  void _tampilkanFormSaran() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.feedback, color: Colors.orange),
                  SizedBox(width: 8),
                  Text(
                    "Saran & Kesan TPM UPNVYK",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _saranController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText:
                      "Tuliskan kesan atau saran untuk perkuliahan di sini...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Terima kasih atas saran Anda!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _saranController.clear();
                },
                child: const Text(
                  "Kirim Form",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Profil Saya"),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // BACKGROUND PARALLAX (GYROSCOPE FIX)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 350,
            child: Transform.translate(
              offset: Offset(_xOffset, _yOffset),
              child: Transform.scale(
                scale: 1.3,
                child: Image.network(
                  'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?q=80&w=1000&auto=format&fit=crop',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 350,
                ),
              ),
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 350,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),

          // KONTEN HALAMAN UTAMA
          Positioned.fill(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.orange, width: 4),
                    ),
                    child: const CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 50, color: Colors.orange),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Pelanggan CaterSmart",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 50),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - 300,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange[100],
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.feedback,
                              color: Colors.orange,
                            ),
                          ),
                          title: const Text(
                            "Berikan Saran & Kesan",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Text(
                            "Terkait perkuliahan teknologi mobile",
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _tampilkanFormSaran,
                        ),

                        const Divider(height: 32),

                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.logout, color: Colors.red),
                          ),
                          title: const Text(
                            "Keluar Akun",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          onTap: _logout,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
