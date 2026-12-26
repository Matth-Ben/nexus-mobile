import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_annotator.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/racial_spellcasting_ability.dart';

/// Caractéristique d'incantation des sorts innés raciaux (ticket Nexus #384,
/// décisions de Matthias du 25/12/2026) : Charisme en 2014, Int/Sag/Cha au
/// choix avec le legs en 2024.
void main() {
  group('RacialSpellcastingAbility', () {
    test('parseStored : seules int/wis/cha', () {
      expect(RacialSpellcastingAbility.parseStored('wis'), 'wis');
      expect(RacialSpellcastingAbility.parseStored('con'), isNull);
      expect(RacialSpellcastingAbility.parseStored(null), isNull);
      expect(RacialSpellcastingAbility.parseStored(3), isNull);
    });

    test('choiceOptions : union ordonnée des règles à choix', () {
      expect(RacialSpellcastingAbility.choiceOptions(['cha', null]), isEmpty);
      expect(RacialSpellcastingAbility.choiceOptions(['cha', 'cha|int|wis']), [
        'int',
        'wis',
        'cha',
      ]);
    });

    test('effective : valeur stockée prioritaire pour tous les sorts', () {
      expect(
        RacialSpellcastingAbility.effective(
          stored: 'int',
          rule: 'cha',
          characterOffersChoice: true,
          edition: '2024',
        ),
        'int',
      );
    });

    test('effective sans valeur : règle fixe ; à choisir en 2024 si le '
        'personnage a une règle à choix (même pour Thaumaturgie, règle cha) ; '
        'Charisme en 2014', () {
      expect(
        RacialSpellcastingAbility.effective(
          stored: null,
          rule: 'cha',
          characterOffersChoice: false,
          edition: '2024',
        ),
        'cha',
      );
      expect(
        RacialSpellcastingAbility.effective(
          stored: null,
          rule: 'cha',
          characterOffersChoice: true,
          edition: '2024',
        ),
        isNull,
      );
      expect(
        RacialSpellcastingAbility.effective(
          stored: null,
          rule: 'int|wis|cha',
          characterOffersChoice: true,
          edition: '2014',
        ),
        'cha',
      );
    });

    test('needsChoice : 2024, aucune valeur, au moins une option', () {
      expect(
        RacialSpellcastingAbility.needsChoice(
          stored: null,
          options: const ['int', 'wis', 'cha'],
          edition: '2024',
        ),
        isTrue,
      );
      expect(
        RacialSpellcastingAbility.needsChoice(
          stored: 'cha',
          options: const ['int', 'wis', 'cha'],
          edition: '2024',
        ),
        isFalse,
      );
      expect(
        RacialSpellcastingAbility.needsChoice(
          stored: null,
          options: const ['int', 'wis', 'cha'],
          edition: '2014',
        ),
        isFalse,
      );
      expect(
        RacialSpellcastingAbility.needsChoice(
          stored: null,
          options: const [],
          edition: '2024',
        ),
        isFalse,
      );
    });
  });

  group('InnateSpellcasting.compute', () {
    test('DD = 8 + maîtrise + mod., attaque = maîtrise + mod.', () {
      final stats = InnateSpellcasting.compute(
        abilityKey: 'cha',
        abilityScores: const {'cha': 17},
        proficiencyBonus: 3,
      );
      expect(stats.saveDc, 14);
      expect(stats.attackBonus, 6);
    });

    test('score absent : 10 (mod. 0)', () {
      final stats = InnateSpellcasting.compute(
        abilityKey: 'int',
        abilityScores: const {},
        proficiencyBonus: 2,
      );
      expect(stats.saveDc, 10);
    });
  });

  group('RacialInnateSpellTraits.merge', () {
    test('la route la plus large l\'emporte', () {
      const common = RacialInnateSpellTraits(abilityRule: 'cha');
      const lineage = RacialInnateSpellTraits(
        castAtSpellLevel: 2,
        castableWithSlot: true,
        fromLineage: true,
        abilityRule: 'int|wis|cha',
      );
      final merged = common.merge(lineage);
      expect(merged.castAtSpellLevel, 2);
      expect(merged.castableWithSlot, isTrue);
      expect(merged.fromLineage, isTrue);
      expect(merged.abilityRule, 'int|wis|cha');
    });
  });

  group('RacialInnateSpellAnnotator.annotate', () {
    const innate = CharacterSpellEntry(
      id: 1,
      name: 'Thaumaturgie',
      level: 0,
      school: '',
      status: SpellStatus.innate,
    );
    const classSpell = CharacterSpellEntry(
      id: 2,
      name: 'Projectile magique',
      level: 1,
      school: '',
      status: SpellStatus.prepared,
    );

    test('annote seulement les sorts à route innée présents dans la table', () {
      final result = RacialInnateSpellAnnotator.annotate(
        [innate, classSpell],
        traitsBySpellId: const {
          1: RacialInnateSpellTraits(abilityRule: 'cha'),
          2: RacialInnateSpellTraits(abilityRule: 'cha'),
        },
        storedAbility: null,
        edition: '2014',
        abilityScores: const {'cha': 14},
        proficiencyBonus: 2,
      );
      expect(result[0].racialInnate!.spellcasting!.saveDc, 12);
      expect(result[1].racialInnate, isNull);
    });

    test('legs 2024 : lancer avec emplacement gardé en 2024, retiré en 2014 '
        '(ticket Nexus #403), autres données conservées', () {
      const legacy = CharacterSpellEntry(
        id: 3,
        name: 'Représailles infernales',
        level: 1,
        school: '',
        status: SpellStatus.known,
        hasInnateRoute: true,
      );
      RacialInnateSpellTraits traitsFor(String edition) =>
          RacialInnateSpellAnnotator.annotate(
            const [legacy],
            traitsBySpellId: const {
              3: RacialInnateSpellTraits(
                castAtSpellLevel: 2,
                castableWithSlot: true,
                fromLineage: true,
                abilityRule: 'int|wis|cha',
              ),
            },
            storedAbility: 'cha',
            edition: edition,
            abilityScores: const {'cha': 14},
            proficiencyBonus: 2,
          ).single.racialInnate!;

      expect(traitsFor('2024').castableWithSlot, isTrue);
      expect(traitsFor('2014').castableWithSlot, isFalse);
      for (final edition in ['2014', '2024']) {
        final traits = traitsFor(edition);
        expect(traits.castAtSpellLevel, 2);
        expect(traits.fromLineage, isTrue);
        expect(traits.abilityRule, 'int|wis|cha');
        expect(traits.spellcasting!.saveDc, 12);
      }
    });

    test('table vide : liste inchangée', () {
      final spells = [innate];
      expect(
        RacialInnateSpellAnnotator.annotate(
          spells,
          traitsBySpellId: const {},
          storedAbility: null,
          edition: '2024',
          abilityScores: const {},
          proficiencyBonus: 2,
        ),
        same(spells),
      );
    });

    test(
      'copies de la fiche (usages, préparation) : racialInnate conservé',
      () {
        final annotated = innate.copyWithRacialInnate(
          const RacialInnateSpellTraits(castableWithSlot: true),
        );
        expect(
          annotated.copyWithInnateUsesSpent(1).racialInnate!.castableWithSlot,
          isTrue,
        );
        expect(
          annotated.copyWithPendingState(prepared: true).racialInnate,
          isNotNull,
        );
      },
    );
  });
}
