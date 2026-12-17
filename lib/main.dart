import 'package:flutter/material.dart';
import 'screens/login_screen.dart';    // Importa a tela de login
import 'screens/dashboard_screen.dart'; // Importa o painel do gestor

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ENG Uniformes',
      debugShowCheckedModeBanner: false, // Remove a faixa de "Debug" no canto superior
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      // Define a tela inicial como a de Login
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}