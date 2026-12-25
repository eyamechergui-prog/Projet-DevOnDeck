import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/config/token_storage.dart';
import 'package:mobile/models/offre_developpeur.dart';
import 'package:mobile/services/offre_developpeur_service.dart';

void main() {
  setUp(() {
    TokenStorage.setToken('jwt-test');
    TokenStorage.onSessionExpired = null;
  });

  tearDown(() {
    TokenStorage.clear();
    TokenStorage.onSessionExpired = null;
  });

  group('OffreDeveloppeur model', () {
    test('lit le JSON du backend', () {
      final offre = OffreDeveloppeur.fromJson({
        'id': 4,
        'titre': 'Développeur Back-End',
        'description': 'Poste à Tunis',
        'competences': ['Java', 'Spring'],
        'datePublication': '2026-12-19',
        'organisation': ' Acme Tunisie ',
        'dejaPostule': true,
      });

      expect(offre.id, 4);
      expect(offre.organisation, 'Acme Tunisie');
      expect(offre.competences, ['Java', 'Spring']);
      expect(offre.dateAffichee, '19/12/2026');
      expect(offre.dejaPostule, isTrue);
    });

    test('valeurs par défaut et date sous forme de tableau', () {
      final offre = OffreDeveloppeur.fromJson({
        'id': 1,
        'titre': 'T',
        'description': 'D',
        'competences': null,
        'datePublication': [2026, 1, 5],
      });

      expect(offre.competences, isEmpty);
      expect(offre.organisation, '');
      expect(offre.dejaPostule, isFalse);
      expect(offre.datePublication, '2026-01-05');
    });

    test('copyWith ne change que dejaPostule', () {
      final offre = OffreDeveloppeur.fromJson({
        'id': 2,
        'titre': 'T',
        'description': 'D',
        'competences': ['Java'],
        'organisation': 'Acme',
        'dejaPostule': false,
      });

      final postulee = offre.copyWith(dejaPostule: true);

      expect(postulee.dejaPostule, isTrue);
      expect(postulee.titre, 'T');
      expect(postulee.organisation, 'Acme');
    });
  });

  group('OffreDeveloppeurService', () {
    test('getOffresDisponibles envoie le token et garde les accents', () async {
      late http.Request recue;
      final service = OffreDeveloppeurService(
        client: MockClient((request) async {
          recue = request;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'id': 1,
                  'titre': 'Développeur',
                  'description': 'Équipe',
                  'competences': ['Java'],
                  'datePublication': '2026-12-19',
                  'organisation': 'Société Générale',
                  'dejaPostule': false,
                },
              ]),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final offres = await service.getOffresDisponibles();

      expect(recue.method, 'GET');
      expect(recue.headers['Authorization'], 'Bearer jwt-test');
      expect(recue.url.path, '/api/developpeur/offres');
      expect(offres.single.titre, 'Développeur');
      expect(offres.single.organisation, 'Société Générale');
    });

    test('postuler envoie un POST et renvoie true (201)', () async {
      late http.Request recue;
      final service = OffreDeveloppeurService(
        client: MockClient((request) async {
          recue = request;
          return http.Response('{"id": 9}', 201);
        }),
      );

      final creee = await service.postuler(7);

      expect(creee, isTrue);
      expect(recue.method, 'POST');
      expect(recue.url.path, '/api/developpeur/offres/7/candidatures');
    });

    test('postuler renvoie false si déjà postulé (409)', () async {
      final service = OffreDeveloppeurService(
        client: MockClient(
          (_) async => http.Response(
            '{"message": "Vous avez déjà postulé à cette offre"}',
            409,
          ),
        ),
      );

      expect(await service.postuler(7), isFalse);
    });

    test('postuler : un 404 donne le message et le code', () async {
      final service = OffreDeveloppeurService(
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode('{"message": "Offre introuvable"}'),
            404,
          ),
        ),
      );

      await expectLater(
        service.postuler(7),
        throwsA(
          isA<OffreDeveloppeurApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having((e) => e.message, 'message', 'Offre introuvable'),
        ),
      );
    });

    test('un 401 ferme la session', () async {
      var fermee = false;
      TokenStorage.onSessionExpired = () => fermee = true;
      final service = OffreDeveloppeurService(
        client: MockClient((_) async => http.Response('', 401)),
      );

      await expectLater(
        service.getOffresDisponibles(),
        throwsA(isA<OffreDeveloppeurApiException>()),
      );
      expect(fermee, isTrue);
    });

    test('un 403 demande un compte développeur', () async {
      final service = OffreDeveloppeurService(
        client: MockClient((_) async => http.Response('', 403)),
      );

      await expectLater(
        service.getOffresDisponibles(),
        throwsA(
          isA<OffreDeveloppeurApiException>().having(
            (e) => e.message,
            'message',
            'Accès refusé : il faut un compte développeur.',
          ),
        ),
      );
    });

    test('sans token : message de session absente', () async {
      TokenStorage.clear();
      final service = OffreDeveloppeurService(
        client: MockClient((_) async => http.Response('[]', 200)),
      );

      expect(
        service.getOffresDisponibles(),
        throwsA(
          isA<OffreDeveloppeurApiException>().having(
            (e) => e.message,
            'message',
            TokenStorage.missingTokenMessage,
          ),
        ),
      );
    });
  });
}