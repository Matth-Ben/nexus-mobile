import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/data/magical_tinkering_row_mapper.dart';

/// `MagicalTinkeringRowMapper.parse` — ticket Project #7 #374.
void main() {
  group('MagicalTinkeringRowMapper.parse', () {
    test('liste vide -> liste vide', () {
      expect(MagicalTinkeringRowMapper.parse(const []), isEmpty);
    });

    test('trie par created_at CROISSANT (le plus ancien en premier), quel '
        'que soit l\'ordre brut renvoyé par PostgREST', () {
      final result = MagicalTinkeringRowMapper.parse([
        {
          'inventory_item_id': 'item-newest',
          'created_at': '2026-12-03T00:00:00Z',
        },
        {
          'inventory_item_id': 'item-oldest',
          'created_at': '2026-12-01T00:00:00Z',
        },
        {
          'inventory_item_id': 'item-middle',
          'created_at': '2026-12-02T00:00:00Z',
        },
      ]);

      expect(result.map((property) => property.inventoryItemId), [
        'item-oldest',
        'item-middle',
        'item-newest',
      ]);
    });

    test('ignore une ligne sans inventory_item_id', () {
      final result = MagicalTinkeringRowMapper.parse([
        {'inventory_item_id': null, 'created_at': '2026-12-01T00:00:00Z'},
        {'inventory_item_id': 'item-1', 'created_at': '2026-12-01T00:00:00Z'},
      ]);

      expect(result.map((property) => property.inventoryItemId), ['item-1']);
    });

    test('ignore une ligne sans created_at exploitable (null, type '
        'inattendu, ou chaîne non parsable)', () {
      final result = MagicalTinkeringRowMapper.parse([
        {'inventory_item_id': 'item-1', 'created_at': null},
        {'inventory_item_id': 'item-2', 'created_at': 1234},
        {'inventory_item_id': 'item-3', 'created_at': 'pas-une-date'},
        {'inventory_item_id': 'item-4', 'created_at': '2026-12-01T00:00:00Z'},
      ]);

      expect(result.map((property) => property.inventoryItemId), ['item-4']);
    });
  });
}
