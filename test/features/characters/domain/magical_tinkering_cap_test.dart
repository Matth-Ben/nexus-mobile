import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/magical_tinkering_cap.dart';

/// `MagicalTinkeringCap.capFor` — ticket Project #7 #374 : le plafond de
/// concurrence de "Bricolage magique" doit TOUJOURS suivre le modificateur
/// d'Intelligence courant, jamais une valeur figée à +4 (défaut RAW de la
/// maquette source, confirmé par `regles-dnd`).
void main() {
  group('MagicalTinkeringCap.capFor', () {
    // score d'Intelligence -> plafond attendu (modificateur D&D 5e standard
    // floor((score - 10) / 2), minimum 1).
    const expectedCapByScore = <int, int>{
      1: 1, // modificateur -5, plancher à 1
      8: 1, // modificateur -1, plancher à 1
      10: 1, // modificateur 0, plancher à 1
      11: 1, // modificateur 0, plancher à 1
      12: 1, // modificateur +1
      13: 1, // modificateur +1
      14: 2, // modificateur +2
      15: 2, // modificateur +2
      16: 3, // modificateur +3
      18: 4, // modificateur +4 — seule valeur où la maquette ("1/4") est juste
      20: 5, // modificateur +5 — preuve que ce n'est pas figé à +4
    };

    expectedCapByScore.forEach((score, expectedCap) {
      test(
        'Intelligence $score -> plafond $expectedCap',
        () => expect(MagicalTinkeringCap.capFor(score), expectedCap),
      );
    });

    test(
      'jamais en dessous de 1 même pour un modificateur très négatif',
      () => expect(MagicalTinkeringCap.capFor(1), 1),
    );
  });
}
