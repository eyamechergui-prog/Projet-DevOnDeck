import 'package:flutter/material.dart';

/// Couleurs des écrans de connexion et d'inscription.
/// Elles viennent de Login.module.css et Register.module.css (version web).
/// Les couleurs communes avec le profil restent dans ProfileColors.
class AuthColors {
  // Page de connexion (Login.module.css)
  static const Color loginBackground = Color(0xFFF3F7F4);
  static const Color slogan = Color(0xFF4F6F61);
  static const Color errorBackground = Color(0xFFFFF2F0);
  static const Color errorBorder = Color(0xFFF3C6C1);

  // Pages d'inscription (Register.module.css)
  static const Color registerBackground = Color(0xFFF4F7F5);
  static const Color registerGreen = Color(0xFF087F50);
  static const Color registerGreenDark = Color(0xFF06663F);
  static const Color registerInputBorder = Color(0xFFD5E0D9);
  static const Color registerLabel = Color(0xFF333333);
  static const Color registerError = Color(0xFFD93025);
  static const Color registerErrorBorder = Color(0xFFF5C2C0);
  static const Color registerMuted = Color(0xFF66776D);
  static const Color chipBackground = Color(0xFFEDF7F1);
  static const Color chipBorder = Color(0xFFB9DEC8);
  static const Color chipText = Color(0xFF0E4A31);
  static const Color sectionDivider = Color(0xFFEBF2ED);
}
