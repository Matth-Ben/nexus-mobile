// Tests unitaires du planificateur de la boucle généralisée "Groupe A"
// (Manœuvres/Tirs arcaniques/Runes/Disciplines élémentaires/Métamagie/
// Infusions) — ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md`
// section 1, `docs/regles-choix-classe-avances.md` section 1.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_feature_choice_loop_planner.dart';
import 'package:personnages/features/character_creation/domain/class_feature_mechanic.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_option.dart';

const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _moine = ClassOption(id: 6, name: 'Moine', description: '', hitDie: 8);
const _ensorceleur = ClassOption(
  id: 2,
  name: 'Ensorceleur',
  description: '',
  hitDie: 6,
);
const _artificier = ClassOption(
  id: 13,
  name: 'Artificier',
  description: '',
  hitDie: 8,
);
const _clerc = ClassOption(id: 3, name: 'Clerc', description: '', hitDie: 8);

const _catalog = ClassCatalog(
  classes: [_guerrier, _moine, _ensorceleur, _artificier, _clerc],
);

const _maitreDeGuerre = SubclassChoiceOption(id: 50, name: 'Maître de guerre');
const _archerArcanique = SubclassChoiceOption(id: 51, name: 'Archer arcanique');
const _chevalierRunique = SubclassChoiceOption(
  id: 52,
  name: 'Chevalier runique',
);
const _champion = SubclassChoiceOption(id: 53, name: 'Champion');
const _voieDesQuatreElements = SubclassChoiceOption(
  id: 60,
  name: 'Voie des quatre éléments',
);

const _subclassCatalog = SubclassChoiceCatalog(
  optionsByClassId: {
    5: [_maitreDeGuerre, _archerArcanique, _chevalierRunique, _champion],
    6: [_voieDesQuatreElements],
  },
  availableFromLevelByClassId: {5: 3, 6: 3},
);

void main() {
  group('ClassFeatureChoiceLoopPlanner.plan', () {
    test('Guerrier Champion (sous-classe sans mécanique du Groupe A) : '
        'aucun élément', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 5,
          subclassId: 53,
          primaryClassLevel: 10,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items, isEmpty);
    });

    test('Guerrier Maître de guerre niveau 7 : 1 élément, quota = 5 '
        '(table[7], jamais un delta)', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 5,
          subclassId: 50,
          primaryClassLevel: 7,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items, hasLength(1));
      final item = items.single;
      expect(item.isPrimary, isTrue);
      expect(item.classId, 5);
      expect(item.className, 'Guerrier');
      expect(item.classLevel, 7);
      expect(item.subclassId, 50);
      expect(item.definition.kind, ClassFeatureMechanicKind.maneuver);
      expect(item.quota, 5);
    });

    test('Guerrier Archer arcanique niveau 3 : quota = 2, subclassId porté '
        '(aptitude de sous-classe)', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 5,
          subclassId: 51,
          primaryClassLevel: 3,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items.single.definition.kind, ClassFeatureMechanicKind.arcaneShot);
      expect(items.single.quota, 2);
      expect(items.single.subclassId, 51);
    });

    test('Guerrier Chevalier runique niveau 18 : quota = 6 (toutes les '
        'runes)', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 5,
          subclassId: 52,
          primaryClassLevel: 18,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items.single.definition.kind, ClassFeatureMechanicKind.rune);
      expect(items.single.quota, 6);
    });

    test('Moine Voie des quatre éléments niveau 11 : quota = 4 '
        '(disciplines élémentaires)', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 6,
          subclassId: 60,
          primaryClassLevel: 11,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(
        items.single.definition.kind,
        ClassFeatureMechanicKind.elementalDiscipline,
      );
      expect(items.single.quota, 4);
    });

    test('Ensorceleur niveau 10 : quota = 3 (Métamagie, table 2014 '
        'uniquement), subclassId toujours null (aptitude de CLASSE)', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 2, primaryClassLevel: 10),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items.single.definition.kind, ClassFeatureMechanicKind.metamagic);
      expect(items.single.quota, 3);
      expect(items.single.subclassId, isNull);
    });

    test(
      'Ensorceleur niveau 2 (seuil 3 pas encore atteint) : aucun élément',
      () {
        final items = ClassFeatureChoiceLoopPlanner.plan(
          draft: const CharacterCreationDraft(classId: 2, primaryClassLevel: 2),
          classCatalog: _catalog,
          anyLevelSubclassCatalog: _subclassCatalog,
        );

        expect(items, isEmpty);
      },
    );

    test('Artificier niveau 6 : quota = 6 (Infusions)', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 13, primaryClassLevel: 6),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items.single.definition.kind, ClassFeatureMechanicKind.infusion);
      expect(items.single.quota, 6);
    });

    test('Clerc (aucune des 6 mécaniques) : aucun élément', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 3, primaryClassLevel: 10),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items, isEmpty);
    });

    test('multiclasse combinant 2 mécaniques du Groupe A : Guerrier Maître '
        'de guerre (classe de départ) + Artificier Infusions (classe '
        'additionnelle) — ordre de build, classe de départ d\'abord', () {
      final items = ClassFeatureChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 5,
          subclassId: 50,
          primaryClassLevel: 7,
          additionalClasses: [ClassLevelEntry(classId: 13, level: 10)],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _subclassCatalog,
      );

      expect(items, hasLength(2));
      expect(items[0].isPrimary, isTrue);
      expect(items[0].definition.kind, ClassFeatureMechanicKind.maneuver);
      expect(items[0].quota, 5);
      expect(items[1].isPrimary, isFalse);
      expect(items[1].additionalIndex, 0);
      expect(items[1].classId, 13);
      expect(items[1].definition.kind, ClassFeatureMechanicKind.infusion);
      expect(items[1].quota, 8);
    });
  });
}
