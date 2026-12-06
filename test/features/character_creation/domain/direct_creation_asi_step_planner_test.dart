// Tests unitaires du planificateur des cartes "Dons & augmentations" —
// ticket Project #7 PR 3/6 (`docs/spec-creation-niveau-n.md` section 4,
// `docs/regles-creation-niveau-n.md` section 4).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_asi_step_planner.dart';

const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _roublard = ClassOption(
  id: 9,
  name: 'Roublard',
  description: '',
  hitDie: 8,
);

const _catalog = ClassCatalog(classes: [_guerrier, _roublard]);

void main() {
  group('DirectCreationAsiStepPlanner.plan', () {
    test('mono-classe niveau 1 : aucune carte (cas majoritaire)', () {
      const draft = CharacterCreationDraft(
        classId: 5,
        primaryClassLevel: 1,
        totalLevel: 1,
      );
      expect(
        DirectCreationAsiStepPlanner.plan(draft: draft, classCatalog: _catalog),
        isEmpty,
      );
    });

    test(
      'mono-classe niveau 3 : toujours aucune carte (sous le 1er seuil)',
      () {
        const draft = CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 3,
          totalLevel: 3,
        );
        expect(
          DirectCreationAsiStepPlanner.plan(
            draft: draft,
            classCatalog: _catalog,
          ),
          isEmpty,
        );
      },
    );

    test(
      'mono-classe niveau 10 : 2 cartes (seuils 4 et 8), ordre croissant',
      () {
        const draft = CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 10,
          totalLevel: 10,
        );
        final items = DirectCreationAsiStepPlanner.plan(
          draft: draft,
          classCatalog: _catalog,
        );

        expect(items, hasLength(2));
        expect(items[0].classId, 5);
        expect(items[0].className, 'Guerrier');
        expect(items[0].classLevel, 4);
        expect(items[0].cardKey, '5:4');
        expect(items[1].classLevel, 8);
        expect(items[1].cardKey, '5:8');
      },
    );

    test('mono-classe niveau 20 : 5 cartes (table complète)', () {
      const draft = CharacterCreationDraft(
        classId: 5,
        primaryClassLevel: 20,
        totalLevel: 20,
      );
      final items = DirectCreationAsiStepPlanner.plan(
        draft: draft,
        classCatalog: _catalog,
      );

      expect(items.map((item) => item.classLevel), [4, 8, 12, 16, 19]);
    });

    test('Guerrier 10 (départ) / Roublard 5 (additionnelle) : classe de départ '
        "d'abord, puis l'additionnelle — jamais fusionné entre classes", () {
      const draft = CharacterCreationDraft(
        classId: 5,
        primaryClassLevel: 10,
        totalLevel: 15,
        additionalClasses: [ClassLevelEntry(classId: 9, level: 5)],
      );
      final items = DirectCreationAsiStepPlanner.plan(
        draft: draft,
        classCatalog: _catalog,
      );

      // Guerrier niveau 10 -> seuils 4, 8 ; Roublard niveau 5 -> seuil 4.
      expect(items, hasLength(3));
      expect(items[0].className, 'Guerrier');
      expect(items[0].classLevel, 4);
      expect(items[1].className, 'Guerrier');
      expect(items[1].classLevel, 8);
      expect(items[2].className, 'Roublard');
      expect(items[2].classLevel, 4);
      // Clés distinctes même avec le même seuil (4) pour les deux classes.
      expect(items[1].cardKey, isNot(items[2].cardKey));
    });

    test('Guerrier 3 / Roublard 2 : aucune carte (aucun seuil atteint)', () {
      const draft = CharacterCreationDraft(
        classId: 5,
        primaryClassLevel: 3,
        totalLevel: 5,
        additionalClasses: [ClassLevelEntry(classId: 9, level: 2)],
      );
      expect(
        DirectCreationAsiStepPlanner.plan(draft: draft, classCatalog: _catalog),
        isEmpty,
      );
    });

    test('classe absente du catalogue : repli "Classe #id"', () {
      const draft = CharacterCreationDraft(
        classId: 42,
        primaryClassLevel: 4,
        totalLevel: 4,
      );
      final items = DirectCreationAsiStepPlanner.plan(
        draft: draft,
        classCatalog: _catalog,
      );

      expect(items, hasLength(1));
      expect(items.single.className, 'Classe #42');
    });
  });
}
