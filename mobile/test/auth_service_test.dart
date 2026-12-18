import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/models/auth_session.dart';
import 'package:mobile/services/auth_service.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: _jsonHeaders,
);

void main() {
  group('AuthService.login', () {
    test('envoie email et mot de passe en JSON et lit le token', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/login');
        expect(request.method, 'POST');
        final sent = jsonDecode(request.body) as Map<String, dynamic>;
        expect(sent, {'email': 'dev@mail.tn', 'password': 'secret123'});
        return _json({
          'token': 'jwt-abc',
          'email': 'dev@mail.tn',
          'role': 'DEVELOPPEUR',
        }, 200);
      });

      final session = await AuthService(client: client)
          .login('dev@mail.tn', 'secret123');

      expect(session.token, 'jwt-abc');
      expect(session.role, UserRole.developer);
    });

    test(
      'affiche le message du serveur quand le mot de passe est faux',
      () async {
        final client = MockClient(
          (_) async =>
              _json({'message': 'Email ou mot de passe incorrect'}, 401),
        );

        expect(
          () => AuthService(client: client).login('a@b.tn', 'faux'),
          throwsA(
            isA<AuthApiException>().having(
              (e) => e.message,
              'message',
              'Email ou mot de passe incorrect',
            ),
          ),
        );
      },
    );

    test('gère un 401 sans corps JSON', () async {
      final client = MockClient((_) async => http.Response('', 401));

      expect(
        () => AuthService(client: client).login('a@b.tn', 'faux'),
        throwsA(
          isA<AuthApiException>().having(
            (e) => e.message,
            'message',
            'Email ou mot de passe incorrect.',
          ),
        ),
      );
    });

    test('signale un serveur injoignable', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('boom'),
      );

      expect(
        () => AuthService(client: client).login('a@b.tn', 'x'),
        throwsA(
          isA<AuthApiException>().having(
            (e) => e.message,
            'message',
            contains('Impossible de joindre le serveur'),
          ),
        ),
      );
    });
  });

  group('AuthService.fetchCurrentUser', () {
    test('envoie le header Authorization et lit email et rôle', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/me');
        expect(request.headers['Authorization'], 'Bearer jwt-abc');
        return _json({'email': 'org@mail.tn', 'role': 'ORGANISATION'}, 200);
      });
      const saved = AuthSession(
        token: 'jwt-abc',
        email: 'x',
        role: 'DEVELOPPEUR',
      );

      final session = await AuthService(client: client).fetchCurrentUser(saved);

      expect(session.token, 'jwt-abc');
      expect(session.email, 'org@mail.tn');
      expect(session.role, UserRole.organization);
    });

    test('un 401 est signalé comme session expirée', () async {
      final client = MockClient((_) async => http.Response('', 401));
      const saved = AuthSession(
        token: 'vieux',
        email: 'x',
        role: 'DEVELOPPEUR',
      );

      expect(
        () => AuthService(client: client).fetchCurrentUser(saved),
        throwsA(
          isA<AuthApiException>().having((e) => e.isUnauthorized, '401', true),
        ),
      );
    });
  });

  group('AuthService inscriptions', () {
    test(
      'organisation : envoie un multipart/form-data avec les champs',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/api/auth/register/organization');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data'),
          );
          expect(request.body, contains('name="organizationName"'));
          expect(request.body, contains('DevOnDeck Tech'));
          return _json({
            'message': 'Compte organisation créé avec succès !',
          }, 201);
        });

        final message = await AuthService(client: client).registerOrganization(
          fields: {'organizationName': 'DevOnDeck Tech', 'email': 'rh@dod.tn'},
        );

        expect(message, 'Compte organisation créé avec succès !');
      },
    );

    test(
      'développeur : remonte le message du serveur en cas de compte existant',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/api/auth/register/developer');
          return _json({'message': 'Cet email est déjà utilisé.'}, 400);
        });

        expect(
          () =>
              AuthService(client: client)
                  .registerDeveloper(fields: {'email': 'a@b.tn'}),
          throwsA(
            isA<AuthApiException>().having(
              (e) => e.message,
              'message',
              'Cet email est déjà utilisé.',
            ),
          ),
        );
      },
    );
  });
}
