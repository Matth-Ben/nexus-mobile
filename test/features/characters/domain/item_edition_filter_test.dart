// Tests unitaires de `domain/item_edition_filter.dart` — ticket Project #7
// « Nexus : objets filtrés par édition et armes classées par donnée ».

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/item_edition_filter.dart';

void main() {
  group('ItemEditionFilter.keep', () {
    test('catégorie "arme" de la même édition que le personnage -> gardée', () {
      expect(
        ItemEditionFilter.keep(
          category: 'arme',
          itemEdition: '2014',
          characterEdition: '2014',
        ),
        isTrue,
      );
    });

    test(
      'catégorie "arme" d\'une autre édition que le personnage -> exclue',
      () {
        expect(
          ItemEditionFilter.keep(
            category: 'arme',
            itemEdition: '2024',
            characterEdition: '2014',
          ),
          isFalse,
        );
        expect(
          ItemEditionFilter.keep(
            category: 'arme',
            itemEdition: '2014',
            characterEdition: '2024',
          ),
          isFalse,
        );
      },
    );

    test('catégories "armure"/"bouclier" : même règle que "arme"', () {
      expect(
        ItemEditionFilter.keep(
          category: 'armure',
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isFalse,
      );
      expect(
        ItemEditionFilter.keep(
          category: 'bouclier',
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isFalse,
      );
    });

    test("catégorie hors des 3 sensibles (ex. 'objet_magique') -> toujours "
        'gardée, même d\'une autre édition (Nexus propose déjà ces objets '
        'aux deux éditions, voir la doc de classe)', () {
      expect(
        ItemEditionFilter.keep(
          category: 'objet_magique',
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isTrue,
      );
      expect(
        ItemEditionFilter.keep(
          category: 'outil',
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isTrue,
      );
      expect(
        ItemEditionFilter.keep(
          category: 'equipement_general',
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isTrue,
      );
      expect(
        ItemEditionFilter.keep(
          category: 'monture_vehicule',
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isTrue,
      );
    });

    test('`itemEdition` absent (null, cache antérieur à ce chantier) traité '
        "comme '2014' pour une catégorie sensible", () {
      expect(
        ItemEditionFilter.keep(
          category: 'arme',
          itemEdition: null,
          characterEdition: '2014',
        ),
        isTrue,
      );
      expect(
        ItemEditionFilter.keep(
          category: 'arme',
          itemEdition: null,
          characterEdition: '2024',
        ),
        isFalse,
      );
    });

    test('`category` absent (null) -> toujours gardée (pas sensible)', () {
      expect(
        ItemEditionFilter.keep(
          category: null,
          itemEdition: '2024',
          characterEdition: '2014',
        ),
        isTrue,
      );
    });
  });
}
