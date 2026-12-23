import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/available_developer.dart';

class DirectoryApiException implements Exception {
  const DirectoryApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DeveloperDirectoryService {
  DeveloperDirectoryService({http.Client? client, this.tokenOverride})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _directoryPath = '/api/organisation/developpeurs';

  final http.Client _client;
  final bool _ownsClient;
  final String? tokenOverride;

  Future<List<AvailableDeveloper>> getAvailableDevelopers() async {
    final headers = _headers();
    final http.Response response;
    try {
      response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}$_directoryPath'),
        headers: headers,
      );
    } on http.ClientException {
      throw const DirectoryApiException('Impossible de joindre le serveur.');
    }

    return _parseDevelopersResponse(response);
  }

  Map<String, String> _headers() {
    final token = tokenOverride ?? TokenStorage.readToken();
    if (token.isEmpty) {
      throw const DirectoryApiException(TokenStorage.missingTokenMessage);
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  List<AvailableDeveloper> _parseDevelopersResponse(http.Response response) {
    const fallbackMessage =
        'Impossible de charger la liste des développeurs disponibles.';

    if (response.statusCode == 401) {
      TokenStorage.handleUnauthorized();
      throw const DirectoryApiException(TokenStorage.sessionExpiredMessage);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const DirectoryApiException(fallbackMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      final message = body?['message'];
      throw DirectoryApiException(
        message is String && message.isNotEmpty ? message : fallbackMessage,
      );
    }

    if (decoded is! List) {
      throw const DirectoryApiException(fallbackMessage);
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AvailableDeveloper.fromJson)
        .toList();
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
