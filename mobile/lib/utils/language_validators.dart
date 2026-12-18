import '../config/languages.dart';

String? validateMainLanguages(List<String> languages) {
  if (languages.length != maxMainLanguages ||
      languages.toSet().length != maxMainLanguages) {
    return 'Sélectionnez exactement $maxMainLanguages langages.';
  }

  return null;
}
