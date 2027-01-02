// Tests unitaires de `domain/innate_spell_usage.dart` : règles d'usage d'un
// sort inné de niveau >= 1 (sans emplacement, une fois par repos long).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/innate_spell_usage.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';

CharacterSpellEntry _spell({
  int level = 2,
  SpellStatus status = SpellStatus.innate,
  int innateUsesSpent = 0,
}) => CharacterSpellEntry(
  id: 1,
  name: 'Test',
  level: level,
  school: '',
  status: status,
  innateUsesSpent: innateUsesSpent,
);

void main() {
  test('un usage par repos long', () {
    expect(InnateSpellUsage.usesPerLongRest, 1);
  });

  group('isLimited', () {
    test("statut 'inné' et niveau >= 1 : oui, du niveau 1 au niveau 9", () {
      for (var level = 1; level <= 9; level++) {
        expect(InnateSpellUsage.isLimited(_spell(level: level)), isTrue);
      }
    });

    test('sort mineur inné (niveau 0) : non, à volonté', () {
      expect(InnateSpellUsage.isLimited(_spell(level: 0)), isFalse);
    });

    test('tout autre statut : non, même avec un compteur renseigné', () {
      for (final status in [SpellStatus.known, SpellStatus.prepared]) {
        expect(
          InnateSpellUsage.isLimited(
            _spell(status: status, innateUsesSpent: 1),
          ),
          isFalse,
          reason: status.value,
        );
      }
    });

    test("sort accordé par une sous-classe dont la ligne en base est 'inné' "
        "(présenté 'préparé') : non, circuit ordinaire", () {
      const granted = CharacterSpellEntry(
        id: 1,
        name: 'Test',
        level: 2,
        school: '',
        status: SpellStatus.prepared,
        storedStatus: SpellStatus.innate,
        grantSource: SpellGrantSource.domain,
      );
      expect(InnateSpellUsage.isLimited(granted), isFalse);
    });

    group('D43 (docs/dette-technique.md) — sort à double route (inné ET '
        'connu/préparé)', () {
      test('hasInnateRoute vrai explicitement, status ordinaire, niveau >= '
          '1 : oui, la route innée reste indépendante du statut affiché', () {
        for (final status in [SpellStatus.known, SpellStatus.prepared]) {
          final dualRoute = CharacterSpellEntry(
            id: 1,
            name: 'Test',
            level: 2,
            school: '',
            status: status,
            hasInnateRoute: true,
          );
          expect(
            InnateSpellUsage.isLimited(dualRoute),
            isTrue,
            reason: status.value,
          );
        }
      });

      test('hasInnateRoute vrai mais niveau 0 (cantrip double route) : non, '
          'à volonté sur les deux routes', () {
        const dualCantrip = CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 0,
          school: '',
          status: SpellStatus.known,
          hasInnateRoute: true,
        );
        expect(InnateSpellUsage.isLimited(dualCantrip), isFalse);
      });

      test('hasInnateRoute vrai mais sort accordé par une sous-classe '
          '(grantSource non nul, D44 hors périmètre) : non, le circuit '
          'ordinaire prime toujours', () {
        const grantedDualRoute = CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 2,
          school: '',
          status: SpellStatus.prepared,
          hasInnateRoute: true,
          grantSource: SpellGrantSource.domain,
        );
        expect(InnateSpellUsage.isLimited(grantedDualRoute), isFalse);
      });

      test('hasInnateRoute explicitement faux pour un sort ordinaire : non, '
          'comportement par défaut inchangé', () {
        const ordinaryOnly = CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 2,
          school: '',
          status: SpellStatus.known,
          hasInnateRoute: false,
        );
        expect(InnateSpellUsage.isLimited(ordinaryOnly), isFalse);
      });

      test('non renseigné (défaut du constructeur) : retombe sur status == '
          "inné, exactement l'ancien comportement (mappeurs qui ne "
          'connaissent pas encore ce champ, ex. shared_character_mapper)', () {
        final innateOnly = CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 2,
          school: '',
          status: SpellStatus.innate,
        );
        expect(innateOnly.hasInnateRoute, isTrue);
        expect(InnateSpellUsage.isLimited(innateOnly), isTrue);

        final ordinary = CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 2,
          school: '',
          status: SpellStatus.known,
        );
        expect(ordinary.hasInnateRoute, isFalse);
        expect(InnateSpellUsage.isLimited(ordinary), isFalse);
      });
    });
  });

  group('usesRemaining / hasUseAvailable', () {
    test('aucun usage dépensé (défaut) : 1 restant, disponible', () {
      expect(InnateSpellUsage.usesRemaining(_spell()), 1);
      expect(InnateSpellUsage.hasUseAvailable(_spell()), isTrue);
    });

    test('un usage dépensé : 0 restant, épuisé', () {
      final spent = _spell(innateUsesSpent: 1);
      expect(InnateSpellUsage.usesRemaining(spent), 0);
      expect(InnateSpellUsage.hasUseAvailable(spent), isFalse);
    });

    test('valeur stockée supérieure à la fréquence (aucune borne haute en '
        'base) : 0 restant, jamais négatif', () {
      expect(InnateSpellUsage.usesRemaining(_spell(innateUsesSpent: 7)), 0);
    });

    test('valeur négative (impossible en base, contrainte check) : bornée à '
        'la fréquence', () {
      expect(InnateSpellUsage.usesRemaining(_spell(innateUsesSpent: -3)), 1);
    });
  });

  group('usageLabel', () {
    test('disponible : « 1 / 1 · repos long » (point médian U+00B7)', () {
      expect(InnateSpellUsage.usageLabel(_spell()), '1 / 1 \u00B7 repos long');
    });

    test('épuisé : « 0 / 1 · repos long »', () {
      expect(
        InnateSpellUsage.usageLabel(_spell(innateUsesSpent: 1)),
        '0 / 1 \u00B7 repos long',
      );
    });
  });

  test('copyWithInnateUsesSpent ne change que le compteur', () {
    const original = CharacterSpellEntry(
      id: 9,
      name: 'Ténèbres',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.innate,
      castingTime: '1 action',
      range: '18 m',
      components: {'verbal': true},
      duration: '10 minutes',
      concentration: true,
      description: 'd',
      isPersisted: false,
      storedStatus: SpellStatus.innate,
      requiresPreparation: false,
    );
    final copy = original.copyWithInnateUsesSpent(1);
    expect(copy.innateUsesSpent, 1);
    expect(copy.id, 9);
    expect(copy.name, 'Ténèbres');
    expect(copy.level, 2);
    expect(copy.school, 'Évocation');
    expect(copy.status, SpellStatus.innate);
    expect(copy.castingTime, '1 action');
    expect(copy.range, '18 m');
    expect(copy.components, {'verbal': true});
    expect(copy.duration, '10 minutes');
    expect(copy.concentration, isTrue);
    expect(copy.description, 'd');
    expect(copy.grantSource, isNull);
    expect(copy.isPersisted, isFalse);
    expect(copy.storedStatus, SpellStatus.innate);
    expect(copy.requiresPreparation, isFalse);
  });

  test('copyWithInnateUsesSpent préserve hasInnateRoute explicite (D43), '
      'même quand status est ordinaire — sans quoi le repli par défaut du '
      'constructeur (status == inné) l\'aurait effacé', () {
    const dualRoute = CharacterSpellEntry(
      id: 9,
      name: 'Thaumaturgie',
      level: 0,
      school: 'Évocation',
      status: SpellStatus.known,
      hasInnateRoute: true,
    );
    final copy = dualRoute.copyWithInnateUsesSpent(1);
    expect(copy.hasInnateRoute, isTrue);
    expect(copy.status, SpellStatus.known);
    expect(copy.innateUsesSpent, 1);
  });

  group('hasDualRoute (panneau « Infos » et carte « Sorts prêts »)', () {
    const slot = CharacterSpellSlot(level: 1, total: 2, used: 0);
    const spent = CharacterSpellSlot(level: 1, total: 2, used: 2);
    const pact = CharacterSpellSlot(level: 1, total: 1, used: 0, isPact: true);

    CharacterSpellEntry spell(
      SpellStatus status, {
      int level = 1,
      bool hasInnateRoute = true,
      bool legacy = false,
      SpellGrantSource? grantSource,
    }) => CharacterSpellEntry(
      id: 1,
      name: 'Test',
      level: level,
      school: '',
      status: status,
      hasInnateRoute: hasInnateRoute,
      grantSource: grantSource,
      racialInnate: RacialInnateSpellTraits(castableWithSlot: legacy),
    );

    test('sort à double route (D43) : oui, avec ou sans emplacement', () {
      for (final slots in [
        [slot],
        [spent],
        const <CharacterSpellSlot>[],
      ]) {
        for (final status in [SpellStatus.known, SpellStatus.prepared]) {
          expect(InnateSpellUsage.hasDualRoute(spell(status), slots), isTrue);
        }
      }
    });

    test('seulement inné, Legs fiélon 2024 : oui dès qu’il a un emplacement de '
        'son niveau, épuisé ou non, pacte compris', () {
      final legacy = spell(SpellStatus.innate, legacy: true);
      expect(InnateSpellUsage.hasDualRoute(legacy, [slot]), isTrue);
      expect(InnateSpellUsage.hasDualRoute(legacy, [spent]), isTrue);
      expect(InnateSpellUsage.hasDualRoute(legacy, [pact]), isTrue);
      expect(InnateSpellUsage.hasDualRoute(legacy, const []), isFalse);
    });

    test('seulement inné, sans route « emplacement » : non', () {
      expect(
        InnateSpellUsage.hasDualRoute(spell(SpellStatus.innate), [slot]),
        isFalse,
      );
    });

    test('sans route innée, mineur, ou accordé par une sous-classe : non', () {
      for (final entry in [
        spell(SpellStatus.prepared, hasInnateRoute: false),
        spell(SpellStatus.known, level: 0),
        spell(SpellStatus.prepared, grantSource: SpellGrantSource.domain),
      ]) {
        expect(InnateSpellUsage.hasDualRoute(entry, [slot]), isFalse);
      }
    });
  });

  group(
    'isKeptPreparedByInnateRoute / awaitsPreparation (ticket Nexus #403)',
    () {
      CharacterSpellEntry spell(
        SpellStatus status, {
        bool hasInnateRoute = true,
        RacialInnateSpellTraits? racialInnate = const RacialInnateSpellTraits(
          castableWithSlot: true,
        ),
      }) => CharacterSpellEntry(
        id: 1,
        name: 'Test',
        level: 1,
        school: '',
        status: status,
        hasInnateRoute: hasInnateRoute,
        racialInnate: racialInnate,
      );

      test('legs 2024 : toujours préparé quel que soit le statut de classe, '
          "n'attend jamais de préparation", () {
        for (final status in SpellStatus.values) {
          final entry = spell(status);
          expect(InnateSpellUsage.isKeptPreparedByInnateRoute(entry), isTrue);
          expect(InnateSpellUsage.awaitsPreparation(entry), isFalse);
        }
      });

      test('connu, non préparé, sans legs 2024 (route innée ordinaire, sans '
          'données raciales, ou sans route innée) : attend sa préparation', () {
        for (final entry in [
          spell(
            SpellStatus.known,
            racialInnate: const RacialInnateSpellTraits(),
          ),
          spell(SpellStatus.known, racialInnate: null),
          spell(SpellStatus.known, hasInnateRoute: false),
        ]) {
          expect(InnateSpellUsage.isKeptPreparedByInnateRoute(entry), isFalse);
          expect(InnateSpellUsage.awaitsPreparation(entry), isTrue);
        }
      });
    },
  );
}
