import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/models/organization_profile.dart';
import 'package:mobile/providers/organization_profile_provider.dart';
import 'package:mobile/services/organization_profile_service.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: _jsonHeaders,
);

const _profileJson = {
  'id': 4,
  'email': 'rh@entreprise.tn',
  'contactFullName': 'Sonia Trabelsi',
  'contactRole': 'Responsable RH',
  'organizationName': 'Tech Solutions',
  'website': 'https://tech-solutions.tn',
  'phone': '+216 20 123 456',
  'address': '12 rue du Lac',
  'country': 'Tunisie',
  'city': 'Tunis',
  'logoUrl': '/uploads/logos/tech.png',
  'description': 'Éditeur de logiciels.',
  'uniqueIdentifier': 'RC123456',
  'sector': 'Services informatiques',
  'companySize': '11 - 50 employés',
};

void main() {
  group('OrganizationProfile model', () {
    test('lit les champs de la réponse backend', () {
      final profile = OrganizationProfile.fromJson(_profileJson);

      expect(profile.id, 4);
      expect(profile.email, 'rh@entreprise.tn');
      expect(profile.contactFullName, 'Sonia Trabelsi');
      expect(profile.contactRole, 'Responsable RH');
      expect(profile.organizationName, 'Tech Solutions');
      expect(profile.website, 'https://tech-solutions.tn');
      expect(profile.phone, '+216 20 123 456');
      expect(profile.address, '12 rue du Lac');
      expect(profile.country, 'Tunisie');
      expect(profile.city, 'Tunis');
      expect(profile.logoUrl, '/uploads/logos/tech.png');
      expect(profile.description, 'Éditeur de logiciels.');
      expect(profile.uniqueIdentifier, 'RC123456');
      expect(profile.sector, 'Services informatiques');
      expect(profile.companySize, '11 - 50 employés');
    });

    test('tolère les valeurs nulles ou absentes', () {
      final profile = OrganizationProfile.fromJson({
        'id': '7',
        'logoUrl': '',
      });

      expect(profile.id, 7);
      expect(profile.logoUrl, isNull);
      expect(profile.organizationName, '');
    });
  });

  group('OrganizationProfileService', () {
    test('GET /api/organisation/me/profile avec le token', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/organisation/me/profile');
        expect(request.headers['Authorization'], 'Bearer org-jwt');
        return _json(_profileJson, 200);
      });

      final profile = await OrganizationProfileService(
        client: client,
        tokenOverride: 'org-jwt',
      ).getProfile();

      expect(profile.organizationName, 'Tech Solutions');
    });

    test('PUT profil envoie un multipart/form-data', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/organisation/me/profile');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data'),
        );
        expect(request.body, contains('name="organizationName"'));
        expect(request.body, contains('Tech Solutions'));
        return _json(_profileJson, 200);
      });

      final profile = await OrganizationProfileService(
        client: client,
        tokenOverride: 'org-jwt',
      ).updateProfile({
        'contactFullName': 'Sonia Trabelsi',
        'organizationName': 'Tech Solutions',
      });

      expect(profile.email, 'rh@entreprise.tn');
    });

    test('PUT mot de passe envoie le JSON attendu', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/organisation/me/profile/password');
        expect(request.headers['Authorization'], 'Bearer org-jwt');
        final sent = jsonDecode(request.body) as Map<String, dynamic>;
        expect(sent, {
          'currentPassword': 'ancien123',
          'newPassword': 'nouveau123',
          'confirmPassword': 'nouveau123',
        });
        return _json({'message': 'Mot de passe mis à jour.'}, 200);
      });

      final message = await OrganizationProfileService(
        client: client,
        tokenOverride: 'org-jwt',
      ).changePassword(
        currentPassword: 'ancien123',
        newPassword: 'nouveau123',
        confirmPassword: 'nouveau123',
      );

      expect(message, 'Mot de passe mis à jour.');
    });

    test('remonte le message et les erreurs de champs du serveur', () async {
      final client = MockClient(
        (_) async => _json({
          'message': 'Données invalides.',
          'errors': {'phone': 'Numéro invalide.'},
        }, 400),
      );

      await expectLater(
        OrganizationProfileService(
          client: client,
          tokenOverride: 'org-jwt',
        ).updateProfile(const {}),
        throwsA(
          isA<OrganizationProfileApiException>()
              .having((e) => e.message, 'message', 'Données invalides.')
              .having(
                (e) => e.fieldErrors['phone'],
                'phone error',
                'Numéro invalide.',
              ),
        ),
      );
    });

    test('401 signale une session expirée', () async {
      final client = MockClient((_) async => http.Response('', 401));

      await expectLater(
        OrganizationProfileService(
          client: client,
          tokenOverride: 'expired',
        ).getProfile(),
        throwsA(
          isA<OrganizationProfileApiException>().having(
            (e) => e.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });

    test('assetUrl construit une URL absolue pour un logo relatif', () {
      expect(
        OrganizationProfileService.assetUrl('/uploads/logos/tech.png'),
        endsWith('/uploads/logos/tech.png'),
      );
      expect(
        OrganizationProfileService.assetUrl('https://cdn.tn/logo.png'),
        'https://cdn.tn/logo.png',
      );
      expect(OrganizationProfileService.assetUrl(null), isNull);
    });
  });

  group('OrganizationProfileProvider', () {
    test('charge le profil et préremplit le formulaire', () async {
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(
          client: MockClient((_) async => _json(_profileJson, 200)),
          tokenOverride: 'org-jwt',
        ),
      );

      await provider.loadProfile();

      expect(provider.isLoading, isFalse);
      expect(provider.profile?.organizationName, 'Tech Solutions');
      expect(provider.field('contactFullName'), 'Sonia Trabelsi');
      expect(provider.field('city'), 'Tunis');
    });

    test('valide les champs obligatoires avec les messages du web', () async {
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(
          client: MockClient((_) async => _json(_profileJson, 200)),
          tokenOverride: 'org-jwt',
        ),
      );
      provider.updateField('contactFullName', '');
      provider.updateField('organizationName', '');
      provider.updateField('phone', '');
      provider.updateField('address', '');
      provider.updateField('city', '');
      provider.updateField('description', '');
      provider.updateField('uniqueIdentifier', '');
      provider.updateField('sector', '');

      await provider.saveProfile();

      expect(
        provider.message,
        "Veuillez corriger les champs signalés avant d'enregistrer.",
      );
      expect(
        provider.errors['contactFullName'],
        'Le nom et prénom du responsable sont obligatoires.',
      );
      expect(
        provider.errors['organizationName'],
        "Le nom de l'organisation est obligatoire.",
      );
      expect(
        provider.errors['uniqueIdentifier'],
        "L'identifiant unique (RC / RNE / MF) est obligatoire.",
      );
      expect(
        provider.errors['sector'],
        "Le secteur d'activité est obligatoire.",
      );
      expect(provider.messageIsSuccess, isFalse);
    });

    test('refuse une URL de site web invalide', () async {
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(
          client: MockClient((_) async => _json(_profileJson, 200)),
          tokenOverride: 'org-jwt',
        ),
      );
      await provider.loadProfile();
      provider.updateField('website', 'pas une url');

      await provider.saveProfile();

      expect(
        provider.errors['website'],
        'URL invalide (ex: https://entreprise.tn).',
      );
    });

    test('enregistre le profil et affiche le succès', () async {
      final client = MockClient((request) async {
        if (request.method == 'GET') return _json(_profileJson, 200);
        return _json({
          ..._profileJson,
          'organizationName': 'Tech Solutions Plus',
        }, 200);
      });
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(client: client, tokenOverride: 'org-jwt'),
      );
      await provider.loadProfile();
      provider.updateField('organizationName', 'Tech Solutions Plus');

      await provider.saveProfile();

      expect(provider.message, 'Profil mis à jour avec succès.');
      expect(provider.messageIsSuccess, isTrue);
      expect(provider.field('organizationName'), 'Tech Solutions Plus');
      expect(provider.isSaving, isFalse);
    });

    test('réinitialise le formulaire à partir du profil chargé', () async {
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(
          client: MockClient((_) async => _json(_profileJson, 200)),
          tokenOverride: 'org-jwt',
        ),
      );
      await provider.loadProfile();
      provider.updateField('organizationName', 'Modifié');

      provider.resetForm();

      expect(provider.field('organizationName'), 'Tech Solutions');
      expect(provider.message, isNull);
    });

    test('valide le changement de mot de passe', () async {
      final client = MockClient((_) async => _json({}, 200));
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(client: client, tokenOverride: 'org-jwt'),
      );

      final missing = await provider.changePassword(
        currentPassword: '',
        newPassword: 'nouveau123',
        confirmPassword: 'nouveau123',
      );
      expect(missing, isFalse);
      expect(
        provider.passwordMessage,
        'Le mot de passe actuel est obligatoire.',
      );

      await provider.changePassword(
        currentPassword: 'ancien123',
        newPassword: 'court',
        confirmPassword: 'court',
      );
      expect(
        provider.passwordMessage,
        'Le nouveau mot de passe doit contenir au moins 8 caractères.',
      );

      await provider.changePassword(
        currentPassword: 'ancien123',
        newPassword: 'nouveau123',
        confirmPassword: 'autre12345',
      );
      expect(
        provider.passwordMessage,
        'Les nouveaux mots de passe ne correspondent pas.',
      );
    });

    test('change le mot de passe avec succès', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/organisation/me/profile/password');
        return _json({'message': 'Mot de passe mis à jour.'}, 200);
      });
      final provider = OrganizationProfileProvider(
        OrganizationProfileService(client: client, tokenOverride: 'org-jwt'),
      );

      final success = await provider.changePassword(
        currentPassword: 'ancien123',
        newPassword: 'nouveau123',
        confirmPassword: 'nouveau123',
      );

      expect(success, isTrue);
      expect(provider.passwordMessage, 'Mot de passe mis à jour.');
      expect(provider.passwordMessageIsSuccess, isTrue);
      expect(provider.isChangingPassword, isFalse);
    });
  });
}
