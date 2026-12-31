import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/proficiency_token_title_formatter.dart';

void main() {
  group('ProficiencyTokenTitleFormatter.titleFor', () {
    const expectedByToken = {
      'courantes': 'Armes courantes',
      'martiales': 'Armes de guerre',
      'légère': 'Armures légères',
      'intermédiaire': 'Armures intermédiaires',
      'lourde': 'Armures lourdes',
      'boucliers': 'Boucliers',
      'intermédiaire (non métallique)':
          'Armures intermédiaires (non métalliques)',
      'boucliers (non métalliques)': 'Boucliers (non métalliques)',
    };

    for (final entry in expectedByToken.entries) {
      test('${entry.key} -> ${entry.value}', () {
        expect(ProficiencyTokenTitleFormatter.titleFor(entry.key), entry.value);
      });
    }

    test('insensible à la casse pour le vocabulaire connu', () {
      expect(
        ProficiencyTokenTitleFormatter.titleFor('MARTIALES'),
        'Armes de guerre',
      );
    });

    test('token déjà spécifique : première lettre en majuscule (accents '
        'conservés, jamais le nom d\'un objet résolu)', () {
      expect(ProficiencyTokenTitleFormatter.titleFor('dagues'), 'Dagues');
      expect(
        ProficiencyTokenTitleFormatter.titleFor('épées courtes'),
        'Épées courtes',
      );
      expect(ProficiencyTokenTitleFormatter.titleFor(''), '');
    });
  });
}
