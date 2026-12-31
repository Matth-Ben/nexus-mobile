import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_spell_slot.dart';
import 'character_spells_section.dart';

/// Carte « EMPLACEMENTS » de l'onglet « Sorts » (`V3Sorts.dc.html:43-51`,
/// ticket Project #7 #417) : le titre puis un bloc « Niv. 1 ●●●○ » par niveau,
/// à la suite, à la ligne quand la place manque.
///
/// Le crayon, calé à droite de la première rangée, ouvre la correction manuelle
/// des emplacements.
class CharacterSpellSlotsCard extends StatelessWidget {
  const CharacterSpellSlotsCard({
    required this.slots,
    required this.onCorrect,
    this.correctEnabled = true,
    super.key,
  });

  static const Key correctionKey = Key('spellSlotsCorrection');

  /// Niveaux d'emplacements utilisables de [spellSlots] (`total > 0`), triés,
  /// même entièrement dépensés, puis la magie de pacte [pactSlot] : jamais
  /// fondue dans les niveaux classiques.
  static List<CharacterSpellSlot> availableSlots(
    List<CharacterSpellSlot> spellSlots,
    CharacterSpellSlot? pactSlot,
  ) => [
    ...[
      for (final slot in spellSlots)
        if (!slot.isPact && slot.level >= 1 && slot.total > 0) slot,
    ]..sort((a, b) => a.level.compareTo(b.level)),
    if (pactSlot != null && pactSlot.total > 0) pactSlot,
  ];

  /// Résultat de [availableSlots], jamais vide.
  final List<CharacterSpellSlot> slots;

  /// `null` : pas de crayon (vue en lecture seule).
  final VoidCallback? onCorrect;

  /// `false` pendant un repos ou un lancer : crayon atténué et inactif.
  final bool correctEnabled;

  /// Écart entre deux blocs, et avant le crayon (`gap:14px`).
  static const double _gap = 14;
  static const double _runGap = 6;

  /// Entre « Niv. 1 » et ses points.
  static const double _dotsGap = 6;

  /// Le contenu de la planche fait 18,5 de haut, ses textes 13.
  static const double _inset = 2.75;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onCorrect = this.onCorrect;
    return SheetCard(
      padding: SheetCardPadding.inline,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _inset),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [
            Expanded(
              child: Wrap(
                spacing: _gap,
                runSpacing: _runGap,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Un seul mot : réduit plutôt que coupé.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Semantics(
                      container: true,
                      header: true,
                      child: Text(
                        l10n.characterSpellsTabBodySlotsCardTitle,
                        style: AppTypography.cardTitle,
                      ),
                    ),
                  ),
                  for (final slot in slots) _level(l10n, slot),
                ],
              ),
            ),
            if (onCorrect != null)
              _CorrectionButton(
                tooltip: l10n.spellSlotCorrectionSheetTitle,
                onTap: correctEnabled ? onCorrect : null,
              ),
          ],
        ),
      ),
    );
  }

  Widget _level(AppLocalizations l10n, CharacterSpellSlot slot) => Semantics(
    container: true,
    excludeSemantics: true,
    label: slot.isPact
        ? l10n.characterSpellsSectionPactSlotsSemanticLabel(
            slot.remaining,
            slot.total,
            slot.level,
          )
        : l10n.characterSpellsSectionSlotLevelSemanticLabel(
            slot.level,
            slot.remaining,
            slot.total,
          ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _dotsGap,
      children: [
        Flexible(
          child: Text(
            slot.isPact
                ? l10n.characterSpellsSlotPactShortLabel(slot.level)
                : l10n.characterSpellsSlotLevelShortLabel(slot.level),
            style: AppTypography.spellSlotLevel,
          ),
        ),
        SpellSlotDots(
          slot: slot,
          filledColor: slot.isPact ? AppColors.accentTeal : AppColors.goldEnd,
        ),
      ],
    ),
  );
}

/// Crayon de 13 à la hauteur d'une ligne de texte, zone de tap de 44×44.
class _CorrectionButton extends StatelessWidget {
  const _CorrectionButton({required this.tooltip, required this.onTap});

  static const double _size = 13;

  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.spellSlotLevel;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return Opacity(
      opacity: onTap == null ? 0.6 : 1,
      child: TapTargetExtender(
        child: Semantics(
          container: true,
          button: true,
          enabled: onTap != null,
          child: Tooltip(
            message: tooltip,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: CharacterSpellSlotsCard.correctionKey,
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  height: math.max(_size, lineHeight),
                  child: const Center(
                    widthFactor: 1,
                    child: SheetGlyphIcon(
                      SheetGlyph.pencil,
                      size: _size,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
