import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/token_storage.dart';
import 'package:mobile/models/auth_session.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/services/auth_service.dart';
import 'package:mobile/services/session_storage.dart';

import 'auth_validators_test.dart' show fakeJwt;

/// Stockage en mémoire pour les tests (pas de vrai Keystore).
class FakeSessionStorage implements SessionStorage {
  AuthSession? saved;

  @override
  Future<void> save(AuthSession session) async => saved = session;

  @override
  Future<AuthSession?> read() async => saved;

  @override
  Future<void> clear() async => saved = null;
}

/// Faux service : on choisit ce que "le serveur" répond.
class FakeAuthService extends AuthService {
  AuthSession? loginResult;
  AuthApiException? loginError;
  AuthSession? meResult;
  AuthApiException? meError;

  @override
  Future<AuthSession> login(String email, String password) async {
    if (loginError != null) throw loginError!;
    return loginResult!;
  }

  @override
  Future<AuthSession> fetchCurrentUser(AuthSession current) async {
    if (meError != null) throw meError!;
    return meResult ?? current;
  }
}

void main() {
  late FakeSessionStorage storage;
  late FakeAuthService service;
  late AuthProvider auth;

  AuthSession sessionWith(String token, {String role = UserRole.developer}) =>
      AuthSession(token: token, email: 'dev@mail.tn', role: role);

  final validToken = fakeJwt(DateTime.now().add(const Duration(hours: 1)));
  final expiredToken = fakeJwt(
    DateTime.now().subtract(const Duration(hours: 1)),
  );

  setUp(() {
    TokenStorage.clear();
    storage = FakeSessionStorage();
    service = FakeAuthService();
    auth = AuthProvider(service, storage);
  });

  tearDown(() => auth.dispose());

  test('connexion réussie : session sauvegardée et token en mémoire', () async {
    service.loginResult = sessionWith(validToken);

    final error = await auth.login('dev@mail.tn', 'secret123');

    expect(error, isNull);
    expect(auth.status, AuthStatus.authenticated);
    expect(auth.session!.role, UserRole.developer);
    expect(storage.saved!.token, validToken);
    expect(TokenStorage.readToken(), validToken);
  });

  test('connexion refusée : renvoie le message et reste déconnecté', () async {
    service.loginError = const AuthApiException(
      'Email ou mot de passe incorrect',
      statusCode: 401,
    );

    final error = await auth.login('dev@mail.tn', 'faux');

    expect(error, 'Email ou mot de passe incorrect');
    expect(auth.status, isNot(AuthStatus.authenticated));
    expect(storage.saved, isNull);
  });

  test('rôle inconnu : connexion refusée', () async {
    service.loginResult = sessionWith(validToken, role: 'ADMIN');

    final error = await auth.login('dev@mail.tn', 'secret123');

    expect(error, isNotNull);
    expect(storage.saved, isNull);
  });

  test('déconnexion : efface session, token mémoire et stockage', () async {
    service.loginResult = sessionWith(validToken);
    await auth.login('dev@mail.tn', 'secret123');

    await auth.logout();

    expect(auth.status, AuthStatus.unauthenticated);
    expect(auth.session, isNull);
    expect(TokenStorage.readToken(), isEmpty);
    expect(storage.saved, isNull);
  });

  test('restauration : session valide rouverte sans se reconnecter', () async {
    storage.saved = sessionWith(validToken);

    await auth.restoreSession();

    expect(auth.status, AuthStatus.authenticated);
    expect(TokenStorage.readToken(), validToken);
  });

  test('restauration : rien de sauvegardé -> écran de connexion', () async {
    await auth.restoreSession();

    expect(auth.status, AuthStatus.unauthenticated);
    expect(auth.infoMessage, isNull);
  });

  test('restauration : token expiré -> session fermée avec message', () async {
    storage.saved = sessionWith(expiredToken);

    await auth.restoreSession();

    expect(auth.status, AuthStatus.unauthenticated);
    expect(auth.infoMessage, TokenStorage.sessionExpiredMessage);
    expect(storage.saved, isNull);
  });

  test('restauration : /me répond 401 -> session fermée', () async {
    storage.saved = sessionWith(validToken);
    service.meError = const AuthApiException('', statusCode: 401);

    await auth.restoreSession();

    expect(auth.status, AuthStatus.unauthenticated);
    expect(storage.saved, isNull);
  });

  test('restauration : serveur injoignable -> session conservée', () async {
    storage.saved = sessionWith(validToken);
    service.meError = const AuthApiException(
      'Impossible de joindre le serveur.',
    );

    await auth.restoreSession();

    expect(auth.status, AuthStatus.authenticated);
    expect(storage.saved, isNotNull);
  });

  test('un 401 reçu par un service ferme la session', () async {
    service.loginResult = sessionWith(validToken);
    await auth.login('dev@mail.tn', 'secret123');

    TokenStorage.handleUnauthorized();
    await Future<void>.delayed(Duration.zero);

    expect(auth.status, AuthStatus.unauthenticated);
    expect(auth.infoMessage, TokenStorage.sessionExpiredMessage);
    expect(storage.saved, isNull);
  });
}
