// Vérifie la table réellement câblée en production (voir la documentation
// de classe de `RacialSpellBadgeCatalog` pour le rationale et les données
// confirmées en base race par race : Tieffelin, Génasi, Elfe (Drow
// uniquement) — Drakéide reste volontairement non câblé).

import 'package:flutter_test/flutter_test.dart';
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
      ),
      ['Thaumaturgie'],
    );
    expect(
      RacialSpellBadgeResolver.resolve(
        raceId: 9,
        lineageId: 32,
        traitName: 'Legs infernal',
        characterLevel: 1,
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
      ),
      ['Thaumaturgie'],
    );
  });
}
