/// Plafond RAW 5e du nombre d'objets portant une infusion ACTIVE
/// simultanément (Artificier, "Infusion d'objets") — ticket Project #7
/// #375 (lève D93 du registre de dette technique, `docs/dette-technique.md`) :
/// 2 aux niveaux 2-5, 3 au niveau 6+, 4 au niveau 10+, 5 au niveau 14+, 6 au
/// niveau 18+ (confirmé par l'agent `regles-dnd`, migration DeepCore
/// `20261222220000_character_infused_items.sql`, qui applique la même table
/// côté serveur dans `set_character_infused_item`).
///
/// **À ne jamais confondre** avec [InfusionsKnownProgression] (nombre
/// d'infusions CONNUES, 4/6/8/10/12 aux mêmes paliers) : deux compteurs RAW
/// indépendants, voir la documentation de classe de cette dernière.
///
/// Contrairement à [MagicalTinkeringCap] (plafond dérivé d'un modificateur
/// de caractéristique, recalculé à chaque lecture), ce plafond est un palier
/// de NIVEAU pur — même structure qu'[InfusionsKnownProgression]
/// .infusionsKnownByLevel]`, une simple table niveau -> valeur.
abstract final class InfusedItemsCap {
  static const String className = 'Artificier';

  static const Map<int, int> capByLevel = {
    1: 0,
    2: 2,
    3: 2,
    4: 2,
    5: 2,
    6: 3,
    7: 3,
    8: 3,
    9: 3,
    10: 4,
    11: 4,
    12: 4,
    13: 4,
    14: 5,
    15: 5,
    16: 5,
    17: 5,
    18: 6,
    19: 6,
    20: 6,
  };

  /// Plafond courant pour un niveau d'Artificier [level] donné — `0` pour
  /// `level <= 0` (pas encore Artificier, ou niveau non résolu), plafonné à
  /// la table au niveau 20 pour toute valeur supérieure (défensif, ne
  /// devrait jamais arriver en pratique).
  static int capFor(int level) {
    if (level <= 0) return 0;
    final clamped = level > 20 ? 20 : level;
    return capByLevel[clamped] ?? 0;
  }
}
