import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/profile_validators.dart';

Map<String, String> validValues() => {
  'firstName': 'Ada',
  'lastName': 'Lovelace',
  'title': 'Developer',
  'location': 'Paris',
  'bio': '',
};

void main() {
  group('validatePersonalInfo', () {
    test('requires a first name and enforces its minimum and maximum', () {
      final values = validValues();
      values['firstName'] = '';
      expect(
        validatePersonalInfo(values)['firstName'],
        'Le prénom est obligatoire.',
      );

      values['firstName'] = 'A';
      expect(
        validatePersonalInfo(values)['firstName'],
        'Le prénom doit contenir au moins 2 caractères.',
      );

      values['firstName'] = 'A' * 51;
      expect(
        validatePersonalInfo(values)['firstName'],
        'Le prénom ne doit pas dépasser 50 caractères.',
      );
    });

    test('requires a last name and enforces its minimum and maximum', () {
      final values = validValues();
      values['lastName'] = '';
      expect(
        validatePersonalInfo(values)['lastName'],
        'Le nom est obligatoire.',
      );

      values['lastName'] = 'B';
      expect(
        validatePersonalInfo(values)['lastName'],
        'Le nom doit contenir au moins 2 caractères.',
      );

      values['lastName'] = 'B' * 51;
      expect(
        validatePersonalInfo(values)['lastName'],
        'Le nom ne doit pas dépasser 50 caractères.',
      );
    });

    test('requires a title and enforces its maximum', () {
      final values = validValues();
      values['title'] = '';
      expect(
        validatePersonalInfo(values)['title'],
        'Le titre professionnel est obligatoire.',
      );

      values['title'] = 'T' * 101;
      expect(
        validatePersonalInfo(values)['title'],
        'Le titre professionnel ne doit pas dépasser 100 caractères.',
      );
    });

    test('requires a location and enforces its maximum', () {
      final values = validValues();
      values['location'] = '';
      expect(
        validatePersonalInfo(values)['location'],
        'La localisation est obligatoire.',
      );

      values['location'] = 'L' * 101;
      expect(
        validatePersonalInfo(values)['location'],
        'La localisation ne doit pas dépasser 100 caractères.',
      );
    });

    test('allows an empty bio but rejects more than 500 characters', () {
      final values = validValues();
      expect(validatePersonalInfo(values), isEmpty);

      values['bio'] = 'B' * 501;
      expect(
        validatePersonalInfo(values)['bio'],
        'La bio ne doit pas dépasser 500 caractères.',
      );
    });

    test('accepts values within all limits', () {
      final values = validValues()
        ..['firstName'] = 'A' * firstNameMaxLength
        ..['lastName'] = 'B' * lastNameMaxLength
        ..['title'] = 'T' * titleMaxLength
        ..['location'] = 'L' * locationMaxLength
        ..['bio'] = 'C' * bioMaxLength;

      expect(validatePersonalInfo(values), isEmpty);
    });
  });
}
