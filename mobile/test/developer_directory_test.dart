import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/models/available_developer.dart';
import 'package:mobile/providers/developer_directory_provider.dart';
import 'package:mobile/screens/developer_directory_screen.dart';
import 'package:mobile/services/developer_directory_service.dart';
import 'package:provider/provider.dart';

void main() {
  group('AvailableDeveloper model', () {
    test('parses JSON fields and computes display helpers', () {
      final dev = AvailableDeveloper.fromJson({
        'developerId': 7,
        'firstName': 'Oussema',
        'lastName': 'Rouahi',
        'email': 'oussema@dev.tn',
        'title': 'Développeur Full-Stack',
        'location': 'Tunis',
        'country': 'Tunisie',
        'experienceLevel': 'Confirmé',
        'yearsOfExperience': 3,
        'availability': 'Immédiate',
        'bio': 'Passionné par Flutter et Spring Boot.',
        'allCompetences': ['Flutter', 'Java', 'React'],
      });

      expect(dev.developerId, 7);
      expect(dev.fullName, 'Oussema Rouahi');
      expect(dev.initials, 'OR');
      expect(dev.formattedLocation, 'Tunis, Tunisie');
      expect(dev.allCompetences, ['Flutter', 'Java', 'React']);
    });
  });

  group('DeveloperDirectoryService & Provider', () {
    test('fetches available developers with bearer token', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/organisation/developpeurs');
        expect(request.headers['Authorization'], 'Bearer test-jwt');
        return http.Response(
          jsonEncode([
            {
              'developerId': 1,
              'firstName': 'Yasmine',
              'lastName': 'Khelifi',
              'email': 'yasmine@dev.tn',
              'title': 'Backend Engineer',
              'availability': 'Immédiate',
              'allCompetences': ['Java', 'Spring Boot'],
            },
          ]),
          200,
        );
      });

      final service = DeveloperDirectoryService(
        client: client,
        tokenOverride: 'test-jwt',
      );
      final provider = DeveloperDirectoryProvider(service);

      await provider.loadDevelopers();

      expect(provider.errorMessage, isNull);
      expect(provider.developers, hasLength(1));
      expect(provider.developers.first.fullName, 'Yasmine Khelifi');
    });

    test('sets errorMessage when API returns 403', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'message': 'Accès réservé aux organisations'}),
          403,
        ),
      );

      final provider = DeveloperDirectoryProvider(
        DeveloperDirectoryService(client: client, tokenOverride: 'dev-jwt'),
      );

      await provider.loadDevelopers();

      expect(provider.developers, isEmpty);
      expect(provider.errorMessage, 'Accès réservé aux organisations');
    });
  });

  group('DeveloperDirectoryScreen widget', () {
    testWidgets('renders loaded developers list', (tester) async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode([
            {
              'developerId': 1,
              'firstName': 'Oussema',
              'lastName': 'Rouahi',
              'email': 'oussema@dev.tn',
              'title': 'Développeur Mobile',
              'location': 'Tunis',
              'country': 'Tunisie',
              'availability': 'Immédiate',
              'allCompetences': ['Flutter', 'Dart'],
            },
          ]),
          200,
        ),
      );

      final provider = DeveloperDirectoryProvider(
        DeveloperDirectoryService(client: client, tokenOverride: 'org-jwt'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<DeveloperDirectoryProvider>.value(
            value: provider,
            child: const DeveloperDirectoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Développeurs disponibles'), findsOneWidget);
      expect(find.text('Oussema Rouahi'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
    });
  });
}
