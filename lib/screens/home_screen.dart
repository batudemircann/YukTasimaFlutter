import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/load.dart';
import 'login_screen.dart';
// Birazdan yapacağımız sayfalar (Kırmızı yanarsa şimdilik yorum satırı yapabilirsin)
import 'add_load_screen.dart'; 
import 'load_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Load>> _loadsFuture;

  @override
  void initState() {
    super.initState();
    _refreshLoads(); // Sayfa açılınca verileri çek
  }

  // Listeyi yenilemek için fonksiyon
  void _refreshLoads() {
    setState(() {
      _loadsFuture = _apiService.getLoads();
    });
  }

  // Çıkış Yapma Fonksiyonu
  void _logout() {
    // Burada token'ı silebilirsin veya direkt giriş sayfasına atarsın
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yük İlanları"),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _logout,
            tooltip: "Çıkış Yap",
          )
        ],
      ),
      // FutureBuilder: Veri gelene kadar dönen daire, gelince listeyi gösterir
      body: FutureBuilder<List<Load>>(
        future: _loadsFuture,
        builder: (context, snapshot) {
          // 1. Durum: Yükleniyor
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Durum: Hata Var
          else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 50),
                  const SizedBox(height: 10),
                  Text("Hata: ${snapshot.error}", textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshLoads, 
                    child: const Text("Tekrar Dene")
                  )
                ],
              ),
            );
          }
          // 3. Durum: Veri Boş
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Henüz hiç yük ilanı yok."));
          }
          // 4. Durum: Veri Geldi (Listeyi Göster)
          else {
            final loads = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async { _refreshLoads(); }, // Aşağı çekince yenile
              child: ListView.builder(
                itemCount: loads.length,
                itemBuilder: (context, index) {
                  final load = loads[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    elevation: 3,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: const Icon(Icons.local_shipping, color: Colors.blue),
                      ),
                      title: Text(
                        load.title, 
                        style: const TextStyle(fontWeight: FontWeight.bold)
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(Icons.my_location, size: 16, color: Colors.green),
                              const SizedBox(width: 5),
                              Text(load.pickupLocation),
                              const Icon(Icons.arrow_right_alt, color: Colors.grey),
                              const Icon(Icons.location_on, size: 16, color: Colors.red),
                              Text(load.dropoffLocation),
                            ],
                          ),
                          Text("${load.weight} kg • ${load.status}"),
                        ],
                      ),
                      isThreeLine: true,
                      onTap: () {
                        // DETAY SAYFASINA GİT (Mesajlar & Puanlama)
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoadDetailScreen(load: load),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
      // YENİ YÜK EKLEME BUTONU
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Ekleme sayfasına git, geri dönünce listeyi yenile
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddLoadScreen()),
          );
          _refreshLoads();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}