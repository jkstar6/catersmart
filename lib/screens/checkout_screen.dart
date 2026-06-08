import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/notification_service.dart';
import 'main_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<dynamic, dynamic>> cartItems;
  final int totalHarga;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.totalHarga,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  LatLng? _lokasiUser;
  bool _isLoadingLokasi = true;
  bool _isProsesCheckout = false;
  String _pesanError = "";

  @override
  void initState() {
    super.initState();
    _dapatkanLokasi();
  }

  // Fungsi mengaktifkan GPS dan mengambil titik koordinat
  Future<void> _dapatkanLokasi() async {
    setState(() {
      _isLoadingLokasi = true;
      _pesanError = "";
    });

    LocationPermission permission;

    // 1. Cek Izin Aplikasi DULU (Ini yang akan memicu pop-up Allow)
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isLoadingLokasi = false;
          _pesanError = "Izin lokasi ditolak.";
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _isLoadingLokasi = false;
        _pesanError = "Izin diblokir permanen. Ubah di Setting HP.";
      });
      return;
    }

    // 2. SETELAH diizinkan, baru cek apakah GPS fisik HP menyala
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _isLoadingLokasi = false;
        _pesanError = "GPS belum menyala. Nyalakan lalu klik Coba Ulang.";
      });
      // Baris ini akan otomatis membuka halaman Setting GPS Android
      await Geolocator.openLocationSettings();
      return;
    }

    // 3. Mengambil posisi saat ini
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _lokasiUser = LatLng(position.latitude, position.longitude);
        _isLoadingLokasi = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingLokasi = false;
        _pesanError = "Gagal mengambil titik koordinat.";
      });
    }
  }

  void _tampilkanPesan(String pesan) {
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _prosesBuatPesanan() async {
    if (_lokasiUser == null) {
      _tampilkanPesan("Tunggu titik lokasi ditemukan sebelum checkout!");
      return;
    }

    setState(() => _isProsesCheckout = true);

    int? userId = await AuthService.getUserId();
    if (userId == null) {
      _tampilkanPesan("Sesi login tidak valid. Silakan login ulang.");
      return;
    }

    // Mengirim pesanan ke MySQL
    bool sukses = await ApiService.checkout(userId, widget.cartItems);

    setState(() => _isProsesCheckout = false);

    if (sukses) {
      CartService.clearCart();

      // Notifikasi Pertama: Pesanan sukses masuk sistem
      NotificationService.tampilkanNotifikasiSukses();

      // ====================================================================
      // OTOMATISASI BARU: Jalankan Timer 10 Detik di Balik Layar untuk MySQL
      // ====================================================================
      Future.delayed(const Duration(seconds: 10), () async {
        bool updateSukses = await ApiService.updateStatusPesanan(userId);

        if (updateSukses) {
          print(
            "Status pesanan di MySQL berhasil diubah menjadi Sedang Diantar!",
          );

          // Memicu Notifikasi Kedua (Sistem HP) tepat saat database berubah permanen
          NotificationService.tampilkanNotifikasi(
            judul: "Pesanan Sedang Diantar! 🏍️",
            pesan: "Kurir CaterSmart sudah meluncur menuju koordinat lokasimu.",
          );
        }
      });
      // ====================================================================

      if (mounted) {
        // Tampilkan dialog sukses seperti biasa
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Pesanan Berhasil! 🎉",
              textAlign: TextAlign.center,
            ),
            content: const Text(
              "Pesananmu masuk ke riwayat dan sedang diproses oleh dapur.",
              textAlign: TextAlign.center,
            ),
            actions: [
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MainScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  child: const Text(
                    "Tutup",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } else {
      _tampilkanPesan("Gagal membuat pesanan. Coba lagi nanti.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout Pesanan"),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Column(
        children: [
          // AREA PETA (LBS)
          Container(
            height: 250,
            width: double.infinity,
            color: Colors.grey[200],
            child: _isLoadingLokasi
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  )
                : _lokasiUser == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_off,
                          size: 40,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _pesanError,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          onPressed:
                              _dapatkanLokasi, // Memanggil ulang fungsi lokasi
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          label: const Text(
                            "Coba Ulang",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  )
                : FlutterMap(
                    options: MapOptions(
                      initialCenter: _lokasiUser!,
                      initialZoom: 16.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.catersmart',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _lokasiUser!,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Ringkasan Pembayaran",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Daftar Menu yang dibeli (Ringkas)
                  ...widget.cartItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "${item['jumlah']}x Menu ID ${item['menu_id']}",
                            ),
                          ), // Nanti kita percantik dengan nama menu
                          Text(
                            "Rp ${item['total_harga']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Divider(height: 32, thickness: 1),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total Tagihan",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Rp ${widget.totalHarga}",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Metode Pembayaran
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.money, color: Colors.orange, size: 32),
                        SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Metode Pembayaran",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              "Bayar di Tempat (COD)",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Tombol Checkout
                  _isProsesCheckout
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Colors.orange,
                          ),
                        )
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _prosesBuatPesanan,
                          child: const Text(
                            "BUAT PESANAN SEKARANG",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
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
