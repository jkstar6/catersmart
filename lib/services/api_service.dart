import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiService {
  // 1. Fungsi untuk Daftar Akun (Register)
  static Future<Map<String, dynamic>> register(
    String nama,
    String email,
    String password,
  ) async {
    final url = Uri.parse('${Constants.baseUrl}/register.php');

    try {
      final response = await http.post(
        url,
        body: {'nama': nama, 'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body); // Mengubah JSON jadi format Dart
      } else {
        return {"status": "error", "pesan": "Gagal terhubung ke server"};
      }
    } catch (e) {
      return {"status": "error", "pesan": "Error koneksi: $e"};
    }
  }

  // 2. Fungsi untuk Login
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse('${Constants.baseUrl}/login.php');

    try {
      final response = await http.post(
        url,
        body: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {"status": "error", "pesan": "Gagal terhubung ke server"};
      }
    } catch (e) {
      return {"status": "error", "pesan": "Error koneksi: $e"};
    }
  }

  // 3. Fungsi untuk Mengambil Daftar Menu Katering
  static Future<List<dynamic>> getMenus() async {
    final url = Uri.parse('${Constants.baseUrl}/get_menu.php');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Balasan dari get_menu.php adalah list/array
        return json.decode(response.body);
      } else {
        return []; // Kalau gagal, kembalikan list kosong
      }
    } catch (e) {
      print("Error ambil menu: $e");
      return [];
    }
  }

  // Fungsi checkout FINAL (Mengirim seluruh isi keranjang)
  static Future<bool> checkout(
    int userId,
    List<Map<dynamic, dynamic>> cartItems,
  ) async {
    try {
      // 1. Rapikan data keranjang Hive menjadi List biasa
      List<Map<String, dynamic>> itemsData = cartItems
          .map(
            (item) => {
              'menu_id': item['menu_id'],
              'jumlah': item['jumlah'],
              'total_harga': item['total_harga'],
            },
          )
          .toList();

      // 2. Kirim ke PHP
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/simpan_pesanan.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'items': itemsData, // Kirim daftar belanjaan
        }),
      );

      if (response.statusCode == 200) {
        final hasil = json.decode(response.body);
        return hasil['status'] == 'success';
      }
      return false;
    } catch (e) {
      print("Error saat checkout: $e");
      return false;
    }
  }
  // --- LANJUTAN FUNGSI API EKSTERNAL ---

  // 4. Fungsi AI Gemini (Diperbarui dengan Konteks Database Asli)
  static Future<String> tanyaGemini(String prompt) async {
    const String apiKey =
        "AIzaSyArGVr7Yy31-tld6vBBygP6hRw0kNj-Mtc"; // Pastikan API Key-mu masih ada di sini
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=$apiKey',
    );

    try {
      // 1. Tarik data menu asli dari XAMPP sebelum bertanya ke AI
      final daftarMenuRaw = await getMenus();
      String teksKonteksMenu = "DAFTAR MENU CATERSMART:\n";

      if (daftarMenuRaw.isNotEmpty) {
        for (var item in daftarMenuRaw) {
          // Mengambil nama dan harga dari JSON XAMPP
          String namaMenu =
              item['nama'] ?? item['nama_makanan'] ?? 'Menu Tidak Diketahui';
          String hargaMenu = item['harga'].toString();
          teksKonteksMenu += "- $namaMenu (Rp $hargaMenu)\n";
        }
      } else {
        teksKonteksMenu += "- Sedang tidak ada menu.\n";
      }

      // 2. Gabungkan data asli dengan pertanyaan User
      String instruksiSystem =
          "Kamu adalah asisten katering CaterSmart. Jawab dengan ramah, informatif, dan sangat singkat untuk menghemat kata.\n\n"
          "$teksKonteksMenu\n"
          "ATURAN MUTLAK:\n"
          "1. HANYA tawarkan menu, harga, atau diskon yang ada di daftar. Tolak menu lain dengan sopan.\n"
          "2. JIKA pertanyaan user di luar konteks katering/CaterSmart, JAWAB HANYA: 'Maaf, saya hanya bisa menjawab hal terkait CaterSmart.'\n"
          "3. DILARANG mengajukan pertanyaan balik kepada user dalam kondisi apa pun.\n"
          "4. Jika user memesan atau bertanya harga, hitungkan estimasi total budgetnya secara langsung.\n\n"
          "Pertanyaan User: $prompt";

      // 3. Tembak ke API Google
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "contents": [
            {
              "parts": [
                {"text": instruksiSystem},
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        print(
          "ALASAN GOOGLE MENOLAK: ${response.statusCode} - ${response.body}",
        );
        return "Maaf, asisten pintar sedang sibuk. Coba lagi nanti.";
      }
    } catch (e) {
      return "Gagal terhubung ke AI: $e";
    }
  }

  // 5. Fungsi Konversi Mata Uang (Frankfurter API)
  static Future<Map<String, dynamic>> convertCurrency(int amountIDR) async {
    final url = Uri.parse(
      'https://api.frankfurter.app/latest?amount=$amountIDR&from=IDR&to=USD,EUR,GBP',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print("Error konversi uang: $e");
    }
    return {};
  }

  // 6. Fungsi Cek Waktu Lintas Zona (TimeAPI.io)
  static Future<String> getWaktuZona(String zona) async {
    // Contoh zona: "Europe/London" atau "Asia/Jakarta"
    final url = Uri.parse(
      'https://timeapi.io/api/Time/current/zone?timeZone=$zona',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['time']; // Mengambil jam saja (contoh: "14:30")
      }
    } catch (e) {
      print("Error ambil waktu: $e");
    }
    return "--:--";
  }

  // Fungsi untuk mengambil riwayat pesanan dari MySQL
  static Future<List<dynamic>> getRiwayatPesanan(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/get_orders.php'),
        body: {'user_id': userId.toString()},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return data['data'];
        }
      }
      return [];
    } catch (e) {
      print("Error ambil riwayat: $e");
      return [];
    }
  }

  // Fungsi untuk mengubah status pesanan di MySQL setelah 10 detik
  static Future<bool> updateStatusPesanan(int userId) async {
    try {
      final response = await http.post(
        // Sesuaikan nama variabel apiUrl/baseUrl dengan yang ada di file kamu
        Uri.parse('${Constants.baseUrl}/update_order_status.php'),
        body: {'user_id': userId.toString()},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'success';
      }
      return false;
    } catch (e) {
      print("Error update status ke DB: $e");
      return false;
    }
  }

  // Fungsi untuk tombol "Pesanan Diterima"
  static Future<bool> selesaikanPesanan(int userId) async {
    try {
      final response = await http.post(
        // Sesuaikan 'baseUrl' atau 'apiUrl' dengan nama variabel di kodemu!
        Uri.parse('${Constants.baseUrl}/selesaikan_pesanan.php'),
        body: {'user_id': userId.toString()},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'success';
      }
      return false;
    } catch (e) {
      print("Error selesaikan pesanan: $e");
      return false;
    }
  }
}
