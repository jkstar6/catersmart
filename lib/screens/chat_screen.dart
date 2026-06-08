import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _pesanController = TextEditingController();
  final List<Map<String, String>> _daftarPesan = [];
  bool _isTyping = false;

  void _kirimPesan() async {
    String teksUser = _pesanController.text.trim();
    if (teksUser.isEmpty) return;

    // 1. Tampilkan pesan user ke layar
    setState(() {
      _daftarPesan.add({"pengirim": "user", "teks": teksUser});
      _pesanController.clear();
      _isTyping = true; // Munculkan indikator AI sedang berpikir
    });

    // 2. Tembak pertanyaan ke Gemini (lewat api_service.dart)
    String balasanAI = await ApiService.tanyaGemini(teksUser);

    // 3. Tampilkan balasan AI ke layar
    setState(() {
      _daftarPesan.add({"pengirim": "ai", "teks": balasanAI});
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tanya AI CaterSmart"),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          // Area Percakapan
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _daftarPesan.length,
              itemBuilder: (context, index) {
                final pesan = _daftarPesan[index];
                bool isUser = pesan["pengirim"] == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.orange[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(pesan["teks"]!),
                  ),
                );
              },
            ),
          ),
          
          // Indikator Loading
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Asisten AI sedang mengetik...", style: TextStyle(color: Colors.grey)),
            ),

          // Area Ketik Pesan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pesanController,
                    decoration: InputDecoration(
                      hintText: "Tanya estimasi budget katering...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.orange,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _kirimPesan,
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