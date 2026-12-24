import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/offre_developpeur.dart';

/// Erreur lisible par l'utilisateur.
/// [statusCode] permet à l'écran de réagir (ex : 404 = l'offre n'existe plus).
class OffreDeveloppeurApiException implements Exception {
  const OffreDeveloppeurApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// US-12 : un développeur consulte les offres et postule.
/// Routes réservées au rôle DEVELOPPEUR (voir SecurityConfig côté backend).
class OffreDeveloppeurService {
  OffreDeveloppeurService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _path = '/api/developpeur/offres';

  final http.Client _client;
  final bool _ownsClient;

  Uri _uri([String suffix = '']) =>
      Uri.parse('${ApiConfig.baseUrl}$_path$suffix');

  Map<String, String> _headers() {
    final token = TokenStorage.readToken();
    if (token.isEmpty) {
      throw const OffreDeveloppeurApiException(
        TokenStorage.missingTokenMessage,
      );
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on http.ClientException {
      throw const OffreDeveloppeurApiException(
        'Impossible de joindre le serveur.',
      );
    }
  }

  /// Décode le corps de la réponse en JSON (null si ce n'est pas du JSON).
  /// utf8.decode sur les octets : sinon les accents (é, è...) sont abîmés.
  Object? _decoder(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }

  /// Ne fait rien si le code est dans [codesOk], sinon lève une exception
  /// avec le message du backend ({"message": "..."}) ou [messageParDefaut].
  void _verifier(
    http.Response response,
    Set<int> codesOk,
    String messageParDefaut,
  ) {
    if (codesOk.contains(response.statusCode)) return;

    if (response.statusCode == 401) {
      // Ferme la session : AuthGate renvoie vers l'écran de connexion.
      TokenStorage.handleUnauthorized();
      throw const OffreDeveloppeurApiException(
        TokenStorage.sessionExpiredMessage,
        statusCode: 401,
      );
    }
    if (response.statusCode == 403) {
      throw const OffreDeveloppeurApiException(
        'Accès refusé : il faut un compte développeur.',
        statusCode: 403,
      );
    }

    final corps = _decoder(response);
    final message = corps is Map<String, dynamic> ? corps['message'] : null;
    throw OffreDeveloppeurApiException(
      message is String && message.isNotEmpty ? message : messageParDefaut,
      statusCode: response.statusCode,
    );
  }

  /// Toutes les offres publiées, de la plus récente à la plus ancienne.
  Future<List<OffreDeveloppeur>> getOffresDisponibles() async {
    final headers = _headers();
    final response = await _send(() => _client.get(_uri(), headers: headers));
    _verifier(response, {200}, 'Impossible de charger les offres.');

    final corps = _decoder(response);
    if (corps is! List) {
      throw const OffreDeveloppeurApiException(
        'Impossible de charger les offres.',
      );
    }

    return corps
        .whereType<Map<String, dynamic>>()
        .map(OffreDeveloppeur.fromJson)
        .toList();
  }

  /// Postule à une offre.
  /// Renvoie true si la candidature est créée (201),
  /// false si le développeur avait déjà postulé (409).
  Future<bool> postuler(int offreId) async {
    final headers = _headers();
    final response = await _send(
      () => _client.post(_uri('/$offreId/candidatures'), headers: headers),
    );

    if (response.statusCode == 409) return false;

    _verifier(response, {200, 201}, "Impossible d'envoyer votre candidature.");
    return true;
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}