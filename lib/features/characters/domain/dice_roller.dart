import 'dart:math';

/// Mode d'un jet de d20 : normal, avec avantage (on garde le plus haut de
/// deux d20) ou avec désavantage (on garde le plus bas). Saisi par le joueur,
/// jamais déduit ni persisté (P2, décision du 11/11/2026).
enum RollMode { normal, advantage, disadvantage }

/// Résultat d'un jet de d20 avec modificateur. Les deux dés tirés sont
/// conservés ([dice]) même quand l'un est écarté.
class RollResult {
  const RollResult({
    required this.dice,
    required this.kept,
    required this.modifier,
    required this.mode,
  });

  /// Dés tirés dans l'ordre : 1 en mode normal, 2 avec avantage/désavantage.
  final List<int> dice;

  /// Dé retenu : le max (avantage), le min (désavantage) ou l'unique dé.
  final int kept;

  final int modifier;
  final RollMode mode;

  int get total => kept + modifier;

  /// Dé écarté (`null` en mode normal). À égalité, c'est le second dé.
  int? get discarded {
    if (dice.length < 2) return null;
    return kept == dice[0] ? dice[1] : dice[0];
  }

  /// Indice du dé écarté dans [dice] (`null` en mode normal) : le second en
  /// cas d'égalité.
  int? get discardedIndex {
    if (dice.length < 2) return null;
    return kept == dice[0] ? 1 : 0;
  }

  /// 20 naturel / 1 naturel : toujours évalués sur le dé GARDÉ, jamais sur le
  /// dé écarté.
  bool get isNaturalTwenty => kept == 20;
  bool get isNaturalOne => kept == 1;
}

/// Résultat d'un jet de dégâts "NdM + modificateur" (ex. "1d8+2", "2d6") —
/// API séparée de [RollMode]/[RollResult] (jamais détournée pour un jet de
/// dégâts) : RAW incontestable, un jet de dégâts n'a jamais d'avantage/
/// désavantage (ticket "Dé 3D façon Baldur's Gate 3", PR 2/2). Tous les dés
/// comptent pour le total, aucun n'est "écarté".
class DamageRollResult {
  const DamageRollResult({
    required this.dice,
    required this.sides,
    required this.modifier,
  });

  /// Valeurs tirées, une par dé, dans l'ordre du tirage — toutes comptent.
  final List<int> dice;

  /// Nombre de faces de chaque dé (tous identiques, ex. 8 pour "2d8").
  final int sides;

  final int modifier;

  int get diceTotal => dice.fold(0, (sum, value) => sum + value);

  /// Total BRUT, éventuellement négatif (ex. 1d4 (1) − 2 = −1) : jamais
  /// plafonné ici, pour qu'un lancer qui n'est pas un jet de dégâts (lancer
  /// libre) ne reçoive jamais un 0 à tort. Le plancher des dégâts est
  /// appliqué par l'affichage via [DamageTotalFloor].
  int get total => diceTotal + modifier;
}

/// Plancher à 0 des jets de DÉGÂTS (décision de Matthias du 23/12/2026,
/// ticket Project #7 #378 : un modificateur négatif ne soigne jamais la
/// cible) — seule source de vérité de cette règle, lue par
/// `damage_roll_sheet.dart` (`floorTotalAtZero`). [floorAtZero] `false`
/// (lancer libre) : le total brut est rendu tel quel.
abstract final class DamageTotalFloor {
  /// `true` si [rawTotal] doit être ramené à 0.
  static bool isFloored(int rawTotal, {required bool floorAtZero}) =>
      floorAtZero && rawTotal < 0;

  /// Total affiché : 0 si [isFloored], sinon [rawTotal].
  static int apply(int rawTotal, {required bool floorAtZero}) =>
      isFloored(rawTotal, floorAtZero: floorAtZero) ? 0 : rawTotal;
}

/// Résultat d'un jet de d100 "percentile" (paire de d10 RAW standard) : un
/// d10 lit les dizaines (00, 10, ..., 90), l'autre les unités (0..9) — voir
/// `dice3d/d100_tens_labels.dart`. [tensDie]/[unitsDie] sont les tirages BRUTS
/// (1..10, "10" représentant la face "0" du d10, même convention que
/// `PentagonalTrapezohedron.faceValues`) ; [tensValue]/[unitsValue] en
/// déduisent la valeur numérique réellement utilisée.
class D100RollResult {
  const D100RollResult({
    required this.tensDie,
    required this.unitsDie,
    required this.modifier,
  });

  /// Tirage brut (1..10) du d10 "dizaines".
  final int tensDie;

  /// Tirage brut (1..10) du d10 "unités".
  final int unitsDie;

  final int modifier;

  /// Valeur numérique de dizaines (0, 10, ..., 90) — `tensDie == 10` vaut 0.
  int get tensValue => (tensDie % 10) * 10;

  /// Valeur numérique d'unités (0..9) — `unitsDie == 10` vaut 0.
  int get unitsValue => unitsDie % 10;

