import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/magical_tinkering_property.dart';
import 'package:personnages/features/characters/domain/offline_magical_tinkering_writes.dart';

/// `offline_magical_tinkering_writes.dart` — ticket Project #7 #374.
void main() {
  final createdAt = DateTime.utc(2026, 12, 22, 10);

  group('MagicalTinkeringWrite.toPayload / parseMagicalTinkeringPayload', () {
    test('aller-retour sans objet éteint', () {
      final write = MagicalTinkeringWrite(
        inventoryItemId: 'item-1',
        createdAt: createdAt,
      );
      final parsed = parseMagicalTinkeringPayload(write.toPayload());

      expect(parsed, isNotNull);
      expect(parsed!.inventoryItemId, 'item-1');
      expect(parsed.createdAt, createdAt);
      expect(parsed.removedInventoryItemId, isNull);
    });

    test('aller-retour avec objet éteint', () {
      final write = MagicalTinkeringWrite(
        inventoryItemId: 'item-new',
        createdAt: createdAt,
        removedInventoryItemId: 'item-old',
      );
      final parsed = parseMagicalTinkeringPayload(write.toPayload());

      expect(parsed!.removedInventoryItemId, 'item-old');
    });

    test('payload invalide (pas un objet) -> null', () {
      expect(parseMagicalTinkeringPayload('pas-un-objet'), isNull);
    });

    test('inventoryItemId absent -> null', () {
      expect(
        parseMagicalTinkeringPayload({
          'createdAt': createdAt.toIso8601String(),
        }),
        isNull,
      );
    });

    test('createdAt non parsable -> null', () {
      expect(
        parseMagicalTinkeringPayload({
          'inventoryItemId': 'item-1',
          'createdAt': 'pas-une-date',
        }),
        isNull,
      );
    });
  });

  group('isValidMagicalTinkeringTargetId', () {
    test('non vide : valide', () {
      expect(isValidMagicalTinkeringTargetId('item-1'), isTrue);
    });

    test('vide : invalide', () {
      expect(isValidMagicalTinkeringTargetId(''), isFalse);
    });
  });

  group('applyMagicalTinkeringWrite', () {
    test('liste vide + nouvel investissement : ajoute l\'objet', () {
      final result = applyMagicalTinkeringWrite(
        const [],
        MagicalTinkeringWrite(inventoryItemId: 'item-1', createdAt: createdAt),
      );

      expect(result.map((p) => p.inventoryItemId), ['item-1']);
    });

    test('plafond atteint : retire l\'objet éteint ET ajoute le nouveau', () {
      final current = [
        MagicalTinkeringProperty(
          inventoryItemId: 'item-old',
          createdAt: createdAt,
        ),
      ];
      final result = applyMagicalTinkeringWrite(
        current,
        MagicalTinkeringWrite(
          inventoryItemId: 'item-new',
          createdAt: createdAt.add(const Duration(minutes: 1)),
          removedInventoryItemId: 'item-old',
        ),
      );

      expect(result.map((p) => p.inventoryItemId), ['item-new']);
    });

    test('réinvestissement dans un objet déjà actif : remplace sa date, '
        'jamais un doublon', () {
      final current = [
        MagicalTinkeringProperty(
          inventoryItemId: 'item-1',
          createdAt: createdAt,
        ),
      ];
      final newCreatedAt = createdAt.add(const Duration(hours: 1));
      final result = applyMagicalTinkeringWrite(
        current,
        MagicalTinkeringWrite(
          inventoryItemId: 'item-1',
          createdAt: newCreatedAt,
        ),
      );

      expect(result, hasLength(1));
      expect(result.single.inventoryItemId, 'item-1');
      expect(result.single.createdAt, newCreatedAt);
    });

    test('résultat toujours trié par ancienneté croissante', () {
      final current = [
        MagicalTinkeringProperty(
          inventoryItemId: 'item-a',
          createdAt: createdAt.add(const Duration(days: 2)),
        ),
        MagicalTinkeringProperty(
          inventoryItemId: 'item-b',
          createdAt: createdAt,
        ),
      ];
      final result = applyMagicalTinkeringWrite(
        current,
        MagicalTinkeringWrite(
          inventoryItemId: 'item-c',
          createdAt: createdAt.add(const Duration(days: 1)),
        ),
      );

      expect(result.map((p) => p.inventoryItemId), [
        'item-b',
        'item-c',
        'item-a',
      ]);
    });
  });
}
