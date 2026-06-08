import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Fungsi untuk menyiapkan "mesin" notifikasi saat aplikasi baru dibuka
  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);
  }

  // Mesi 1: Notifikasi Statis (Untuk Checkout Sukses)
  static Future<void> tampilkanNotifikasiSukses() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'catersmart_channel_01', 
      'Pesanan CaterSmart', 
      channelDescription: 'Notifikasi untuk status pesanan katering',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      0, // ID Notifikasi 0
      'CaterSmart: Transaksi Sukses! 🎉', 
      'Pesanan kateringmu sudah masuk antrean dapur. Terima kasih!', 
      details,
    );
  }

  // Mesin 2: Notifikasi Dinamis (BARU DITAMBAHKAN UNTUK SIMULASI KURIR)
  // Fungsi ini menerima parameter 'judul' dan 'pesan' yang bisa diubah-ubah
  static Future<void> tampilkanNotifikasi({required String judul, required String pesan}) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'catersmart_channel_02', // Kita bedakan ID channel-nya
      'Pengiriman CaterSmart', 
      channelDescription: 'Notifikasi pelacakan kurir katering',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      styleInformation: BigTextStyleInformation(''), // Agar teks panjang (koordinat) tidak terpotong
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      1, // ID Notifikasi 1 (Beda dengan notifikasi pertama agar tidak tertimpa)
      judul, 
      pesan, 
      details,
    );
  }
}