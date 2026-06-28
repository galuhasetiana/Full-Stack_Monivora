import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/login_page.dart';
import 'screens/dashboard_page.dart';
import 'services/api_service.dart';
import 'screens/register_page.dart';
import 'screens/forgot_password_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize locale data for intl package (id_ID)
  await initializeDateFormatting('id_ID', null);

  // Cek apakah user sudah login sebelumnya
  final token = await ApiService.getToken();

  runApp(MyApp(initialRoute: token != null ? 'dashboard' : 'login'));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MONIVORA',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      initialRoute: initialRoute,
      routes: {
        'login': (context) => const LoginPage(),
        'dashboard': (context) => const DashboardPage(),
        'register': (context) => const RegisterPage(),
        'forgot_password': (context) => const ForgotPasswordPage(),
      },
    );
  }
  
  // Tema gelap khas MONIVORA
  ThemeData _buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFFB87A3A),
      scaffoldBackgroundColor: const Color(0xFF0D1229),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0D1229),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1E2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFB87A3A)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB87A3A),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFB87A3A),
        ),
      ),
    );
  }
}

// Import halaman-halaman yang diperlukan
