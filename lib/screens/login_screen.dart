import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart'; // Birazdan oluşturacağız, kırmızı yanarsa korkma!
import 'register_screen.dart'; // İstersen sonra ekleriz, şimdilik yorum satırı yapabilirsin

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Text kutularındaki veriyi okumak için Controller'lar
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  // Yükleniyor animasyonu için değişken
  bool _isLoading = false;
  final ApiService _apiService = ApiService();

  void _login() async {
    // 1. Kutular boş mu kontrol et
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen tüm alanları doldurun")),
      );
      return;
    }

    setState(() {
      _isLoading = true; // Yükleniyor dönmeye başlasın
    });

    // 2. API'ye sor: Bu kullanıcı doğru mu?
    bool success = await _apiService.login(
      _emailController.text,
      _passwordController.text,
    );

    setState(() {
      _isLoading = false; // Yükleniyor dursun
    });

    // 3. Sonuca göre işlem yap
    if (success) {
      // Başarılı! Ana Sayfaya git ve Geri butonunu iptal et (pushReplacement)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      // Başarısız! Hata mesajı göster
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Giriş Başarısız! Email veya şifre hatalı."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Giriş Yap")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo veya İkon
              const Icon(Icons.local_shipping, size: 100, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                "Yük Taşıma Sistemi",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),

              // Email Kutusu
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),

              // Şifre Kutusu
              TextField(
                controller: _passwordController,
                obscureText: true, // Şifreyi gizle (***)
                decoration: const InputDecoration(
                  labelText: "Şifre",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 30),

              // Giriş Butonu (Yükleniyorsa dönen daire göster)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _login,
                        child: const Text("GİRİŞ YAP", style: TextStyle(fontSize: 18)),
                      ),
              ),
              
              const SizedBox(height: 20),
              
              // Kayıt Ol Linki (Opsiyonel)
              TextButton(
  onPressed: () {
     // Artık RegisterScreen oluşturulduğu için hata vermeyecek
     Navigator.push(
       context, 
       MaterialPageRoute(builder: (context) => const RegisterScreen())
     );
  }, 
  child: const Text("Hesabın yok mu? Kayıt Ol"),
)
            ],
          ),
        ),
      ),
    );
  }
}