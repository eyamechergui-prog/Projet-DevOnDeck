import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home_shell.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

/// Choisit l'écran à afficher selon l'état de la session :
/// vérification en cours, connecté (espace du rôle) ou non connecté.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.checking:
        return const SplashScreen();
      case AuthStatus.authenticated:
        return HomeShell(session: auth.session!);
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
