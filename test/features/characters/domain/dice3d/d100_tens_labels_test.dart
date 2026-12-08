import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/d100_tens_labels.dart';

void main() {
  test('1..10 -> "10".."90","00", jamais "0" seul', () {
    final expected = {
      1: '10',
      2: '20',
      3: '30',
      4: '40',
      5: '50',
      6: '60',
      7: '70',
      8: '80',
      9: '90',
      10: '00',
    };
    expected.forEach((unitsValue, label) {
      expect(D100TensLabels.labelFor(unitsValue), label);
    });
  });

  test('10 libellés distincts, toujours 2 caractères', () {
    final labels = [for (var v = 1; v <= 10; v++) D100TensLabels.labelFor(v)];
    expect(labels.toSet(), hasLength(10));
    for (final l in labels) {
      expect(l, hasLength(2));
    }
  });
}
