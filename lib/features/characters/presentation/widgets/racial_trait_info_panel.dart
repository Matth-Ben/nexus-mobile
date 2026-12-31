import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_racial_trait.dart';
import '../../domain/class_feature_usage_formatter.dart';

/// Callback d'exécution de l'action "Utiliser" un trait racial à usage
/// limité par repos (ticket Project #7 #373) — même principe que
/// `UseFeatCallback` (`feat_info_panel.dart`) : sans paramètre, l'appelant
/// ([CharacterRacialTraitsCard], via
/// `character_detail_screen.dart::_useRacialTrait`) a déjà fermé sur le
/// trait concerné au moment de construire ce callback.
typedef UseRacialTraitInfoCallback = void Function();

/// Ouvre le panneau "Infos" d'un trait racial — carte "TRAITS RACIAUX" de
/// l'onglet "Aptitudes" (`character_racial_traits_card.dart`) : même gabarit
/// B que `feat_info_panel.dart`/`class_feature_info_panel.dart`
/// ([SheetHeaderBar], contenu scrollable), toujours MOINS une ligne qu'elles
/// portent toutes les deux : pas de "Prérequis" (`feat_info_panel.dart`) ni
/// de "Obtenue au niveau X" (`class_feature_info_panel.dart`) — un trait
/// racial n'a ni l'un ni l'autre, il est acquis dès la création du
/// personnage avec la race elle-même.
///
/// [isUsable] (ticket Project #7 #373, résolu par l'appelant via
/// [CharacterRacialTrait.isUsableAtLevel] — ce panneau ne recalcule jamais
/// lui-même le gating par niveau) : pied avec compteur d'usage + bouton
/// "Utiliser" quand vrai (même pattern que
/// `feat_info_panel.dart`/`class_feature_info_panel.dart`) ; `false` par
/// défaut, comportement historique inchangé (aucun pied/bouton) pour
/// l'immense majorité des traits (sans usage limité RAW, ou dont le niveau
/// requis n'est pas encore atteint). Le texte RAW de la limite d'usage
/// reste dans [CharacterRacialTrait.description], lu ici tel quel, y
/// compris quand [isUsable] est faux faute de niveau atteint.
Future<void> showRacialTraitInfoPanel(
  BuildContext context, {
  required CharacterRacialTrait trait,
  bool isUsable = false,
  bool canUse = true,
  UseRacialTraitInfoCallback? onUseTrait,
}) async {
  final shouldUse = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _RacialTraitInfoPanelContent(
      trait: trait,
      isUsable: isUsable,
      canUse: canUse,
    ),
  );
  if (shouldUse == true) {
    onUseTrait?.call();
  }
}

class _RacialTraitInfoPanelContent extends StatelessWidget {
  const _RacialTraitInfoPanelContent({
    required this.trait,
    required this.isUsable,
    required this.canUse,
  });

  final CharacterRacialTrait trait;
  final bool isUsable;

  /// `false` : bouton "Utiliser" désactivé (écriture en cours côté fiche) —
  /// même principe que `feat_info_panel.dart`/`class_feature_info_panel
  /// .dart`.
  final bool canUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxUses = isUsable ? trait.usesMax : null;
    final remaining = maxUses == null ? 0 : trait.usesRemaining ?? maxUses;
    final exhausted = remaining <= 0;

    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(title: trait.name.toUpperCase()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    maxUses == null ? AppSpacing.lg : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ticket Project #7 #373 : ligne "Utilisations"
                      // seulement pour un trait à usage limité ET déjà
                      // utilisable au niveau du personnage (sinon, cette
                      // ligne n'existait pas avant cet ajout — pas de
                      // régression pour un trait passif ou pas encore
                      // atteint).
                      if (maxUses != null) ...[
                        _RacialTraitInfoRow(
                          label: l10n.racialTraitInfoPanelUsesLabel,
                          value: ClassFeatureUsageFormatter.formatCounts(
                            remaining: remaining,
                            usesMax: maxUses,
                            restType: trait.restType,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      DisplayText(
                        l10n.racialTraitInfoPanelDescriptionLabel,
                        style: AppTypography.display(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        trait.description.isEmpty
                            ? l10n.racialTraitInfoPanelDescriptionUnavailable
                            : trait.description,
                        style: AppTypography.body(fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              if (maxUses != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: SheetFooter(
                    right: SheetButton(
                      label: l10n.racialTraitInfoPanelUseButton,
                      role: SheetButtonRole.primary,
                      onPressed: exhausted || !canUse
                          ? null
                          : () => Navigator.of(context).pop(true),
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

/// Ligne "libellé/valeur" — même gabarit que
/// `feat_info_panel.dart::_FeatInfoRow`/
/// `class_feature_info_panel.dart::_FeatureInfoRow`, dupliqué ici plutôt que
/// partagé (même rationale de duplication que le reste de ce dépôt).
class _RacialTraitInfoRow extends StatelessWidget {
  const _RacialTraitInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.body(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
