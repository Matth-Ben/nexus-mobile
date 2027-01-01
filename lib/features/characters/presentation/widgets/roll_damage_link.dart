import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dice_type_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/dice_notation_parser.dart';
import '../../domain/dice_roller.dart';
import 'damage_roll_sheet.dart';

/// Lien "Lancer les dégâts" — même gabarit que
/// `item_info_panel.dart::_SetPriceLink`/`_ToggleAttunedLink` (icône
/// silhouette de dé 14px + `font.body` 13 w700 `textSecondary`,
/// `ConstrainedBox(minHeight: 44)`, `InkWell` nu sans `Material` ajouté) —
/// ouvre [showDamageRollSheet] pour un seul lancer de dégâts (ticket "Dé 3D
/// façon Baldur's Gate 3", PR 2/2). Jamais affiché sur un sort (voir
/// `spell_info_panel.dart`, hors périmètre : `SpellDamageDiceExtractor` est
/// jugé insuffisamment fiable pour piloter un vrai lancer).
///
/// Jamais gaté par un `readOnly` quelconque de l'appelant : les jets de d20
/// existants (compétences/sauvegardes) sont déjà disponibles sans
/// restriction en vue partagée en lecture seule
/// (`shared_character_view_screen.dart`) — un jet de dégâts reste cohérent
/// avec ce principe.
class RollDamageLink extends StatelessWidget {
  const RollDamageLink({
    required this.label,
    required this.count,
    required this.sides,
    this.modifier = 0,
    this.damageType,
    super.key,
  });

  /// Titre de la feuille ouverte (ex. "Dégâts").
  final String label;

  final int count;
  final int sides;
  final int modifier;

  /// `null` : omis de l'affichage et du libellé d'accessibilité.
  final String? damageType;

  /// Types de dé réels que [showDamageRollSheet] sait lancer (d4/d6/d8/
  /// d10/d12, plus d100 comme paire de d10 — voir `dice_roller.dart`).
  /// [DiceNotationParser.parse] est partagé avec des usages purement
  /// décoratifs (`DiceTypeBadge`, tolérant n'importe quel `sides` via son
  /// repli cercle) : cette liste n'y est donc PAS validée, seulement ici,
  /// au point d'entrée qui déclenche une action réelle
  /// ([DieKind.fromSides], qui lève sans ce garde-fou en amont — voir le
  /// commentaire de code-reviewer sur la PR #330).
  static const _standardSides = StandardDieSides.rollable;

  /// `null` si [dice] n'est pas une notation "NdM" reconnaissable
  /// ([DiceNotationParser]), ou si le nombre de faces reconnu ne
  /// correspond à aucun dé réel (ex. donnée legacy/mal saisie en base,
  /// "1d3") — jamais affiché dans ce cas plutôt que de risquer un crash au
  /// tap (voir les appelants, ex. `item_info_panel.dart`).
  static RollDamageLink? maybe({
    required String label,
    required String dice,
    int modifier = 0,
    String? damageType,
  }) {
    final parsed = DiceNotationParser.parse(dice);
    if (parsed == null) return null;
    if (!_standardSides.contains(parsed.sides)) return null;
    return RollDamageLink(
      label: label,
      count: parsed.count,
      sides: parsed.sides,
      modifier: modifier,
      damageType: damageType,
    );
  }

  String get _notation => '${count}d$sides';

  String _semanticsLabel(AppLocalizations l10n) {
    final parts = [
      l10n.rollDamageActionLabel(_notation),
      if (modifier != 0)
        modifier < 0
            ? l10n.diceRollSemanticsModifierMinus(-modifier)
            : l10n.diceRollSemanticsModifierPlus(modifier),
      if (damageType != null) l10n.damageRollSemanticsType(damageType!),
    ];
    return parts.join(', ');
  }

  /// Ouvre la feuille du lancer, sans passer par ce lien : ligne de
  /// `CharacterPactWeaponCard`.
  void open(BuildContext context) => showDamageRollSheet(
    context,
    label: label,
    rolls: [
      DamageRollSpec(
        count: count,
        sides: sides,
        modifier: modifier,
        damageType: damageType,
      ),
    ],
    floorTotalAtZero: true,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: _semanticsLabel(l10n),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => open(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          // Jamais `mainAxisSize: MainAxisSize.min` ici : `Flexible` a
          // besoin de la largeur complète offerte par le parent pour
          // passer à la ligne à ×2,0/×3,0 sur 320 dp plutôt que déborder
          // (même gabarit que `_ToggleAttunedLink`).
          child: Row(
            children: [
              CustomPaint(
                size: const Size(14, 14),
                painter: DiceShapePainter(sides: sides),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  l10n.rollDamageLinkLabel,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
