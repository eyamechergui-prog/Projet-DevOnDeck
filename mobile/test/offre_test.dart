import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/config/token_storage.dart';
import 'package:mobile/models/offre.dart';
import 'package:mobile/services/offre_service.dart';

void main() {
  setUp(() {
    TokenStorage.setToken('jwt-test');
    TokenStorage.onSessionExpired = null;
  });

  tearDown(() {
    TokenStorage.clear();
    TokenStorage.onSessionExpired = null;
  });

  group('Offre model', () {
    test('lit le JSON et formate la date', () {
      final offre = Offre.fromJson({
        'id': 3,
        'titre': 'Développeur Back-End',
        'description': 'Poste à Tunis',
        'competences': ['Java', 'Spring'],
        'datePublication': '2026-12-19',
      });

      expect(offre.id, 3);
      expect(offre.competences, ['Java', 'Spring']);
      expect(offre.dateAffichee, '19/12/2026');
    });

    test('accepte une date sous forme de tableau', () {
      final offre = Offre.fromJson({
        'id': 1,
        'titre': 'T',
        'description': 'D',
        'competences': null,
        'datePublication': [2026, 1, 5],
      });

      expect(offre.competences, isEmpty);
      expect(offre.datePublication, '2026-01-05');
    });
  });

  group('OffreService', () {
    test('getMesOffres envoie le token et garde les accents', () async {
      late http.Request recue;
      final service = OffreService(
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
                },
              ]),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final offres = await service.getMesOffres();

      expect(recue.headers['Authorization'], 'Bearer jwt-test');
      expect(recue.url.path, '/api/organisation/offres');
      expect(offres.single.titre, 'Développeur');
    });

    test('ajouterOffre envoie titre, description et compétences', () async {
      late Map<String, dynamic> corps;
      final service = OffreService(
        client: MockClient((request) async {
          corps = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{}', 201);
        }),
      );

      await service.ajouterOffre('Titre', 'Desc', ['Java', 'SQL']);

      expect(corps['titre'], 'Titre');
      expect(corps['competences'], ['Java', 'SQL']);
    });

    test('affiche le message texte du backend pour une erreur 400', () async {
      final service = OffreService(
        client: MockClient(
          (_) async => http.Response('Le titre est obligatoire', 400),
        ),
      );

      expect(
        () => service.ajouterOffre('', 'd', ['a']),
        throwsA(
          isA<OffreApiException>().having(
            (e) => e.message,
            'message',
            'Le titre est obligatoire',
          ),
        ),
      );
    });

    test('un 401 ferme la session', () async {
      var fermee = false;
      TokenStorage.onSessionExpired = () => fermee = true;
      final service = OffreService(
        client: MockClient((_) async => http.Response('', 401)),
      );

      await expectLater(
        service.getMesOffres(),
        throwsA(isA<OffreApiException>()),
      );
      expect(fermee, isTrue);
    });

    test('supprimerOffre accepte 204', () async {
      late http.Request recue;
      final service = OffreService(
        client: MockClient((request) async {
          recue = request;
          return http.Response('', 204);
        }),
      );

      await service.supprimerOffre(5);

      expect(recue.method, 'DELETE');
      expect(recue.url.path, '/api/organisation/offres/5');
    });

    test('sans token : message de session absente', () async {
      TokenStorage.clear();
      final service = OffreService(
        client: MockClient((_) async => http.Response('[]', 200)),
      );

      expect(
        service.getMesOffres(),
        throwsA(
          isA<OffreApiException>().having(
            (e) => e.message,
            'message',
            TokenStorage.missingTokenMessage,
          ),
        ),
      );
    });
  });
}
