import 'package:flutter/material.dart';

/// Palette des écrans de connexion, d'inscription et du profil organisation.
/// Elle reprend exactement les variables de Auth.css et
/// OrganizationProfilePage.module.css (version web).
class AuthColors {
  // Fonds
  static const Color bgWhite = Color(0xFFFFFFFF);
  static const Color bgBeige = Color(0xFFF5F0E8);
  static const Color bgBeigeSubtle = Color(0xFFFAF7F2);
  static const Color bgBeigeStrong = Color(0xFFE8DCCB);

  // Bordures
  static const Color border = Color(0xFFE0D6C6);
  static const Color borderSubtle = Color(0xFFE2D8C9);
  static const Color borderHover = Color(0xFFC8BAA4);

  // Textes
  static const Color textMain = Color(0xFF1A1816);
  static const Color textEditorialMuted = Color(0xFF5C544B);
  static const Color textMuted = Color(0xFF6B6259);

  // Accent brun
  static const Color accent = Color(0xFF5C4A36);
  static const Color accentHover = Color(0xFF473929);

  // Erreurs
  static const Color error = Color(0xFFB44134);
  static const Color errorBg = Color(0xFFFDF5F3);
  static const Color errorBorder = Color(0xFFE6C6C1);

  // Bouton principal beige
  static const Color primaryBorder = Color(0xFFD8C7AE);
  static const Color primaryText = Color(0xFF3D2F22);
  static const Color primaryHover = Color(0xFFDCCBB3);

  // Fond de la page d'accueil web (Home.module.css : --cream)
  static const Color webHomeBackground = Color(0xFFF5F1E8);

  // Palette complète de la page d'accueil web (Home.module.css)
  static const Color webHomeCream = Color(0xFFF5F1E8);
  static const Color webHomeWhite = Color(0xFFFFFFFF);
  static const Color webHomeBrown = Color(0xFF5C4A36);
  static const Color webHomeBrownDark = Color(0xFF4A3B2A);
  static const Color webHomeInk = Color(0xFF1A1A1A);
  static const Color webHomeMuted = Color(0xFF5F5A52);
  static const Color webHomeLine = Color(0xFFD9D6CF);
  static const Color webHomeLineSoft = Color(0xFFEBE4DA);

  // Anciens noms conservés pour les écrans qui les utilisaient encore.
  static const Color loginBackground = bgBeige;
  static const Color slogan = textEditorialMuted;
  static const Color errorBackground = errorBg;
  static const Color registerBackground = bgWhite;
  static const Color registerGreen = accent;
  static const Color registerGreenDark = accentHover;
  static const Color registerInputBorder = border;
  static const Color registerLabel = textMain;
  static const Color registerError = error;
  static const Color registerErrorBorder = errorBorder;
  static const Color registerMuted = textMuted;
  static const Color chipBackground = bgBeigeSubtle;
  static const Color chipBorder = border;
  static const Color chipText = textMain;
  static const Color sectionDivider = border;
}
