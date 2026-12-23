import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/selected_file.dart';
import 'package:mobile/utils/auth_validators.dart';
import 'package:mobile/utils/jwt_utils.dart';

/// Fabrique un faux JWT (la signature n'est pas vérifiée côté mobile).
String fakeJwt(DateTime expiresAt) {
  String encode(Map<String, dynamic> data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');

  final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
  return '${encode({'alg': 'HS256'})}.${encode({'sub': 'a@b.tn', 'exp': exp})}.signature';
}

void main() {
  group('validateLogin', () {
    test('signale les champs vides', () {
      final errors = validateLogin(email: ' ', password: '');
      expect(errors['email'], 'Veuillez introduire votre email');
      expect(errors['password'], 'Veuillez introduire votre mot de passe');
    });

    test('signale un email invalide', () {
      final errors = validateLogin(email: 'pas-un-email', password: 'x');
      expect(errors['email'], 'Adresse email invalide');
      expect(errors.containsKey('password'), isFalse);
    });

    test('accepte des données correctes', () {
      expect(validateLogin(email: 'a@b.tn', password: 'secret'), isEmpty);
    });
  });

  group('validateDeveloperRegistration', () {
    Map<String, String> validValues() => {
      'email': 'dev@mail.tn',
      'firstName': 'Youssef',
      'lastName': 'Test',
      'password': 'motdepasse',
      'confirmPassword': 'motdepasse',
      'phone': '+216 20 000 000',
      'country': 'Tunisie',
      'location': 'Tunis',
      'headline': 'Développeur Flutter',
      'experienceLevel': 'Junior (0 - 2 ans)',
      'yearsOfExperience': '',
      'githubUrl': '',
      'linkedinUrl': '',
      'portfolioUrl': '',
    };

    test('accepte un formulaire complet', () {
      final errors = validateDeveloperRegistration(
        values: validValues(),
        skills: ['Flutter'],
        avatar: null,
        resume: null,
        acceptTerms: true,
      );
      expect(errors, isEmpty);
    });

    test(
      'refuse des mots de passe différents et des conditions non acceptées',
      () {
        final values = validValues()..['confirmPassword'] = 'autre';
        final errors = validateDeveloperRegistration(
          values: values,
          skills: [],
          avatar: null,
          resume: null,
          acceptTerms: false,
        );
        expect(
          errors['confirmPassword'],
          'Les mots de passe ne correspondent pas.',
        );
        expect(errors['skills'], 'Ajoutez au moins une compétence technique.');
        expect(errors['acceptTerms'], isNotNull);
      },
    );

    test('refuse un mot de passe trop court et une URL invalide', () {
      final values = validValues()
        ..['password'] = 'court'
        ..['confirmPassword'] = 'court'
        ..['githubUrl'] = 'github.com/moi';
      final errors = validateDeveloperRegistration(
        values: values,
        skills: ['Dart'],
        avatar: null,
        resume: null,
        acceptTerms: true,
      );
      expect(errors['password'], 'Minimum 8 caractères requis.');
      expect(errors['githubUrl'], isNotNull);
    });

    test('refuse un CV au mauvais format', () {
      final errors = validateDeveloperRegistration(
        values: validValues(),
        skills: ['Dart'],
        avatar: null,
        resume: const SelectedFile(path: '/x/cv.txt', name: 'cv.txt', size: 10),
        acceptTerms: true,
      );
      expect(errors['resumeFile'], isNotNull);
    });
  });

  group('validateOrganizationRegistration', () {
    test('signale les champs obligatoires manquants', () {
      final errors = validateOrganizationRegistration(
        values: {},
        logo: null,
        acceptTerms: false,
      );
      for (final field in [
        'email',
        'contactFullName',
        'password',
        'confirmPassword',
        'organizationName',
        'phone',
        'address',
        'country',
        'city',
        'description',
        'uniqueIdentifier',
        'sector',
        'acceptTerms',
      ]) {
        expect(errors.containsKey(field), isTrue, reason: field);
      }
    });
  });

  group('mergeSkills', () {
    test('sépare par virgules, retire les doublons et les valeurs vides', () {
      final result = mergeSkills(['Java'], 'React, java, , SQL');
      expect(result, ['Java', 'React', 'SQL']);
    });

    test('ignore une compétence de plus de 40 caractères', () {
      expect(mergeSkills([], 'a' * 41), isEmpty);
    });

    test('limite à 30 compétences', () {
      final many = List.generate(35, (i) => 'skill$i').join(',');
      expect(mergeSkills([], many).length, 30);
    });
  });

  group('isJwtExpired', () {
    test('un token futur n\'est pas expiré', () {
      final token = fakeJwt(DateTime.now().add(const Duration(hours: 1)));
      expect(isJwtExpired(token), isFalse);
    });

    test('un token passé est expiré', () {
      final token = fakeJwt(
        DateTime.now().subtract(const Duration(minutes: 1)),
      );
      expect(isJwtExpired(token), isTrue);
    });

    test('un token illisible est considéré comme expiré', () {
      expect(isJwtExpired('n-importe-quoi'), isTrue);
      expect(isJwtExpired('a.b.c'), isTrue);
    });
  });
}
