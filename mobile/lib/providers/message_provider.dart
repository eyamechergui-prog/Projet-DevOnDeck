import 'package:flutter/foundation.dart';

import '../models/message.dart';
import '../services/message_service.dart';

/// État de la messagerie (US-35). Un seul provider pour les deux rôles :
/// - organisation : [loadSent] et [send]
/// - développeur  : [loadInbox], [markAsRead] et [refreshUnreadCount]
class MessageProvider extends ChangeNotifier {
  MessageProvider(this._service);

  /// Longueur maximale acceptée par le backend.
  static const int maxContentLength = 2000;

  final MessageService _service;

  List<Message> _messages = [];
  int unreadCount = 0;
  bool isLoading = false;
  bool isSending = false;
  String? errorMessage;
  bool _disposed = false;

  List<Message> get messages => _messages;

  Future<void> loadInbox() => _load(_service.getInbox);

  Future<void> loadSent() => _load(_service.getSentMessages);

  /// Rechargement silencieux (sans spinner) pour l'actualisation automatique.
  Future<void> refreshInbox() => _silentLoad(_service.getInbox);

  Future<void> refreshSent() => _silentLoad(_service.getSentMessages);

  Future<void> _silentLoad(Future<List<Message>> Function() fetch) async {
    try {
      _messages = await fetch();
      errorMessage = null;
      notifyListeners();
    } on MessageApiException {
      // silencieux : on garde les messages déjà affichés
    }
  }

  Future<void> _load(Future<List<Message>> Function() fetch) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _messages = await fetch();
    } on MessageApiException catch (error) {
      errorMessage = error.message;
      _messages = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Le badge est facultatif : en cas d'erreur on garde l'ancienne valeur.
  Future<void> refreshUnreadCount() async {
    try {
      unreadCount = await _service.getUnreadCount();
      notifyListeners();
    } on MessageApiException {
      // rien à afficher : l'écran des messages montrera l'erreur
    }
  }

  /// Renvoie null si le message est marqué comme lu, sinon le message d'erreur.
  Future<String?> markAsRead(int messageId) async {
    try {
      final updated = await _service.markAsRead(messageId);
      _messages = [
        for (final message in _messages)
          message.id == messageId ? message.copyWith(read: updated.read) : message,
      ];
      unreadCount = _messages.where((message) => !message.read).length;
      notifyListeners();
      return null;
    } on MessageApiException catch (error) {
      return error.message;
    }
  }

  /// Envoie un message. Renvoie null si tout va bien, sinon le message d'erreur.
  Future<String?> send({
    required int recipientId,
    required String content,
  }) async {
    if (isSending) return null;

    final trimmed = content.trim();
    if (trimmed.isEmpty) return 'Le message ne peut pas être vide.';
    if (trimmed.length > maxContentLength) {
      return 'Le message ne doit pas dépasser $maxContentLength caractères.';
    }

    isSending = true;
    notifyListeners();
    try {
      await _service.sendMessage(recipientId: recipientId, content: trimmed);
      return null;
    } on MessageApiException catch (error) {
      return error.message;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  // Une requête peut se terminer après la fermeture de l'écran (déconnexion) :
  // on évite alors d'avertir un provider déjà détruit.
  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _service.dispose();
    super.dispose();
  }
}
