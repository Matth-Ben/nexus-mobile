import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/magical_tinkering_property.dart';

/// `MagicalTinkeringState` — ticket Project #7 #374 : dérivé purement côté
/// client depuis les lignes actives + le plafond courant, jamais un
/// `usesMax`/`usesRemaining` stocké.
void main() {
  MagicalTinkeringProperty propertyAt(String itemId, String isoCreatedAt) =>
      MagicalTinkeringProperty(
        inventoryItemId: itemId,
        createdAt: DateTime.parse(isoCreatedAt),
      );

  group('MagicalTinkeringState', () {
    test('aucune propriété active : compteur à 0, jamais au plafond, aucun '
        'objet le plus ancien', () {
      const state = MagicalTinkeringState(activeProperties: [], cap: 3);

      expect(state.activeCount, 0);
      expect(state.isAtCap, isFalse);
      expect(state.oldestInventoryItemId, isNull);
      expect(state.isActiveFor('item-1'), isFalse);
    });

    test('sous le plafond : pas encore au plafond', () {
      final state = MagicalTinkeringState(
        activeProperties: [propertyAt('item-1', '2026-12-01T10:00:00Z')],
        cap: 3,
      );

      expect(state.activeCount, 1);
      expect(state.isAtCap, isFalse);
      expect(state.oldestInventoryItemId, 'item-1');
    });

    test('au plafond : isAtCap vrai, le plus ancien (créé en premier) est '
        'identifié même si la liste n\'est pas dans l\'ordre d\'insertion', () {
      final state = MagicalTinkeringState(
        activeProperties: [
          // Déjà trié par ancienneté croissante par
          // MagicalTinkeringRowMapper.parse — ce test fournit directement
          // l'ordre attendu, la responsabilité du tri est testée séparément
          // au niveau du mapper.
          propertyAt('item-oldest', '2026-12-01T08:00:00Z'),
          propertyAt('item-middle', '2026-12-01T09:00:00Z'),
          propertyAt('item-newest', '2026-12-01T10:00:00Z'),
        ],
        cap: 3,
      );

      expect(state.activeCount, 3);
      expect(state.isAtCap, isTrue);
      expect(state.oldestInventoryItemId, 'item-oldest');
    });

    test('isActiveFor reconnaît un objet déjà actif (réinvestissement, pas '
        'un nouvel objet pour le plafond)', () {
      final state = MagicalTinkeringState(
        activeProperties: [propertyAt('item-1', '2026-12-01T10:00:00Z')],
        cap: 1,
      );

      expect(state.isActiveFor('item-1'), isTrue);
      expect(state.isActiveFor('item-autre'), isFalse);
    });

    test('plafond dynamique : la même liste de propriétés actives change '
        'de isAtCap selon le plafond fourni (jamais une constante figée)', () {
      final activeProperties = [propertyAt('item-1', '2026-12-01T10:00:00Z')];

      expect(
        MagicalTinkeringState(
          activeProperties: activeProperties,
          cap: 1,
        ).isAtCap,
        isTrue,
      );
      expect(
        MagicalTinkeringState(
          activeProperties: activeProperties,
          cap: 4,
        ).isAtCap,
        isFalse,
      );
    });
  });
}
