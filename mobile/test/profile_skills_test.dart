import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/skills.dart';
import 'package:mobile/utils/skill_validators.dart';

void main() {
  group('normalizeSkill', () {
    test('uses the predefined spelling when the match ignores case', () {
      expect(normalizeSkill('  rEaCt  '), 'React');
    });

    test('collapses spaces and capitalizes custom skill words', () {
      expect(normalizeSkill('  mY   cUSTOM  library '), 'My Custom Library');
    });
  });

  group('validateNewSkill', () {
    test('enforces the 40-character limit', () {
      expect(validateNewSkill('S' * maxSkillLength, []), isNull);
      expect(
        validateNewSkill('S' * (maxSkillLength + 1), []),
        'La compétence ne doit pas dépasser 40 caractères',
      );
    });

    test('rejects duplicates ignoring case', () {
      expect(
        validateNewSkill('rEaCt', ['React']),
        'Cette compétence existe déjà',
      );
    });

    test('allows at most 30 skills', () {
      final skills = List.generate(maxSkills, (index) => 'Skill $index');

      expect(validateNewSkill('New Skill', skills), 'Maximum 30 compétences');
      expect(
        validateNewSkill('New Skill', skills.take(maxSkills - 1).toList()),
        isNull,
      );
    });
  });
}
