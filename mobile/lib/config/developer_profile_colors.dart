import 'package:flutter/material.dart';

/// Palette du profil Développeur (identité de la page de connexion web).
/// ProfileColors reste inchangé car d'autres écrans l'utilisent.
class DeveloperProfileColors {
  static const Color pageBackground = Color(0xFFFFFFFF);
  static const Color beige = Color(0xFFF5F1E9);
  static const Color text = Color(0xFF1A1816);
  static const Color heading = Color(0xFF1A1816);
  static const Color muted = Color(0xFF6B6259);
  static const Color accent = Color(0xFF5C4A36);
  static const Color languageSelectedBackground = beige;
  static const Color languageBackground = Color(0xFFFFFFFF);
  static const Color skillBackground = beige;
  static const Color cardBorder = Color(0xFFE0D8CC);
  static const Color skillBorder = cardBorder;
  static const Color inputBackground = Color(0xFFFFFFFF);
  static const Color inputBorder = cardBorder;
  static const Color inputHint = Color(0xFF9A928A);
  static const Color inputLabel = text;
  static const Color error = Color(0xFFB44134);
  static const Color white = Color(0xFFFFFFFF);
}

/// Thème Material de l'espace Développeur : remplace la graine verte globale.
ThemeData developerProfileTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: DeveloperProfileColors.accent,
    primary: DeveloperProfileColors.accent,
    surface: DeveloperProfileColors.white,
  ),
  scaffoldBackgroundColor: DeveloperProfileColors.pageBackground,
);
