import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/infused_items_cap.dart';

/// `InfusedItemsCap` — plafond RAW 5e d'objets infusés simultanément
/// (Artificier, ticket Project #7 #375, lève D93) : 2 aux niveaux 2-5, 3 au
/// niveau 6+, 4 au niveau 10+, 5 au niveau 14+, 6 au niveau 18+.
void main() {
  group('InfusedItemsCap.capFor', () {
    test('niveau 1 : pas encore de plafond (0)', () {
      expect(InfusedItemsCap.capFor(1), 0);
    });

    test('niveaux 2 à 5 : plafond 2', () {
      for (final level in [2, 3, 4, 5]) {
        expect(InfusedItemsCap.capFor(level), 2, reason: 'niveau $level');
      }
    });

    test('niveaux 6 à 9 : plafond 3', () {
      for (final level in [6, 7, 8, 9]) {
        expect(InfusedItemsCap.capFor(level), 3, reason: 'niveau $level');
      }
    });

    test('niveaux 10 à 13 : plafond 4', () {
      for (final level in [10, 11, 12, 13]) {
        expect(InfusedItemsCap.capFor(level), 4, reason: 'niveau $level');
      }
    });

    test('niveaux 14 à 17 : plafond 5', () {
      for (final level in [14, 15, 16, 17]) {
        expect(InfusedItemsCap.capFor(level), 5, reason: 'niveau $level');
      }
    });

    test('niveaux 18 à 20 : plafond 6', () {
      for (final level in [18, 19, 20]) {
        expect(InfusedItemsCap.capFor(level), 6, reason: 'niveau $level');
      }
    });

    test('niveau 0 ou négatif : 0, jamais une exception', () {
      expect(InfusedItemsCap.capFor(0), 0);
      expect(InfusedItemsCap.capFor(-1), 0);
    });

    test('niveau > 20 : plafonné à la valeur du niveau 20 (défensif)', () {
      expect(InfusedItemsCap.capFor(25), 6);
    });
  });
}
