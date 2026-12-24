import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/models/candidature_recue.dart';
import 'package:mobile/services/candidature_service.dart';

Map<String, dynamic> _candidature({int id = 1, int developerId = 4}) => {
  'id': id,
  'offreId': 12,
  'offreTitre': 'Développeur Full-Stack',
  'developerId': developerId,
  'firstName': 'Oussema',
  'lastName': 'Rouahi',
  'email': 'oussema@dev.tn',
  'title': 'Développeur Full-Stack',
  'availability': 'Immédiate',
  'location': 'Tunis',
  'country': 'Tunisie',
  'experienceLevel': 'Confirmé (2 - 5 ans)',
  'yearsOfExperience': 3,
  'bio': 'Passionné par les applications web.',
  'competences': ['Java', 'TypeScript', 'React', 'Spring Boot'],
  'datePostulation': '2026-12-24',
  'statut': 'EN_ATTENTE',
};

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('CandidatureRecue.fromJson lit les champs et formate la date', () {
    final candidature = CandidatureRecue.fromJson(_candidature());

    expect(candidature.fullName, 'Oussema Rouahi');
    expect(candidature.offreTitre, 'Développeur Full-Stack');
    expect(candidature.developerId, 4);
    expect(candidature.competences, hasLength(4));
    expect(candidature.formattedDate, '24/12/2026');
    expect(candidature.formattedLocation, 'Tunis, Tunisie');
    expect(candidature.statutLabel, 'En attente');
  });

  test('getCandidaturesRecues : GET /api/organisation/candidatures', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return _json([_candidature()], 200);
    });
    final service = CandidatureService(client: client, tokenOverride: 'org-jwt');

    final candidatures = await service.getCandidaturesRecues();

    expect(captured.method, 'GET');
    expect(captured.url.path, '/api/organisation/candidatures');
    expect(captured.headers['Authorization'], 'Bearer org-jwt');
    expect(candidatures, hasLength(1));
    expect(candidatures.first.firstName, 'Oussema');
  });

  test('getCandidaturesOffre : GET /api/organisation/offres/{id}/candidatures', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return _json([_candidature()], 200);
    });
    final service = CandidatureService(client: client, tokenOverride: 'org-jwt');

    final candidatures = await service.getCandidaturesOffre(12);

    expect(captured.url.path, '/api/organisation/offres/12/candidatures');
    expect(candidatures, hasLength(1));
  });

  test('getCandidaturesRecues : remonte le message d\'erreur du serveur', () async {
    final client = MockClient(
      (_) async => _json({'message': 'Accès réservé aux organisations'}, 403),
    );
    final service = CandidatureService(client: client, tokenOverride: 'org-jwt');

    expect(
      () => service.getCandidaturesRecues(),
      throwsA(
        isA<CandidatureApiException>().having(
          (error) => error.message,
          'message',
          'Accès réservé aux organisations',
        ),
      ),
    );
  });

  test('getCandidaturesOffre : 404 offre introuvable', () async {
    final client = MockClient(
      (_) async => _json({'message': 'Offre introuvable'}, 404),
    );
    final service = CandidatureService(client: client, tokenOverride: 'org-jwt');

    expect(
      () => service.getCandidaturesOffre(999),
      throwsA(
        isA<CandidatureApiException>().having(
          (error) => error.message,
          'message',
          'Offre introuvable',
        ),
      ),
    );
  });
}
