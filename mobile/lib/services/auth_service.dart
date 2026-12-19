import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import '../models/auth_session.dart';
import '../models/selected_file.dart';

/// Erreur renvoyée par l'API d'authentification, avec un message
/// déjà lisible par l'utilisateur.
class AuthApiException implements Exception {
  const AuthApiException(this.message, {this.statusCode});

  final String message;

  /// Code HTTP (400, 401...) ou null si le serveur n'a pas répondu.
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Appels HTTP vers /api/auth du backend Spring Boot existant.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  static const String _authPath = '/api/auth';
  static const Duration _timeout = Duration(seconds: 20);
  static const Duration _uploadTimeout = Duration(seconds: 90);

  final http.Client _client;

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$_authPath$path');

  /// POST /api/auth/login
  Future<AuthSession> login(String email, String password) async {
    final response = await _send(
      () => _client
          .post(
            _uri('/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout),
    );

    final body = _decodeBody(response);
    if (response.statusCode != 200) {
      throw _errorFromResponse(
        response,
        body,
        fallback401: 'Email ou mot de passe incorrect.',
      );
    }

    final session = AuthSession.fromLoginJson(body);
    if (session.token.isEmpty) {
      throw const AuthApiException("Le serveur n'a pas retourné de token.");
    }
    return session;
  }

  /// GET /api/auth/me : vérifie que le token est encore accepté.
  /// Renvoie {email, role}. Lance une exception avec statusCode 401
  /// si la session a expiré.
  Future<AuthSession> fetchCurrentUser(AuthSession current) async {
    final response = await _send(
      () => _client
          .get(
            _uri('/me'),
            headers: {'Authorization': 'Bearer ${current.token}'},
          )
          .timeout(_timeout),
    );

    final body = _decodeBody(response);
    if (response.statusCode != 200) {
      throw _errorFromResponse(
        response,
        body,
        fallback401: 'Session expirée, veuillez vous reconnecter.',
      );
    }

    return current.copyWith(
      email: body['email'] as String?,
      role: body['role'] as String?,
    );
  }

  /// POST /api/auth/register/developer (multipart/form-data)
  /// Renvoie le message de succès du serveur.
  Future<String> registerDeveloper({
    required Map<String, String> fields,
    SelectedFile? avatar,
    SelectedFile? resume,
  }) {
    return _register(
      '/register/developer',
      fields,
      files: {'avatar': avatar, 'resumeFile': resume},
      defaultMessage: 'Compte développeur créé avec succès !',
    );
  }

  /// POST /api/auth/register/organization (multipart/form-data)
  Future<String> registerOrganization({
    required Map<String, String> fields,
    SelectedFile? logo,
  }) {
    return _register(
      '/register/organization',
      fields,
      files: {'logo': logo},
      defaultMessage: 'Compte organisation créé avec succès !',
    );
  }

  Future<String> _register(
    String path,
    Map<String, String> fields, {
    required Map<String, SelectedFile?> files,
    required String defaultMessage,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.fields.addAll(fields);

    try {
      for (final entry in files.entries) {
        final file = entry.value;
        if (file == null) continue;
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            file.path,
            filename: file.name,
            contentType: _contentTypeFor(file.extension),
          ),
        );
      }
    } catch (_) {
      throw const AuthApiException(
        'Erreur de chargement des fichiers. Veuillez les sélectionner à nouveau.',
      );
    }

    final response = await _send(() async {
      final streamed = await _client.send(request).timeout(_uploadTimeout);
      return http.Response.fromStream(streamed);
    });

    final body = _decodeBody(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _errorFromResponse(response, body);
    }

    final message = body['message'];
    return message is String && message.isNotEmpty ? message : defaultMessage;
  }

  /// Le backend refuse un fichier dont le type MIME n'est pas dans sa liste,
  /// on l'indique donc explicitement.
  MediaType _contentTypeFor(String extension) {
    switch (extension) {
      case '.png':
        return MediaType('image', 'png');
      case '.jpg':
      case '.jpeg':
        return MediaType('image', 'jpeg');
      case '.webp':
        return MediaType('image', 'webp');
      case '.pdf':
        return MediaType('application', 'pdf');
      case '.doc':
        return MediaType('application', 'msword');
      case '.docx':
        return MediaType(
          'application',
          'vnd.openxmlformats-officedocument.wordprocessingml.document',
        );
      default:
        return MediaType('application', 'octet-stream');
    }
  }

  /// Exécute une requête en transformant les erreurs réseau en message clair.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on TimeoutException {
      throw const AuthApiException(
        'Le serveur met trop de temps à répondre. Réessayez.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        'Impossible de joindre le serveur. Vérifiez votre connexion.',
      );
    }
  }

  /// Lit le JSON de la réponse. Renvoie une Map vide si le corps est
  /// vide ou n'est pas du JSON (cas d'un 401 sans corps, par exemple).
  Map<String, dynamic> _decodeBody(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  AuthApiException _errorFromResponse(
    http.Response response,
    Map<String, dynamic> body, {
    String? fallback401,
  }) {
    final serverMessage = body['message'];
    final status = response.statusCode;

    if (serverMessage is String && serverMessage.isNotEmpty) {
      return AuthApiException(serverMessage, statusCode: status);
    }

    final String message;
    switch (status) {
      case 400:
        message = 'Données invalides.';
      case 401:
        message = fallback401 ?? 'Session expirée, veuillez vous reconnecter.';
      case 403:
        message = 'Accès refusé.';
      case 404:
        message = 'Ressource introuvable.';
      default:
        message = 'Erreur serveur, réessayez plus tard.';
    }
    return AuthApiException(message, statusCode: status);
  }
}
