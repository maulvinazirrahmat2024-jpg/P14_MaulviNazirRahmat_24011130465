import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() => runApp(const AbsensiApp());

class AbsensiApp extends StatelessWidget {
  const AbsensiApp({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1E3093),
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'Absensi QR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFFBF8FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F2FB),
          foregroundColor: Color(0xFF1B1B21),
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const HomePage(),
    );
  }
}
