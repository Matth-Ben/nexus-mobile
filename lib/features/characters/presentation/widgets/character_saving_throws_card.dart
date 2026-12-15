import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/saving_throw_calculator.dart';
import '../../domain/signed_modifier_formatter.dart';
import 'dice_roll_sheet.dart';

/// "For"/"Dex"/"Con"/"Int"/"Sag"/"Cha" — dupliqué depuis
/// `character_creation/domain/race_summary_formatter.dart`
/// (`_abilityAbbreviations`, privée, non réutilisable telle quelle), même
/// rationale de duplication que `summary_step_screen.dart`. Résolution
/// localisée via les clés `.arb` partagées `characterAbilityAbbreviationXxx`
/// (chantier "traduction de l'app" Phase B, lot "Characters — fiche
/// (identité/statistiques)") — mêmes clés que `character_skills_card.dart`,
/// même principe que `characterLevelAbbreviation` (clé `.arb` réutilisée,
/// code Dart dupliqué).
Map<String, String> _abilityAbbreviations(AppLocalizations l10n) => {
  'str': l10n.characterAbilityAbbreviationStr,
  'dex': l10n.characterAbilityAbbreviationDex,
  'con': l10n.characterAbilityAbbreviationCon,
  'int': l10n.characterAbilityAbbreviationInt,
  'wis': l10n.characterAbilityAbbreviationWis,
  'cha': l10n.characterAbilityAbbreviationCha,
};

/// "Sauvegarde de Force" / "Strength saving throw" : libellé accessible d'une
/// ligne et titre de la feuille de dés qu'elle ouvre.
String _savingThrowLabel(AppLocalizations l10n, String abilityKey) =>
    switch (abilityKey) {
      'str' => l10n.characterSavingThrowLabelStr,
      'dex' => l10n.characterSavingThrowLabelDex,
      'con' => l10n.characterSavingThrowLabelCon,
      'int' => l10n.characterSavingThrowLabelInt,
      'wis' => l10n.characterSavingThrowLabelWis,
      'cha' => l10n.characterSavingThrowLabelCha,
      _ => l10n.characterSavingThrowsCardTitle,
    };

/// Carte "Jets de sauvegarde" de l'onglet "Personnage" : les 6
/// caractéristiques (pas 4, voir la spec de la tâche qui a produit ce
/// fichier), dans l'ordre canonique For/Dex/Con/Int/Sag/Cha.
class CharacterSavingThrowsCard extends StatelessWidget {
  const CharacterSavingThrowsCard({required this.results, super.key});

  /// Déjà calculés par l'appelant via `SavingThrowCalculator.computeAll` —
  /// widget purement présentationnel.
  final List<SavingThrowResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
        // Aucune ombre (ticket Project #7 #348, point 6) : la maquette ne
        // porte pas de `box-shadow` sur cette carte — l'ancienne
        // `shadow.element-pop` (ticket #346, point 11) lui avait été
        // appliquée à tort, depuis une capture d'écran de la maquette.
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.characterSavingThrowsCardTitle,
                  style: AppTypography.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              // Légende "• maîtrisé" (ticket Project #7 #346, point 9) —
              // comparaison directe à la maquette "FicheV2Multi", absente
              // avant ce correctif.
              Text(
                '• ${l10n.characterSavingThrowProficient}',
                style: AppTypography.body(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              for (final result in results) _SavingThrowItem(result: result),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavingThrowItem extends StatelessWidget {
  const _SavingThrowItem({required this.result});

  final SavingThrowResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = _savingThrowLabel(l10n, result.abilityKey);
    final bonusPhrase = result.bonus < 0
        ? l10n.diceRollSemanticsModifierMinus(-result.bonus)
        : l10n.diceRollSemanticsModifierPlus(result.bonus);
    final stateLabel = result.isProficient
        ? l10n.characterSavingThrowProficient
        : l10n.characterSavingThrowNotProficient;

    // Valeur du bonus — pastille encadrée dorée si maîtrisé (ticket Project
    // #7 #346, point 9 : remplace l'ancien point 8px + texte plat par une
    // pastille `goldEnd`/`cardEmphasis`, comparaison directe à la maquette
    // "FicheV2Multi"), texte nu sinon.
    final bonusText = Text(
      SignedModifierFormatter.format(result.bonus),
      style: AppTypography.body(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        // `textPrimary` (pas `textSecondary`) : aligné sur
        // `character_skills_card.dart::_SkillRow`, même rôle visuel (bonus
        // final en gras) — incohérence entre les deux cartes signalée en
        // revue direction-artistique.
        color: result.bonus < 0 ? AppColors.accentBrick : AppColors.textPrimary,
      ),
    );
    final bonusValue = result.isProficient
        ? Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 1,
            ),
            decoration: BoxDecoration(
              color: AppColors.parchmentCardAlt,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: AppColors.goldEnd,
                width: AppBorders.cardEmphasis,
              ),
            ),
            child: bonusText,
          )
        : bonusText;

    // Chaque caractéristique dans sa propre case (point 9, "esprit de la
    // grille à 6 boîtes" de la maquette) — ligne tappable (comme les tuiles
    // de caractéristique) : ouvre la feuille de dés avec le bonus déjà
    // calculé par `SavingThrowCalculator`, maîtrise comprise. Zone de
    // tap >= 44.
    return Semantics(
      button: true,
      label: label,
      // Bonus signé et état de maîtrise : sans `value`, `excludeSemantics`
      // masquerait « For +5 » et l'état de maîtrise aux lecteurs d'écran.
      value: '$bonusPhrase, $stateLabel',
      excludeSemantics: true,
      onTap: () => _roll(context, label),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => _roll(context, label),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 52),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.parchmentCardAlt,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: AppColors.woodLight,
                width: AppBorders.card,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _abilityAbbreviations(l10n)[result.abilityKey] ??
                      result.abilityKey,
                  style: AppTypography.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                bonusValue,
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _roll(BuildContext context, String label) {
    showDiceRollSheet(context, label: label, modifier: result.bonus);
  }
}
