import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';
import '../widgets/devondeck_brand.dart';

/// Affiché une fraction de seconde au lancement, pendant la vérification
/// de la session sauvegardée.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AuthColors.loginBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DevOnDeckBrand(),
            SizedBox(height: 28),
            CircularProgressIndicator(color: ProfileColors.green),
          ],
        ),
      ),
    );
  }
}
