import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/profile_colors.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';
import 'services/auth_service.dart';
import 'services/session_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        // Dès le lancement, on tente de restaurer la session sauvegardée.
        ChangeNotifierProvider(
          create: (context) =>
              AuthProvider(context.read<AuthService>(), SessionStorage())
                ..restoreSession(),
        ),
      ],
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
      // AuthGate affiche la connexion ou l'espace de l'utilisateur.
      home: const AuthGate(),
    );
  }
}
