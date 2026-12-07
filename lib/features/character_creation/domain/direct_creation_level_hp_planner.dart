import '../../characters/domain/level_up_hit_points_calculator.dart';
import 'direct_creation_class_build.dart';

/// Lignes `character_level_hp` (historique/audit, voir la documentation de
/// `data/character_creation_repository.dart::createCharacter`) pour un
/// personnage construit DIRECTEMENT à un niveau N (1 à 20), mono ou
/// multiclasse — ticket Project #7 PR 4/6.
///
/// Cette table est purement un historique (jamais relue pour calculer quoi
/// que ce soit ailleurs dans ce dépôt, voir le dé de vie
/// `domain/hit_dice_pool.dart`, qui lit `character_classes.level` et non
/// cette table) : il n'y a donc pas de "bonne" façon RAW unique de répartir
/// les N niveaux du personnage entre les classes du build dans cet historique
/// (RAW doc section 0 : aucun ordre chronologique n'est requis). La
/// répartition choisie ici reprend EXACTEMENT l'ordre d'itération de
/// [DirectCreationHitPointsCalculator.maxHp] (classe de départ d'abord — son
/// niveau 1 compte le dé MAXIMUM, ses niveaux suivants la valeur MOYENNE —
/// puis chaque classe additionnelle, tous ses niveaux à la valeur MOYENNE),
/// pour qu'un lecteur qui somme ces lignes retrouve exactement le même total
/// (hors bonus `HitPointBonusRules`, jamais inclus dans `hp_rolled` — même
/// convention que la ligne niveau 1 déjà écrite par ce fichier avant ce
/// ticket).
abstract final class DirectCreationLevelHpPlanner {
  /// Une ligne par niveau de personnage, 1 à N (= somme des niveaux de
  /// [classes]) — `level` strictement croissant et sans trou, jamais un
  /// niveau de classe individuel.
  static List<({int level, int hpRolled})> rows(
    List<DirectCreationClassBuild> classes,
  ) {
    final primary = classes.firstWhere((entry) => entry.isPrimary);
    final result = <({int level, int hpRolled})>[
      (level: 1, hpRolled: primary.hitDie),
    ];

    var level = 2;
    final ordered = [primary, ...classes.where((entry) => !entry.isPrimary)];
    for (final entry in ordered) {
      final extraLevels = entry.isPrimary ? entry.level - 1 : entry.level;
      for (var i = 0; i < extraLevels; i++) {
        result.add((
          level: level,
          hpRolled: LevelUpHitPointsCalculator.averageValue(entry.hitDie),
        ));
        level++;
      }
    }
    return result;
  }
}
