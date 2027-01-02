import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/tap_target_extender.dart';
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

/// Carte « Jets de sauvegarde » de l'onglet « Perso » (`V3Perso.dc.html:126-157`,
/// ticket Project #7 #420) : les six caractéristiques, dans l'ordre FOR, DEX,
/// CON, INT, SAG, CHA.
///
/// Six colonnes égales ; 3 × 2 en grande police
/// ([AppTypography.isStackedText]), sinon le libellé deviendrait illisible.
class CharacterSavingThrowsCard extends StatelessWidget {
  const CharacterSavingThrowsCard({required this.results, super.key});

  /// Déjà calculés par l'appelant via `SavingThrowCalculator.computeAll` —
  /// widget purement présentationnel.
  final List<SavingThrowResult> results;

  /// Écart entre deux cases, et entre les deux rangées en grande police.
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final columns = AppTypography.isStackedText(context) ? 3 : 6;
    return SheetCard(
      title: l10n.characterSavingThrowsCardTitle,
      padding: SheetCardPadding.grid,
      trailing:
          // Légende "• maîtrisé" (ticket Project #7 #346, point 9) —
          // comparaison directe à la maquette "FicheV2Multi", absente
          // avant ce correctif. Point rond doré SÉPARÉ + texte brun
          // feutré (ticket Project #7 #352, point 4 : le "•" était un
          // simple caractère texte `textSecondary`, jugé « déjà
          // correct » à tort au ticket #350 — valeur exacte de
          // `FicheV2.dc.html.html:138`, même patron que le point devant
          // chaque libellé de caractéristique maîtrisée dans la grille).
          //
          // `FittedBox` (ticket Project #7 #416) : à x3,0 sur 320 dp, la
          // légende entière débordait de l'en-tête. Elle est réduite pour
          // tenir plutôt que coupée (« maît… » n'expliquerait plus le
          // point) ; rendu inchangé tant qu'elle tient, donc à x1,0.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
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
                  // Méta d'en-tête de carte, 10/700 `#8A5A34`
                  // (`V3Perso.dc.html:129`, ticket Project #7 #416). La
                  // taille 10 a d'abord été une demande de Matthias
                  // (16/12/2026, ticket #356, point 2 : lisibilité) contre
                  // les 9 px de l'ancienne maquette FicheV2 ; la planche V3
                  // la reprend. Ne pas la ramener à 9.
                  style: AppTypography.cardMeta,
                ),
              ],
            ),
          ),
      child: Column(
        spacing: _gap,
        children: [
          for (var first = 0; first < results.length; first += columns)
            Row(
              spacing: _gap,
              children: [
                for (final result in results.skip(first).take(columns))
                  Expanded(child: _SavingThrowItem(result: result)),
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

    return TapTargetExtender(
      child: Semantics(
        button: true,
        label: label,
        // Bonus signé et état de maîtrise : sans `value`, `excludeSemantics`
        // masquerait « FOR +5 » et l'état de maîtrise aux lecteurs d'écran.
        value: '$bonusPhrase, $stateLabel',
        excludeSemantics: true,
        onTap: () => _roll(context, label),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.tile),
            onTap: () => _roll(context, label),
            child: Container(
              // `padding:4px 0 3px` : la largeur vient de la colonne.
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 3),
              decoration: BoxDecoration(
                color: isProficient
                    ? AppColors.savingThrowProficientBackground
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.tile),
                border: Border.all(
                  color: isProficient
                      ? AppColors.goldEnd
                      : AppColors.gaugeTrack,
                  width: 1.5,
                ),
              ),
              // `FittedBox` : filet de sécurité d'une case étroite, rendu
              // inchangé tant que le contenu tient.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isProficient) ...[
                          // Remonté de 1 par rapport au libellé
                          // (`vertical-align:1px`).
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Container(
                              key: const Key('savingThrowProficientDot'),
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.goldEnd,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                        ],
                        Text(
                          (_abilityAbbreviations(l10n)[result.abilityKey] ??
                                  result.abilityKey)
                              .toUpperCase(),
                          style: AppTypography.saveLabel,
                        ),
                      ],
                    ),
                    Text(
                      SignedModifierFormatter.format(result.bonus),
                      style: AppTypography.saveValue.copyWith(
                        color: result.bonus < 0 ? AppColors.accentBrick : null,
                      ),
                    ),
                  ],
                ),
              ),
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
