import 'dice_roller.dart';

/// Notation et bornes d'un lancer libre (ticket Project #7 #378), affichées
/// par la ligne d'aperçu de `free_dice_roll_sheet.dart` : « 2d6 + 3 —
/// résultat entre 5 et 15 ». Bornes négatives possibles (pas de plancher :
/// le lancer libre n'est pas un jet de dégâts).
class FreeDiceRange {
  const FreeDiceRange._({
    required this.notation,
    required this.min,
    required this.max,
  });

  /// [count] est ignoré pour un d100 (toujours un seul jet, voir
  /// [DamageRollSpec.notation]).
  factory FreeDiceRange.of({
    required int count,
    required int sides,
    required int modifier,
  }) {
    final spec = DamageRollSpec(count: count, sides: sides);
    final dice = sides == 100 ? 1 : count;
    final sign = modifier < 0 ? '−' : '+';
    return FreeDiceRange._(
      notation: modifier == 0
          ? spec.notation
          : '${spec.notation} $sign ${modifier.abs()}',
      min: dice + modifier,
      max: dice * sides + modifier,
    );
  }

  /// « 2d6 + 3 », « 1d20 », « 1d8 − 2 ».
  final String notation;
  final int min;
  final int max;
}
