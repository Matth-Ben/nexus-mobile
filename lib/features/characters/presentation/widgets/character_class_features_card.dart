import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_class_feature.dart';
import '../../domain/class_feature_usage_formatter.dart';
import '../../domain/magical_tinkering_property.dart';
import 'class_feature_action_sheet.dart';
import 'class_feature_info_panel.dart';
import 'limited_use_pips_row.dart';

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
    this.magicalTinkeringState,
    this.onOpenMagicalTinkering,
    this.onOpenInfusionManagement,
    this.actionsDisabled = false,
    this.title,
    super.key,
  });

  final List<CharacterClassFeature> features;
  final UseClassFeatureCallback onUseFeature;

  /// `CharacterDetail.magicalTinkeringState` — plafond dynamique + objets
  /// actuellement actifs de "Bricolage magique" (ticket Project #7 #374),
  /// consommé UNIQUEMENT par la ligne dont [CharacterClassFeature
  /// .isConcurrencyCap] est vrai (au plus une à ce jour, voir sa
  /// documentation). `null` : repli défensif sur un plafond de 1 sans objet
  /// actif plutôt qu'un crash (ne devrait arriver que pour un appelant qui
  /// ne le fournit pas encore, ex. `character_spells_tab_body.dart`, dont le
  /// filtre aux aptitudes non passives exclut de toute façon cette ligne).
  final MagicalTinkeringState? magicalTinkeringState;

  /// Callback de l'action "Utiliser" d'une aptitude dont
  /// [CharacterClassFeature.isConcurrencyCap] est vrai — ouvre le sélecteur
  /// d'objet (`magical_tinkering_item_picker_sheet.dart`) plutôt que
  /// d'appeler [onUseFeature] (qui suppose un compteur `usesRemaining`,
  /// absent ici). `null` : la ligne reste tappable mais n'ouvre rien (repli
  /// défensif, même rationale que [magicalTinkeringState]).
  final ValueChanged<CharacterClassFeature>? onOpenMagicalTinkering;

  /// Callback de la ligne "Infusion d'objets" (Artificier,
  /// [CharacterClassFeature.isInfusionManagement], ticket Project #7 #375 —
  /// lève D93) : ouvre `showInfusionManagementSheet` plutôt que le panneau
  /// "Infos" générique (cette aptitude n'a pas de compteur `usesRemaining`/
  /// `usesMax` exploitable, même rationale que [onOpenMagicalTinkering]).
  /// `null` : la ligne reste tappable mais n'ouvre rien (repli défensif, même
  /// convention que [onOpenMagicalTinkering]).
  final ValueChanged<CharacterClassFeature>? onOpenInfusionManagement;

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
              magicalTinkeringState: magicalTinkeringState,
              onOpenMagicalTinkering: onOpenMagicalTinkering,
              onOpenInfusionManagement: onOpenInfusionManagement,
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
    required this.magicalTinkeringState,
    required this.onOpenMagicalTinkering,
    required this.onOpenInfusionManagement,
    required this.enabled,
  });

  final CharacterClassFeature feature;
  final UseClassFeatureCallback onUseFeature;
  final MagicalTinkeringState? magicalTinkeringState;
  final ValueChanged<CharacterClassFeature>? onOpenMagicalTinkering;
  final ValueChanged<CharacterClassFeature>? onOpenInfusionManagement;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Ticket Project #7 #374 : "Bricolage magique" (plafond de concurrence)
    // ouvre directement le sélecteur d'objet au tap, jamais le panneau
    // "Infos" générique — celui-ci suppose un compteur `usesRemaining`/
    // `usesMax`, absent pour cette aptitude (voir `CharacterClassFeature
    // .isConcurrencyCap`). Retour direction-artistique (22/12/2026) : jamais
    // le chevron générique ici (signifiant trompeur — il n'ouvre pas un
    // panneau d'infos) ; [_ConcurrencyCapTrailing] porte lui-même le libellé
    // "Utiliser" à la place.
    if (feature.isConcurrencyCap) {
      final callback = onOpenMagicalTinkering;
      final concurrencyRow = Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                feature.name,
                style: AppTypography.body(fontSize: 14),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: _ConcurrencyCapTrailing(
                state: magicalTinkeringState,
                l10n: l10n,
              ),
            ),
          ],
        ),
      );
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled && callback != null ? () => callback(feature) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: concurrencyRow,
          ),
        ),
      );
    }

    // Ticket Project #7 #375 (lève D93) : "Infusion d'objets" (Artificier)
    // ouvre directement `showInfusionManagementSheet` au tap, jamais le
    // panneau "Infos" générique — même rationale que [feature
    // .isConcurrencyCap] ci-dessus (aptitude sans compteur `usesRemaining`/
    // `usesMax` exploitable). Bouton "Gérer" à la place du chevron générique
    // trompeur (décision chef de projet, même précédent que le libellé
    // "Utiliser" de "Bricolage magique").
    if (feature.isInfusionManagement) {
      final callback = onOpenInfusionManagement;
      final infusionRow = Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                feature.name,
                style: AppTypography.body(fontSize: 14),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.characterClassFeaturesCardInfusionManagementManageLabel,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled && callback != null ? () => callback(feature) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: infusionRow,
          ),
        ),
      );
    }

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
///
/// Cas additionnel, hors matrice #371 (ticket Project #7 #374) : plafond de
/// concurrence ([feature.isConcurrencyCap]), **jamais construit par ce
/// widget** — `_FeatureRow.build` le court-circuite entièrement pour cette
/// aptitude (ligne dédiée avec [_ConcurrencyCapTrailing] et sans chevron,
/// voir sa documentation) : gardé seulement en commentaire pour situer ce
/// cas dans la matrice d'états d'ensemble.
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

