// Ticket Project #7 #378 : notation et bornes du lancer libre (déplacé de
// `free_dice_roll_sheet.dart` vers le domaine, revue de code).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/free_dice_range.dart';

void main() {
  test('3d8 − 2 : entre 1 et 22', () {
    final range = FreeDiceRange.of(count: 3, sides: 8, modifier: -2);
    expect(range.notation, '3d8 − 2');
    expect(range.min, 1);
    expect(range.max, 22);
  });

  test('d100 : un seul jet quel que soit le nombre, entre 1 et 100', () {
    final d100 = FreeDiceRange.of(count: 4, sides: 100, modifier: 0);
    expect(d100.notation, '1d100');
    expect(d100.min, 1);
    expect(d100.max, 100);
  });

  test('2d6 + 3 : entre 5 et 15', () {
    final range = FreeDiceRange.of(count: 2, sides: 6, modifier: 3);
    expect(range.notation, '2d6 + 3');
    expect(range.min, 5);
    expect(range.max, 15);
  });

  test(
    'bornes négatives conservées (pas de plancher pour le lancer libre)',
    () {
      final range = FreeDiceRange.of(count: 1, sides: 4, modifier: -6);
      expect(range.min, -5);
      expect(range.max, -2);
    },
  );
}
