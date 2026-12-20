import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';

class SkillsApiException implements Exception {
  const SkillsApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DeveloperSkillsService {
  static const String _skillsPath = '/api/developpeur/me/skills';

  Future<List<String>> getSkills() async {
    final response = await _send(
      () => http.get(
        Uri.parse('${ApiConfig.baseUrl}$_skillsPath'),
        headers: _headers(),
      ),
    );

    return _parseSkills(response, fallbackMessage: 'Erreur lors du chargement');
  }

  Future<void> saveSkills(List<String> skills) async {
    final response = await _send(
      () => http.put(
        Uri.parse('${ApiConfig.baseUrl}$_skillsPath'),
        headers: _headers(),
        body: jsonEncode({'skills': skills}),
      ),
    );

    _parseSkills(response, fallbackMessage: "Erreur lors de l'enregistrement");
  }

  Map<String, String> _headers() {
    final token = TokenStorage.readToken();
    if (token.isEmpty) {
      throw const SkillsApiException(TokenStorage.missingTokenMessage);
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
      throw const SkillsApiException('Impossible de joindre le serveur.');
    }
  }

  List<String> _parseSkills(
    http.Response response, {
    required String fallbackMessage,
  }) {
    if (response.statusCode == 204) return const [];

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw SkillsApiException(fallbackMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      final message = body?['message'];
      throw SkillsApiException(
        message is String && message.isNotEmpty ? message : fallbackMessage,
      );
    }

    if (decoded is! List) {
      throw SkillsApiException(fallbackMessage);
    }

    return [
      for (final skill in decoded)
        if (skill is String)
          skill
        else
          throw SkillsApiException(fallbackMessage),
    ];
  }
}
