import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> pesanan;

  const OrderDetailScreen({super.key, required this.pesanan});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late String _status;
  bool _isLoadingSelesai = false;

  @override
  void initState() {
    super.initState();
    _status = widget.pesanan['status'];
  }

  // FUNGSI BARU: Menarik layar ke bawah untuk cek status terbaru di MySQL
  Future<void> _refreshDetail() async {
    int? userId = await AuthService.getUserId();

    if (userId != null) {
      final dataRaw = await ApiService.getRiwayatPesanan(userId);
      if (mounted) {
        // Mencari pesanan spesifik ini di dalam data terbaru dari server
        var pesananTerbaru = dataRaw.firstWhere(
          (row) => row['id'].toString() == widget.pesanan['id'].toString(),
          orElse: () => null,
        );

        if (pesananTerbaru != null) {
          setState(() {
            _status = pesananTerbaru['status_pesanan'] ?? _status;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Status pesanan diperbarui!"),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.blue,
            ),
          );
        }
      }
    }
  }

  void _selesaikanPesanan() async {
    setState(() => _isLoadingSelesai = true);

    int? userId = await AuthService.getUserId();
    if (userId != null) {
      bool sukses = await ApiService.selesaikanPesanan(userId);
      if (sukses && mounted) {
        setState(() {
          _status = 'Selesai';
          _isLoadingSelesai = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Pesanan selesai!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        if (mounted) {
          setState(() => _isLoadingSelesai = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Gagal menyelesaikan pesanan."),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isSelesai = _status == 'Selesai';
    Color cardColor = isSelesai ? Colors.green.shade50 : Colors.orange.shade50;
    Color statusTextColor = isSelesai ? Colors.green : Colors.orange;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF9),
      appBar: AppBar(
        title: const Text(
          "Detail Status Pesanan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      // PERBAIKAN: Membungkus layar dengan RefreshIndicator
      body: RefreshIndicator(
        onRefresh: _refreshDetail,
        color: Colors.orange,
        child: SingleChildScrollView(
          // PERBAIKAN: Physics ini wajib agar layar selalu bisa ditarik
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. KARTU STATUS BESAR
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusTextColor.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Status Pengiriman",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _status,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: statusTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(
                      color: statusTextColor.withOpacity(0.2),
                      thickness: 1,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Waktu Pemesanan: ${widget.pesanan['tgl'].toString().substring(0, 16)}",
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              const Text(
                "Item Menu:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // 2. DAFTAR ITEM MENU BERSERTA GAMBAR
              ...((widget.pesanan['daftar_menu_lengkap'] as List<dynamic>).map((
                item,
              ) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 60,
                          height: 60,
                          color: Colors.orange.shade100,
                          child: const Icon(
                            Icons.fastfood,
                            color: Colors.orange,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          item['nama'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "${item['qty']}x",
                            style: const TextStyle(color: Colors.grey),
                          ),
                          Text(
                            "Rp ${item['harga']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              })),

              const Divider(height: 32, thickness: 1),

              // 3. BARIS INFO TAMBAHAN
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.notes,
                  color: Colors.orange,
                  size: 28,
                ),
                title: const Text(
                  "Catatan Koki Catering",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  "Tidak ada catatan",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.map, color: Colors.blue, size: 28),
                title: const Text(
                  "Titik Koordinat Tujuan",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  "${widget.pesanan['lat']}, ${widget.pesanan['lng']}",
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.payments,
                  color: Colors.green,
                  size: 28,
                ),
                title: const Text(
                  "Sistem Pembayaran",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  widget.pesanan['pembayaran'],
                  style: const TextStyle(color: Colors.grey),
                ),
              ),

              const Divider(height: 32, thickness: 1),

              // 4. TOTAL PEMBAYARAN
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Pembayaran:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Rp ${widget.pesanan['total']}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // 5. TOMBOL DITERIMA
              if (_status == 'Sedang Diantar')
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isLoadingSelesai ? null : _selesaikanPesanan,
                  icon: _isLoadingSelesai
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check_circle, color: Colors.white),
                  label: Text(
                    _isLoadingSelesai ? "MEMPROSES..." : "PESANAN DITERIMA",
                    style: const TextStyle(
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
    );
  }
}
