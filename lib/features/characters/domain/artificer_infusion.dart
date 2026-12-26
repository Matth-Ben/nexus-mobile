import '../../../core/utils/french_text_normalizer.dart';

/// Infusions d'Artificier (TCE) dont l'app calcule un effet chiffré, ou
/// qu'elle doit reconnaître (« Réplique d'objet magique »).
///
/// Seul endroit qui associe un NOM d'infusion à sa mécanique (ticket Nexus
/// #400, D371) : bonus d'arme (`WeaponAttackCalculator.infusionBonusFor`), CA
/// (`ArmorClassCalculator.compute`) et harmonisation d'une réplique
/// (`KnownInfusion.isReplica`). L'app ne connaît l'infusion d'un objet que par
/// son nom (`character_class_options.chosen_value`, FR du catalogue DeepCore
/// à l'écriture) : la reconnaissance accepte le nom FR, ses variantes de
/// traduction et le nom anglais, sans accents ni casse ni espaces superflus
/// ([FrenchTextNormalizer]). DeepCore reconnaît les mêmes infusions par la
/// traduction EN de `class_options` (`private.character_armor_class`,
/// `set_character_infused_item`).
enum ArtificerInfusion {
  /// Arme améliorée (Enhanced Weapon) : +1 attaque et dégâts, +2 dès le
  /// niveau 10 d'Artificier.
  enhancedWeapon({'arme amelioree', 'enhanced weapon'}),

  /// Arme radieuse (Radiant Weapon) : +1 attaque et dégâts.
  radiantWeapon({'arme radieuse', 'arme rayonnante', 'radiant weapon'}),

  /// Arme boomerang (Returning Weapon) : +1 attaque et dégâts.
  returningWeapon({'arme boomerang', 'arme de retour', 'returning weapon'}),

  /// Tir répété (Repeating Shot) : +1 attaque et dégâts.
  repeatingShot({'tir repete', 'repeating shot'}),

  /// Défense améliorée (Enhanced Defense) : +1 à la CA, +2 dès le niveau 10
  /// d'Artificier, sur l'armure ou le bouclier retenu.
  enhancedDefense({'defense amelioree', 'enhanced defense'}),

  /// Bouclier de répulsion (Repulsion Shield) : +1 à la CA sur le bouclier
  /// retenu, harmonisation requise.
  repulsionShield({'bouclier de repulsion', 'repulsion shield'}),

  /// Réplique d'objet magique (Replicate Magic Item) : harmonisation selon
  /// l'objet répliqué.
  replicateMagicItem({"replique d'objet magique", 'replicate magic item'});

  const ArtificerInfusion(this._names);

  /// Noms reconnus, déjà normalisés ([FrenchTextNormalizer.normalize]).
  final Set<String> _names;

  /// Infusion reconnue d'après [name] (FR, variante ou EN, sans accents ni
  /// casse), `null` pour toute autre infusion (aucun effet calculé).
  static ArtificerInfusion? recognize(String name) {
    final key = FrenchTextNormalizer.normalize(name);
    for (final infusion in values) {
      if (infusion._names.contains(key)) return infusion;
    }
    return null;
  }
}
