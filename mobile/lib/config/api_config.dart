import 'package:flutter/foundation.dart';

/// Adresse du backend Spring Boot.
///
/// C'est le SEUL fichier à regarder pour changer l'adresse du serveur.
///
/// - Émulateur Android : 10.0.2.2 désigne l'ordinateur qui héberge l'émulateur
///   (localhost, lui, désignerait l'émulateur lui-même).
/// - Téléphone physique : lancez l'app avec l'IP locale de votre ordinateur
///   (même réseau Wi-Fi) :
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
/// - Autre plateforme (Windows, web...) : localhost.
class ApiConfig {
  /// Adresse imposée en ligne de commande (vide si non fournie).
  static const String _customBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_customBaseUrl.isNotEmpty) return _customBaseUrl;

    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }
}
