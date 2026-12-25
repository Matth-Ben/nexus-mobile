// Tests de `RacialSpellBadgeResolver` — voir aussi
// `racial_spell_badge_catalog_test.dart` pour la table réellement câblée en
// production (Tieffelin uniquement, voir sa documentation de classe). Les
// cas pluriels/troncature ci-dessous utilisent des [rules] injectées
// (fixture à 2+ sorts, type Tieffelin illustratif) plutôt que la vraie table
// — voir le rapport de la tâche qui a introduit ce fichier.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/racial_spell_badge_catalog.dart';
import 'package:personnages/features/characters/domain/racial_spell_badge_resolver.dart';

void main() {
  const tieffelinLikeRules = [
    RacialSpellBadgeRule(
      raceId: 9,
      traitName: 'Legs infernal',
      spells: [
        RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 1),
      ],
    ),
    RacialSpellBadgeRule(
      raceId: 9,
      lineageId: 32,
      traitName: 'Legs infernal',
      spells: [
        RacialSpellBadgeSpellRef(
          name: 'Représailles infernales',
          characterLevel: 3,
        ),
        RacialSpellBadgeSpellRef(name: 'Ténèbres', characterLevel: 5),
      ],
    ),
  ];

  test('race hors univers fini (ex. Humain) : aucune règle ne matche, '
      'repli silencieux', () {
    final result = RacialSpellBadgeResolver.resolve(
      raceId: 1,
      lineageId: null,
      traitName: "N'importe quel trait",
      characterLevel: 20,
      rules: tieffelinLikeRules,
    );

    expect(result, isNull);
  });

  test('raceId nul (race personnalisée) : repli silencieux', () {
    final result = RacialSpellBadgeResolver.resolve(
      raceId: null,
      lineageId: null,
      traitName: 'Legs infernal',
      characterLevel: 20,
      rules: tieffelinLikeRules,
    );

    expect(result, isNull);
  });

  test('nom de trait qui ne correspond à aucune règle de cette race : '
      'repli silencieux (jamais de badge posé sur le mauvais trait)', () {
    final result = RacialSpellBadgeResolver.resolve(
      raceId: 9,
      lineageId: null,
      traitName: 'Vision dans le noir',
      characterLevel: 20,
      rules: tieffelinLikeRules,
    );

    expect(result, isNull);
  });

  test('singulier : race/trait reconnus, lignée non choisie (ou non '
      'concernée) -> un seul sort (le badge appelant doit utiliser "Sort : "'
      ' au singulier)', () {
    final result = RacialSpellBadgeResolver.resolve(
      raceId: 9,
      lineageId: null,
      traitName: 'Legs infernal',
      characterLevel: 1,
      rules: tieffelinLikeRules,
    );

    expect(result, ['Thaumaturgie']);
  });

  test('comparaison insensible à la casse/aux espaces du nom de trait', () {
    final result = RacialSpellBadgeResolver.resolve(
      raceId: 9,
      lineageId: null,
      traitName: '  LEGS INFERNAL  ',
      characterLevel: 1,
      rules: tieffelinLikeRules,
    );

    expect(result, ['Thaumaturgie']);
  });

  test('pluriel : lignée choisie correspondant à une règle supplémentaire -> '
      'les sorts des 2 règles fusionnés, triés par niveau de personnage '
      'croissant (cas Tieffelin : 1/3/5), UNE FOIS le niveau 5 atteint', () {
    final result = RacialSpellBadgeResolver.resolve(
      raceId: 9,
      lineageId: 32,
      traitName: 'Legs infernal',
      characterLevel: 5,
      rules: tieffelinLikeRules,
    );

    expect(result, ['Thaumaturgie', 'Représailles infernales', 'Ténèbres']);
  });

  test(
    'lignée choisie qui NE correspond à AUCUNE règle de lignée précise : '
    'seuls les sorts indépendants de la lignée (lineageId nul) ressortent',
    () {
      final result = RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: 999,
        traitName: 'Legs infernal',
        characterLevel: 20,
        rules: tieffelinLikeRules,
      );

      expect(result, ['Thaumaturgie']);
    },
  );

  group('filtrage par characterLevel (correctif ticket #371 — '
      'characterLevel ne servait avant QUE de clé de tri, jamais à '
      'exclure un sort pas encore acquis)', () {
    test('un sort à un niveau ultérieur (ex. 3/5) n\'est pas encore inclus '
        'à un niveau de personnage inférieur', () {
      final result = RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: 32,
        traitName: 'Legs infernal',
        characterLevel: 2,
        rules: tieffelinLikeRules,
      );

      expect(result, ['Thaumaturgie']);
    });

    test('inclut progressivement les sorts au fur et à mesure que le '
        'niveau de personnage augmente (paliers 1/3/5)', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 9,
          lineageId: 32,
          traitName: 'Legs infernal',
          characterLevel: 1,
          rules: tieffelinLikeRules,
        ),
        ['Thaumaturgie'],
      );
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 9,
          lineageId: 32,
          traitName: 'Legs infernal',
          characterLevel: 3,
          rules: tieffelinLikeRules,
        ),
        ['Thaumaturgie', 'Représailles infernales'],
      );
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 9,
          lineageId: 32,
          traitName: 'Legs infernal',
          characterLevel: 5,
          rules: tieffelinLikeRules,
        ),
        ['Thaumaturgie', 'Représailles infernales', 'Ténèbres'],
      );
    });

    test('si le filtrage par niveau ne laisse plus aucun sort, le '
        'comportement doit être identique au cas "aucun rattachement '
        'trouvé" (null, jamais un badge vide)', () {
      const highLevelOnlyRules = [
        RacialSpellBadgeRule(
          raceId: 9,
          traitName: 'Legs infernal',
          spells: [
            RacialSpellBadgeSpellRef(name: 'Ténèbres', characterLevel: 5),
          ],
        ),
      ];

      final result = RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: null,
        traitName: 'Legs infernal',
        characterLevel: 1,
        rules: highLevelOnlyRules,
      );

      expect(result, isNull);
    });

    test('Génasi du feu (table réellement câblée en prod, race_id 23, trait '
        '"Atteindre le brasier") : niveau 1 ou 2 -> SEUL "Création de '
        'flamme", jamais "Mains brûlantes" (niveau 3) par anticipation', () {
      for (final level in [1, 2]) {
        final result = RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Atteindre le brasier',
          characterLevel: level,
          rules: RacialSpellBadgeCatalog.rules,
        );

        expect(result, ['Création de flamme'], reason: 'niveau $level');
      }
    });

    test('Génasi du feu (table réellement câblée en prod) : niveau 3 et '
        'au-delà -> badge pluriel avec les 2 sorts', () {
      for (final level in [3, 4, 20]) {
        final result = RacialSpellBadgeResolver.resolve(
          raceId: 23,
          lineageId: null,
          traitName: 'Atteindre le brasier',
          characterLevel: level,
          rules: RacialSpellBadgeCatalog.rules,
        );

        expect(result, [
          'Création de flamme',
          'Mains brûlantes',
        ], reason: 'niveau $level');
      }
    });

    test('Elfe noir (Drow, table réellement câblée en prod, race_id 2, '
        'trait "Magie féerique drow") : niveau 1 ou 2 -> SEUL "Lueurs '
        'dansantes", ni "Feu follet" (niveau 3) ni "Ténèbres" (niveau 5) '
        'par anticipation', () {
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: 1,
          rules: RacialSpellBadgeCatalog.rules,
        ),
        ['Lueurs dansantes'],
      );
      expect(
        RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: 2,
          rules: RacialSpellBadgeCatalog.rules,
        ),
        ['Lueurs dansantes'],
      );
    });

    test('Elfe noir (Drow, table réellement câblée en prod) : niveau 3 ou 4 '
        '-> "Feu follet" rejoint le badge, "Ténèbres" (niveau 5) toujours '
        'absent', () {
      for (final level in [3, 4]) {
        final result = RacialSpellBadgeResolver.resolve(
          raceId: 2,
          lineageId: null,
          traitName: 'Magie féerique drow',
          characterLevel: level,
          rules: RacialSpellBadgeCatalog.rules,
        );

        expect(result, [
          'Lueurs dansantes',
          'Feu follet',
        ], reason: 'niveau $level');
      }
    });

    test('Elfe noir (Drow, table réellement câblée en prod) : niveau 5 et '
        'au-delà -> les 3 sorts', () {
      final result = RacialSpellBadgeResolver.resolve(
        raceId: 2,
        lineageId: null,
        traitName: 'Magie féerique drow',
        characterLevel: 5,
        rules: RacialSpellBadgeCatalog.rules,
      );

      expect(result, ['Lueurs dansantes', 'Feu follet', 'Ténèbres']);
    });

    test('Tieffelin (table réellement câblée en prod) : un seul sort au '
        'niveau 1, non concerné par le filtrage par niveau — confirmation '
        'explicite pour ne pas laisser le ticket #384 réintroduire '
        'silencieusement le même bug si un 2e sort est ajouté un jour', () {
      final result = RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: null,
        traitName: 'Legs infernal',
        characterLevel: 1,
        // Ticket Nexus #384 : le badge 2014 est lu sur la fiche.
        sheetInnateSpells: const [
          RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 0),
        ],
        rules: RacialSpellBadgeCatalog.rules,
      );

      expect(result, ['Thaumaturgie']);
    });
  });
}
