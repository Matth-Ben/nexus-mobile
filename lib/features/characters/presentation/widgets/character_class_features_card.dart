import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_class_feature.dart';
import '../../domain/class_feature_usage_formatter.dart';
import 'class_feature_action_sheet.dart';
import 'class_feature_info_panel.dart';

/// Carte "APTITUDES DE CLASSE" de l'onglet "Compétences" : une ligne par
/// aptitude de classe déjà atteinte par le niveau actuel du personnage, avec
/// à droite soit un compteur d'usage ("X / Y · repos long"/"repos court")
/// pour une aptitude à usage limité, soit "Passive" sinon.
///
/// Chaque aptitude (passive comprise) est cliquable et ouvre directement son
/// panneau de description ([showClassFeatureInfoPanel]), qui porte aussi le
/// bouton "Utiliser" d'une aptitude à usage limité.
///
/// N'affiche rien tant que [features] est vide — appelant responsable de ne
/// pas monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
///
/// [title] surchargeable (par défaut
/// [AppLocalizations.characterClassFeaturesCardTitle] — valeur par défaut de
/// paramètre non constante, car dépendante du contexte, voir [build]) —
/// réutilisé tel quel par `character_spells_tab_body.dart` pour sa carte de
/// pied "INVOCATIONS & APTITUDES À USAGE LIMITÉ" (recettage
/// direction-artistique du 13/09), filtrée aux seules aptitudes non
/// passives : même formatage de ligne que la carte "Aptitudes de classe" de
/// l'onglet "Compétences", sans dupliquer [_FeatureRow].
class CharacterClassFeaturesCard extends StatelessWidget {
  const CharacterClassFeaturesCard({
    required this.features,
    required this.onUseFeature,
    this.actionsDisabled = false,
    this.title,
    super.key,
  });

  final List<CharacterClassFeature> features;
  final UseClassFeatureCallback onUseFeature;

  /// `null` : résolu vers [AppLocalizations.characterClassFeaturesCardTitle]
  /// dans [build] — un paramètre de constructeur `const` ne peut pas appeler
  /// `AppLocalizations.of(context)!`, voir la doc de classe.
  final String? title;

  /// `true` pendant qu'un repos (court ou long) est en cours d'application —
  /// voir `character_detail_screen.dart::_isApplyingRest` et la
  /// documentation de `character_spells_section.dart::actionsDisabled` pour
  /// le rationale exact (même verrou, même type de course fermée).
  final bool actionsDisabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DisplayText(
            title ?? l10n.characterClassFeaturesCardTitle,
            style: AppTypography.display(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final feature in features)
            _FeatureRow(
              feature: feature,
              onUseFeature: onUseFeature,
              enabled: !actionsDisabled,
            ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.feature,
    required this.onUseFeature,
    required this.enabled,
  });

  final CharacterClassFeature feature;
  final UseClassFeatureCallback onUseFeature;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(feature.name, style: AppTypography.body(fontSize: 14)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: _FeatureTrailing(feature: feature, l10n: l10n),
          ),
          const SizedBox(width: AppSpacing.xs / 2),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
        ],
      ),
    );

    // Toute aptitude (passive comprise) ouvre directement son panneau de
    // description au tap (demande utilisateur, 2026-09-24) ; pour une
    // aptitude à usage limité, ce panneau porte aussi le bouton "Utiliser",
    // désactivé tant que [enabled] est faux.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showClassFeatureInfoPanel(
          context,
          feature: feature,
          onUseFeature: onUseFeature,
          canUse: enabled,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: row,
        ),
      ),
    );
  }
}

