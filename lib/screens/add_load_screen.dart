import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddLoadScreen extends StatefulWidget {
  const AddLoadScreen({super.key});

  @override
  State<AddLoadScreen> createState() => _AddLoadScreenState();
}

class _AddLoadScreenState extends State<AddLoadScreen> {
  // Form verilerini tutacak kontrolcüler
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();

  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _submitLoad() async {
    // 1. Basit Doğrulama: Boş alan var mı?
    if (_titleController.text.isEmpty ||
        _weightController.text.isEmpty ||
        _pickupController.text.isEmpty ||
        _dropoffController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen zorunlu alanları doldurun")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Kilo bilgisini String'den Double'a çeviriyoruz
      double weight = double.parse(_weightController.text);

      // 3. API Servisini çağırıyoruz
      await _apiService.addLoad(
        _titleController.text,
        _descController.text,
        weight,
        _pickupController.text,
        _dropoffController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Yük ilanı başarıyla eklendi!")),
        );
        // Başarılı olursa sayfayı kapat ve geriye (Ana Sayfaya) dön
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata oluştu: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Yeni Yük İlanı Ekle")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.add_box, size: 80, color: Colors.blue),
            const SizedBox(height: 20),

            // Başlık
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Yük Başlığı (Örn: Ev Eşyası)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 15),

            // Açıklama
            TextField(
              controller: _descController,
              maxLines: 3, // Biraz daha geniş olsun
              decoration: const InputDecoration(
                labelText: "Açıklama (Opsiyonel)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 15),

            // Ağırlık
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number, // Sadece sayı klavyesi açılsın
              decoration: const InputDecoration(
                labelText: "Ağırlık (kg)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.line_weight),
                suffixText: "kg",
              ),
            ),
            const SizedBox(height: 15),

            // Nereden - Nereye Yan Yana
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pickupController,
                    decoration: const InputDecoration(
                      labelText: "Nereden",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.my_location),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _dropoffController,
                    decoration: const InputDecoration(
                      labelText: "Nereye",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Kaydet Butonu
            SizedBox(
              width: double.infinity,
              height: 50,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _submitLoad,
                      icon: const Icon(Icons.save),
                      label: const Text("İLANI YAYINLA", style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}