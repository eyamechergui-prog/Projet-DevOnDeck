import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/developer_profile.dart';

class ProfileApiException implements Exception {
  const ProfileApiException(this.message, {this.fieldErrors = const {}});

  final String message;
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

class ProfileService {
  static const String _profilePath = '/api/developpeur/me/profile';

  Future<DeveloperProfile> getProfile() async {
    final headers = _headers();
    final response = await _send(
      () => http.get(
        Uri.parse('${ApiConfig.baseUrl}$_profilePath'),
        headers: headers,
      ),
    );

    return _parseProfileResponse(
      response,
      fallbackMessage: 'Erreur lors du chargement du profil',
    );
  }

  Future<DeveloperProfile> updateProfile(DeveloperProfile profile) async {
    final headers = _headers();
    final response = await _send(
      () => http.put(
        Uri.parse('${ApiConfig.baseUrl}$_profilePath'),
        headers: headers,
        body: jsonEncode(profile.toJson()),
      ),
    );

    return _parseProfileResponse(
      response,
      fallbackMessage: 'Erreur lors de la mise à jour du profil',
    );
  }

  Future<void> updateLanguages(List<String> languages) async {
    final headers = _headers();
    final response = await _send(
      () => http.put(
        Uri.parse('${ApiConfig.baseUrl}$_profilePath'),
        headers: headers,
        body: jsonEncode({'languages': languages}),
      ),
    );

    _parseProfileResponse(
      response,
      fallbackMessage: 'Erreur lors de la mise à jour des langages',
    );
  }

  Map<String, String> _headers() {
    final token = TokenStorage.readToken();
    if (token.isEmpty) {
      throw const ProfileApiException(TokenStorage.missingTokenMessage);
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
      throw const ProfileApiException('Impossible de joindre le serveur.');
    }
  }

  DeveloperProfile _parseProfileResponse(
    http.Response response, {
    required String fallbackMessage,
  }) {
    if (response.statusCode == 401) {
      TokenStorage.handleUnauthorized();
      throw const ProfileApiException(TokenStorage.sessionExpiredMessage);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw ProfileApiException(fallbackMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      final message = body?['message'];
      throw ProfileApiException(
        message is String && message.isNotEmpty ? message : fallbackMessage,
        fieldErrors: _readFieldErrors(body?['errors']),
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw ProfileApiException(fallbackMessage);
    }

    return DeveloperProfile.fromJson(decoded);
  }

  Map<String, String> _readFieldErrors(Object? value) {
    if (value is! Map) return const {};

    return {
      for (final entry in value.entries)
        if (entry.key is String && entry.value is String)
          entry.key as String: entry.value as String,
    };
  }
}