/// "Bricolage magique" (ticket Project #7 #374) : compteur "X/Y" (objets
/// actifs / plafond dynamique), JAMAIS de badge "Épuisée" — contrairement à
/// [_UsagePipsTrailing], cette aptitude reste toujours utilisable même au
/// plafond (investir un nouvel objet y éteint alors automatiquement le plus
/// ancien, voir `character_detail_screen.dart::_openMagicalTinkeringPicker`).
/// [state] `null` (appelant qui ne le fournit pas encore) retombe sur "0/1"
/// plutôt que de crasher.
///
/// Porte aussi le libellé "Utiliser" (retour direction-artistique du
/// 22/12/2026, ticket #374) : le mot "Utiliser" n'apparaissait nulle part
/// dans le flux pour cette aptitude (contrairement à la matrice #371/#372/
/// #373, où le panneau "Infos" ouvert au tap porte ce bouton — "Bricolage
/// magique" supprime cette étape intermédiaire SANS réintroduire le
/// libellé ailleurs). Calqué EXACTEMENT sur `_ManageLink` de
/// `character_ready_spells_card.dart` (même style de texte) : un `Text`
/// simple, PAS un `InkWell`/`Material` séparé — aucun nouveau point de tap,
/// ce libellé reste à l'intérieur de l'unique `InkWell` qui couvre déjà
/// toute la ligne (`_FeatureRow.build`), remplaçant le chevron générique
/// trompeur (il n'ouvre pas un panneau d'infos ici, mais directement le
/// sélecteur d'objet).
class _ConcurrencyCapTrailing extends StatelessWidget {
  const _ConcurrencyCapTrailing({required this.state, required this.l10n});

  final MagicalTinkeringState? state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final activeCount = state?.activeCount ?? 0;
    final cap = state?.cap ?? 1;
    final counterLabel = l10n.characterClassFeaturesCardConcurrencyCapCounter(
      activeCount,
      cap,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l10n.characterClassFeaturesCardConcurrencyCapSemanticLabel(
            activeCount,
            cap,
          ),
          container: true,
          excludeSemantics: true,
          child: Text(
            counterLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          l10n.characterClassFeaturesCardMagicalTinkeringUseLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// États 4/5 de la matrice : pastilles de charges pleines/vides, suivies du
/// badge [AppLocalizations.characterClassFeaturesCardExhaustedBadge]
/// ("Épuisée", jamais "Utilisée") quand [feature.usesRemaining] est épuisé —
/// rendues par [LimitedUsePipsRow] (composant partagé depuis le ticket
/// #373, voir sa documentation de classe ; auparavant dupliqué ici). Le
/// compteur textuel historique ("X / Y · repos long") reste disponible dans
/// le panneau "Infos" ([ClassFeatureUsageFormatter.format]), porté ici par
/// le seul `Semantics.label` pour un lecteur d'écran.
class _UsagePipsTrailing extends StatelessWidget {
  const _UsagePipsTrailing({required this.feature, required this.l10n});

  final CharacterClassFeature feature;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final max = feature.usesMax!;
    return LimitedUsePipsRow(
      usesMax: max,
      usesRemaining: feature.usesRemaining ?? max,
      exhaustedLabel: l10n.characterClassFeaturesCardExhaustedBadge,
      semanticLabel: ClassFeatureUsageFormatter.format(feature) ?? '',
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
