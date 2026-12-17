import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/profile_colors.dart';
import 'providers/profile_provider.dart';
import 'screens/profile_screen.dart';
import 'services/profile_service.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ProfileProvider(ProfileService()),
      child: const DevOnDeckApp(),
    ),
  );
}

class DevOnDeckApp extends StatelessWidget {
  const DevOnDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevOnDeck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: ProfileColors.green,
          surface: ProfileColors.white,
        ),
        scaffoldBackgroundColor: ProfileColors.pageBackground,
        useMaterial3: true,
      ),
      home: const ProfileScreen(),
    );
  }
}
