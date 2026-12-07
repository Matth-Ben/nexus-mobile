// Tests unitaires du planificateur de l'écran dédié "Invocations" (Groupe B)
// — ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 2,
// `docs/regles-choix-classe-avances.md` Groupe B.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/invocations_creation_planner.dart';
import 'package:personnages/features/characters/domain/warlock_pact.dart';

void main() {
  group('InvocationsCreationPlanner.plan', () {
    test('Occultiste niveau 1 (quota nul avant le niveau 2) : null', () {
      final item = InvocationsCreationPlanner.plan(
        classId: 42,
        classLevel: 1,
        warlockPactKey: null,
        knownCantripSpellIds: const {},
      );

      expect(item, isNull);
    });

    test('Occultiste niveau 9 : quota = 5 (table B1, delta irrégulier — '
        'table[9]=5, jamais un delta de montée de niveau), pacte et '
        'cantrips connus propagés', () {
      final item = InvocationsCreationPlanner.plan(
        classId: 42,
        classLevel: 9,
        warlockPactKey: 'lame',
        knownCantripSpellIds: const {7, 12},
      );

      expect(item, isNotNull);
      expect(item!.classId, 42);
      expect(item.classLevel, 9);
      expect(item.quota, 5);
      expect(item.knownPact, WarlockPact.blade);
      expect(item.knownCantripSpellIds, {7, 12});
    });

    test('Occultiste niveau 18 : quota = 8 (maximum RAW)', () {
      final item = InvocationsCreationPlanner.plan(
        classId: 42,
        classLevel: 18,
        warlockPactKey: null,
        knownCantripSpellIds: const {},
      );

      expect(item!.quota, 8);
    });
  });
}
