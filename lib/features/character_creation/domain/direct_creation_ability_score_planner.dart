import '../../characters/domain/hit_point_bonus_rules.dart';
import 'asi_card_selection.dart';
import 'direct_creation_asi_step_planner.dart';

/// Résultat de [DirectCreationAbilityScorePlanner.apply] : les scores de
/// caractéristiques FINAUX (bonus racial + dons/augmentations de l'écran
/// "Dons & augmentations" inclus) et si un des dons choisis est "Robuste
/// physiquement" (`HitPointBonusRules.toughFeatName`, +2 PV par niveau total
/// — voir `domain/direct_creation_hit_points_calculator.dart`).
typedef DirectCreationFinalAbilityScores = ({
  Map<String, int> abilityScores,
  bool hasToughFeat,
});

/// Applique cumulativement, dans l'ordre de [DirectCreationAsiStepPlanner
/// .plan], chaque carte "Dons & augmentations" choisie
/// (`CharacterCreationDraft.asiCardSelections`) aux scores de
/// caractéristiques déjà bonus-raciaux-inclus — ticket Project #7 PR 4/6.
///
/// Logique PARTAGÉE entre l'affichage (`SummaryStepScreen`, aperçu avant
/// création) et la persistance (`CharacterCreationRepository.createCharacter`)
/// pour ne jamais risquer une divergence entre les deux : un bug ici serait
/// visible soit comme un aperçu faux, soit comme un personnage créé faux,
/// selon lequel des deux appelants aurait sa propre copie — voir le risque
/// explicitement signalé par `regles-dnd` (`docs/regles-creation-niveau-n.md`
/// section 2.2) pour les bonus de PV.
///
/// Plafond RAW 20 par caractéristique (`AsiCardSelectionRules
/// .abilityScoreCap`), appliqué défensivement même si l'écran est déjà censé
/// l'empêcher (D284/D285, `docs/dette-technique.md`).
///
/// [featNamesById] : nom résolu de chaque don CHOISI (clé = `featId`
/// converti en chaîne) — chaque appelant le construit depuis sa propre
/// source (catalogue déjà en mémoire côté écran, lecture `translations`
/// côté persistance), voir la doc de chaque appelant. Une entrée manquante
/// (don non résolu) ne compte simplement jamais comme "Robuste physiquement".
abstract final class DirectCreationAbilityScorePlanner {
  static DirectCreationFinalAbilityScores apply({
    required Map<String, int> baseAbilityScores,
    required List<AsiCardItem> asiCardItems,
    required Map<String, AsiCardSelection> asiCardSelections,
    required Map<String, String> featNamesById,
  }) {
    final abilityScores = Map<String, int>.from(baseAbilityScores);
    var hasToughFeat = false;
    for (final item in asiCardItems) {
      final selection =
          asiCardSelections[item.cardKey] ?? const AsiCardSelection();
      if (selection.method == AsiCardMethod.feat) {
        final ability = selection.featAbility;
        if (ability != null) {
          abilityScores[ability] = ((abilityScores[ability] ?? 10) + 1).clamp(
            1,
            20,
          );
        }
        if (featNamesById['${selection.featId}'] ==
            HitPointBonusRules.toughFeatName) {
          hasToughFeat = true;
        }
      } else {
        for (final allocation in selection.abilityAllocations.entries) {
          abilityScores[allocation.key] =
              ((abilityScores[allocation.key] ?? 10) + allocation.value).clamp(
                1,
                20,
              );
        }
      }
    }
    return (abilityScores: abilityScores, hasToughFeat: hasToughFeat);
  }
}
