import '../../../core/rules/character_class.dart';
import 'character_class_feature.dart';

/// Utilisations d'une aptitude à un niveau de classe donné : [max], ou aucun
/// compteur si [unlimited].
typedef ClassFeatureUses = ({int? max, bool unlimited});

/// Nombre d'utilisations des aptitudes de classe que `class_features` ne sait
/// pas exprimer (ticket Nexus #444). Deux écarts :
/// - un même pouvoir y a une ligne par palier (`Conduit divin`, `Conduit divin
///   (2/repos)`...) : [collapseTiers] n'en garde qu'une ;
/// - une ligne n'y porte qu'un nombre fixe alors que le total suit le niveau
///   (Rage, Source de magie, Présage) : [usesAt].
///
/// Valeurs des règles de 2014, validées par `regles-dnd`, appliquées aussi aux
/// personnages 2024 (décision de Matthias du 02/01/2027 : le texte affiché est
/// celui de 2014, les valeurs 2024 viendront avec leurs textes, #445).
///
/// Toujours repérées par classe ET nom exact, jamais par le nom seul : trois
/// serments de Paladin ont aussi une aptitude « Conduit divin ». Le niveau est
/// celui de la classe qui porte l'aptitude, jamais le niveau total.
abstract final class ClassFeatureUseRules {
  static const _rage = 'Rage';
  static const _sorceryPoints = 'Source de magie';

  /// Sans effet à ce jour : la base n'a pas de compteur pour cette aptitude,
  /// qui reste donc passive ([usesAt]). À venir avec #445.
  static const _portent = 'Présage';
  static const _wildShape = 'Forme sauvage';
  static const _improvedWildShape = 'Forme sauvage améliorée';

  /// Nom de chaque ligne de palier -> pouvoir affiché.
  ///
  /// Les quatre « Arcanum mystique » de l'Occultiste n'y sont pas : ce sont
  /// quatre sorts différents, chacun avec son utilisation.
  static const _powerByTierName = <CharacterClass, Map<String, String>>{
    CharacterClass.cleric: {
      'Conduit divin': 'Conduit divin',
      'Conduit divin (2/repos)': 'Conduit divin',
      'Conduit divin (3/repos)': 'Conduit divin',
    },
    CharacterClass.druid: {
      _wildShape: _wildShape,
      _improvedWildShape: _wildShape,
    },
    CharacterClass.fighter: {
      'Fougue guerrière': 'Fougue guerrière',
      'Fougue (2)': 'Fougue guerrière',
      'Inflexible (1)': 'Inflexible',
      'Inflexible (2)': 'Inflexible',
      'Inflexible (3)': 'Inflexible',
    },
  };

  /// Aptitudes dont le total dépend du niveau au-delà de la ligne en base.
  static const _levelScaledNames = <CharacterClass, Set<String>>{
    CharacterClass.barbarian: {_rage},
    CharacterClass.sorcerer: {_sorceryPoints},
    CharacterClass.wizard: {_portent},
    CharacterClass.druid: {_wildShape, _improvedWildShape},
  };

  /// Utilisations de l'aptitude [name] de [className] au niveau de classe
  /// [level]. [staticMax] (nombre en base) partout où les règles n'en disent
  /// pas plus, et pour une aptitude sans compteur (`null`), qui le reste.
  static ClassFeatureUses usesAt({
    required String? className,
    required String? name,
    required int level,
    required int? staticMax,
  }) {
    if (staticMax == null || !_isLevelScaled(className, name)) {
      return (max: staticMax, unlimited: false);
    }
    return switch (name) {
      _rage => switch (level) {
        >= 20 => (max: null, unlimited: true),
        >= 17 => (max: 6, unlimited: false),
        >= 12 => (max: 5, unlimited: false),
        >= 6 => (max: 4, unlimited: false),
        >= 3 => (max: 3, unlimited: false),
        _ => (max: 2, unlimited: false),
      },
      _sorceryPoints => (max: level, unlimited: false),
      _portent => (max: level >= 14 ? 3 : 2, unlimited: false),
      // Le nombre en base est juste jusqu'au niveau 19.
      _wildShape ||
      _improvedWildShape when level >= 20 => (max: null, unlimited: true),
      _ => (max: staticMax, unlimited: false),
    };
  }

