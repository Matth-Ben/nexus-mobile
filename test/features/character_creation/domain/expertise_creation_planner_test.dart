// Tests unitaires du planificateur de l'écran fusionné "Expertise" (Groupe
// C) — ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section
// 3, `docs/regles-choix-classe-avances.md` Groupe C.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/expertise_creation_planner.dart';

const _roublard = ClassOption(
  id: 9,
  name: 'Roublard',
  description: '',
  hitDie: 8,
);
const _barde = ClassOption(id: 4, name: 'Barde', description: '', hitDie: 8);
const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);

const _catalog = ClassCatalog(classes: [_roublard, _barde, _guerrier]);

void main() {
  group('ExpertiseCreationPlanner.plan', () {
    test('Roublard niveau 5 (seuil 6 pas encore atteint) : quota nul', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(classId: 9, primaryClassLevel: 5),
        classCatalog: _catalog,
        allProficientSkillNames: const ['Discrétion', 'Perception'],
      );

      expect(plan.quota, 0);
      expect(plan.allowsThievesToolsSubstitution, isFalse);
    });

    test('Roublard niveau 6 : quota = 2, substitution outils de voleur '
        'proposée, pool = compétences déjà maîtrisées moins celles déjà '
        'promues au niveau 1', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 9,
          primaryClassLevel: 6,
          expertiseSkillChoices: ['Discrétion'],
        ),
        classCatalog: _catalog,
        allProficientSkillNames: const [
          'Discrétion',
          'Perception',
          'Escamotage',
        ],
      );

      expect(plan.quota, 2);
      expect(plan.allowsThievesToolsSubstitution, isTrue);
      expect(plan.roguishClassLevel, 6);
      expect(plan.candidateSkillNames, ['Perception', 'Escamotage']);
    });

    test('Barde niveau 3 : quota = 2, jamais de substitution outils de '
        'voleur (RAW : Barde non concerné)', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(classId: 4, primaryClassLevel: 3),
        classCatalog: _catalog,
        allProficientSkillNames: const ['Représentation', 'Persuasion'],
      );

      expect(plan.quota, 2);
      expect(plan.allowsThievesToolsSubstitution, isFalse);
      expect(plan.bardClassLevel, 3);
    });

    test('Barde niveau 10 : quota = 4 (2 + 2, cumulatif)', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(classId: 4, primaryClassLevel: 10),
        classCatalog: _catalog,
        allProficientSkillNames: const [
          'Représentation',
          'Persuasion',
          'Intimidation',
          'Histoire',
        ],
      );

      expect(plan.quota, 4);
    });

    test('multiclasse Roublard 6 / Barde 10 : quota combiné = 6 (2 + 4), '
        'MÊME pool global partagé entre les deux classes', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(
          classId: 9,
          primaryClassLevel: 6,
          additionalClasses: [ClassLevelEntry(classId: 4, level: 10)],
        ),
        classCatalog: _catalog,
        allProficientSkillNames: const [
          'Discrétion',
          'Perception',
          'Escamotage',
          'Représentation',
          'Persuasion',
          'Intimidation',
        ],
      );

      expect(plan.quota, 6);
      expect(plan.allowsThievesToolsSubstitution, isTrue);
      expect(plan.roguishClassLevel, 6);
      expect(plan.bardClassLevel, 10);
      expect(plan.candidateSkillNames, hasLength(6));
    });

    test('quota plafonné au nombre de candidats réellement disponibles '
        '(garde défensive, même principe que le niveau 1)', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(classId: 9, primaryClassLevel: 6),
        classCatalog: _catalog,
        allProficientSkillNames: const ['Discrétion'],
      );

      // 1 compétence candidate + 1 substitution outils de voleur = 2
      // emplacements disponibles, quota RAW = 2 : atteint exactement.
      expect(plan.quota, 2);
    });

    test('Guerrier (aucun déclenchement Expertise) : quota nul', () {
      final plan = ExpertiseCreationPlanner.plan(
        draft: const CharacterCreationDraft(classId: 5, primaryClassLevel: 20),
        classCatalog: _catalog,
        allProficientSkillNames: const ['Athlétisme'],
      );

      expect(plan.quota, 0);
    });
  });
}
