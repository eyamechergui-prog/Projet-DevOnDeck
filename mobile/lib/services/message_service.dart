import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/token_storage.dart';
import '../models/message.dart';

class MessageApiException implements Exception {
  const MessageApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Appels HTTP de la messagerie (US-35). Ce sont les MÊMES routes que la
/// version web (US-17) : backend Spring Boot partagé.
///
/// - Organisation : POST/GET /api/organisation/messages
/// - Développeur  : GET /api/developpeur/messages, /unread-count, PUT /{id}/read
class MessageService {
  MessageService({http.Client? client, this.tokenOverride})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _organisationPath = '/api/organisation/messages';
  static const String _developerPath = '/api/developpeur/messages';
  static const Duration _timeout = Duration(seconds: 20);

  final http.Client _client;
  final bool _ownsClient;
  final String? tokenOverride;

  /// Organisation : envoie un message à un développeur.
  Future<Message> sendMessage({
    required int recipientId,
    required String content,
  }) async {
    final response = await _send(
      () => _client.post(
        _uri(_organisationPath),
        headers: _headers(),
        body: jsonEncode({'recipientId': recipientId, 'content': content}),
      ),
    );
    final decoded = _decode(response, "Impossible d'envoyer le message.");
    if (decoded is! Map<String, dynamic>) {
      throw const MessageApiException("Impossible d'envoyer le message.");
    }
    return Message.fromJson(decoded);
  }

  /// Organisation : messages envoyés.
  Future<List<Message>> getSentMessages() {
    return _getList(
      _organisationPath,
      'Impossible de charger les messages envoyés.',
    );
  }

  /// Développeur : boîte de réception.
  Future<List<Message>> getInbox() {
    return _getList(_developerPath, 'Impossible de charger vos messages.');
  }

  /// Développeur : nombre de messages non lus.
  Future<int> getUnreadCount() async {
    const fallback = 'Impossible de charger le nombre de messages non lus.';
    final response = await _send(
      () => _client.get(_uri('$_developerPath/unread-count'), headers: _headers()),
    );
    final decoded = _decode(response, fallback);
    final count = decoded is Map<String, dynamic> ? decoded['count'] : null;
    if (count is! num) throw const MessageApiException(fallback);
    return count.toInt();
  }

  /// Développeur : marque un message comme lu.
  Future<Message> markAsRead(int messageId) async {
    const fallback = 'Impossible de marquer le message comme lu.';
    final response = await _send(
      () => _client.put(_uri('$_developerPath/$messageId/read'), headers: _headers()),
    );
    final decoded = _decode(response, fallback);
    if (decoded is! Map<String, dynamic>) {
      throw const MessageApiException(fallback);
    }
    return Message.fromJson(decoded);
  }

  Future<List<Message>> _getList(String path, String fallback) async {
    final response = await _send(
      () => _client.get(_uri(path), headers: _headers()),
    );
    final decoded = _decode(response, fallback);
    if (decoded is! List) throw MessageApiException(fallback);

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Message.fromJson)
        .toList();
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Map<String, String> _headers() {
    final token = tokenOverride ?? TokenStorage.readToken();
    if (token.isEmpty) {
      throw const MessageApiException(TokenStorage.missingTokenMessage);
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw const MessageApiException(
        'Le serveur met trop de temps à répondre. Réessayez.',
      );
    } on http.ClientException {
      throw const MessageApiException('Impossible de joindre le serveur.');
    }
  }

  /// Vérifie le code HTTP et décode le JSON (message du serveur si erreur).
  Object? _decode(http.Response response, String fallbackMessage) {
    if (response.statusCode == 401) {
      TokenStorage.handleUnauthorized();
      throw const MessageApiException(TokenStorage.sessionExpiredMessage);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw MessageApiException(fallbackMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      final message = body?['message'];
      throw MessageApiException(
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
