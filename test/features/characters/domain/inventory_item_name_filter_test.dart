// Recherche par nom de l'onglet Sac (ticket Project #7 #416).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/inventory_item_name_filter.dart';

final _items = [
  for (final name in [
    'Épée courte',
    "Anneau de marche sur l'eau",
    'Potion de soins',
    'Cœur de dragon',
  ])
    CharacterInventoryItem(id: name, name: name, quantity: 1, equipped: false),
];

void main() {
  List<String> search(String query) => [
    for (final item in InventoryItemNameFilter.apply(_items, query)) item.name,
  ];

  test('sans casse ni accents, dans un sens comme dans l\'autre', () {
    expect(search('epee'), ['Épée courte']);
    expect(search('ÉPÉE'), ['Épée courte']);
    expect(search('sôins'), ['Potion de soins']);
  });

  test('apostrophe droite ou typographique (clavier iOS)', () {
    expect(search("l'eau"), ["Anneau de marche sur l'eau"]);
    expect(search('l’eau'), ["Anneau de marche sur l'eau"]);
  });

  test('au milieu du nom, espaces de bord ignorés, ordre conservé', () {
    expect(search('  de '), [
      "Anneau de marche sur l'eau",
      'Potion de soins',
      'Cœur de dragon',
    ]);
  });

  test('vide ou espaces : aucun filtre', () {
    expect(InventoryItemNameFilter.isActive(''), isFalse);
    expect(InventoryItemNameFilter.isActive('   '), isFalse);
    expect(InventoryItemNameFilter.isActive('a'), isTrue);
    expect(InventoryItemNameFilter.apply(_items, '  '), same(_items));
  });

  test('sans résultat', () => expect(search('licorne'), isEmpty));
}
