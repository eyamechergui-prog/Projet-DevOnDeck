import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/candidature_recue.dart';

class CandidatureApiException implements Exception {
  const CandidatureApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Appels HTTP des candidatures reçues (côté organisation).
///
/// - GET /api/organisation/candidatures : toutes les candidatures reçues
/// - GET /api/organisation/offres/{id}/candidatures : celles d'une offre
class CandidatureService {
  CandidatureService({http.Client? client, this.tokenOverride})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _path = '/api/organisation';
  static const Duration _timeout = Duration(seconds: 20);

  final http.Client _client;
  final bool _ownsClient;
  final String? tokenOverride;

  Future<List<CandidatureRecue>> getCandidaturesRecues() {
    return _getList(
      '$_path/candidatures',
      'Impossible de charger les candidatures reçues.',
    );
  }

  Future<List<CandidatureRecue>> getCandidaturesOffre(int offreId) {
    return _getList(
      '$_path/offres/$offreId/candidatures',
      'Impossible de charger les candidatures de cette offre.',
    );
  }

  Future<List<CandidatureRecue>> _getList(
    String path,
    String fallbackMessage,
  ) async {
    final token = tokenOverride ?? TokenStorage.readToken();
    if (token.isEmpty) {
      throw const CandidatureApiException(TokenStorage.missingTokenMessage);
    }

    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const CandidatureApiException(
        'Le serveur met trop de temps à répondre. Réessayez.',
      );
    } on http.ClientException {
      throw const CandidatureApiException('Impossible de joindre le serveur.');
    }

    if (response.statusCode == 401) {
      TokenStorage.handleUnauthorized();
      throw const CandidatureApiException(TokenStorage.sessionExpiredMessage);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw CandidatureApiException(fallbackMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      final message = body?['message'];
      if (response.statusCode == 403) {
        throw CandidatureApiException(
          message is String && message.isNotEmpty
              ? message
              : 'Accès réservé aux organisations.',
        );
      }
      throw CandidatureApiException(
        message is String && message.isNotEmpty ? message : fallbackMessage,
      );
    }

    if (decoded is! List) {
      throw CandidatureApiException(fallbackMessage);
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(CandidatureRecue.fromJson)
        .toList();
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
