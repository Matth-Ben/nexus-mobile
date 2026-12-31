import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ability_glyph.dart';
import '../../../../core/widgets/d20_glyph.dart';
import '../../../../core/widgets/sheet_auto_stack.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/skill_bonus_calculator.dart';
import 'dice_roll_sheet.dart';

/// "For"/"Dex"/"Con"/"Int"/"Sag"/"Cha" — dupliqué depuis
/// `character_saving_throws_card.dart` (`_abilityAbbreviations`, privée, non
/// réutilisable telle quelle), même rationale de duplication que partout
/// ailleurs dans ce dépôt. Résolution localisée via les clés `.arb`
/// partagées `characterAbilityAbbreviationXxx` — voir la doc de classe de
/// `character_saving_throws_card.dart::_abilityAbbreviations`.
Map<String, String> _abilityAbbreviations(AppLocalizations l10n) => {
  'str': l10n.characterAbilityAbbreviationStr,
  'dex': l10n.characterAbilityAbbreviationDex,
  'con': l10n.characterAbilityAbbreviationCon,
  'int': l10n.characterAbilityAbbreviationInt,
  'wis': l10n.characterAbilityAbbreviationWis,
  'cha': l10n.characterAbilityAbbreviationCha,
};

/// Carte "LES 18 COMPÉTENCES" du volet Compétences (`V3Apt.dc.html:38-169`,
/// ticket Project #7 #417) : une ligne de 28 par compétence (point de
/// maîtrise, nom, caractéristique, bonus final, bouton de jet), avec une
/// légende "maîtrisée" en tête de carte.
///
/// Chaque ligne est tappable : ouvre `showDiceRollSheet` (mini lancer de dé
/// virtuel, `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`,
/// section "Onglet Compétences") avec le bonus déjà calculé de cette
/// compétence — jamais désactivé par un `actionsDisabled` (contrairement aux
/// autres cartes de cet onglet) : un lancer de dé n'écrit jamais en base,
/// donc reste utilisable même dans la vue en lecture seule d'un personnage
/// partagé (`SharedCharacterViewScreen`).
class CharacterSkillsCard extends StatelessWidget {
  const CharacterSkillsCard({required this.results, super.key});

  /// Déjà calculés par l'appelant via `SkillBonusCalculator.computeAll` —
  /// widget purement présentationnel, même convention que
  /// `CharacterSavingThrowsCard`.
  final List<SkillBonusResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterSkillsCardTitle,
      padding: SheetCardPadding.tight,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          const _SkillDot(size: 8, filled: true),
          Flexible(
            child: SheetCardMeta(
              l10n.characterSkillsCardMasteredLegend,
              wraps: true,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, result) in results.indexed)
            _SkillRow(
              key: ValueKey('skillRow-${result.skillId}'),
              result: result,
              showDivider: index < results.length - 1,
            ),
        ],
      ),
    );
  }
}

/// Ligne d'une compétence. Lignes jointives de 28, toute la ligne est la zone
/// de tap : même exception aux 44 de Q2 que `SheetListRow.compact`.
///
/// Le nom n'est jamais coupé : dès qu'il ne tient plus à côté des trois blocs
/// de droite, ou en grande police ([AppTypography.isStackedText]), ceux-ci
/// passent dessous ([SheetAutoStack]). Seul sur sa rangée et encore trop long
/// (« Représentation » à x3,0 sur 320 dp), il est réduit. La maîtrise double
/// (expertise) garde le point plein, comme la maîtrise simple.
class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.result, required this.showDivider, super.key});

  /// Hauteur, séparateur compris (`height:28px`) ; la ligne grandit avec la
  /// police système.
  static const double _height = 28;
  static const double _gap = 8;
  static const double _dotSize = 9;

  /// Largeurs des blocs caractéristique et bonus à la taille de police ×1.
  static const double _abilityWidth = 42;
  static const double _bonusWidth = 26;

  final SkillBonusResult result;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    // Nœud à part : les textes de la ligne y sont lus ensemble.
    return Semantics(
      container: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => showDiceRollSheet(
            context,
            label: result.name,
            modifier: result.bonus,
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: _height),
            decoration: showDivider
                ? const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.rowDivider),
                    ),
                  )
                : null,
            child: SheetAutoStack(
              keepsTitleWhole: true,
              builder: (stacked) => _content(context, stacked: stacked),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, {required bool stacked}) {
    final l10n = AppLocalizations.of(context)!;
    final scale = AppTypography.textScaleOf(context);
    final mastered = result.isMastered;
    final abbreviation =
        _abilityAbbreviations(l10n)[result.abilityId] ?? result.abilityId;

    final dot = SheetAutoStackAside(
      gap: _gap,
      child: _SkillDot(size: _dotSize, filled: mastered),
    );
    final name = SheetAutoStackTitle(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          result.name,
          // Seul le point dit la maîtrise à l'écran.
          semanticsLabel: mastered
              ? '${result.name}, ${l10n.characterSkillsCardMasteredLegend}'
              : null,
          maxLines: 1,
          style: AppTypography.rowTitleCompact.copyWith(
            fontWeight: mastered ? FontWeight.w700 : null,
          ),
        ),
      ),
    );
    final ability = SheetAutoStackAside(
      gap: _gap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: _abilityWidth * scale),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (AbilityGlyph.isDrawn(result.abilityId)) ...[
              AbilityGlyph(result.abilityId),
              const SizedBox(width: 4),
            ],
            Text(
              abbreviation.toUpperCase(),
              // En majuscules, certaines voix épellent « D-E-X ».
              semanticsLabel: abbreviation,
              style: AppTypography.skillAbility,
            ),
          ],
        ),
      ),
    );
    final bonus = SheetAutoStackAside(
      gap: _gap,
      child: ConstrainedBox(
        // Même largeur sur toutes les lignes : les bonus restent alignés.
        constraints: BoxConstraints(minWidth: _bonusWidth * scale),
        child: Text(
          SignedModifierFormatter.format(result.bonus),
          textAlign: TextAlign.right,
          style: result.bonus < 0
              ? AppTypography.skillBonus.copyWith(color: AppColors.accentBrick)
              : AppTypography.skillBonus,
        ),
      ),
    );
    const roll = SheetAutoStackAside(gap: _gap, child: _RollButton());

    if (!stacked) {
      return Row(
        spacing: _gap,
        children: [
          dot,
          Expanded(child: name),
          ability,
          bonus,
          roll,
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Row(
            spacing: _gap,
            children: [
              dot,
              Expanded(child: name),
            ],
          ),
          Padding(
            // Sous le nom.
            padding: const EdgeInsets.only(left: _dotSize + _gap),
            child: Row(
              spacing: _gap,
              children: [
                Expanded(
                  child: Align(alignment: Alignment.centerLeft, child: ability),
                ),
                bonus,
                roll,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton de jet en bout de ligne (`V3Apt.dc.html:48`), décoratif : toute la
/// ligne lance le jet.
class _RollButton extends StatelessWidget {
  const _RollButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: AppColors.woodLight, width: 1.5),
      ),
      child: const D20Glyph(),
    );
  }
}

/// Point de maîtrise : plein ou vide (`V3Apt.dc.html:44, :51`).
class _SkillDot extends StatelessWidget {
  const _SkillDot({required this.size, required this.filled});

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.goldEnd : null,
        border: Border.all(
          color: filled ? AppColors.woodLight : AppColors.placeholder,
          width: 1.5,
        ),
      ),
    );
  }
}
