import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/languages.dart';
import 'package:mobile/utils/language_validators.dart';

void main() {
  group('validateMainLanguages', () {
    test('requires exactly five distinct languages', () {
      expect(
        validateMainLanguages(availableLanguages.take(4).toList()),
        'Sélectionnez exactement 5 langages.',
      );
      expect(
        validateMainLanguages(availableLanguages.take(6).toList()),
        'Sélectionnez exactement 5 langages.',
      );
      expect(
        validateMainLanguages(availableLanguages.take(5).toList()),
        isNull,
      );
      expect(
        validateMainLanguages([
          ...availableLanguages.take(4),
          availableLanguages.first,
        ]),
        'Sélectionnez exactement 5 langages.',
      );
    });
  });
}
