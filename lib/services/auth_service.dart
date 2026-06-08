import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // Membuat instance brankas aman
  static const _storage = FlutterSecureStorage();

  // Menyimpan ID pengguna saat berhasil login
  static Future<void> simpanUserId(int id) async {
    await _storage.write(key: 'user_id', value: id.toString());
  }

  // Mengambil ID pengguna (misalnya untuk checkout nanti)
  static Future<int?> getUserId() async {
    String? id = await _storage.read(key: 'user_id');
    return id != null ? int.parse(id) : null;
  }

  // Menghapus ID saat pengguna logout
  static Future<void> hapusSesi() async {
    await _storage.delete(key: 'user_id');
  }
}
