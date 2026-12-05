import 'package:flutter/material.dart';
import 'screens/splash.dart';

void main() => runApp(const GreenLeafApp());

class GreenLeafApp extends StatelessWidget {
  const GreenLeafApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GreenLeaf Nursery',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF047857), // Emerald
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFECFDF5),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    home: const SplashScreen(),
  );
}
