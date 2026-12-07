import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/asi_card_selection.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_ability_score_planner.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_asi_step_planner.dart';

void main() {
  group('DirectCreationAbilityScorePlanner.apply', () {
    const baseScores = {
      'str': 15,
      'dex': 14,
      'con': 13,
      'int': 10,
      'wis': 10,
      'cha': 8,
    };
    const item = AsiCardItem(
      cardKey: '5:4',
      classId: 5,
      className: 'Guerrier',
      classLevel: 4,
    );

    test('aucune carte : scores inchangés, aucun don Robuste', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: baseScores,
        asiCardItems: const [],
        asiCardSelections: const {},
        featNamesById: const {},
      );

      expect(result.abilityScores, baseScores);
      expect(result.hasToughFeat, isFalse);
    });

    test('allocation +2 sur une seule caractéristique', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: baseScores,
        asiCardItems: const [item],
        asiCardSelections: const {
          '5:4': AsiCardSelection(
            method: AsiCardMethod.allocate,
            abilityAllocations: {'con': 2},
          ),
        },
        featNamesById: const {},
      );

      expect(result.abilityScores['con'], 15);
      expect(result.abilityScores['str'], 15);
      expect(result.hasToughFeat, isFalse);
    });

    test('allocation +1/+1 sur deux caractéristiques', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: baseScores,
        asiCardItems: const [item],
        asiCardSelections: const {
          '5:4': AsiCardSelection(
            method: AsiCardMethod.allocate,
            abilityAllocations: {'str': 1, 'dex': 1},
          ),
        },
        featNamesById: const {},
      );

      expect(result.abilityScores['str'], 16);
      expect(result.abilityScores['dex'], 15);
    });

    test('don avec demi-caractéristique : +1 appliqué', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: baseScores,
        asiCardItems: const [item],
        asiCardSelections: const {
          '5:4': AsiCardSelection(
            method: AsiCardMethod.feat,
            featId: 99,
            featAbility: 'con',
          ),
        },
        featNamesById: const {'99': 'Vigilance'},
      );

      expect(result.abilityScores['con'], 14);
      expect(result.hasToughFeat, isFalse);
    });

    test('don "Robuste physiquement" : hasToughFeat devient true', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: baseScores,
        asiCardItems: const [item],
        asiCardSelections: const {
          '5:4': AsiCardSelection(method: AsiCardMethod.feat, featId: 42),
        },
        featNamesById: const {'42': 'Robuste physiquement'},
      );

      expect(result.hasToughFeat, isTrue);
    });

    test('plafond RAW 20 : une allocation ne peut jamais dépasser 20', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: const {'str': 19},
        asiCardItems: const [item],
        asiCardSelections: const {
          '5:4': AsiCardSelection(
            method: AsiCardMethod.allocate,
            abilityAllocations: {'str': 2},
          ),
        },
        featNamesById: const {},
      );

      expect(result.abilityScores['str'], 20);
    });

    test(
      'cartes appliquées cumulativement, dans l\'ordre de [asiCardItems]',
      () {
        const secondItem = AsiCardItem(
          cardKey: '9:4',
          classId: 9,
          className: 'Roublard',
          classLevel: 4,
        );
        final result = DirectCreationAbilityScorePlanner.apply(
          baseAbilityScores: const {'dex': 14},
          asiCardItems: const [item, secondItem],
          asiCardSelections: const {
            '5:4': AsiCardSelection(
              method: AsiCardMethod.allocate,
              abilityAllocations: {'dex': 1},
            ),
            '9:4': AsiCardSelection(
              method: AsiCardMethod.allocate,
              abilityAllocations: {'dex': 1},
            ),
          },
          featNamesById: const {},
        );

        expect(result.abilityScores['dex'], 16);
      },
    );

    test('carte manquante dans la map (défensif) : aucun effet, pas de '
        'crash', () {
      final result = DirectCreationAbilityScorePlanner.apply(
        baseAbilityScores: baseScores,
        asiCardItems: const [item],
        asiCardSelections: const {},
        featNamesById: const {},
      );

      expect(result.abilityScores, baseScores);
    });
  });
}
