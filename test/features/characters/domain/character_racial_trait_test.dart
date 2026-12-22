// Tests unitaires de `domain/character_racial_trait.dart` (ticket Project #7
// #373, "Fiche V3" : suivi d'usage limité par repos pour les traits raciaux).
//
// Verrouille le gating par niveau ([isUsableAtLevel]) ET `copyWithUsesRemaining`
// — même rationale que `character_class_feature_test.dart`/
// `character_feat_summary_test.dart` pour les deux autres types à usage
// limité de ce chantier. Les cas "Mains guérisseuses"/"Révélation céleste"
// (Aasimar) reproduisent exactement le seed réel décrit par le ticket.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';

void main() {
  group('isPassive', () {
    test('vrai quand usesMax est nul (immense majorité des traits)', () {
      const trait = CharacterRacialTrait(
        name: 'Vision dans le noir',
        description: 'Vous voyez dans le noir.',
      );

      expect(trait.isPassive, isTrue);
    });

    test('faux quand usesMax est renseigné', () {
      const trait = CharacterRacialTrait(
        name: 'Mains guérisseuses',
        description: 'Vous pouvez soigner.',
        id: 1,
        usesMax: 1,
        restType: 'repos_long',
      );

      expect(trait.isPassive, isFalse);
    });
  });

  group('isUsableAtLevel', () {
    test(
      'faux pour un trait passif, quel que soit le niveau du personnage',
      () {
        const trait = CharacterRacialTrait(
          name: 'Vision dans le noir',
          description: 'Vous voyez dans le noir.',
        );

        expect(trait.isUsableAtLevel(1), isFalse);
        expect(trait.isUsableAtLevel(20), isFalse);
      },
    );

    test(
      '"Mains guérisseuses" (minLevel nul) : utilisable dès le niveau 1',
      () {
        const trait = CharacterRacialTrait(
          name: 'Mains guérisseuses',
          description: 'Vous pouvez soigner.',
          id: 1,
          usesMax: 1,
          restType: 'repos_long',
        );

        expect(trait.isUsableAtLevel(1), isTrue);
        expect(trait.isUsableAtLevel(20), isTrue);
      },
    );

    test(
      '"Révélation céleste" (minLevel 3) : PAS utilisable aux niveaux 1 et 2 '
      '— aucun compteur ne doit être exposé avant ce niveau',
      () {
        const trait = CharacterRacialTrait(
          name: 'Révélation céleste',
          description: 'À partir du niveau 3...',
          id: 2,
          usesMax: 1,
          restType: 'repos_long',
          minLevel: 3,
        );

        expect(trait.isUsableAtLevel(1), isFalse);
        expect(trait.isUsableAtLevel(2), isFalse);
      },
    );

    test(
      '"Révélation céleste" (minLevel 3) : utilisable à partir du niveau 3',
      () {
        const trait = CharacterRacialTrait(
          name: 'Révélation céleste',
          description: 'À partir du niveau 3...',
          id: 2,
          usesMax: 1,
          restType: 'repos_long',
          minLevel: 3,
        );

        expect(trait.isUsableAtLevel(3), isTrue);
        expect(trait.isUsableAtLevel(20), isTrue);
      },
    );
  });

  group('copyWithUsesRemaining', () {
    test('ne change que le compteur, tous les autres champs sont préservés à '
        "l'identique (y compris minLevel)", () {
      const original = CharacterRacialTrait(
        name: 'Révélation céleste',
        description: 'À partir du niveau 3...',
        id: 2,
        usesMax: 1,
        usesRemaining: 1,
        restType: 'repos_long',
        minLevel: 3,
      );

      final copy = original.copyWithUsesRemaining(0);

      expect(copy.usesRemaining, 0);
      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.description, original.description);
      expect(copy.usesMax, original.usesMax);
      expect(copy.restType, original.restType);
      expect(copy.minLevel, original.minLevel);
    });

    test('sur un trait passif (usesMax/restType/minLevel nuls) : les null '
        'restent null, seul le compteur change', () {
      const original = CharacterRacialTrait(
        name: 'Vision dans le noir',
        description: 'Vous voyez dans le noir.',
      );

      final copy = original.copyWithUsesRemaining(5);

      expect(copy.usesRemaining, 5);
      expect(copy.usesMax, isNull);
      expect(copy.restType, isNull);
      expect(copy.minLevel, isNull);
    });
  });
}