/// Zone de fin de ligne d'une aptitude de classe — matrice d'états à 5 cas
/// (ticket Project #7 #371, "Fiche V3", spec intégrale direction-artistique
/// #366) :
/// 1. Passive, sans badge — ne devrait pas arriver pour une aptitude de
///    classe (voir 2.), gardé pour la robustesse (aucun des 3 autres cas
///    résolu : ne devrait jamais se produire en pratique).
/// 2. Passive + badge "Niv. {N}" : [feature.isPassive] et pas de sort inné.
/// 3. Passive + badge violet "Sort : {nom}" : [feature.innateSpellName] non
///    nul — remplace le badge de niveau (jamais les deux à la fois, un seul
///    badge par ligne).
/// 4/5. À usage limité (disponible/épuisée) : pastilles de charges, "Épuisée"
///    en 5. — [feature.isPassive] faux, voir [_UsagePipsTrailing]. Le bouton
///    "Utiliser" reste exclusivement dans le panneau "Infos"
///    (`class_feature_info_panel.dart`), jamais dupliqué sur la carte.
class _FeatureTrailing extends StatelessWidget {
  const _FeatureTrailing({required this.feature, required this.l10n});

  final CharacterClassFeature feature;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (!feature.isPassive) {
      return _UsagePipsTrailing(feature: feature, l10n: l10n);
    }
    if (feature.innateSpellName case final spellName?
        when spellName.isNotEmpty) {
      return _SpellBadge(
        label: l10n.characterClassFeaturesCardSpellBadgeSingular(spellName),
      );
    }
    return _LevelBadge(
      label: l10n.characterClassFeaturesCardLevelBadge(feature.level),
    );
  }
}

/// États 4/5 de la matrice : pastilles de charges pleines/vides (même
/// visuel que `character_spells_section.dart::_SpellSlotDot`, dupliqué ici
/// plutôt que partagé — même précédent de duplication que le reste de ce
/// dépôt), suivies du badge [AppLocalizations.characterClassFeaturesCardExhaustedBadge]
/// ("Épuisée", jamais "Utilisée") quand [feature.usesRemaining] est épuisé.
/// Le compteur textuel historique ("X / Y · repos long") reste disponible
/// dans le panneau "Infos" ([ClassFeatureUsageFormatter.format]), porté ici
/// par le seul [Semantics.label] pour un lecteur d'écran.
class _UsagePipsTrailing extends StatelessWidget {
  const _UsagePipsTrailing({required this.feature, required this.l10n});

  final CharacterClassFeature feature;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final max = feature.usesMax!;
    final total = max < 0 ? 0 : max;
    final remaining = (feature.usesRemaining ?? max).clamp(0, total);
    final exhausted = remaining <= 0;
    final semanticLabel = ClassFeatureUsageFormatter.format(feature) ?? '';

    return Semantics(
      label: semanticLabel,
      container: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            _UsagePipDot(filled: i < remaining),
          ],
          if (exhausted) ...[
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                l10n.characterClassFeaturesCardExhaustedBadge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentBrick,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UsagePipDot extends StatelessWidget {
  const _UsagePipDot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.goldEnd : Colors.transparent,
        border: filled
            ? null
            : Border.all(color: AppColors.woodLight, width: 1.5),
      ),
    );
  }
}

/// État 2 de la matrice : badge "Niv. {N}" — même habillage que
/// `_RowBadge` de `character_spells_section.dart` (fond
/// `parchment.card-alt`, liseré `wood.light` 1px, `radius.sm`, texte
/// `font.display`), dupliqué ici plutôt que partagé.
class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.woodLight, width: 1),
      ),
      child: DisplayText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.display(
          fontSize: 11,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// État 3 de la matrice : badge violet "Sort : {nom}" — EXACTEMENT les
/// mêmes tokens que `_ConcentrationTag` de
/// `character_ready_spells_card.dart` (fond
/// [AppColors.conditionAccentBackground], bordure [AppColors.accentViolet]
/// 1px, texte [AppColors.accentVioletDark]), seule différence volontaire :
/// `fontSize: 11` (pas 8-10px comme les badges à une lettre déjà en place)
/// — ce badge porte un nom de sort à lire, plancher d'accessibilité 11px de
/// `docs/cahier-des-charges/10-design-system.md` §7 (voir aussi le badge
/// pluriel équivalent de `character_racial_traits_card.dart`).
class _SpellBadge extends StatelessWidget {
  const _SpellBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.conditionAccentBackground,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.accentViolet, width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.accentVioletDark,
        ),
      ),
    );
  }
}
