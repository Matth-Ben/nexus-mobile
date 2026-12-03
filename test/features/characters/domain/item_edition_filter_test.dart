// Tests unitaires de `domain/item_edition_filter.dart` — ticket Project #7
// « Nexus : objets filtrés par édition et armes classées par donnée ».
//
// Correctif relevé par `regles-dnd` en revue de cette PR (régression
// bloquante, pas seulement préparatoire) : `characters.edition`/
// `CharacterCreationDraft.edition` peuvent déjà valoir '2024' en production
// (étape "Édition" de la création, dette D118), alors qu'aucune arme/armure/
// bouclier 2024 n'existe encore en base — sans repli, un personnage 2024
// verrait un catalogue totalement vide pour ces 3 catégories.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/item_edition_filter.dart';

class _Item {
  const _Item({required this.category, required this.edition});
  final String? category;
  final String? edition;
}

List<_Item> _filter(List<_Item> items, String characterEdition) =>
    ItemEditionFilter.filterByEdition(
      items,
      categoryOf: (item) => item.category,
      editionOf: (item) => item.edition,
      characterEdition: characterEdition,
    );

void main() {
  group('ItemEditionFilter.filterByEdition', () {
    test('catégorie sensible, correspondance exacte avec l\'édition du '
        "personnage -> gardée", () {
      const weapon = _Item(category: 'arme', edition: '2014');
      expect(_filter([weapon], '2014'), [weapon]);
    });

    test("repli sur '2014' quand AUCUNE ligne de la catégorie n'existe pour "
        "l'édition du personnage (personnage 2024 aujourd'hui, catalogue "
        "encore 100% 2014) : jamais un catalogue vide pour une catégorie "
        'entière', () {
      const dagger = _Item(category: 'arme', edition: '2014');
      const leather = _Item(category: 'armure', edition: '2014');
      const shield = _Item(category: 'bouclier', edition: '2014');
      final result = _filter([dagger, leather, shield], '2024');

      expect(result, [dagger, leather, shield]);
    });

    test("personnage 2014 (cas réel d'aujourd'hui) : comportement inchangé, "
        'toutes les armes/armures/boucliers 2014 gardées', () {
      const dagger = _Item(category: 'arme', edition: '2014');
      const leather = _Item(category: 'armure', edition: '2014');
      final result = _filter([dagger, leather], '2014');

      expect(result, [dagger, leather]);
    });

    test("dès qu'une ligne 2024 existe pour une catégorie, le personnage 2024 "
        "la voit à la place du repli 2014, SANS la ligne 2014 correspondante "
        '(jamais de doublon du même objet)', () {
      const dagger2014 = _Item(category: 'arme', edition: '2014');
      const dagger2024 = _Item(category: 'arme', edition: '2024');
      final for2024 = _filter([dagger2014, dagger2024], '2024');
      final for2014 = _filter([dagger2014, dagger2024], '2014');

      expect(for2024, [dagger2024]);
      expect(for2014, [dagger2014]);
    });

    test("le repli par catégorie est indépendant d'une catégorie à l'autre : "
        "une catégorie déjà migrée en 2024 n'entraîne pas de repli pour une "
        "autre catégorie qui ne l'est pas encore", () {
      const dagger2024 = _Item(category: 'arme', edition: '2024');
      const leather2014 = _Item(category: 'armure', edition: '2014');
      final result = _filter([dagger2024, leather2014], '2024');

      // L'arme 2024 est gardée (correspondance exacte) ; l'armure, encore
      // 100% 2014, retombe sur son repli '2014' et reste donc visible.
      expect(result, [dagger2024, leather2014]);
    });

    test("catégorie hors des 3 sensibles (ex. 'objet_magique') -> toujours "
        'gardée, même d\'une autre édition (Nexus propose déjà ces objets '
        'aux deux éditions, voir la doc de classe)', () {
      const magicItem = _Item(category: 'objet_magique', edition: '2024');
      const tool = _Item(category: 'outil', edition: '2024');
      const gear = _Item(category: 'equipement_general', edition: '2024');
      const mount = _Item(category: 'monture_vehicule', edition: '2024');
      final result = _filter([magicItem, tool, gear, mount], '2014');

      expect(result, [magicItem, tool, gear, mount]);
    });

    test('`itemEdition` absent (null, cache antérieur à ce chantier) traité '
        "comme '2014'", () {
      const cachedWeapon = _Item(category: 'arme', edition: null);
      expect(_filter([cachedWeapon], '2014'), [cachedWeapon]);
      expect(_filter([cachedWeapon], '2024'), [cachedWeapon]);
    });

    test('`category` absent (null) -> toujours gardée (pas sensible)', () {
      const noCategory = _Item(category: null, edition: '2024');
      expect(_filter([noCategory], '2014'), [noCategory]);
    });

    test('liste vide -> liste vide, sans exception', () {
      expect(_filter(const [], '2024'), isEmpty);
    });
  });
}
