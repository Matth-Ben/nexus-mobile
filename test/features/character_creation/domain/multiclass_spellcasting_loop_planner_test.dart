// Tests unitaires du planificateur de la boucle généralisée "Sorts" —
// ticket Project #7 PR 2/6 (`docs/spec-creation-niveau-n.md` sections 5-6,
// `docs/regles-creation-niveau-n.md` sections 5-6).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/multiclass_spellcasting_loop_planner.dart';

const _clerc = ClassOption(id: 3, name: 'Clerc', description: '', hitDie: 8);
const _magicien = ClassOption(
  id: 1,
  name: 'Magicien',
  description: '',
  hitDie: 6,
);
const _ensorceleur = ClassOption(
  id: 6,
  name: 'Ensorceleur',
  description: '',
  hitDie: 6,
);
const _occultiste = ClassOption(
  id: 7,
  name: 'Occultiste',
  description: '',
  hitDie: 8,
);
const _paladin = ClassOption(
  id: 4,
  name: 'Paladin',
  description: '',
  hitDie: 10,
);
const _rodeur = ClassOption(id: 8, name: 'Rôdeur', description: '', hitDie: 10);
const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _artificier = ClassOption(
  id: 13,
  name: 'Artificier',
  description: '',
  hitDie: 8,
);
const _barde = ClassOption(id: 2, name: 'Barde', description: '', hitDie: 8);

const _catalog = ClassCatalog(
  classes: [
    _clerc,
    _magicien,
    _ensorceleur,
    _occultiste,
    _paladin,
    _rodeur,
    _guerrier,
    _artificier,
    _barde,
  ],
);

