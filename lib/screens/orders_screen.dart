import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<dynamic> _riwayatPesananDikelompokkan = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataRiwayat();
  }

  Future<void> _ambilDataRiwayat() async {
    int? userId = await AuthService.getUserId();

    if (userId != null) {
      final dataRaw = await ApiService.getRiwayatPesanan(userId);

      if (mounted) {
        setState(() {
          Map<String, Map<String, dynamic>> groups = {};

          for (var row in dataRaw) {
            String tglKey = row['tanggal_pesan'] ?? '';

            if (!groups.containsKey(tglKey)) {
              groups[tglKey] = {
                'id': row['id'].toString(),
                'status': row['status_pesanan'] ?? 'Diproses',
                'pembayaran': 'COD (Bayar Tunai Saat Kurir Datang)',
                'lat': -7.8873,
                'lng': 110.3272,
                'total':
                    0, // PERBAIKAN: Ubah nama kunci menjadi 'total' agar sinkron dengan detail
                'tgl': tglKey,
                'daftar_menu_lengkap': <Map<String, dynamic>>[],
              };
            }

            int hargaMenu = int.parse(row['total_harga'].toString());
            // PERBAIKAN: Akumulasi menggunakan kunci 'total'
            groups[tglKey]!['total'] =
                (groups[tglKey]!['total'] as int) + hargaMenu;

            (groups[tglKey]!['daftar_menu_lengkap']
                    as List<Map<String, dynamic>>)
                .add({
                  'nama': row['nama_menu'] ?? 'Menu ID ${row['menu_id']}',
                  'qty': row['jumlah'],
                  'harga': hargaMenu,
                });
          }

          _riwayatPesananDikelompokkan = groups.values.toList();
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF9),
      appBar: AppBar(
        title: const Text(
          "Riwayat Pesanan Catering",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : _riwayatPesananDikelompokkan.isEmpty
          ? const Center(child: Text("Belum ada riwayat pesanan."))
          : RefreshIndicator(
              onRefresh: _ambilDataRiwayat,
              color: Colors.orange,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: _riwayatPesananDikelompokkan.length,
                itemBuilder: (context, index) {
                  final grupPesanan = _riwayatPesananDikelompokkan[index];
                  final List<Map<String, dynamic>> itemsMenu =
                      grupPesanan['daftar_menu_lengkap'];

                  String namaMenuPertama = itemsMenu.isNotEmpty
                      ? itemsMenu[0]['nama']
                      : 'Pesanan';
                  String ringkasanMenu =
                      "${itemsMenu.length} Menu Catering: $namaMenuPertama";
                  if (itemsMenu.length > 1) {
                    ringkasanMenu += " (+${itemsMenu.length - 1} lainnya)";
                  }

                  return Card(
                    elevation: 1,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "ORD-${grupPesanan['id']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              Text(
                                grupPesanan['tgl'].toString().substring(0, 16),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),

                          Text(
                            ringkasanMenu,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // PERBAIKAN: Menampilkan total menggunakan kunci 'total'
                              Text(
                                "Total: Rp ${grupPesanan['total']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                  fontSize: 16,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  grupPesanan['status'],
                                  style: const TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  // Mengirim data grupPesanan yang sekarang sudah memiliki kunci 'total' yang valid
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => OrderDetailScreen(
                                        pesanan: grupPesanan,
                                      ),
                                    ),
                                  ).then((_) => _ambilDataRiwayat());
                                },
                                child: const Text(
                                  "Lihat Detail",
                                  style: TextStyle(
                                    color: Colors.brown,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Fitur Pesan Lagi segera hadir!",
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Pesan Lagi",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
