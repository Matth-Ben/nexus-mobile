import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/segmented_toggle.dart';
import '../../../../../core/widgets/selectable_option_tile.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/dice_roller.dart';
import '../../../domain/signed_modifier_formatter.dart';

// Éléments d'affichage partagés par les feuilles de d20 (jet de compétence
// `dice_roll_sheet.dart`, jet d'attaque `weapon_attack_sheet.dart`, ticket
// Project #7 #378) et, pour `DiceEndFadeCurve`, la feuille de dégâts —
// extraits tels quels de `dice_roll_sheet.dart`.

/// Nom localisé d'un [RollMode].
String rollModeName(AppLocalizations l10n, RollMode mode) => switch (mode) {
  RollMode.normal => l10n.diceRollModeNormal,
  RollMode.advantage => l10n.diceRollModeAdvantage,
  RollMode.disadvantage => l10n.diceRollModeDisadvantage,
};

/// « plus 3 » / « moins 2 » (lecteur d'écran).
String rollModifierSemantics(AppLocalizations l10n, int modifier) =>
    modifier < 0
    ? l10n.diceRollSemanticsModifierMinus(-modifier)
    : l10n.diceRollSemanticsModifierPlus(modifier);

/// Segment « Avantage, dés 14 et 3, 3 écarté » d'un jet à deux d20, `null`
/// en mode normal.
String? rollDiceSemantics(AppLocalizations l10n, RollResult result) {
  final discarded = result.discarded;
  if (discarded == null) return null;
  return l10n.diceRollSemanticsDice(
    rollModeName(l10n, result.mode),
    result.dice[0],
    result.dice[1],
    discarded,
  );
}

/// "+ 3" / "− 2" (signe séparé du chiffre) pour la ligne de détail.
String spacedSignedModifier(int modifier) {
  final signed = SignedModifierFormatter.format(modifier);
  return '${signed.substring(0, 1)} ${signed.substring(1)}';
}

/// Fondu de la formule : derniers 200 ms du contrôleur unique.
class DiceEndFadeCurve extends Curve {
  const DiceEndFadeCurve(this.totalSeconds);

  final double totalSeconds;

  @override
  double transformInternal(double t) =>
      ((t * totalSeconds - (totalSeconds - 0.2)) / 0.2).clamp(0.0, 1.0);
}

/// Région live du résultat : vide tant que le dé roule, le libellé complet
/// n'arrive (et n'est annoncé) qu'une fois le dé posé ; le contenu visuel est
/// exclu de la sémantique (le libellé le résume).
class DiceResultLiveRegion extends StatelessWidget {
  const DiceResultLiveRegion({
    required this.settled,
    required this.label,
    required this.child,
    super.key,
  });

  final bool settled;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      label: settled ? label : '',
      child: ExcludeSemantics(child: child),
    );
  }
}

/// Sélecteur Normal / Avantage / Désavantage : bascule segmentée en une
/// ligne, en colonne de tuiles dès l'échelle de texte 1,5 (3 segments ne
/// tiennent plus sur 360 dp).
class RollModeSelector extends StatelessWidget {
  const RollModeSelector({
    required this.mode,
    required this.onChanged,
    super.key,
  });

  final RollMode mode;
  final ValueChanged<RollMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 15;

    return Semantics(
      container: true,
      label: l10n.diceRollModeGroupLabel,
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final option in RollMode.values) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: SelectableOptionTile(
                      title: rollModeName(l10n, option),
                      selected: option == mode,
                      onTap: () => onChanged(option),
                    ),
                  ),
                  if (option != RollMode.values.last)
                    const SizedBox(height: AppSpacing.xs),
                ],
              ],
            )
          : SegmentedToggle<RollMode>(
              value: mode,
              onChanged: onChanged,
              options: [
                for (final option in RollMode.values)
                  SegmentedToggleOption(
                    value: option,
                    label: rollModeName(l10n, option),
                  ),
              ],
            ),
    );
  }
}

/// Ligne de détail : formule simple en mode normal ; avec avantage/
/// désavantage, les deux d20 avec le dé écarté barré ET suivi du mot
/// « écarté » (jamais la couleur seule).
class RollResultDetail extends StatelessWidget {
  const RollResultDetail({required this.result, super.key});

  final RollResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.body(fontSize: 20, fontWeight: FontWeight.w800);

    if (result.discardedIndex == null) {
      return Text(
        l10n.diceRollSheetFormula(
          result.kept,
          SignedModifierFormatter.format(result.modifier),
          result.total,
        ),
        textAlign: TextAlign.center,
        style: style,
      );
    }

    List<InlineSpan> die(int index) {
      final value = '${result.dice[index]}';
      if (index != result.discardedIndex) return [TextSpan(text: value)];
      return [
        TextSpan(
          text: value,
          style: const TextStyle(
            decoration: TextDecoration.lineThrough,
            decorationColor: AppColors.accentBrick,
            decorationThickness: 2,
          ),
        ),
        TextSpan(text: ' (${l10n.diceRollDiscarded})'),
      ];
    }

    final tail = l10n.diceRollDetailTail(
      result.kept,
      spacedSignedModifier(result.modifier),
      result.total,
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text:
                '${l10n.diceRollDetailLead(rollModeName(l10n, result.mode))} ',
          ),
          ...die(0),
          TextSpan(text: ' ${l10n.diceRollDetailAnd} '),
          ...die(1),
          TextSpan(text: ' $tail'),
        ],
      ),
      textAlign: TextAlign.center,
      style: style,
    );
  }
}
