// Tests unitaires du planificateur de la boucle généralisée "Sous-classe"/
// "Choix nommé" — ticket Project #7 PR 2/6 (`docs/spec-creation-niveau-n.md`
// section 3, `docs/regles-creation-niveau-n.md` section 3).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_choice_rules.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/multiclass_choice_loop_planner.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_option.dart';

const _clerc = ClassOption(id: 3, name: 'Clerc', description: '', hitDie: 8);
const _magicien = ClassOption(
  id: 1,
  name: 'Magicien',
  description: '',
  hitDie: 6,
);
const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _rodeur = ClassOption(id: 8, name: 'Rôdeur', description: '', hitDie: 10);
const _roublard = ClassOption(
  id: 9,
  name: 'Roublard',
  description: '',
  hitDie: 8,
);

const _catalog = ClassCatalog(
  classes: [_clerc, _magicien, _guerrier, _rodeur, _roublard],
);

const _domaineVie = SubclassChoiceOption(id: 31, name: 'Domaine de la Vie');
const _ecoleEvocation = SubclassChoiceOption(id: 11, name: 'École Évocation');

/// Catalogue "any level" : Clerc (seuil 1), Magicien (seuil 2), Guerrier
/// (seuil 3) — Rôdeur et Roublard n'ont volontairement pas de sous-classe
/// portée ici (non concernés), pour vérifier que l'absence de seuil
/// n'est jamais traitée comme "concerné".
const _anyLevelCatalog = SubclassChoiceCatalog(
  optionsByClassId: {
    3: [_domaineVie],
    1: [_ecoleEvocation],
    5: [],
  },
  availableFromLevelByClassId: {3: 1, 1: 2, 5: 3},
);

