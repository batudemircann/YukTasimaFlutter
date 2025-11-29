import 'dart:convert';
import 'package:http/http.dart' as http;
// Modelleri import ediyoruz
import '../models/user.dart';
import '../models/load.dart';
import '../models/message.dart';
import '../models/rating.dart';

class ApiService {
  // Android Emülatör için: http://10.0.2.2:PORT
  // Gerçek Cihaz için bilgisayarın IP adresi: http://192.168.1.X:PORT
  final String baseUrl = "http://10.0.2.2:7191/api"; 

  // Giriş yaptıktan sonra TOKEN'ı burada tutacağız
  static String? _token;

  // ---------------------------------------------------------------------------
  // YARDIMCI METODLAR
  // ---------------------------------------------------------------------------
  
  // Her istekte Token'ı Header'a ekleyen yardımcı fonksiyon
  Map<String, String> get _headers {
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (_token != null) "Authorization": "Bearer $_token",
    };
  }

  // ---------------------------------------------------------------------------
  // 1. AUTH CONTROLLER İŞLEMLERİ
  // ---------------------------------------------------------------------------

  // Giriş Yap
  Future<bool> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/Auth/login');
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"}, // Login'de token gerekmez
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token']; // Token'ı hafızaya aldık!
        print("Giriş Başarılı. Token: $_token");
        return true;
      } else {
        print("Giriş Hatası: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Bağlantı Hatası: $e");
      return false;
    }
  }

  // Kayıt Ol
  Future<bool> register(String name, String email, String password, String role) async {
    final url = Uri.parse('$baseUrl/Auth/register');
    
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
        "role": role, // "Sender" veya "Carrier"
      }),
    );

    return response.statusCode == 200;
  }

  // ---------------------------------------------------------------------------
  // 2. LOAD CONTROLLER İŞLEMLERİ
  // ---------------------------------------------------------------------------

  // Tüm Yükleri Getir
  Future<List<Load>> getLoads() async {
    final url = Uri.parse('$baseUrl/Load/list');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Load.fromJson(e)).toList();
    } else {
      throw Exception('Yükler getirilemedi: ${response.statusCode}');
    }
  }

  // Yeni Yük Ekle
  Future<void> addLoad(String title, String desc, double weight, String pickup, String dropoff) async {
    final url = Uri.parse('$baseUrl/Load/add');
    
    await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        "title": title,
        "description": desc,
        "weight": weight,
        "pickupLocation": pickup,
        "dropoffLocation": dropoff,
      }),
    );
  }

  // Yük Durumu Güncelle (Örn: Teslim Edildi)
  Future<void> updateLoadStatus(int loadId, String newStatus) async {
    final url = Uri.parse('$baseUrl/Load/$loadId/status');
    
    await http.put(
      url,
      headers: _headers,
      body: jsonEncode({"status": newStatus}),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. MESSAGE CONTROLLER İŞLEMLERİ
  // ---------------------------------------------------------------------------

  // Mesajları Getir
  Future<List<Message>> getMessages(int loadId) async {
    final url = Uri.parse('$baseUrl/LoadMessage/load/$loadId');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Message.fromJson(e)).toList();
    } else {
      throw Exception('Mesajlar yüklenemedi');
    }
  }

  // Mesaj Gönder
  Future<void> sendMessage(int loadId, String content) async {
    final url = Uri.parse('$baseUrl/LoadMessage/send');
    
    await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        "loadId": loadId,
        "content": content,
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. RATING CONTROLLER İŞLEMLERİ
  // ---------------------------------------------------------------------------

  Future<List<Rating>> getRatings(int loadId) async {
    final url = Uri.parse('$baseUrl/Rating/load/$loadId');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Rating.fromJson(e)).toList();
    } else {
      throw Exception('Yorumlar yüklenemedi');
    }
  }

  Future<void> addRating(int loadId, int rate, String comment) async {
    final url = Uri.parse('$baseUrl/Rating/add');
    
    await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        "loadId": loadId,
        "rate": rate,
        "comment": comment,
      }),
    );
  }
}