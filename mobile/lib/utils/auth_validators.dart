import '../config/register_options.dart';
import '../models/selected_file.dart';

/// Validations des formulaires de connexion et d'inscription.
/// Elles reprennent celles de la version web et du backend ; chaque fonction
/// renvoie une Map {nomDuChamp: messageDErreur} (vide = tout est correct).

final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

bool isValidEmail(String value) => _emailPattern.hasMatch(value.trim());

/// Une URL facultative est valide si elle est vide ou en http(s).
bool isValidOptionalUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return true;

  final uri = Uri.tryParse(trimmed);
  if (uri == null || uri.host.isEmpty) return false;
  return uri.scheme == 'http' || uri.scheme == 'https';
}

bool isValidImageFile(SelectedFile? file) {
  if (file == null) return true;
  const allowed = ['.png', '.jpg', '.jpeg', '.webp'];
  return allowed.contains(file.extension) && file.size <= maxImageSize;
}

bool isValidResumeFile(SelectedFile? file) {
  if (file == null) return true;
  const allowed = ['.pdf', '.doc', '.docx'];
  return allowed.contains(file.extension) && file.size <= maxResumeSize;
}

/// Ajoute à [existing] les compétences écrites dans [rawText]
/// (séparées par des virgules). Règles du backend : 40 caractères max
/// par compétence, 30 au total, pas de doublon.
List<String> mergeSkills(List<String> existing, String rawText) {
  final merged = [...existing];
  final seen = existing.map((skill) => skill.toLowerCase()).toSet();

  for (final part in rawText.split(',')) {
    final skill = part.trim();
    if (skill.isEmpty || skill.length > 40 || merged.length >= 30) continue;
    if (seen.add(skill.toLowerCase())) {
      merged.add(skill);
    }
  }
  return merged;
}

Map<String, String> validateLogin({
  required String email,
  required String password,
}) {
  final errors = <String, String>{};

  if (email.trim().isEmpty) {
    errors['email'] = 'Veuillez introduire votre email';
  } else if (!isValidEmail(email)) {
    errors['email'] = 'Adresse email invalide';
  }

  if (password.trim().isEmpty) {
    errors['password'] = 'Veuillez introduire votre mot de passe';
  }

  return errors;
}

/// Vérifie le mot de passe et sa confirmation (communs aux deux inscriptions).
void _validatePasswords(
  Map<String, String> values,
  Map<String, String> errors,
) {
  final password = values['password'] ?? '';
  final confirmPassword = values['confirmPassword'] ?? '';

  if (password.isEmpty) {
    errors['password'] = 'Le mot de passe est obligatoire.';
  } else if (password.length < 8) {
    errors['password'] = 'Minimum 8 caractères requis.';
  }

  if (confirmPassword.isEmpty) {
    errors['confirmPassword'] = 'Veuillez confirmer le mot de passe.';
  } else if (password != confirmPassword) {
    errors['confirmPassword'] = 'Les mots de passe ne correspondent pas.';
  }
}

/// Ajoute une erreur si la valeur est vide.
void _requireValue(
  Map<String, String> values,
  Map<String, String> errors,
  String field,
  String message,
) {
  if ((values[field] ?? '').trim().isEmpty) {
    errors[field] = message;
  }
}

