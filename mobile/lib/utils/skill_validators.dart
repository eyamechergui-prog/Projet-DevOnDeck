import '../config/skills.dart';

String normalizeSkill(String value) {
  final trimmedValue = value.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (trimmedValue.isEmpty) return '';

  for (final skill in predefinedSkills) {
    if (skill.toLowerCase() == trimmedValue.toLowerCase()) {
      return skill;
    }
  }

  return trimmedValue
      .split(' ')
      .map(
        (word) => '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

String? validateNewSkill(String skill, List<String> currentSkills) {
  if (skill.isEmpty) {
    return 'Veuillez saisir une compétence';
  }
  if (skill.length > maxSkillLength) {
    return 'La compétence ne doit pas dépasser 40 caractères';
  }
  if (currentSkills.any(
    (currentSkill) => currentSkill.toLowerCase() == skill.toLowerCase(),
  )) {
    return 'Cette compétence existe déjà';
  }
  if (currentSkills.length >= maxSkills) {
    return 'Maximum 30 compétences';
  }

  return null;
}
