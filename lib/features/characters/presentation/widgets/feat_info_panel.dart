import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/feature_activation.dart';
import 'feature_activation_label.dart';

/// Ouvre le panneau "Infos" d'un don — même gabarit B que
/// `class_feature_info_panel.dart` ([SheetHeaderBar], contenu scrollable),
/// mais SANS pied fixe/bouton d'action — un don n'a pas d'activation
/// ("Utiliser"/"Lancer" n'ont pas de sens ici), le bouton de fermeture (X) de
/// [SheetHeaderBar] suffit.
///
/// Généralisé à `name`/`description`/[prerequisiteText] plutôt que typé sur
/// un seul modèle de domaine (chantier carte "DONS" de l'onglet "Aptitudes",
/// voir `character_feats_card.dart`) : partagé par deux provenances qui
/// n'ont pas le même cycle de vie —
/// - `LevelUpFeatOption` (`domain/level_up_feat_option.dart`), étape "Choix
///   à faire" de la montée de niveau, sous-mode "don" (spec visuelle
///   direction-artistique section 2 de `presentation/level_up_screen.dart`) :
///   consultable pendant la sélection uniquement, aucune persistance dans un
///   nouvel onglet de la fiche ;
/// - `CharacterFeatSummary` (`domain/character_feat_summary.dart`), carte
///   "DONS" de l'onglet "Aptitudes" : un don déjà possédé par le
///   personnage.
///
/// Les deux rendent un panneau pixel-identique (même contenu, même mise en
/// page) sans dupliquer ce widget.
///
/// [activation]/[reactionTrigger]/[range] (ticket Project #7 #371, "Fiche
/// V3") : `'passive'`/`null`/`null` par défaut — `LevelUpFeatOption` ne les
/// fournit pas encore (don pas encore possédé, pas de régression : la ligne
/// "Activation" affiche alors "Passif" par défaut, même convention que
/// `CharacterFeatSummary.activation`), seul `CharacterFeatsCard` (don déjà
/// possédé) les transmet réellement.
Future<void> showFeatInfoPanel(
  BuildContext context, {
  required String name,
  required String description,
  String? prerequisiteText,
  String activation = 'passive',
  String? reactionTrigger,
  String? range,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _FeatInfoPanelContent(
      name: name,
      description: description,
      prerequisiteText: prerequisiteText,
      activation: activation,
      reactionTrigger: reactionTrigger,
      range: range,
    ),
  );
}

class _FeatInfoPanelContent extends StatelessWidget {
  const _FeatInfoPanelContent({
    required this.name,
    required this.description,
    this.prerequisiteText,
    this.activation = 'passive',
    this.reactionTrigger,
    this.range,
  });

  final String name;
  final String description;
  final String? prerequisiteText;
  final String activation;
  final String? reactionTrigger;
  final String? range;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parsedActivation = FeatureActivation.fromRaw(activation);
    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(title: name.toUpperCase()),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (prerequisiteText case final prerequisite?) ...[
                        Text(
                          l10n.featInfoPanelPrerequisiteLabel(prerequisite),
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      _FeatInfoRow(
                        label: l10n.featInfoPanelActivationLabel,
                        value: featureActivationLabel(l10n, parsedActivation),
                      ),
                      if (parsedActivation == FeatureActivation.reaction &&
                          reactionTrigger != null &&
                          reactionTrigger!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        _FeatInfoRow(
                          label: l10n.featInfoPanelReactionTriggerLabel,
                          value: reactionTrigger!,
                        ),
                      ],
                      if (range != null && range!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        _FeatInfoRow(
                          label: l10n.featInfoPanelRangeLabel,
                          value: range!,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      DisplayText(
                        l10n.featInfoPanelDescriptionLabel,
                        style: AppTypography.display(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        description,
                        style: AppTypography.body(fontSize: 14, height: 1.4),
                      ),
                    ],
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
/// `class_feature_info_panel.dart::_FeatureInfoRow`/
/// `spell_info_panel.dart::_SpellInfoRow`, dupliqué ici plutôt que partagé
/// (même rationale de duplication que le reste de ce dépôt).
class _FeatInfoRow extends StatelessWidget {
  const _FeatInfoRow({required this.label, required this.value});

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
