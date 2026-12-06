import '../../characters/domain/level_up_feat_option.dart';
import 'asi_card_selection.dart';

/// Logique pure de l'écran "Dons & augmentations" — ticket Project #7 PR
/// 3/6, extraite de `presentation/asi_step_screen.dart` pour rester testable
/// sans widget, même principe que `SpellsStepSelection`/
/// `SkillsAndToolsStepSelection`.
abstract final class AsiCardSelectionRules {
  /// Budget RAW de points à répartir en mode [AsiCardMethod.allocate]
  /// (+2 à une caractéristique OU +1 à deux) — même valeur que
  /// `_abilityScoreImprovementBudget` de `level_up_screen.dart`, dupliquée
  /// ici par la même convention que le reste de ce dépôt (ne jamais coupler
  /// deux écrans entre eux pour une constante partagée).
  static const int allocationBudget = 2;

  /// Plafond RAW d'une augmentation d'ASI (hors magie, hors scope de cette
  /// création) — `docs/regles-creation-niveau-n.md` section 4.
  static const int abilityScoreCap = 20;

  /// Somme des points déjà alloués sur [selection] (mode
  /// [AsiCardMethod.allocate] uniquement — toujours 0 en mode
  /// [AsiCardMethod.feat], qui ne renseigne jamais [AsiCardSelection
  /// .abilityAllocations]).
  static int allocatedPoints(AsiCardSelection selection) =>
      selection.abilityAllocations.values.fold(0, (sum, value) => sum + value);

  /// Caractéristique du +1 d'un demi-don [feat] : la seule possible s'il n'y
  /// en a qu'une, [chosen] si elle fait partie des options du don, `null`
  /// sinon (choix encore en attente) — même logique que `_featAbilityFor`
  /// de `level_up_screen.dart`.
  static String? resolvedFeatAbility(LevelUpFeatOption? feat, String? chosen) {
    if (feat == null || feat.increasableAbilities.isEmpty) return null;
    if (feat.increasableAbilities.length == 1) {
      return feat.increasableAbilities.single;
    }
    return feat.increasableAbilities.contains(chosen) ? chosen : null;
  }

  /// `true` si [selection] est un choix valide et complet pour "Suivant" —
  /// mode allocation : budget ENTIÈREMENT alloué (ex. 2 ; RAW n'autorise pas
  /// de laisser des points non dépensés) ; mode don : un don choisi, ET sa
  /// caractéristique augmentée choisie s'il en propose plusieurs (une seule
  /// option se résout automatiquement, voir [resolvedFeatAbility]).
  static bool isComplete({
    required AsiCardSelection selection,
    required List<LevelUpFeatOption> feats,
  }) {
    if (selection.method == AsiCardMethod.feat) {
      final featId = selection.featId;
      if (featId == null) return false;
      final feat = _featById(feats, featId);
      if (feat == null) return false;
      return feat.increasableAbilities.length < 2 ||
          selection.featAbility != null;
    }
    return allocatedPoints(selection) == allocationBudget;
  }

  /// Scores de caractéristiques cumulés AVANT la carte d'index [index] de
  /// [orderedSelections] (même ordre que
  /// `DirectCreationAsiStepPlanner.plan`) : [baseScores] (déjà finaux —
  /// bonus racial inclus, AVANT toute augmentation) auxquels s'ajoutent
  /// l'allocation ou le demi-don de CHAQUE carte PRÉCÉDENTE (jamais la carte
  /// courante elle-même, ni les cartes suivantes) — nécessaire pour afficher
  /// "score actuel" et plafonner à [abilityScoreCap] carte par carte, les
  /// augmentations des cartes précédentes s'appliquant bien avant celle en
  /// cours (section 0 de la RAW doc : aucun ordre chronologique n'est
  /// *requis*, mais une fois choisi par [DirectCreationAsiStepPlanner], le
  /// calcul cumulatif doit rester cohérent avec cet ordre).
  static Map<String, int> scoresBeforeCard({
    required Map<String, int> baseScores,
    required List<AsiCardSelection> orderedSelections,
    required int index,
  }) {
    final scores = Map<String, int>.from(baseScores);
    for (var i = 0; i < index; i++) {
      final selection = orderedSelections[i];
      if (selection.method == AsiCardMethod.feat) {
        final ability = selection.featAbility;
        if (ability != null) {
          scores[ability] = (scores[ability] ?? 10) + 1;
        }
        continue;
      }
      for (final entry in selection.abilityAllocations.entries) {
        scores[entry.key] = (scores[entry.key] ?? 10) + entry.value;
      }
    }
    return scores;
  }

  static LevelUpFeatOption? _featById(
    List<LevelUpFeatOption> feats,
    Object featId,
  ) {
    for (final feat in feats) {
      if (feat.id == featId) return feat;
    }
    return null;
  }
}
