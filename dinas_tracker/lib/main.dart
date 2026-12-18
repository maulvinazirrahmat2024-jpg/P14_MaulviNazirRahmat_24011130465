import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/trip_repository.dart';
import 'pages/map_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox(TripRepository.boxName);
  runApp(const DinasApp());
}

class DinasApp extends StatelessWidget {
  const DinasApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3093)),
      scaffoldBackgroundColor: const Color(0xFFFBF8FF),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF5F2FB)),
    ),
    home: const MapPage(),
  );
}
