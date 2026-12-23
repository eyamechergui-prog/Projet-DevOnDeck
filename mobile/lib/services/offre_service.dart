import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/offre.dart';

/// Erreur lisible par l'utilisateur (même principe que DirectoryApiException).
class OffreApiException implements Exception {
  const OffreApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Envoie les requêtes « offres » au backend Spring Boot.
/// Les écrans n'appellent jamais le serveur directement : ils passent ici.
///
/// - L'adresse du serveur vient de ApiConfig (le seul endroit à modifier).
/// - Le token JWT vient de TokenStorage (rempli par la connexion de l'équipe).
class OffreService {
  OffreService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _path = '/api/organisation/offres';

  final http.Client _client;
  final bool _ownsClient;

  Uri _uri([String suffix = '']) =>
      Uri.parse('${ApiConfig.baseUrl}$_path$suffix');

  Map<String, String> _headers() {
    final token = TokenStorage.readToken();
    if (token.isEmpty) {
      throw const OffreApiException(TokenStorage.missingTokenMessage);
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  /// Exécute la requête et traduit « serveur injoignable » en message simple.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on http.ClientException {
      throw const OffreApiException('Impossible de joindre le serveur.');
    }
  }

  /// Vérifie la réponse : ne fait rien si le code est dans [codesOk],
  /// sinon lève une OffreApiException avec un message simple.
  void _verifier(http.Response response, Set<int> codesOk) {
    if (codesOk.contains(response.statusCode)) return;

    if (response.statusCode == 401) {
      // Ferme la session : AuthGate renvoie vers l'écran de connexion.
      TokenStorage.handleUnauthorized();
      throw const OffreApiException(TokenStorage.sessionExpiredMessage);
    }
    if (response.statusCode == 403) {
      throw const OffreApiException(
        'Accès refusé : il faut un compte organisation.',
      );
    }
    if (response.statusCode == 404) {
      throw const OffreApiException('Offre introuvable.');
    }

    // Le backend répond 400 avec un simple texte (ex : "Le titre est obligatoire").
    final texte = utf8.decode(response.bodyBytes).trim();
    if (response.statusCode == 400 && texte.isNotEmpty && texte.length < 200) {
      throw OffreApiException(texte);
    }
    throw OffreApiException('Erreur ${response.statusCode}.');
  }

  /// US-28 : publier une offre (le backend répond 201).
  Future<void> ajouterOffre(
    String titre,
    String description,
    List<String> competences,
  ) async {
    final headers = _headers();
    final response = await _send(
      () => _client.post(
        _uri(),
        headers: headers,
        body: jsonEncode({
          'titre': titre,
          'description': description,
          'competences': competences,
        }),
      ),
    );
    _verifier(response, {200, 201});
  }

  /// US-29 : les offres de l'organisation connectée.
  Future<List<Offre>> getMesOffres() async {
    final headers = _headers();
    final response = await _send(() => _client.get(_uri(), headers: headers));
    _verifier(response, {200});

    // utf8.decode sur les octets : sinon les accents (é, è...) sont abîmés.
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const OffreApiException('Réponse du serveur illisible.');
    }
    if (decoded is! List) {
      throw const OffreApiException('Réponse du serveur illisible.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Offre.fromJson)
        .toList();
  }

  /// US-30 : supprimer une offre (le backend répond 204).
  Future<void> supprimerOffre(int id) async {
    final headers = _headers();
    final response = await _send(
      () => _client.delete(_uri('/$id'), headers: headers),
    );
    _verifier(response, {200, 204});
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
