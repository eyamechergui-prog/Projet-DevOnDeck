const int firstNameMaxLength = 50;
const int lastNameMaxLength = 50;
const int titleMaxLength = 100;
const int locationMaxLength = 100;
const int bioMaxLength = 500;

Map<String, String> validatePersonalInfo(Map<String, String> values) {
  final errors = <String, String>{};
  final firstName = (values['firstName'] ?? '').trim();
  final lastName = (values['lastName'] ?? '').trim();
  final title = (values['title'] ?? '').trim();
  final location = (values['location'] ?? '').trim();
  final bio = values['bio'] ?? '';

  if (firstName.isEmpty) {
    errors['firstName'] = 'Le prénom est obligatoire.';
  } else if (firstName.length < 2) {
    errors['firstName'] = 'Le prénom doit contenir au moins 2 caractères.';
  } else if (firstName.length > firstNameMaxLength) {
    errors['firstName'] = 'Le prénom ne doit pas dépasser 50 caractères.';
  }

  if (lastName.isEmpty) {
    errors['lastName'] = 'Le nom est obligatoire.';
  } else if (lastName.length < 2) {
    errors['lastName'] = 'Le nom doit contenir au moins 2 caractères.';
  } else if (lastName.length > lastNameMaxLength) {
    errors['lastName'] = 'Le nom ne doit pas dépasser 50 caractères.';
  }

  if (title.isEmpty) {
    errors['title'] = 'Le titre professionnel est obligatoire.';
  } else if (title.length > titleMaxLength) {
    errors['title'] =
        'Le titre professionnel ne doit pas dépasser 100 caractères.';
  }

  if (location.isEmpty) {
    errors['location'] = 'La localisation est obligatoire.';
  } else if (location.length > locationMaxLength) {
    errors['location'] = 'La localisation ne doit pas dépasser 100 caractères.';
  }

  if (bio.length > bioMaxLength) {
    errors['bio'] = 'La bio ne doit pas dépasser 500 caractères.';
  }

  return errors;
}
