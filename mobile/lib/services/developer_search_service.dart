import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/developer_search_result.dart';

class SearchApiException implements Exception {
  const SearchApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DeveloperSearchService {
  DeveloperSearchService({http.Client? client, this.tokenOverride})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _searchPath = '/api/organisation/recherche/developpeurs';
  static const String _skillsPath = '/api/organisation/recherche/competences';

  final http.Client _client;
  final bool _ownsClient;
  final String? tokenOverride;

  Future<List<DeveloperSearchResult>> searchDevelopers({
    List<String> skills = const [],
    String query = '',
    String experienceLevel = '',
    String availability = '',
    String matchMode = 'ALL',
  }) async {
    final headers = _headers();
    final queryParams = <String, String>{};

    if (skills.isNotEmpty) {
      queryParams['skills'] = skills.join(',');
    }
    if (query.trim().isNotEmpty) {
      queryParams['q'] = query.trim();
    }
    if (experienceLevel.trim().isNotEmpty) {
      queryParams['experienceLevel'] = experienceLevel.trim();
    }
    if (availability.trim().isNotEmpty) {
      queryParams['availability'] = availability.trim();
    }
    if (matchMode.trim().isNotEmpty) {
      queryParams['matchMode'] = matchMode.trim();
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}$_searchPath').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final http.Response response;
    try {
      response = await _client.get(uri, headers: headers);
    } on http.ClientException {
      throw const SearchApiException('Impossible de joindre le serveur.');
    }

    return _parseSearchResponse(response);
  }

  Future<List<String>> getSkillSuggestions() async {
    final headers = _headers();
    final http.Response response;
    try {
      response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}$_skillsPath'),
        headers: headers,
      );
    } on http.ClientException {
      throw const SearchApiException('Impossible de joindre le serveur.');
    }

    const fallbackMessage =
        'Impossible de charger les suggestions de compétences.';
    final decoded = _decodeJson(response, fallbackMessage);

    if (decoded is! List) {
      throw const SearchApiException(fallbackMessage);
    }

    return decoded.whereType<String>().toList();
  }

  Map<String, String> _headers() {
    final token = tokenOverride ?? TokenStorage.readToken();
    if (token.isEmpty) {
      throw const SearchApiException(TokenStorage.missingTokenMessage);
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  List<DeveloperSearchResult> _parseSearchResponse(http.Response response) {
    const fallbackMessage =
        'Impossible de rechercher les profils développeurs.';
    final decoded = _decodeJson(response, fallbackMessage);

    if (decoded is! List) {
      throw const SearchApiException(fallbackMessage);
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(DeveloperSearchResult.fromJson)
        .toList();
  }

  Object? _decodeJson(http.Response response, String fallbackMessage) {
    if (response.statusCode == 401) {
      TokenStorage.handleUnauthorized();
      throw const SearchApiException(TokenStorage.sessionExpiredMessage);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw SearchApiException(fallbackMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      final message = body?['message'];
      throw SearchApiException(
        message is String && message.isNotEmpty ? message : fallbackMessage,
      );
    }

    return decoded;
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
