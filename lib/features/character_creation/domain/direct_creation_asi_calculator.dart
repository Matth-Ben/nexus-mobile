import '../../characters/domain/level_up_block_reason.dart';
import 'direct_creation_class_build.dart';

/// Dons/augmentations de caractéristique (ASI) gagnés par un personnage
/// construit DIRECTEMENT à un niveau N — `docs/regles-creation-niveau-n.md`
/// section 4.
///
/// Décision déjà actée (pas le RAW strict Guerrier/Roublard) : réutilise
/// directement `LevelUpBlockRules.abilityScoreImprovementLevels`, comptés
/// PAR CLASSE sur le niveau DANS cette classe, jamais le niveau total du
/// personnage — chaque classe calcule ses propres seuils indépendamment.
abstract final class DirectCreationAsiCalculator {
  /// Seuils d'ASI atteints par un niveau de classe [classLevel], triés par
  /// ordre croissant (ex. niveau de classe 10 -> `[4, 8]`) — un seuil par
  /// carte de l'écran "Dons & augmentations"
  /// (`domain/direct_creation_asi_step_planner.dart`), qui en a besoin
  /// individuellement (pas seulement leur compte) pour afficher "niveau
  /// {classLevel}" sur chaque carte.
  static List<int> thresholdsForClassLevel(int classLevel) =>
      LevelUpBlockRules.abilityScoreImprovementLevels
          .where((level) => level <= classLevel)
          .toList()
        ..sort();

  /// Nombre d'ASI cumulés pour un niveau de classe [classLevel] (table
  /// cumulative RAW doc section 4 : 0 aux niveaux 1-3, 1 aux niveaux 4-7, 2
  /// aux niveaux 8-11, 3 aux niveaux 12-15, 4 aux niveaux 16-18, 5 aux
  /// niveaux 19-20).
  static int asiCountForClassLevel(int classLevel) =>
      thresholdsForClassLevel(classLevel).length;

  /// Total pour [classes] = somme de [asiCountForClassLevel] appliquée au
  /// niveau de CHAQUE classe séparément.
  static int totalAsiCount(List<DirectCreationClassBuild> classes) =>
      totalAsiCountForLevels(classes.map((entry) => entry.level));

  /// Variante de [totalAsiCount] quand seuls les niveaux de classe sont
  /// connus (pas encore leur nom/dé de vie, voir [DirectCreationClassBuild])
  /// — utilisée pour une décision de navigation qui ne doit pas dépendre du
  /// catalogue de classes (voir
  /// `presentation/ability_score_step_screen.dart::_submit`).
  static int totalAsiCountForLevels(Iterable<int> classLevels) =>
      classLevels.fold(0, (sum, level) => sum + asiCountForClassLevel(level));
}