  /// Noms en base des aptitudes de [className] dont [usesAt] corrige le total.
  static Set<String> levelScaledNamesOf(String? className) =>
      _levelScaledNames[CharacterClass.fromFrenchName(className)] ?? const {};

  static bool _isLevelScaled(String? className, String? name) =>
      levelScaledNamesOf(className).contains(name);

  /// Classe de [classNames] dont une règle ci-dessus vise l'aptitude [name],
  /// `null` si aucune — pour une source qui n'indique pas la classe de chaque
  /// aptitude (vue partagée, qui n'envoie que des aptitudes de classe de base).
  static String? classNameFor(String name, Iterable<String> classNames) {
    for (final className in classNames) {
      final characterClass = CharacterClass.fromFrenchName(className);
      if ((_powerByTierName[characterClass]?.containsKey(name) ?? false) ||
          _isLevelScaled(className, name)) {
        return className;
      }
    }
    return null;
  }

  /// Remplace les paliers d'un même pouvoir par une seule aptitude, sous le nom
  /// du pouvoir : la ligne du palier le plus haut (son texte reprend celui des
  /// autres), avec le niveau auquel le pouvoir a été obtenu.
  ///
  /// [attained] : aptitudes atteintes et classe qui les donne, `null` pour une
  /// aptitude de sous-classe (jamais regroupée). Une ligne sans compteur n'est
  /// jamais regroupée non plus.
  ///
  /// Une dépense faite sur un palier inférieur avant le passage de niveau est
  /// conservée (voir [CharacterClassFeature.copyWithTierUses]). Le repos
  /// remplit toutes les lignes du pouvoir, masquées comprises : une vieille
  /// dépense ne survit donc pas à un repos qui le recharge.
  static List<CharacterClassFeature> collapseTiers(
    Iterable<({String? className, CharacterClassFeature feature})> attained,
  ) {
    final result = <CharacterClassFeature>[];
    final tiersByPower =
        <(CharacterClass, String), List<CharacterClassFeature>>{};
    for (final (:className, :feature) in attained) {
      final characterClass = CharacterClass.fromFrenchName(className);
      final power = _powerByTierName[characterClass]?[feature.name];
      if (characterClass == null ||
          power == null ||
          (feature.usesMax == null && !feature.isUnlimited)) {
        result.add(feature);
        continue;
      }
      tiersByPower.putIfAbsent((characterClass, power), () => []).add(feature);
    }

    tiersByPower.forEach((key, tiers) {
      tiers.sort((a, b) {
        final byLevel = a.level.compareTo(b.level);
        return byLevel != 0 ? byLevel : a.id.compareTo(b.id);
      });
      final lowerTiers = tiers.sublist(0, tiers.length - 1);
      var merged = tiers.last.copyAsPower(
        name: key.$2,
        level: tiers.first.level,
        // Renseignée sur certains paliers seulement (« Fougue guerrière », pas
        // « Fougue (2) ») ; 'passive' est le défaut de la colonne.
        activatedAs: tiers.lastWhere(
          (tier) => tier.activation != 'passive',
          orElse: () => tiers.last,
        ),
        lowerTiers: [
          for (final tier in lowerTiers) (id: tier.id, usesMax: tier.usesMax),
        ],
      );
      for (final tier in lowerTiers) {
        if (tier.usesRemaining case final remaining?) {
          merged = merged.copyWithTierUses(tier.id, remaining);
        }
      }
      result.add(merged);
    });
    return result;
  }
}
