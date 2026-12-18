import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_session.dart';

/// Sauvegarde la session sur le téléphone, dans le stockage sécurisé
/// (Keystore sur Android). On y met le JWT, l'email et le rôle.
/// Le mot de passe n'est jamais enregistré.
class SessionStorage {
  SessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'auth_email';
  static const String _roleKey = 'auth_role';

  final FlutterSecureStorage _storage;

  Future<void> save(AuthSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _emailKey, value: session.email);
    await _storage.write(key: _roleKey, value: session.role);
  }

  /// Renvoie la session sauvegardée, ou null s'il n'y en a pas
  /// (ou si elle est incomplète / illisible).
  Future<AuthSession?> read() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final email = await _storage.read(key: _emailKey);
      final role = await _storage.read(key: _roleKey);

      if (token == null || email == null || role == null) return null;
      if (token.isEmpty || !UserRole.isKnown(role)) return null;

      return AuthSession(token: token, email: email, role: role);
    } catch (_) {
      // Stockage illisible (ex: données restaurées d'un autre appareil).
      await clear();
      return null;
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _emailKey);
      await _storage.delete(key: _roleKey);
    } catch (_) {
      // Rien de plus à faire : la session mémoire est déjà effacée.
    }
  }
}
