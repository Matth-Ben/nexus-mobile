// Vérifie la table réellement câblée en production (voir la documentation
// de classe de `RacialSpellBadgeCatalog` pour le rationale et les données
// confirmées en base race par race : Tieffelin, Génasi, Elfe (Drow
// uniquement) — Drakéide reste volontairement non câblé).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/racial_spell_badge_catalog.dart';
import 'package:personnages/features/characters/domain/racial_spell_badge_resolver.dart';

void main() {
  test('Tieffelin (race_id = 9), trait "Legs infernal" : badge "Thaumaturgie"'
      ' niveau 1, quelle que soit la lignée (lineage_id indépendant côté '
      'racial_innate_spells)', () {
    expect(
      RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: null,
        traitName: 'Legs infernal',
        characterLevel: 1,
        sheetInnateSpells: const [
          RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 0),
        ],
      ),
      ['Thaumaturgie'],
    );
    expect(
      RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: 32,
        traitName: 'Legs infernal',
        characterLevel: 1,
        sheetInnateSpells: const [
          RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 0),
        ],
      ),
      ['Thaumaturgie'],
    );
  });

  group('Génasi (race_id = 23) — un trait par sous-race', () {
    test('Génasi de l\'air, trait "Se mêler au vent" : badge "Lévitation"'
        ' niveau 1', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Se mêler au vent',
          characterLevel: 1,
        ),
        ['Lévitation'],
      );
    });

    test('Génasi de la terre, trait "Fusionner avec la pierre" : badge '
        '"Passage sans trace" niveau 1', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Fusionner avec la pierre',
          characterLevel: 1,
        ),
        ['Passage sans trace'],
      );
    });

    test('Génasi du feu, trait "Atteindre le brasier" : badge pluriel '
        '"Création de flamme" (niveau 1) puis "Mains brûlantes" (niveau 3), '
        'triés par niveau croissant, UNE FOIS le niveau 3 atteint', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Atteindre le brasier',
          characterLevel: 3,
        ),
        ['Création de flamme', 'Mains brûlantes'],
      );
    });

    test('Génasi du feu niveau 1 ou 2 (correctif ticket #371) : SEUL '
        '"Création de flamme" ressort, "Mains brûlantes" (niveau 3) ne doit '
        'pas apparaître par anticipation', () {
      for (final level in [1, 2]) {
        expect(
          RacialSpellBadgeResolver.resolve(
            raceId: 23,
            lineageId: null,
            traitName: 'Atteindre le brasier',
            characterLevel: level,
          ),
          ['Création de flamme'],
          reason: 'niveau $level',
        );
      }
    });

    test('Génasi de l\'eau, trait "Appeler la vague" : badge pluriel '
        '"Façonnage de l\'eau" (niveau 1) puis "Création ou destruction '
        'd\'eau" (niveau 3), triés par niveau croissant, UNE FOIS le niveau '
        '3 atteint', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Appeler la vague',
          characterLevel: 3,
        ),
        ["Façonnage de l'eau", "Création ou destruction d'eau"],
      );
    });

    test('Génasi de l\'eau niveau 1 ou 2 (correctif ticket #371) : SEUL '
        '"Façonnage de l\'eau" ressort, "Création ou destruction d\'eau" '
        '(niveau 3) ne doit pas apparaître par anticipation', () {
      for (final level in [1, 2]) {
        expect(
          RacialSpellBadgeResolver.resolve(
            raceId: 23,
            lineageId: null,
            traitName: 'Appeler la vague',
            characterLevel: level,
          ),
          ["Façonnage de l'eau"],
          reason: 'niveau $level',
        );
      }
    });

    test('un trait de sous-race ne match pas pour une autre sous-race '
        '(ex. le trait du feu ne renvoie rien pour une requête air)', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Peu importe',
          characterLevel: 20,
        ),
        isNull,
      );
    });
  });

  group('Elfe (race_id = 2) — Drow uniquement', () {
    test('Elfe noir (Drow), trait "Magie féerique drow" : badge pluriel à 3 '
        'sorts "Lueurs dansantes" (niveau 1), "Feu follet" (niveau 3), '
        '"Ténèbres" (niveau 5) — le label affiché joint TOUS les noms '
        '(`spellNames.join`, voir `character_racial_traits_card.dart`), la '
        'troncature visuelle "…" après la largeur disponible reste un '
        "concern du widget (maxLines: 1 / overflow: ellipsis sur "
        '`_RacialTraitSpellBadge`), pas du resolver : on vérifie ici que les '
        '3 noms complets sont bien tous renvoyés, non tronqués, dans l\'ordre '
        'de niveau, UNE FOIS le niveau 5 atteint', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: 5,
        ),
        ['Lueurs dansantes', 'Feu follet', 'Ténèbres'],
      );
    });

    test('Elfe noir (Drow) à chaque palier 1/3/4/5 (correctif ticket #371) : '
        'seuls les sorts déjà acquis à ce niveau ressortent, jamais "Feu '
        'follet" avant le niveau 3 ni "Ténèbres" avant le niveau 5', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: 1,
        ),
        ['Lueurs dansantes'],
      );
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: 3,
        ),
        ['Lueurs dansantes', 'Feu follet'],
      );
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: 4,
        ),
        ['Lueurs dansantes', 'Feu follet'],
      );
    });

    test('Haut-elfe et Elfe des bois : aucun badge (spell_id NULL / aucune '
        'ligne racial_innate_spells en base, voir la documentation de '
        'classe de `RacialSpellBadgeCatalog`)', () {
      for (final traitName in ['Magie féerique', 'Entraînement elfique']) {
        expect(
          RacialSpellBadgeResolver.resolve(
            raceId: 2,
            lineageId: null,
            traitName: traitName,
            characterLevel: 20,
          ),
          isNull,
        );
      }
    });
  });

  test('aucune autre race ne déclenche de badge (Drakéide volontairement '
      'non câblé, voir la documentation de classe de '
      '`RacialSpellBadgeCatalog`)', () {
    for (final raceId in [1, 5, 6]) {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: raceId,
          lineageId: null,
          traitName: 'Peu importe',
          characterLevel: 20,
        ),
        isNull,
      );
    }
  });

  test('Tieffelin : un seul sort au niveau 1, donc non concerné par le '
      'filtrage par niveau (confirmation explicite pour ne pas réintroduire '
      'silencieusement le bug #371 au ticket #384 si un 2e sort est ajouté '
      'un jour)', () {
    expect(
      RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: null,
        traitName: 'Legs infernal',
        characterLevel: 1,
        sheetInnateSpells: const [
          RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 0),
        ],
      ),
      ['Thaumaturgie'],
    );
  });

  group('Tieffelin, ticket Nexus #384', () {
    List<String>? resolve(
      String trait,
      int level, {
      List<RacialSpellBadgeSpellRef> sheetSpells = const [],
    }) => RacialSpellBadgeResolver.resolve(
      raceId: 9,
      lineageId: 40,
      traitName: trait,
      characterLevel: level,
      sheetInnateSpells: sheetSpells,
    );

    const thaumaturgy = RacialSpellBadgeSpellRef(
      name: 'Thaumaturgie',
      characterLevel: 0,
    );
    const rebuke = RacialSpellBadgeSpellRef(
      name: 'Représailles infernales',
      characterLevel: 1,
      fromLineage: true,
    );
    const darkness = RacialSpellBadgeSpellRef(
      name: 'Ténèbres',
      characterLevel: 2,
      fromLineage: true,
    );

    test('2014 « Legs infernal » : sorts réellement présents sur la fiche '
        '(niv. 1 : Thaumaturgie ; niv. 3 : + Représailles infernales ; '
        'niv. 5 : + Ténèbres), jamais Trait de feu', () {
      expect(resolve('Legs infernal', 1, sheetSpells: [thaumaturgy]), [
        'Thaumaturgie',
      ]);
      expect(resolve('Legs infernal', 3, sheetSpells: [rebuke, thaumaturgy]), [
        'Thaumaturgie',
        'Représailles infernales',
      ]);
      expect(
        resolve(
          'Legs infernal',
          5,
          sheetSpells: [darkness, rebuke, thaumaturgy],
        ),
        ['Thaumaturgie', 'Représailles infernales', 'Ténèbres'],
      );
      expect(resolve('Legs infernal', 20), isNull);
    });

    test("2024 « Présence d'outre-monde » : Thaumaturgie", () {
      expect(resolve("Présence d'outre-monde", 1), ['Thaumaturgie']);
      expect(resolve("Présence d'outre-monde", 5), ['Thaumaturgie']);
    });

    test('2024 « Legs fiélon » : sorts du legs réellement présents sur la '
        'fiche, par niveau de sort ; jamais la ligne commune ; aucun badge '
        'sans sort de legs', () {
      expect(resolve('Legs fiélon', 1, sheetSpells: [thaumaturgy]), isNull);
      expect(
        resolve(
          'Legs fiélon',
          5,
          sheetSpells: const [
            thaumaturgy,
            RacialSpellBadgeSpellRef(
              name: 'Immobilisation de personne',
              characterLevel: 2,
              fromLineage: true,
            ),
            RacialSpellBadgeSpellRef(
              name: 'Aspersion empoisonnée',
              characterLevel: 0,
              fromLineage: true,
            ),
            RacialSpellBadgeSpellRef(
              name: 'Rayon empoisonné',
              characterLevel: 1,
              fromLineage: true,
            ),
          ],
        ),
        [
          'Aspersion empoisonnée',
          'Rayon empoisonné',
          'Immobilisation de personne',
        ],
      );
    });

    test('sorts de la fiche ignorés par un trait qui ne les demande pas', () {
      expect(
        resolve(
          "Présence d'outre-monde",
          5,
          sheetSpells: const [
            RacialSpellBadgeSpellRef(
              name: 'Trait de feu',
              characterLevel: 0,
              fromLineage: true,
            ),
          ],
        ),
        ['Thaumaturgie'],
      );
    });
  });

  test('sheetInnateSpellRefs : seuls les sorts innés raciaux, origine '
      'conservée', () {
    final refs = RacialSpellBadgeResolver.sheetInnateSpellRefs(const [
      CharacterSpellEntry(
        id: 1,
        name: 'Thaumaturgie',
        level: 0,
        school: '',
        status: SpellStatus.innate,
        racialInnate: RacialInnateSpellTraits(),
      ),
      CharacterSpellEntry(
        id: 2,
        name: 'Rayon empoisonné',
        level: 1,
        school: '',
        status: SpellStatus.innate,
        racialInnate: RacialInnateSpellTraits(fromLineage: true),
      ),
      CharacterSpellEntry(
        id: 3,
        name: 'Projectile magique',
        level: 1,
        school: '',
        status: SpellStatus.prepared,
        racialInnate: RacialInnateSpellTraits(fromLineage: true),
      ),
      CharacterSpellEntry(
        id: 4,
        name: 'Sort importé',
        level: 1,
        school: '',
        status: SpellStatus.innate,
      ),
    ]);
    expect(
      [for (final ref in refs) ref.name],
      ['Thaumaturgie', 'Rayon empoisonné'],
    );
    expect([for (final ref in refs) ref.fromLineage], [false, true]);
    expect(refs[1].characterLevel, 1);
  });
}
