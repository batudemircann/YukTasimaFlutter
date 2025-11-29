import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/load.dart';
import '../models/message.dart';
import '../models/rating.dart';

class LoadDetailScreen extends StatefulWidget {
  final Load load; // Hangi yükün detayındayız?

  const LoadDetailScreen({super.key, required this.load});

  @override
  State<LoadDetailScreen> createState() => _LoadDetailScreenState();
}

class _LoadDetailScreenState extends State<LoadDetailScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  
  // Tab Kontrolcüsü (Detay, Mesaj, Puan)
  late TabController _tabController;

  // Veri Listeleri (Future)
  late Future<List<Message>> _messagesFuture;
  late Future<List<Rating>> _ratingsFuture;

  // Form Kontrolcüleri
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _ratingCommentController = TextEditingController();
  int _selectedRating = 5; // Varsayılan puan

  // EKLENEN 1: Anlık durumu tutacak değişken
  String _currentStatus = "";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // EKLENEN 2: Sayfa açılırken yükün mevcut durumunu alıyoruz
    _currentStatus = widget.load.status;

    _refreshMessages();
    _refreshRatings();
  }

  void _refreshMessages() {
    setState(() {
      _messagesFuture = _apiService.getMessages(widget.load.id);
    });
  }

  void _refreshRatings() {
    setState(() {
      _ratingsFuture = _apiService.getRatings(widget.load.id);
    });
  }

  // --- EKLENEN 3: DURUM GÜNCELLEME FONKSİYONLARI ---
  
  // API'ye gidip durumu güncelleyen metod
  void _updateStatus(String newStatus) async {
    try {
      await _apiService.updateLoadStatus(widget.load.id, newStatus);
      
      // Başarılı olursa ekranı güncelle
      setState(() {
        _currentStatus = newStatus;
      });
      
      // Pencere açıksa kapat
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context); 
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Durum güncellendi: $newStatus")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e")),
      );
    }
  }

  // Seçenekleri gösteren pencereyi açan metod
  void _showStatusDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Durumu Değiştir"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.local_shipping, color: Colors.blue),
                title: const Text("Taşıma Aşamasında"),
                onTap: () => _updateStatus("Taşıma Aşamasında"),
              ),
              ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text("Teslim Edildi"),
                onTap: () => _updateStatus("Teslim Edildi"),
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red),
                title: const Text("İptal Edildi"),
                onTap: () => _updateStatus("İptal Edildi"),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- MESAJ GÖNDERME FONKSİYONU ---
  void _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    try {
      await _apiService.sendMessage(widget.load.id, _messageController.text);
      _messageController.clear();
      _refreshMessages();
      FocusScope.of(context).unfocus();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
    }
  }

  // --- PUAN VERME FONKSİYONU ---
  void _submitRating() async {
    try {
      await _apiService.addRating(
        widget.load.id,
        _selectedRating,
        _ratingCommentController.text,
      );
      _ratingCommentController.clear();
      _refreshRatings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Değerlendirme kaydedildi!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.load.title),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.info), text: "Detay"),
            Tab(icon: Icon(Icons.message), text: "Mesajlar"),
            Tab(icon: Icon(Icons.star), text: "Puanlar"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailTab(),  // 1. Sekme Tasarımı
          _buildMessageTab(), // 2. Sekme Tasarımı
          _buildRatingTab(),  // 3. Sekme Tasarımı
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // 1. SEKME: DETAYLAR (GÜNCELLENDİ)
  // ----------------------------------------------------------
  Widget _buildDetailTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(Icons.description, "Açıklama", widget.load.description ?? "Açıklama yok"),
          const Divider(),
          _buildInfoRow(Icons.line_weight, "Ağırlık", "${widget.load.weight} kg"),
          const Divider(),
          _buildInfoRow(Icons.my_location, "Nereden", widget.load.pickupLocation),
          const Divider(),
          _buildInfoRow(Icons.location_on, "Nereye", widget.load.dropoffLocation),
          const Divider(),
          // GÜNCELLEME: Artık _currentStatus değişkenini gösteriyoruz
          _buildInfoRow(Icons.info_outline, "Durum", _currentStatus),
          
          const SizedBox(height: 30),
          
          // GÜNCELLEME: Yeni Buton Tasarımı
          Center(
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: _showStatusDialog, // Yeni fonksiyonu çağırıyor
                icon: const Icon(Icons.edit),
                label: const Text("Durum Güncelle", style: TextStyle(fontSize: 16)),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 28),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 16)),
            ],
          )
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // 2. SEKME: MESAJLAŞMA (AYNI)
  // ----------------------------------------------------------
  Widget _buildMessageTab() {
    return Column(
      children: [
        Expanded(
          child: FutureBuilder<List<Message>>(
            future: _messagesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Henüz mesaj yok. İlk mesajı sen yaz!"));
              }

              final messages = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(msg.content),
                      subtitle: Text(msg.createdAt.toString().substring(0, 16)),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          color: Colors.grey[200],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: "Mesaj yaz...",
                    border: OutlineInputBorder(),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.blue),
                onPressed: _sendMessage,
              )
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // 3. SEKME: DEĞERLENDİRME (AYNI)
  // ----------------------------------------------------------
  Widget _buildRatingTab() {
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(10),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                const Text("Değerlendirme Yap", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Puan: "),
                    DropdownButton<int>(
                      value: _selectedRating,
                      items: [1, 2, 3, 4, 5].map((e) => DropdownMenuItem(value: e, child: Text("$e Yıldız"))).toList(),
                      onChanged: (val) => setState(() => _selectedRating = val!),
                    ),
                  ],
                ),
                TextField(
                  controller: _ratingCommentController,
                  decoration: const InputDecoration(hintText: "Yorumunuz (Opsiyonel)"),
                ),
                const SizedBox(height: 5),
                ElevatedButton(onPressed: _submitRating, child: const Text("Gönder")),
              ],
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: FutureBuilder<List<Rating>>(
            future: _ratingsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Henüz değerlendirme yapılmamış."));
              }

              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final rating = snapshot.data![index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.amber,
                      child: Text("${rating.rate}"),
                    ),
                    title: Text(rating.comment ?? "Yorum yok"),
                    subtitle: Text(rating.createdAt.toString().substring(0, 10)),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}