void main() {
  group('MulticlassSpellcastingLoopPlanner.plan', () {
    test('Guerrier mono-classe (non lanceur) : aucun lanceur, aucun '
        'Occultiste', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 5, primaryClassLevel: 5),
        classCatalog: _catalog,
        finalAbilityScores: const {},
      );

      expect(loop.casters, isEmpty);
      expect(loop.warlock, isNull);
    });

    test('Ensorceleur mono-classe niveau 5 ("connu") : quotas = tables '
        'SpellsKnownProgression niveau 5, isPreparedCaster == false', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 6, primaryClassLevel: 5),
        classCatalog: _catalog,
        finalAbilityScores: const {},
      );

      expect(loop.casters, hasLength(1));
      final item = loop.casters.single;
      expect(item.className, 'Ensorceleur');
      expect(item.isPreparedCaster, isFalse);
      expect(item.cantripQuota, 5); // cantripsKnownByLevel['Ensorceleur'][5]
      expect(item.spellQuota, 6); // spellsKnownByLevel['Ensorceleur'][5]
      expect(item.maxCastableSpellLevel, 3); // _fullCasterSlots[5]
    });

    test('Clerc mono-classe niveau 5 ("préparé") : quota de sorts = '
        'niveau + modificateur de Sagesse, isPreparedCaster == true', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 3, primaryClassLevel: 5),
        classCatalog: _catalog,
        finalAbilityScores: const {'wis': 16}, // modificateur +3
      );

      expect(loop.casters, hasLength(1));
      final item = loop.casters.single;
      expect(item.isPreparedCaster, isTrue);
      expect(item.cantripQuota, 4); // cantripsKnownByLevel['Clerc'][5]
      expect(item.spellQuota, 8); // niveau 5 + modificateur +3
      expect(item.maxCastableSpellLevel, 3);
    });

    test('Magicien mono-classe niveau 5 : traité comme "connu" (grimoire), '
        'PAS "préparé" — décision du chef de projet du 04/12/2026', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 1, primaryClassLevel: 5),
        classCatalog: _catalog,
        finalAbilityScores: const {'int': 10},
      );

      expect(loop.casters, hasLength(1));
      final item = loop.casters.single;
      expect(item.isPreparedCaster, isFalse);
      expect(item.cantripQuota, 4); // cantripsKnownByLevel['Magicien'][5]
      expect(item.spellQuota, 14); // spellsKnownByLevel['Magicien'][5]
    });

    test('Paladin mono-classe niveau 1 : RAW aucun cantrip, aucun sort avant '
        'le niveau 2 — jamais d\'itération vide dans la boucle', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 4, primaryClassLevel: 1),
        classCatalog: _catalog,
        finalAbilityScores: const {'cha': 18}, // modificateur +4
      );

      // Garde-fou RAW (voir le rapport de tâche) : sans ce garde-fou,
      // `PreparedSpellsLimit.limitFor` planchait à 1 malgré 0 emplacement de
      // sort au niveau 1 pour un demi-lanceur.
      expect(loop.casters, isEmpty);
    });

    test('Paladin 1 / Magicien 1 (multiclasse) : le Paladin, demi-lanceur '
        'RAW sans aucun sort à SON PROPRE niveau 1, ne doit PAS obtenir un '
        'quota de sorts préparables simplement parce que le Magicien '
        'contribue des emplacements au niveau combiné — régression du '
        'garde-fou qui comparait à tort au niveau castable PARTAGÉ plutôt '
        'qu\'au niveau castable STANDALONE du Paladin seul', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 4, // Paladin, classe de départ
          primaryClassLevel: 1,
          additionalClasses: const [ClassLevelEntry(classId: 1, level: 1)],
        ),
        classCatalog: _catalog,
        finalAbilityScores: const {'cha': 18, 'int': 10}, // Paladin mod +4
      );

      // Niveau de lanceur combiné = 1 (Magicien, complet) + 1~/2=0 (Paladin,
      // demi) = 1 -> le niveau castable PARTAGÉ est donc >= 1 (non nul),
      // c'est précisément ce qui faisait échouer l'ancien garde-fou RAW-faux
      // pour le Paladin : son propre niveau 1 n'a RAW aucun emplacement de
      // sort (demi-lanceur, `_halfCasterSlots[1]` = tout à zéro).
      final paladinEntries = loop.casters.where(
        (item) => item.className == 'Paladin',
      );
      expect(
        paladinEntries,
        isEmpty,
        reason:
            'le Paladin niveau 1 ne doit RAW proposer ni cantrip ni sort '
            'préparable, même multiclassé avec un lanceur qui contribue des '
            'emplacements au niveau combiné — même comportement que mono-'
            'classe (voir le test "Paladin mono-classe niveau 1" ci-dessus)',
      );

      // Le Magicien reste intact : son propre quota "connu" (pas affecté par
      // ce garde-fou, réservé aux lanceurs "préparés") et le niveau castable
      // PARTAGÉ (RAW doc section 5.1, intentionnellement inchangé par ce
      // correctif) restent corrects.
      final magicien = loop.casters.singleWhere(
        (item) => item.className == 'Magicien',
      );
      expect(magicien.isPreparedCaster, isFalse);
      expect(magicien.maxCastableSpellLevel, 1);
    });

    test('Artificier 1 / Barde 1 (multiclasse, demi-lanceur "préparé" '
        'DIFFÉRENT du Paladin déjà couvert ci-dessus + lanceur complet '
        '"connu") : généralise le garde-fou RAW niveau 1 à une autre classe '
        'que celle précédemment testée (Paladin/Magicien) — qa-testeur, '
        'ticket Project #7 PR 2/6', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 13, // Artificier, classe de départ
          primaryClassLevel: 1,
          additionalClasses: const [ClassLevelEntry(classId: 2, level: 1)],
        ),
        classCatalog: _catalog,
        finalAbilityScores: const {'int': 14, 'cha': 10}, // Artificier +2
      );

      // Niveau de lanceur combiné = 1 (Barde, complet) + 1~/2=0 (Artificier,
      // demi) = 1 -> niveau castable PARTAGÉ non nul, exactement la même
      // structure que la régression Paladin/Magicien déjà corrigée, mais
      // avec une PAIRE DE CLASSES DIFFÉRENTE (demi-lanceur "préparé" !=
      // Paladin, lanceur complet "connu" != Magicien) : si le garde-fou
      // n'était pas généralisé (ex. codé en dur pour "Paladin" plutôt que
      // pour tout lanceur demi/"préparé"), ce cas resterait RAW-faux.
      final artificier = loop.casters.singleWhere(
        (item) => item.className == 'Artificier',
      );
      expect(artificier.isPreparedCaster, isTrue);
      // Cantrips CONNUS de l'Artificier à son propre niveau 1 : RAW réel (2,
      // table dédiée `SpellsKnownProgression`, indépendante des emplacements
      // de sorts) — PAS affecté par ce garde-fou (qui ne porte que sur les
      // sorts "préparés", jamais les cantrips).
      expect(artificier.cantripQuota, 2);
      // Sorts "préparables" de niveau >= 1 : DOIT rester à 0 malgré le
      // niveau castable PARTAGÉ non nul, exactement comme pour le Paladin —
      // l'Artificier n'a RAW (table simplifiée Paladin/Rôdeur, D41) aucun
      // emplacement de sort à SON PROPRE niveau 1.
      expect(
        artificier.spellQuota,
        0,
        reason:
            'comme le Paladin, l\'Artificier demi-lanceur niveau 1 ne doit '
            'RAW proposer aucun sort préparable, même multiclassé avec un '
            'lanceur complet qui contribue des emplacements au niveau '
            'combiné',
      );

      // Le Barde reste intact : lanceur "connu", jamais concerné par ce
      // garde-fou, quotas pris directement dans la table à SON PROPRE
      // niveau 1.
      final barde = loop.casters.singleWhere(
        (item) => item.className == 'Barde',
      );
      expect(barde.isPreparedCaster, isFalse);
      expect(barde.cantripQuota, 2); // cantripsKnownByLevel['Barde'][1]
      expect(barde.spellQuota, 4); // spellsKnownByLevel['Barde'][1]
      expect(barde.maxCastableSpellLevel, 1); // niveau combiné partagé
      expect(artificier.maxCastableSpellLevel, 1); // même valeur, partagée
    });

    test('Paladin mono-classe niveau 5 : quota = moitié du niveau (arrondi '
        'inférieur) + modificateur de Charisme', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 4, primaryClassLevel: 5),
        classCatalog: _catalog,
        finalAbilityScores: const {'cha': 18}, // modificateur +4
      );

      expect(loop.casters, hasLength(1));
      final item = loop.casters.single;
      expect(item.isPreparedCaster, isTrue);
      expect(item.cantripQuota, 0); // Paladin n'a RAW aucun cantrip
      expect(item.spellQuota, 6); // 5~/2=2 + 4
      expect(item.maxCastableSpellLevel, 2); // _halfCasterSlots[5]
    });

    test('Paladin 3 / Rôdeur 3 (multiclasse, 2 demi-lanceurs) : niveau de '
        'lanceur combiné = 3 (addition PUIS division, décision du '
        '09/10/2026), PARTAGÉ entre les deux itérations', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 4,
          primaryClassLevel: 3,
          additionalClasses: const [ClassLevelEntry(classId: 8, level: 3)],
        ),
        classCatalog: _catalog,
        finalAbilityScores: const {'cha': 14, 'wis': 14}, // +2 chacun
      );

      expect(loop.casters, hasLength(2));
      // Niveau de lanceur combiné = 0 (complet) + (3+3)~/2 (demi) = 3 ->
      // table DES LANCEURS COMPLETS au niveau 3 ([4, 2, 0...], RAW doc
      // section 5.2) -> niveau de sort max castable = 2, PARTAGÉ par les
      // deux itérations (jamais recalculé séparément depuis la table
      // "demi-lanceur autonome" de chacun, qui donnerait 1 chacun — RAW
      // faux dès 2 lanceurs "non-pacte" ou plus, voir RAW doc section 5.1).
      for (final item in loop.casters) {
        expect(item.maxCastableSpellLevel, 2);
      }
      final paladin = loop.casters.firstWhere((c) => c.className == 'Paladin');
      final rodeur = loop.casters.firstWhere((c) => c.className == 'Rôdeur');
      expect(paladin.isPreparedCaster, isTrue);
      expect(paladin.spellQuota, 3); // 3~/2=1 + 2
      expect(rodeur.isPreparedCaster, isFalse); // Rôdeur = "connu"
      expect(rodeur.spellQuota, 3); // spellsKnownByLevel['Rôdeur'][3]
      expect(rodeur.cantripQuota, 0); // Rôdeur n'a RAW aucun cantrip
    });

    test('Occultiste TOUJOURS séparé, même multiclassé avec un autre '
        'lanceur : jamais dans `casters`, jamais dans le calcul combiné', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 6,
          primaryClassLevel: 3,
          additionalClasses: const [ClassLevelEntry(classId: 7, level: 3)],
        ),
        classCatalog: _catalog,
        finalAbilityScores: const {'cha': 10},
      );

      expect(loop.casters, hasLength(1));
      expect(loop.casters.single.className, 'Ensorceleur');
      // Niveau combiné = SEULEMENT Ensorceleur (3), l'Occultiste n'entre
      // jamais dans ce calcul (RAW doc section 5.1).
      expect(
        loop.casters.single.maxCastableSpellLevel,
        2,
      ); // _fullCasterSlots[3]

      expect(loop.warlock, isNotNull);
      expect(loop.warlock!.classId, 7);
      expect(loop.warlock!.classLevel, 3);
      expect(
        loop.warlock!.cantripQuota,
        2,
      ); // cantripsKnownByLevel['Occultiste'][3]
      expect(
        loop.warlock!.spellQuota,
        4,
      ); // spellsKnownByLevel['Occultiste'][3]
      expect(
        loop.warlock!.maxCastableSpellLevel,
        2,
      ); // pactMagicFor(3).slotLevel
      expect(loop.warlock!.showPactChoice, isTrue); // niveau >= 3
    });

    test('Occultiste niveau 2 : pas encore de faveur de pacte '
        '(showPactChoice == false)', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: const CharacterCreationDraft(classId: 7, primaryClassLevel: 2),
        classCatalog: _catalog,
        finalAbilityScores: const {'cha': 10},
      );

      expect(loop.warlock!.showPactChoice, isFalse);
    });

    test('classe additionnelle : isPrimary == false, additionalIndex '
        'correct', () {
      final loop = MulticlassSpellcastingLoopPlanner.plan(
        draft: CharacterCreationDraft(
          classId: 5, // Guerrier, non lanceur, classe de départ
          primaryClassLevel: 2,
          additionalClasses: const [ClassLevelEntry(classId: 6, level: 3)],
        ),
        classCatalog: _catalog,
        finalAbilityScores: const {},
      );

      expect(loop.casters, hasLength(1));
      expect(loop.casters.single.isPrimary, isFalse);
      expect(loop.casters.single.additionalIndex, 0);
      expect(loop.casters.single.classId, 6);
    });
  });
}