void main() {
  group('MulticlassChoiceLoopPlanner.plan', () {
    test('mono-classe niveau 1, Clerc déjà résolu (subclassId non nul) : '
        'aucun élément en attente', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 3,
          subclassId: 31,
          primaryClassLevel: 1,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, isEmpty);
    });

    test('mono-classe niveau 1, Guerrier (choix nommé déjà résolu à l\'étape '
        '"Classe") : jamais de choix nommé en attente pour la classe de '
        'départ', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 5,
          classFeatureChoiceValue: 'Combat à deux armes',
          primaryClassLevel: 1,
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, isEmpty);
    });

    test('classe de départ Magicien (seuil 2) niveau 5, sous-classe pas '
        'encore choisie : 1 élément en attente, isPrimary', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 1, primaryClassLevel: 5),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, hasLength(1));
      expect(items.single.isPrimary, isTrue);
      expect(items.single.additionalIndex, isNull);
      expect(items.single.classId, 1);
      expect(items.single.className, 'Magicien');
      expect(items.single.classLevel, 5);
      expect(items.single.kind, MulticlassChoiceKind.subclass);
      expect(items.single.subclassOptions.single.name, 'École Évocation');
    });

    test('classe de départ Magicien niveau 1 (seuil 2 pas encore atteint) : '
        'aucun élément en attente', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 1, primaryClassLevel: 1),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, isEmpty);
    });

    test('classe additionnelle Clerc (seuil 1, TOUJOURS atteint) sans '
        'sous-classe choisie : en attente, même si le seuil est 1 — '
        'jamais résolue par le mécanisme historique (classe de départ '
        'uniquement)', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 5,
          // Classe de départ déjà entièrement résolue (choix nommé ET
          // sous-classe, celle-ci bien que Guerrier ait aussi un seuil 3
          // dans `_anyLevelCatalog` pour les autres cas de ce fichier) :
          // seule la classe ADDITIONNELLE (Clerc) doit produire un élément.
          classFeatureChoiceValue: 'Combat à deux armes',
          subclassId: 999,
          primaryClassLevel: 3,
          additionalClasses: const [ClassLevelEntry(classId: 3, level: 2)],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, hasLength(1));
      expect(items.single.isPrimary, isFalse);
      expect(items.single.additionalIndex, 0);
      expect(items.single.classId, 3);
      expect(items.single.kind, MulticlassChoiceKind.subclass);
    });

    test('classe additionnelle Guerrier niveau 2 (seuil sous-classe 3, pas '
        'encore atteint) mais choix nommé jamais résolu : SEUL le choix '
        'nommé est en attente', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 3,
          subclassId: 31,
          primaryClassLevel: 2,
          additionalClasses: const [ClassLevelEntry(classId: 5, level: 2)],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, hasLength(1));
      expect(items.single.kind, MulticlassChoiceKind.namedChoice);
      expect(items.single.namedChoiceKind, ClassChoiceKind.fightingStyle);
      expect(items.single.isPrimary, isFalse);
      expect(items.single.additionalIndex, 0);
      expect(items.single.classLevel, 2);
    });

    test('classe additionnelle Guerrier niveau 3 (seuil sous-classe atteint) '
        'ET choix nommé jamais résolu : 2 éléments en attente pour CETTE '
        'classe (sous-classe PUIS choix nommé, ordre de construction)', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 3,
          subclassId: 31,
          primaryClassLevel: 2,
          additionalClasses: const [ClassLevelEntry(classId: 5, level: 3)],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, hasLength(2));
      expect(items[0].kind, MulticlassChoiceKind.subclass);
      expect(items[1].kind, MulticlassChoiceKind.namedChoice);
      expect(items[0].additionalIndex, 0);
      expect(items[1].additionalIndex, 0);
    });

    test('classe additionnelle déjà entièrement résolue (sous-classe ET '
        'choix nommé) : aucun élément en attente pour elle', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 3,
          subclassId: 31,
          primaryClassLevel: 2,
          additionalClasses: const [
            ClassLevelEntry(
              classId: 5,
              level: 3,
              subclassId: 999,
              classFeatureChoiceValue: 'Combat à deux armes',
            ),
          ],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, isEmpty);
    });

    test('classe sans seuil dans le catalogue "any level" (Rôdeur ici, non '
        'concerné par une sous-classe dans ce catalogue de test) : jamais '
        'de sous-classe en attente quel que soit le niveau, mais le choix '
        'nommé (Ennemi juré) reste en attente', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 3,
          subclassId: 31,
          primaryClassLevel: 2,
          additionalClasses: const [ClassLevelEntry(classId: 8, level: 5)],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, hasLength(1));
      expect(items.single.kind, MulticlassChoiceKind.namedChoice);
      expect(items.single.namedChoiceKind, ClassChoiceKind.favoredEnemy);
    });

    test('classe additionnelle Roublard (Expertise) : HORS PÉRIMÈTRE, '
        "jamais d'élément en attente (ni sous-classe ni choix nommé) — voir "
        'la doc de classe du planificateur', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 3,
          subclassId: 31,
          primaryClassLevel: 2,
          additionalClasses: const [ClassLevelEntry(classId: 9, level: 3)],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, isEmpty);
    });

    test('build multiclasse complet : classe de départ EN ATTENTE (Magicien '
        'niveau 5) puis plusieurs classes additionnelles, dans l\'ordre de '
        'additionalClasses — le Guerrier additionnel niveau 3 produit DEUX '
        'éléments (sous-classe ET choix nommé, tous deux en attente)', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 1,
          primaryClassLevel: 5,
          additionalClasses: const [
            ClassLevelEntry(classId: 5, level: 3),
            ClassLevelEntry(classId: 3, level: 1),
          ],
        ),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, hasLength(4));
      expect(items[0].isPrimary, isTrue);
      expect(items[0].className, 'Magicien');
      expect(items[0].kind, MulticlassChoiceKind.subclass);
      expect(items[1].isPrimary, isFalse);
      expect(items[1].additionalIndex, 0);
      expect(items[1].className, 'Guerrier');
      expect(items[1].kind, MulticlassChoiceKind.subclass);
      expect(items[2].isPrimary, isFalse);
      expect(items[2].additionalIndex, 0);
      expect(items[2].className, 'Guerrier');
      expect(items[2].kind, MulticlassChoiceKind.namedChoice);
      expect(items[3].isPrimary, isFalse);
      expect(items[3].additionalIndex, 1);
      expect(items[3].className, 'Clerc');
      expect(items[3].kind, MulticlassChoiceKind.subclass);
    });

    test('aucune classe de départ (classId == null, défensif) : jamais de '
        'crash, aucun élément en attente pour elle', () {
      final items = MulticlassChoiceLoopPlanner.plan(
        draft: const CharacterCreationDraft(),
        classCatalog: _catalog,
        anyLevelSubclassCatalog: _anyLevelCatalog,
      );

      expect(items, isEmpty);
    });
  });
}
