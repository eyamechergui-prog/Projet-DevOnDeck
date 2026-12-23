import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/organization_profile.dart';
import '../models/selected_file.dart';

/// Erreur renvoyée par l'API du profil organisation.
class OrganizationProfileApiException implements Exception {
  const OrganizationProfileApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

/// Appels HTTP du profil organisation, identiques à la version web
/// (organizationProfileService.js) :
/// - GET /api/organisation/me/profile
/// - PUT /api/organisation/me/profile (multipart/form-data + logo optionnel)
/// - PUT /api/organisation/me/profile/password (JSON)
class OrganizationProfileService {
  OrganizationProfileService({http.Client? client, this.tokenOverride})
    : _client = client ?? http.Client();

  static const String _profilePath = '/api/organisation/me/profile';
  static const String _passwordPath = '/api/organisation/me/profile/password';
  static const Duration _timeout = Duration(seconds: 20);
  static const Duration _uploadTimeout = Duration(seconds: 90);

  final http.Client _client;

  /// Token passé explicitement dans les tests (sinon TokenStorage).
  final String? tokenOverride;

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  String _token() {
    final token = tokenOverride ?? TokenStorage.readToken();
    if (token.isEmpty) {
      throw const OrganizationProfileApiException(
        TokenStorage.missingTokenMessage,
      );
    }
    return token;
  }

  /// GET /api/organisation/me/profile
  Future<OrganizationProfile> getProfile() async {
    final token = _token();
    final response = await _send(
      () => _client
          .get(
            _uri(_profilePath),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          )
          .timeout(_timeout),
    );

    return _parseProfile(
      response,
      fallbackMessage: 'Impossible de charger le profil.',
    );
  }

  /// PUT /api/organisation/me/profile (multipart/form-data)
  Future<OrganizationProfile> updateProfile(
    Map<String, String> fields, {
    SelectedFile? logo,
  }) async {
    final token = _token();
    final request = http.MultipartRequest('PUT', _uri(_profilePath));
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.fields.addAll(fields);

    try {
      if (logo != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'logo',
            logo.path,
            filename: logo.name,
            contentType: _contentTypeFor(logo.extension),
          ),
        );
      }
    } catch (_) {
      throw const OrganizationProfileApiException(
        'Erreur de chargement du fichier. Veuillez réessayer.',
      );
    }

    final response = await _send(() async {
      final streamed = await _client.send(request).timeout(_uploadTimeout);
      return http.Response.fromStream(streamed);
    });

    return _parseProfile(
      response,
      fallbackMessage: 'Impossible de mettre à jour le profil.',
    );
  }

  /// PUT /api/organisation/me/profile/password (JSON)
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final token = _token();
    final response = await _send(
      () => _client
          .put(
            _uri(_passwordPath),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'currentPassword': currentPassword,
              'newPassword': newPassword,
              'confirmPassword': confirmPassword,
            }),
          )
          .timeout(_timeout),
    );

    final body = _decodeBody(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _errorFrom(response, body);
    }

    final message = body['message'];
    return message is String && message.isNotEmpty
        ? message
        : 'Mot de passe mis à jour avec succès.';
  }

  /// Construit l'URL absolue d'un logo renvoyé par le backend
  /// (ex: /uploads/logos/xxx.png), comme getAssetUrl() côté web.
  static String? assetUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (RegExp(r'^https?://', caseSensitive: false).hasMatch(path)) {
      return path;
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return '${ApiConfig.baseUrl}$normalized';
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request();
    } on TimeoutException {
      throw const OrganizationProfileApiException(
        'Le serveur met trop de temps à répondre. Réessayez.',
      );
    } on http.ClientException {
      throw const OrganizationProfileApiException(
        'Impossible de joindre le serveur.',
      );
    }
  }

  OrganizationProfile _parseProfile(
    http.Response response, {
    required String fallbackMessage,
  }) {
    final body = _decodeBody(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _errorFrom(response, body, fallbackMessage: fallbackMessage);
    }
    return OrganizationProfile.fromJson(body);
  }

  OrganizationProfileApiException _errorFrom(
    http.Response response,
    Map<String, dynamic> body, {
    String? fallbackMessage,
  }) {
    final status = response.statusCode;
    if (status == 401) {
      TokenStorage.handleUnauthorized();
      return const OrganizationProfileApiException(
        TokenStorage.sessionExpiredMessage,
        statusCode: 401,
      );
    }

    final serverMessage = body['message'];
    if (serverMessage is String && serverMessage.isNotEmpty) {
      return OrganizationProfileApiException(
        serverMessage,
        statusCode: status,
        fieldErrors: _readFieldErrors(body['errors']),
      );
    }

    return OrganizationProfileApiException(
      fallbackMessage ?? _messageForStatus(status),
      statusCode: status,
      fieldErrors: _readFieldErrors(body['errors']),
    );
  }

  String _messageForStatus(int status) {
    switch (status) {
      case 400:
        return 'Données invalides.';
      case 401:
        return TokenStorage.sessionExpiredMessage;
      case 403:
        return 'Accès refusé.';
      case 404:
        return 'Profil introuvable.';
      default:
        return 'Erreur serveur, réessayez plus tard.';
    }
  }

  Map<String, dynamic> _decodeBody(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  Map<String, String> _readFieldErrors(Object? value) {
    if (value is! Map) return const {};

    return {
      for (final entry in value.entries)
        if (entry.key is String && entry.value is String)
          entry.key as String: entry.value as String,
    };
  }

  MediaType _contentTypeFor(String extension) {
    switch (extension) {
      case '.png':
        return MediaType('image', 'png');
      case '.jpg':
      case '.jpeg':
        return MediaType('image', 'jpeg');
      case '.webp':
        return MediaType('image', 'webp');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}
