import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/models/developer_search_result.dart';
import 'package:mobile/providers/developer_search_provider.dart';
import 'package:mobile/screens/developer_search_screen.dart';
import 'package:mobile/services/developer_search_service.dart';
import 'package:provider/provider.dart';

void main() {
  group('DeveloperSearchResult model', () {
    test('parses search result with matchedCompetences', () {
      final result = DeveloperSearchResult.fromJson({
        'developerId': 4,
        'firstName': 'Yasmine',
        'lastName': 'Khelifi',
        'email': 'yasmine@dev.tn',
        'title': 'Full-Stack Developer',
        'location': 'Tunis',
        'country': 'Tunisie',
        'competences': ['Java', 'React', 'Flutter'],
        'matchedCompetences': ['Java', 'React'],
      });

      expect(result.fullName, 'Yasmine Khelifi');
      expect(result.formattedLocation, 'Tunis, Tunisie');
      expect(result.matchedCompetences, ['Java', 'React']);
    });
  });

  group('DeveloperSearchService & Provider', () {
    test('passes skills, matchMode, and query parameters to API', () async {
      Uri? capturedUri;

      final client = MockClient((request) async {
        if (request.url.path == '/api/organisation/recherche/competences') {
          return http.Response(jsonEncode(['Flutter', 'Java', 'React']), 200);
        }
        capturedUri = request.url;
        return http.Response(
          jsonEncode([
            {
              'developerId': 2,
              'firstName': 'Karim',
              'lastName': 'Mansour',
              'email': 'karim@dev.tn',
              'title': 'Mobile Developer',
              'competences': ['Flutter', 'Dart'],
              'matchedCompetences': ['Flutter'],
            },
          ]),
          200,
        );
      });

      final service = DeveloperSearchService(
        client: client,
        tokenOverride: 'org-jwt',
      );
      final provider = DeveloperSearchProvider(service);

      await provider.loadSuggestions();
      await provider.addSkillsFromText('Flutter, Dart');
      await provider.setMatchMode('ANY');

      expect(provider.suggestions, ['Flutter', 'Java', 'React']);
      expect(capturedUri?.path, '/api/organisation/recherche/developpeurs');
      expect(capturedUri?.queryParameters['skills'], 'Flutter,Dart');
      expect(capturedUri?.queryParameters['matchMode'], 'ANY');
      expect(provider.results, hasLength(1));
      expect(provider.results.first.fullName, 'Karim Mansour');
    });
  });

  group('DeveloperSearchScreen widget', () {
    testWidgets('displays suggestions, filters and highlighted matches', (
      tester,
    ) async {
      final client = MockClient((request) async {
        if (request.url.path == '/api/organisation/recherche/competences') {
          return http.Response(jsonEncode(['Flutter', 'Java']), 200);
        }
        final skills = request.url.queryParameters['skills'] ?? '';
        if (skills.contains('Flutter')) {
          return http.Response(
            jsonEncode([
              {
                'developerId': 1,
                'firstName': 'Oussema',
                'lastName': 'Rouahi',
                'email': 'oussema@dev.tn',
                'title': 'Mobile & Web Dev',
                'availability': 'Immédiate',
                'competences': ['Flutter', 'Java'],
                'matchedCompetences': ['Flutter'],
              },
            ]),
            200,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      final provider = DeveloperSearchProvider(
        DeveloperSearchService(client: client, tokenOverride: 'org-jwt'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<DeveloperSearchProvider>.value(
            value: provider,
            child: const DeveloperSearchScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recherche par compétences'), findsOneWidget);
      expect(find.text('+ Flutter'), findsOneWidget);

      await tester.tap(find.text('+ Flutter'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Oussema Rouahi'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Oussema Rouahi'), findsOneWidget);
      expect(find.text('1 correspondante(s)'), findsOneWidget);
    });
  });
}