Map<String, String> validateDeveloperRegistration({
  required Map<String, String> values,
  required List<String> skills,
  required SelectedFile? avatar,
  required SelectedFile? resume,
  required bool acceptTerms,
}) {
  final errors = <String, String>{};

  final email = values['email'] ?? '';
  if (email.trim().isEmpty) {
    errors['email'] = "L'adresse email est obligatoire.";
  } else if (!isValidEmail(email)) {
    errors['email'] = 'Adresse email invalide.';
  }

  _requireValue(values, errors, 'firstName', 'Le prénom est obligatoire.');
  _requireValue(values, errors, 'lastName', 'Le nom est obligatoire.');
  _validatePasswords(values, errors);
  _requireValue(
    values,
    errors,
    'phone',
    'Le numéro de téléphone est obligatoire.',
  );
  _requireValue(values, errors, 'country', 'Le pays est obligatoire.');
  _requireValue(
    values,
    errors,
    'location',
    "La ville ou l'adresse est obligatoire.",
  );
  _requireValue(
    values,
    errors,
    'headline',
    'Le titre du profil est obligatoire.',
  );
  _requireValue(
    values,
    errors,
    'experienceLevel',
    "Le niveau d'expérience est obligatoire.",
  );

  final years = (values['yearsOfExperience'] ?? '').trim();
  if (years.isNotEmpty) {
    final parsed = int.tryParse(years);
    if (parsed == null || parsed < 0 || parsed > 70) {
      errors['yearsOfExperience'] = 'Valeur entre 0 et 70.';
    }
  }

  if (skills.isEmpty) {
    errors['skills'] = 'Ajoutez au moins une compétence technique.';
  }

  if (!isValidOptionalUrl(values['githubUrl'] ?? '')) {
    errors['githubUrl'] =
        'URL GitHub invalide (ex: https://github.com/username).';
  }
  if (!isValidOptionalUrl(values['linkedinUrl'] ?? '')) {
    errors['linkedinUrl'] =
        'URL LinkedIn invalide (ex: https://linkedin.com/in/username).';
  }
  if (!isValidOptionalUrl(values['portfolioUrl'] ?? '')) {
    errors['portfolioUrl'] =
        'URL Portfolio invalide (ex: https://mon-site.dev).';
  }

  if (!isValidImageFile(avatar)) {
    errors['avatar'] = 'Image PNG, JPG ou WEBP uniquement (max 5 Mo).';
  }
  if (!isValidResumeFile(resume)) {
    errors['resumeFile'] =
        'CV au format PDF, DOC ou DOCX uniquement (max 10 Mo).';
  }

  if (!acceptTerms) {
    errors['acceptTerms'] = "Vous devez accepter les conditions d'utilisation.";
  }

  return errors;
}

Map<String, String> validateOrganizationRegistration({
  required Map<String, String> values,
  required SelectedFile? logo,
  required bool acceptTerms,
}) {
  final errors = <String, String>{};

  final email = values['email'] ?? '';
  if (email.trim().isEmpty) {
    errors['email'] = "L'email professionnel est obligatoire.";
  } else if (!isValidEmail(email)) {
    errors['email'] = 'Adresse email invalide.';
  }

  _requireValue(
    values,
    errors,
    'contactFullName',
    'Le nom et prénom du responsable sont obligatoires.',
  );
  _validatePasswords(values, errors);
  _requireValue(
    values,
    errors,
    'organizationName',
    "Le nom de l'organisation est obligatoire.",
  );

  if (!isValidOptionalUrl(values['website'] ?? '')) {
    errors['website'] = 'URL invalide (ex: https://entreprise.tn).';
  }

  _requireValue(values, errors, 'phone', 'Le téléphone est obligatoire.');
  _requireValue(values, errors, 'address', "L'adresse est obligatoire.");
  _requireValue(values, errors, 'country', 'Le pays est obligatoire.');
  _requireValue(
    values,
    errors,
    'city',
    'La ville ou le gouvernorat est obligatoire.',
  );
  _requireValue(
    values,
    errors,
    'description',
    "La description de l'organisation est obligatoire.",
  );
  _requireValue(
    values,
    errors,
    'uniqueIdentifier',
    "L'identifiant unique (RC / RNE / MF) est obligatoire.",
  );
  _requireValue(
    values,
    errors,
    'sector',
    "Le secteur d'activité est obligatoire.",
  );

  if (!isValidImageFile(logo)) {
    errors['logo'] = 'Image PNG, JPG ou WEBP uniquement (max 5 Mo).';
  }

  if (!acceptTerms) {
    errors['acceptTerms'] = "Vous devez accepter les conditions d'utilisation.";
  }

  return errors;
}
