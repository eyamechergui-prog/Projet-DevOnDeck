import 'package:flutter/material.dart';

import 'screens/test_login_screen.dart';

void main() {
  runApp(const DevOnDeckApp());
}

class DevOnDeckApp extends StatelessWidget {
  const DevOnDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevOnDeck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF146C43)),
        useMaterial3: true,
      ),
      home: const TestLoginScreen(),
    );
  }
}
