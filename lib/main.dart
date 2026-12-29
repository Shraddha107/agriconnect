import 'package:flutter/material.dart';
import 'features/super_admin/super_admin_screen.dart';
import 'features/super_admin/super_admin_theme.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const AgriConnectApp());
}

class AgriConnectApp extends StatelessWidget {
  const AgriConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: SuperAdminColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: SuperAdminColors.primaryGreen,
          primary: SuperAdminColors.primaryGreen,
          surface: SuperAdminColors.card,
        ),
        fontFamily: 'Roboto',
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/super-admin': (_) => const SuperAdminScreen(),
      },
    );
  }
}