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
              // avant ce correctif. Point rond doré SÉPARÉ + texte brun
              // feutré (ticket Project #7 #352, point 4 : le "•" était un
              // simple caractère texte `textSecondary`, jugé « déjà
              // correct » à tort au ticket #350 — valeur exacte de
              // `FicheV2.dc.html.html:138`, même patron que le point devant
              // chaque libellé de caractéristique maîtrisée dans la grille).
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.goldEnd,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    l10n.characterSavingThrowProficient,
                    style: AppTypography.body(
                      // 10 (ticket Project #7 #356, point 2) — DÉROGATION
                      // VOULUE à la valeur source de la maquette (9px),
                      // demandée explicitement par Matthias le 16/12/2026
                      // pour la lisibilité (pas un écart à corriger vers
                      // la maquette). Alignée sur le titre voisin "JETS DE
                      // SAUVEGARDE", déjà à 10px dans la même ligne. Un
                      // futur ticket de fidélité maquette ne doit PAS la
                      // ramener à 9px sans relire cette décision.
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Grille à 6 colonnes ÉGALES (`Row` de `Expanded`, `gap:6px`) —
          // ticket Project #7 #350, point 6 : valeur exacte du fichier
          // source de la maquette (`FicheV2.dc.html.html:140-165` :
          // `grid-template-columns:repeat(6,1fr)`), contre le `Wrap` d'avant
          // ce correctif (colonnes de largeur variable selon le contenu,
          // jamais alignées en grille).
          Row(
            children: [
              for (var i = 0; i < results.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _SavingThrowItem(result: results[i])),
              ],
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
    final isProficient = result.isProficient;

    // Chaque caractéristique dans sa propre case d'une grille à 6 colonnes
    // (voir `CharacterSavingThrowsCard.build`) — ligne tappable (comme les
    // tuiles de caractéristique) : ouvre la feuille de dés avec le bonus
    // déjà calculé par `SavingThrowCalculator`, maîtrise comprise. Zone de
    // tap >= 44.
    //
    // Indicateur de maîtrise (ticket Project #7 #350, point 6, valeur
    // exacte du fichier source de la maquette) : fond + bordure de TOUTE LA
    // CASE ([AppColors.savingThrowProficientBackground]/[AppColors.goldEnd])
    // + un point 5×5 [AppColors.goldEnd] AVANT le libellé — contre l'ancienne
    // pastille dorée encadrant seulement le bonus (ticket #346, point 9),
    // qui ne correspond à aucun style réel de la maquette une fois son
    // fichier source consulté.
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
          borderRadius: BorderRadius.circular(4),
          onTap: () => _roll(context, label),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            // `padding:4px 0 3px` (`FicheV2.dc.html.html:142`) : vertical
            // asymétrique (4 en haut, 3 en bas), AUCUN padding horizontal —
            // la case elle-même (`Expanded`, 1/6 de la largeur de la carte)
            // fixe la largeur, pas ce padding.
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isProficient
                  ? AppColors.savingThrowProficientBackground
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: isProficient ? AppColors.goldEnd : AppColors.gaugeTrack,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // `FittedBox` (bug confirmé en revue de code, ticket Project
                // #7 #361 : ce contenu n'avait jamais été exercé à une
                // échelle de police extrême avant que cette carte ne soit
                // réutilisée sur `shared_character_view_screen.dart`, seul
                // écran à la fois sous `displayScaleFactors`/
                // `displayScaleWidths` ET à monter cette carte — débordement
                // horizontal réel au-delà d'environ x2,0 sur 320dp, la case
                // étant 1/6 de la largeur de la carte) : même traitement que
                // `_StatPill`/`_AbilityCircle` (filet de sécurité, ne réduit
                // que si le contenu déborde, rendu inchangé sinon).
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isProficient) ...[
                        Container(
                          key: const Key('savingThrowProficientDot'),
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.goldEnd,
                          ),
                        ),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        _abilityAbbreviations(l10n)[result.abilityKey] ??
                            result.abilityKey,
                        style: AppTypography.body(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    SignedModifierFormatter.format(result.bonus),
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: result.bonus < 0
                          ? AppColors.accentBrick
                          : AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                ),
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
