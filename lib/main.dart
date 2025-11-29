import 'package:flutter/material.dart';
import 'screens/login_screen.dart'; // Giriş ekranımızı içeri alıyoruz

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Sağ üstteki "Debug" bandını kaldırır
      title: 'Nakliye Projesi',
      theme: ThemeData(
        // Uygulamanın genel rengini buradan ayarlayabilirsin
        primarySwatch: Colors.blue,
        useMaterial3: true, // Daha modern bir görünüm için
      ),
      // İşte sihirli dokunuş burası!
      // Uygulama açılınca varsayılan sayaç yerine LoginScreen açılacak.
      home: const LoginScreen(), 
    );
  }
}