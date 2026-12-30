import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/class_feature_usage_formatter.dart';
import '../../domain/feature_activation.dart';
import 'feature_activation_label.dart';

/// Callback d'exécution de l'action "Utiliser" un don à usage limité par
/// repos (ticket Project #7 #372) — même principe que
/// `UseClassFeatureCallback` (`class_feature_action_sheet.dart`), mais sans
/// paramètre : l'appelant ([CharacterFeatsCard], via
/// `character_detail_screen.dart::_useFeat`) a déjà fermé sur le don
/// concerné au moment de construire ce callback (voir
/// [showFeatInfoPanel.onUseFeat]), plutôt que de typer ce fichier sur
/// `CharacterFeatSummary` (voir la doc de classe de [showFeatInfoPanel] pour
/// le rationale de généralisation).
typedef UseFeatCallback = void Function();

/// Ouvre le panneau "Infos" d'un don — même gabarit B que
/// `class_feature_info_panel.dart` ([SheetHeaderBar], contenu scrollable),
/// avec pied fixe/bouton "Utiliser" seulement quand [usesMax] est non nul
/// (don à usage limité par repos, ticket Project #7 #372) — sinon (dons
/// passifs, immense majorité, et toute provenance qui ne transmet pas encore
/// [usesMax]) le bouton de fermeture (X) de [SheetHeaderBar] suffit, comme
/// avant cet ajout.
///
/// Généralisé à `name`/`description`/[prerequisiteText] plutôt que typé sur
/// un seul modèle de domaine (chantier carte "DONS" de l'onglet "Aptitudes",
/// voir `character_feats_card.dart`) : partagé par deux provenances qui
/// n'ont pas le même cycle de vie —
/// - `LevelUpFeatOption` (`domain/level_up_feat_option.dart`), étape "Choix
///   à faire" de la montée de niveau, sous-mode "don" (spec visuelle
///   direction-artistique section 2 de `presentation/level_up_screen.dart`) :
///   consultable pendant la sélection uniquement, aucune persistance dans un
///   nouvel onglet de la fiche — ne transmet jamais [usesMax]/[onUseFeat]
///   (un don pas encore possédé ne s'utilise pas) ;
/// - `CharacterFeatSummary` (`domain/character_feat_summary.dart`), carte
///   "DONS" de l'onglet "Aptitudes" : un don déjà possédé par le
///   personnage, seule provenance à transmettre [usesMax]/[onUseFeat] pour
///   un don à usage limité.
///
/// Les deux rendent un panneau pixel-identique hors pied (même contenu, même
/// mise en page) sans dupliquer ce widget.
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
  int? usesMax,
  int? usesRemaining,
  String? restType,
  UseFeatCallback? onUseFeat,
  bool canUse = true,
}) async {
  final shouldUse = await showModalBottomSheet<bool>(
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
      usesMax: usesMax,
      usesRemaining: usesRemaining,
      restType: restType,
      canUse: canUse,
    ),
  );
  if (shouldUse == true) {
    onUseFeat?.call();
  }
}

class _FeatInfoPanelContent extends StatelessWidget {
  const _FeatInfoPanelContent({
    required this.name,
    required this.description,
    this.prerequisiteText,
    this.activation = 'passive',
    this.reactionTrigger,
    this.range,
    this.usesMax,
    this.usesRemaining,
    this.restType,
    this.canUse = true,
  });

  final String name;
  final String description;
  final String? prerequisiteText;
  final String activation;
  final String? reactionTrigger;
  final String? range;

  /// `feats.uses_per_rest->>'amount'`, `null` pour un don passif (pied sans
  /// bouton "Utiliser" dans ce cas — voir la doc de classe de
  /// [showFeatInfoPanel]).
  final int? usesMax;
  final int? usesRemaining;
  final String? restType;

  /// `false` : bouton "Utiliser" désactivé (écriture en cours côté fiche) —
  /// même principe que `class_feature_info_panel.dart::canUse`.
  final bool canUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parsedActivation = FeatureActivation.fromRaw(activation);
    final maxUses = usesMax;
    final remaining = maxUses == null ? 0 : usesRemaining ?? maxUses;
    final exhausted = remaining <= 0;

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
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    maxUses == null ? AppSpacing.lg : 0,
                  ),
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
                      // Ticket Project #7 #372 : ligne "Utilisations"
                      // seulement pour un don à usage limité (sinon, cette
                      // ligne n'existait pas avant cet ajout — pas de
                      // régression pour `LevelUpFeatOption`).
                      if (maxUses != null) ...[
                        _FeatInfoRow(
                          label: l10n.featInfoPanelUsesLabel,
                          value: ClassFeatureUsageFormatter.formatCounts(
                            remaining: remaining,
                            usesMax: maxUses,
                            restType: restType,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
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
                      label: l10n.featInfoPanelUseButton,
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
