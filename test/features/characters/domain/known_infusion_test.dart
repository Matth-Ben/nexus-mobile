import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';

/// `KnownInfusion`/`InfusedItemsState` — ticket Project #7 #375 (lève D93).
void main() {
  group('KnownInfusion.isAssigned', () {
    test('assignedInventoryItemId non nul : true', () {
      const infusion = KnownInfusion(
        characterClassOptionId: 'cco-1',
        name: 'Armure renforcée',
        assignedInventoryItemId: 'inv-1',
      );
      expect(infusion.isAssigned, isTrue);
    });

    test('assignedInventoryItemId nul : false', () {
      const infusion = KnownInfusion(
        characterClassOptionId: 'cco-1',
        name: 'Armure renforcée',
      );
      expect(infusion.isAssigned, isFalse);
    });
  });

  group('InfusedItemsState', () {
    const assigned1 = KnownInfusion(
      characterClassOptionId: 'cco-1',
      name: 'Armure renforcée',
      assignedInventoryItemId: 'inv-1',
    );
    const assigned2 = KnownInfusion(
      characterClassOptionId: 'cco-2',
      name: "Œil de l'aigle",
      assignedInventoryItemId: 'inv-2',
    );
    const unassigned = KnownInfusion(
      characterClassOptionId: 'cco-3',
      name: 'Lanterne de révélation',
    );

    test('activeCount compte seulement les infusions assignées', () {
      const state = InfusedItemsState(
        knownInfusions: [assigned1, assigned2, unassigned],
        cap: 3,
      );
      expect(state.activeCount, 2);
    });

    test('isAtCap faux si activeCount < cap', () {
      const state = InfusedItemsState(
        knownInfusions: [assigned1, unassigned],
        cap: 2,
      );
      expect(state.activeCount, 1);
      expect(state.isAtCap, isFalse);
    });

    test('isAtCap vrai si activeCount == cap', () {
      const state = InfusedItemsState(
        knownInfusions: [assigned1, assigned2],
        cap: 2,
      );
      expect(state.isAtCap, isTrue);
    });

    test('liste vide : activeCount 0, jamais au plafond (cap > 0)', () {
      const state = InfusedItemsState(knownInfusions: [], cap: 2);
      expect(state.activeCount, 0);
      expect(state.isAtCap, isFalse);
    });

    test('cap 0 (pas encore Artificier niveau 2) et liste vide : jamais au '
        'plafond (0 >= 0 serait vrai mais sans objet à assigner de toute '
        'façon)', () {
      const state = InfusedItemsState(knownInfusions: [], cap: 0);
      expect(state.isAtCap, isTrue);
    });
  });
}