  /// Total des deux dés (avant modificateur) : `tensValue + unitsValue`,
  /// SAUF le cas 00 + 0 qui vaut 100 (règle RAW standard du d100, pas 0).
  int get diceTotal {
    final t = tensValue, u = unitsValue;
    return t == 0 && u == 0 ? 100 : t + u;
  }

  int get total => diceTotal + modifier;
}

/// Un lancer de dégâts à décrire à [DiceRoller.rollDamage]/[DiceRoller
/// .rollD100] : [count] dés à [sides] faces (ex. 2d6 : `count: 2, sides: 6`),
/// un éventuel [modifier] et le [damageType] affiché à côté du total
/// ("tranchant", "feu"...) — `null` si inconnu (jamais affiché dans ce cas,
/// voir `roll_damage_link.dart`/`damage_roll_sheet.dart`).
///
/// [sides] == 100 déclenche un jet de d100 (paire de d10, voir
/// [D100RollResult]) plutôt qu'un dé à 100 faces ; [count] est alors ignoré
/// (toujours un seul jet de d100).
class DamageRollSpec {
  const DamageRollSpec({
    required this.count,
    required this.sides,
    this.modifier = 0,
    this.damageType,
  });

  final int count;
  final int sides;
  final int modifier;
  final String? damageType;

  /// Notation "NdM" normalisée (ex. "1d8", "2d6", "1d100").
  String get notation => '${sides == 100 ? 1 : count}d$sides';
}

/// Faces de dés réellement lançables par les feuilles de dés animés
/// (`DieKind.fromSides` lève pour toute autre valeur) — seule source de ces
/// listes (ticket Project #7 #378, revue de code).
abstract final class StandardDieSides {
  /// Dés d'arme : d4, d6, d8, d10, d12 (jamais de d100 pour une arme).
  static const Set<int> weapon = {4, 6, 8, 10, 12};

  /// Dés d'arme plus le d100 (lancé en paire de d10).
  static const Set<int> rollable = {...weapon, 100};
}

/// Tirage pur de dés — "mini lancer de dé virtuel" des jets de
/// compétences/caractéristiques de la fiche personnage, voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
/// "Onglet Compétences".
///
/// [random] injectable (défaut `Random()`, non déterministe) pour rester
/// testable — un test qui appellerait `Random()` directement ne pourrait
/// jamais vérifier une valeur précise, seulement un intervalle.
abstract final class DiceRoller {
  /// Résultat entre 1 et 20 inclus.
  static int rollD20({Random? random}) => rollDie(20, random: random);

  /// Un dé à [sides] faces : résultat entre 1 et [sides] inclus.
  static int rollDie(int sides, {Random? random}) {
    assert(sides >= 2, 'Un dé a au moins 2 faces.');
    return (random ?? Random()).nextInt(sides) + 1;
  }

  /// Jet de d20 avec [mode] et [modifier]. Le premier dé est tiré d'abord,
  /// puis le second seulement avec avantage/désavantage (en mode normal, la
  /// séquence de [random] est donc identique à [rollD20]).
  static RollResult rollD20Check({
    RollMode mode = RollMode.normal,
    int modifier = 0,
    Random? random,
  }) {
    final rng = random ?? Random();
    final first = rollDie(20, random: rng);
    if (mode == RollMode.normal) {
      return RollResult(
        dice: [first],
        kept: first,
        modifier: modifier,
        mode: mode,
      );
    }
    final second = rollDie(20, random: rng);
    final kept = mode == RollMode.advantage
        ? max(first, second)
        : min(first, second);
    return RollResult(
      dice: [first, second],
      kept: kept,
      modifier: modifier,
      mode: mode,
    );
  }

  /// Jet de dégâts "NdM + modificateur" (ex. 1d8, 2d6) : [count] dés à
  /// [sides] faces, tous comptés (jamais d'avantage/désavantage ni de dé
  /// écarté — voir [DamageRollResult]). [sides] == 100 n'est jamais passé
  /// ici : un d100 se tire avec [rollD100] (paire de d10), pas comme un dé à
  /// 100 faces.
  static DamageRollResult rollDamage({
    required int count,
    required int sides,
    int modifier = 0,
    Random? random,
  }) {
    assert(count >= 1, 'Un jet de dégâts tire au moins un dé.');
    assert(
      sides >= 2 && sides != 100,
      'Faces invalides pour rollDamage : $sides (un d100 se tire avec rollD100).',
    );
    final rng = random ?? Random();
    return DamageRollResult(
      dice: [for (var i = 0; i < count; i++) rollDie(sides, random: rng)],
      sides: sides,
      modifier: modifier,
    );
  }

  /// Jet de d100 "percentile" : une paire de d10 (dizaines puis unités), RAW
  /// standard — voir [D100RollResult].
  static D100RollResult rollD100({int modifier = 0, Random? random}) {
    final rng = random ?? Random();
    final tens = rollDie(10, random: rng);
    final units = rollDie(10, random: rng);
    return D100RollResult(tensDie: tens, unitsDie: units, modifier: modifier);
  }
}
