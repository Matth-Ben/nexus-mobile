// Tests unitaires de la logique pure de l'écran "Dons & augmentations" —
// ticket Project #7 PR 3/6 (`docs/spec-creation-niveau-n.md` section 4).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/asi_card_selection.dart';
import 'package:personnages/features/character_creation/domain/asi_card_selection_rules.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';

const _tough = LevelUpFeatOption(
  id: 1,
  name: 'Robuste physiquement',
  description: '',
);

const _resilient = LevelUpFeatOption(
  id: 2,
  name: 'Résilient',
  description: '',
  increasableAbilities: ['str', 'dex', 'con', 'int', 'wis', 'cha'],
);

const _actor = LevelUpFeatOption(
  id: 3,
  name: 'Acteur',
  description: '',
  increasableAbilities: ['cha'],
);

void main() {
  group('AsiCardSelectionRules.allocatedPoints', () {
    test('somme des points alloués', () {
      const selection = AsiCardSelection(
        abilityAllocations: {'str': 1, 'con': 1},
      );
      expect(AsiCardSelectionRules.allocatedPoints(selection), 2);
    });

    test('0 pour une sélection vide', () {
      expect(
        AsiCardSelectionRules.allocatedPoints(const AsiCardSelection()),
        0,
      );
    });
  });

  group('AsiCardSelectionRules.resolvedFeatAbility', () {
    test('null si le don est null ou sans augmentation', () {
      expect(AsiCardSelectionRules.resolvedFeatAbility(null, null), isNull);
      expect(AsiCardSelectionRules.resolvedFeatAbility(_tough, null), isNull);
    });

    test('auto-résolu si une seule caractéristique possible', () {
      expect(AsiCardSelectionRules.resolvedFeatAbility(_actor, null), 'cha');
      // Même si une autre valeur (périmée) était stockée.
      expect(AsiCardSelectionRules.resolvedFeatAbility(_actor, 'str'), 'cha');
    });

    test('en attente tant que non choisi explicitement parmi plusieurs', () {
      expect(
        AsiCardSelectionRules.resolvedFeatAbility(_resilient, null),
        isNull,
      );
    });

    test('choix explicite retenu si valide', () {
      expect(
        AsiCardSelectionRules.resolvedFeatAbility(_resilient, 'wis'),
        'wis',
      );
    });

    test('choix explicite ignoré si hors des options du don', () {
      expect(
        AsiCardSelectionRules.resolvedFeatAbility(_resilient, 'bogus'),
        isNull,
      );
    });
  });

  group('AsiCardSelectionRules.isComplete', () {
    final feats = [_tough, _resilient, _actor];

    test(
      'mode allocation : incomplet tant que le budget n\'est pas épuisé',
      () {
        expect(
          AsiCardSelectionRules.isComplete(
            selection: const AsiCardSelection(abilityAllocations: {'str': 1}),
            feats: feats,
          ),
          isFalse,
        );
      },
    );

    test(
      'mode allocation : complet à budget entièrement réparti (+2 ou +1/+1)',
      () {
        expect(
          AsiCardSelectionRules.isComplete(
            selection: const AsiCardSelection(abilityAllocations: {'str': 2}),
            feats: feats,
          ),
          isTrue,
        );
        expect(
          AsiCardSelectionRules.isComplete(
            selection: const AsiCardSelection(
              abilityAllocations: {'str': 1, 'con': 1},
            ),
            feats: feats,
          ),
          isTrue,
        );
      },
    );

    test('mode don : incomplet tant qu\'aucun don n\'est choisi', () {
      expect(
        AsiCardSelectionRules.isComplete(
          selection: const AsiCardSelection(method: AsiCardMethod.feat),
          feats: feats,
        ),
        isFalse,
      );
    });

    test(
      'mode don : complet sans augmentation de caractéristique (Robuste)',
      () {
        expect(
          AsiCardSelectionRules.isComplete(
            selection: const AsiCardSelection(
              method: AsiCardMethod.feat,
              featId: 1,
            ),
            feats: feats,
          ),
          isTrue,
        );
      },
    );

    test('mode don : incomplet tant que la caractéristique du demi-don à choix '
        "multiple n'est pas choisie", () {
      expect(
        AsiCardSelectionRules.isComplete(
          selection: const AsiCardSelection(
            method: AsiCardMethod.feat,
            featId: 2,
          ),
          feats: feats,
        ),
        isFalse,
      );
    });

    test('mode don : complet une fois la caractéristique choisie', () {
      expect(
        AsiCardSelectionRules.isComplete(
          selection: const AsiCardSelection(
            method: AsiCardMethod.feat,
            featId: 2,
            featAbility: 'wis',
          ),
          feats: feats,
        ),
        isTrue,
      );
    });

    test('mode don : complet d\'office pour un demi-don à option unique', () {
      expect(
        AsiCardSelectionRules.isComplete(
          selection: const AsiCardSelection(
            method: AsiCardMethod.feat,
            featId: 3,
            featAbility: 'cha',
          ),
          feats: feats,
        ),
        isTrue,
      );
    });

    test('mode don : incomplet si le featId choisi n\'existe plus dans le catalogue', () {
      expect(
        AsiCardSelectionRules.isComplete(
          selection: const AsiCardSelection(
            method: AsiCardMethod.feat,
            featId: 999,
          ),
          feats: feats,
        ),
        isFalse,
      );
    });
  });

  group('AsiCardSelectionRules.scoresBeforeCard', () {
    test('index 0 : juste les scores de base, aucun cumul', () {
      final scores = AsiCardSelectionRules.scoresBeforeCard(
        baseScores: const {'str': 16},
        orderedSelections: const [
          AsiCardSelection(abilityAllocations: {'str': 2}),
        ],
        index: 0,
      );
      expect(scores['str'], 16);
    });

    test(
      'cumule les allocations des cartes précédentes (jamais la courante)',
      () {
        final scores = AsiCardSelectionRules.scoresBeforeCard(
          baseScores: const {'str': 16, 'con': 14},
          orderedSelections: const [
            AsiCardSelection(abilityAllocations: {'str': 2}),
            AsiCardSelection(abilityAllocations: {'con': 1, 'str': 1}),
          ],
          index: 1,
        );
        // Carte 0 déjà appliquée (str +2), carte 1 (index courant) PAS encore.
        expect(scores['str'], 18);
        expect(scores['con'], 14);
      },
    );

    test('cumule aussi le demi-don d\'une carte précédente', () {
      final scores = AsiCardSelectionRules.scoresBeforeCard(
        baseScores: const {'cha': 14},
        orderedSelections: const [
          AsiCardSelection(
            method: AsiCardMethod.feat,
            featId: 3,
            featAbility: 'cha',
          ),
          AsiCardSelection(),
        ],
        index: 1,
      );
      expect(scores['cha'], 15);
    });

    test('caractéristique absente de baseScores retombe sur 10', () {
      final scores = AsiCardSelectionRules.scoresBeforeCard(
        baseScores: const {},
        orderedSelections: const [
          AsiCardSelection(abilityAllocations: {'int': 1}),
        ],
        index: 1,
      );
      expect(scores['int'], 11);
    });
  });
}
