import 'package:flutter/foundation.dart';

import '../config/token_storage.dart';
import '../models/auth_session.dart';
import '../services/auth_service.dart';
import '../services/session_storage.dart';
import '../utils/jwt_utils.dart';

enum AuthStatus {
  /// Au lancement : on regarde s'il existe une session sauvegardée.
  checking,
  authenticated,
  unauthenticated,
}

/// Gère la session de l'utilisateur : connexion, restauration au lancement,
/// expiration (401) et déconnexion.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service, this._storage) {
    // Quand un service reçoit une réponse 401, on ferme la session.
    TokenStorage.onSessionExpired = _handleSessionExpired;
  }

  final AuthService _service;
  final SessionStorage _storage;

  AuthStatus status = AuthStatus.checking;
  AuthSession? session;

  /// Message à afficher sur l'écran de connexion (ex: session expirée).
  String? infoMessage;

  /// Au lancement de l'app : restaure la session sauvegardée si elle est valide.
  Future<void> restoreSession() async {
    final saved = await _storage.read();

    if (saved == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    // 1) Token visiblement expiré : inutile d'interroger le serveur.
    if (isJwtExpired(saved.token)) {
      await _closeSession(message: TokenStorage.sessionExpiredMessage);
      return;
    }

    // 2) On demande au serveur si le token est toujours accepté.
    try {
      final verified = await _service.fetchCurrentUser(saved);
      if (!UserRole.isKnown(verified.role)) {
        await _closeSession(message: 'Rôle utilisateur non reconnu.');
        return;
      }
      try {
        await _storage.save(verified);
      } catch (_) {
        // Pas grave : la session sauvegardée reste valable.
      }
      _openSession(verified);
    } on AuthApiException catch (error) {
      if (error.isUnauthorized) {
        await _closeSession(message: TokenStorage.sessionExpiredMessage);
      } else {
        // Serveur injoignable : on garde la session (le token n'est pas
        // expiré). Les écrans afficheront leur propre erreur réseau.
        _openSession(saved);
      }
    }
  }

  /// Connexion. Renvoie null si tout va bien, sinon le message d'erreur.
  Future<String?> login(String email, String password) async {
    try {
      final newSession = await _service.login(email, password);

      if (!UserRole.isKnown(newSession.role)) {
        return 'Rôle utilisateur non reconnu.';
      }

      await _storage.save(newSession);
      _openSession(newSession);
      return null;
    } on AuthApiException catch (error) {
      return error.message;
    } catch (_) {
      return "Impossible d'enregistrer la session sur ce téléphone.";
    }
  }

  /// Déconnexion : efface le token en mémoire et sur le téléphone.
  Future<void> logout() => _closeSession();

  void clearInfoMessage() {
    if (infoMessage == null) return;
    infoMessage = null;
    notifyListeners();
  }

  void _openSession(AuthSession newSession) {
    TokenStorage.setToken(newSession.token);
    session = newSession;
    infoMessage = null;
    status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> _closeSession({String? message}) async {
    TokenStorage.clear();
    session = null;
    infoMessage = message;
    status = AuthStatus.unauthenticated;
    notifyListeners();
    await _storage.clear();
  }

  void _handleSessionExpired() {
    if (status != AuthStatus.authenticated) return;
    _closeSession(message: TokenStorage.sessionExpiredMessage);
  }

  @override
  void dispose() {
    TokenStorage.onSessionExpired = null;
    super.dispose();
  }
}
