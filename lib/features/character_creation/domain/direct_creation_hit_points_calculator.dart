import '../../characters/domain/hit_point_bonus_rules.dart';
import '../../characters/domain/level_up_hit_points_calculator.dart';
import 'direct_creation_class_build.dart';
import 'hit_points_calculator.dart';

/// Points de vie maximum d'un personnage construit DIRECTEMENT à un niveau N
/// (1 à 20), mono ou multiclasse — `docs/regles-creation-niveau-n.md`
/// section 2.2. Combine en une seule passe (pas de rejeu rétroactif) :
/// - le niveau 1 de la classe de départ ([HitPointsCalculator.maxHpAtLevel1]) ;
/// - chaque AUTRE niveau (2 à N, quelle que soit sa classe — y compris les
///   niveaux >= 2 de la classe de départ elle-même), valeur moyenne du dé de
///   CETTE classe ([LevelUpHitPointsCalculator]) ;
/// - les bonus par niveau de [HitPointBonusRules.perLevelBonus] (Nain des
///   collines/don Robuste : +1/+2 par niveau TOTAL ; Résilience draconique :
///   +1 par niveau d'Ensorceleur seulement), appliqués une fois par niveau
///   dans la même boucle — jamais la logique rétroactive à part
///   (`toughFeatRetroactiveBonus`) du flux de montée de niveau existant :
///   ici chaque niveau de [classes] est déjà traité individuellement.
///
/// Ne couvre pas la Faveur de robustesse (épique, +40) ni aucun autre don —
/// hors périmètre de cette itération (voir D280/D281,
/// `docs/dette-technique.md`, et le rapport de tâche du ticket).
abstract final class DirectCreationHitPointsCalculator {
  /// [classes] : toutes les classes du personnage, EXACTEMENT une avec
  /// `isPrimary: true` (non revérifié ici — voir
  /// `DirectCreationMulticlassValidator.hasExactlyOnePrimaryClass`, à
  /// appeler avant). [subraceName]/[hasToughFeat] constants pour tout le
  /// calcul (RAW doc section 2.2 : "un seul calcul en une passe suffit", pas
  /// de logique "depuis quel niveau" pour une construction directe).
  static int maxHp({
    required List<DirectCreationClassBuild> classes,
    required int constitutionModifier,
    required String? subraceName,
    required bool hasToughFeat,
  }) {
    final primary = classes.firstWhere((entry) => entry.isPrimary);
    var total =
        HitPointsCalculator.maxHpAtLevel1(
          hitDie: primary.hitDie,
          constitutionModifier: constitutionModifier,
        ) +
        HitPointBonusRules.perLevelBonus(
          subraceName: subraceName,
          hasToughFeat: hasToughFeat,
          levelingClassName: primary.className,
          levelingSubclassName: primary.subclassName,
        );

    for (final entry in classes) {
      // La classe de départ a déjà compté son niveau 1 ci-dessus : il ne lui
      // reste que `level - 1` "autres niveaux" à ajouter, contre `level`
      // entiers pour toute classe additionnelle (RAW doc section 2.2 point
      // 2 : "y compris les niveaux >= 2 de la classe de départ elle-même").
      final extraLevels = entry.isPrimary ? entry.level - 1 : entry.level;
      for (var i = 0; i < extraLevels; i++) {
        total +=
            LevelUpHitPointsCalculator.hpGain(
              rolledOrAverageValue: LevelUpHitPointsCalculator.averageValue(
                entry.hitDie,
              ),
              constitutionModifier: constitutionModifier,
            ) +
            HitPointBonusRules.perLevelBonus(
              subraceName: subraceName,
              hasToughFeat: hasToughFeat,
              levelingClassName: entry.className,
              levelingSubclassName: entry.subclassName,
            );
      }
    }
    return total;
  }
}
