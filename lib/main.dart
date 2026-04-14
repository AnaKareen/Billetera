import 'package:flutter/material.dart';
import 'screens/lock_screen.dart';

void main() {
  runApp(const MiBilleteraApp());
}

class MiBilleteraApp extends StatelessWidget {
  const MiBilleteraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi Billetera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF820AD1),
          surface: const Color(0xFF1a1a2e),
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const LockScreen(),
    );
  }
}