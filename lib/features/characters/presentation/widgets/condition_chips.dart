import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dashed_border_painter.dart';
import '../../../../core/widgets/pixel_icon.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/condition_type.dart';
import 'condition_texts.dart';

/// Au-delà de ce facteur d'échelle de police, la zone n'applique plus de
/// plafond de pastilles (« +N ») : la `Wrap` passe simplement à la ligne.
const double kConditionsCapMaxTextScale = 1.3;

/// Zone d'état (P6) : pastilles des conditions actives, en une seule `Wrap`.
///
/// - Éditable ([onEdit] non nul) : sans condition, un seul bouton discret
///   « + État » (aucune pastille vide, aucun titre) ; avec au moins une
///   condition, les pastilles puis un bouton d'édition distinct. Un tap sur
///   une pastille, sur « +N » ou sur le bouton appelle [onEdit].
/// - Lecture seule ([onEdit] nul) : pastilles sans zone de tap, rien du tout
///   si aucune condition (la hauteur de la carte hôte ne change pas). Seule
///   exception : « +N » est un bouton si [onTapMore] est fourni (V3-5).
///
/// [maxFullChips] plafonne les pastilles complètes (puis « +N ») tant que la
/// police reste normale ; `null` = toutes les pastilles. [compact] = variante
/// de la carte membre du MJ (hauteur 24, texte 11).
class ConditionsZone extends StatelessWidget {
  const ConditionsZone({
    required this.conditions,
    this.onEdit,
    this.onTapMore,
    this.maxFullChips,
    this.compact = false,
    super.key,
  });

  final List<ConditionType> conditions;
  final VoidCallback? onEdit;

  /// Tap sur la seule pastille « +N » (V3-5) : prioritaire sur [onEdit] pour
  /// cette pastille ; les pastilles individuelles ne sont jamais concernées.
  final VoidCallback? onTapMore;
  final int? maxFullChips;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sorted = sortConditionsForDisplay(conditions, l10n);
    final editable = onEdit != null;

    if (sorted.isEmpty) {
      return editable
          ? _AddConditionButton(onPressed: onEdit!)
          : const SizedBox.shrink();
    }

    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final cap = maxFullChips;
    final capped =
        cap != null &&
        textScale <= kConditionsCapMaxTextScale &&
        sorted.length > cap;
    final visible = capped ? sorted.take(cap) : sorted;
    final hidden = capped ? sorted.skip(cap).toList() : const <ConditionType>[];

    return Semantics(
      container: true,
      label: l10n.conditionsZoneSemanticsLabel(
        sorted.map((c) => c.label(l10n)).join(', '),
      ),
      // Le bouton d'édition vit hors de la `Wrap` (V3-4) : dedans, il tombait
      // seul sur une 2e ligne quand les pastilles remplissaient la 1re
      // (3 pastilles à 411 dp). En `Row`, il reste en fin de 1re ligne et les
      // pastilles passent à la ligne dans la largeur restante.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final condition in visible)
                  ConditionChip(
                    condition: condition,
                    compact: compact,
                    onTap: onEdit,
                  ),
                if (hidden.isNotEmpty)
                  _MoreChip(
                    hidden: hidden,
                    compact: compact,
                    onTap: onTapMore ?? onEdit,
                    // Le hint annonce la feuille de liste, pas l'éditeur.
                    withListHint: onTapMore != null,
                  ),
              ],
            ),
          ),
          if (editable) _EditConditionsButton(onPressed: onEdit!),
        ],
      ),
    );
  }
}

/// Variante "ligne unique défilante" de la zone d'état pour le composite
/// radial de l'onglet "Personnage" (ticket Project #7 #340, spec visuelle
/// direction-artistique section 4). Une 1re décision de Matthias (12/12/2026)
/// avait gardé [ConditionChip] tel quel (pictogramme pixel art) ici, seule la
/// disposition changeant — **décision annulée** par celle du 15/12/2026
/// (ticket #346, point 8, comparaison directe à la maquette "FicheV2Multi") :
/// cette ligne affiche désormais [ConditionDotChip] (style "point coloré"
/// simplifié), PAS [ConditionChip]. Ce changement de style reste scopé à CE
/// widget : [ConditionChip] (pictogramme pixel art) continue d'habiller
/// [ConditionsZone] exactement comme avant, pour tous ses autres appelants
/// (`shared_character_view_screen.dart`/`group_members_tab_body.dart`),
/// hors périmètre du ticket #346 (qui ne couvre que l'onglet "Personnage").
/// Contrairement à [ConditionsZone] (`Wrap` plafonné + bouton d'édition
/// séparé), toutes les pastilles défilent horizontalement sur une seule
/// ligne, jamais plafonnées (pas de pastille « +N », le défilement absorbe
/// n'importe quel nombre de conditions — même consolidation mono/multiclasse
/// que `CharacterClassPillsRow`, qui réutilise le même patron visuel "ligne
/// défilante + chevron d'affordance"), suivies d'un chevron fixe hors du
/// défilement qui signale que toute la ligne est tappable EN UN SEUL geste —
/// pas de bouton "+ État"/crayon d'édition séparé ici (voir plutôt
/// [ConditionsAddSquareButton], sibling séparé de ce widget dans
/// `character_detail_screen.dart`, contrairement à [ConditionsZone] qui porte
/// son propre bouton d'édition intégré).
class ConditionsScrollStrip extends StatelessWidget {
  const ConditionsScrollStrip({
    required this.conditions,
    this.onTap,
    super.key,
  });

  final List<ConditionType> conditions;

  /// Ouvre `showConditionsSheet` — `null` pour une vue en lecture seule
  /// (`SharedCharacterViewScreen`/membre de groupe ne passent jamais par ce
  /// widget, seul `CharacterRadialVitalsHub` l'utilise à ce jour, mais le
  /// même contrat `null` = lecture seule que [ConditionsZone] est conservé
  /// par cohérence).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sorted = sortConditionsForDisplay(conditions, l10n);
    final tappable = onTap != null;

    if (sorted.isEmpty && !tappable) {
      return const SizedBox.shrink();
    }

    final scrollable = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: sorted.isEmpty
            ? [
                Text(
                  l10n.conditionsAddButtonLabel,
                  style: AppTypography.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ]
            : [
                for (final condition in sorted) ...[
                  ConditionDotChip(condition: condition),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
      ),
    );

    final row = Row(
      children: [
        Expanded(child: scrollable),
        if (tappable) ...[
          const SizedBox(width: AppSpacing.xs),
          const Icon(
            Icons.chevron_right,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ],
      ],
    );

    if (!tappable) {
      return Semantics(
        container: true,
        label: l10n.conditionsZoneSemanticsLabel(
          sorted.map((c) => c.label(l10n)).join(', '),
        ),
        child: row,
      );
    }

    final label = sorted.isEmpty
        ? l10n.conditionsAddSemanticsLabel
        : l10n.conditionsZoneSemanticsLabel(
            sorted.map((c) => c.label(l10n)).join(', '),
          );

    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(alignment: Alignment.centerLeft, child: row),
          ),
        ),
      ),
    );
  }
}

/// Pastille d'une condition : `PixelIcon` 16 dp `accent.brick` + libellé
/// (jamais d'icône seule), fond `parchment.card-alt`, bordure 1 px
/// `accent.brick`. Hauteur visuelle 28 (24 en [compact]), zone de tap 44 si
/// [onTap] est fourni.
class ConditionChip extends StatelessWidget {
  const ConditionChip({
    required this.condition,
    this.compact = false,
    this.onTap,
    super.key,
  });

  final ConditionType condition;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ChipShell(
      semanticsLabel: l10n.conditionChipSemanticsLabel(
        condition.label(l10n),
        condition.rule(l10n),
      ),
      compact: compact,
      onTap: onTap,
      leading: PixelIcon(
        matrix: condition.pixelMatrix,
        size: 16,
        color: AppColors.accentBrick,
      ),
      label: condition.label(l10n),
    );
  }
}

/// Pastille "point coloré" d'une condition (ticket Project #7 #346, point 8,
/// corrigé au ticket #348 point 5) — remplace le pictogramme pixel art de
/// [ConditionChip] par un simple point de couleur + le libellé texte,
/// UNIQUEMENT pour [ConditionsScrollStrip] (voir sa documentation de classe
/// pour le rationale de ce périmètre restreint, décision de Matthias du
/// 15/12/2026 qui annule celle du 12/12/2026). Couleur UNIQUE pour tous les
/// types de conditions (point/bordure [AppColors.accentViolet], texte
/// [AppColors.accentVioletDark], fond [AppColors.conditionAccentBackground])
/// — `ConditionTypeTexts.dotColor` (mapping par catégorie D&D introduit au
/// ticket #346) retiré : la maquette montre la même couleur sur 4
/// conditions de catégories différentes (`FicheV2Multi5
/// .dc.html.html:166-186`), le mapping était une invention sans base
/// réelle. Rectangle à coins arrondis `radius.md` (pas une pilule,
/// contrairement au ticket #346) — sans [onTap] ici (la zone de tap vit sur
/// TOUTE la ligne de [ConditionsScrollStrip], pas pastille par pastille).
class ConditionDotChip extends StatelessWidget {
  const ConditionDotChip({required this.condition, super.key});

  final ConditionType condition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.conditionChipSemanticsLabel(
        condition.label(l10n),
        condition.rule(l10n),
      ),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: AppColors.conditionAccentBackground,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.accentViolet, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentViolet,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              condition.label(l10n),
              style: AppTypography.body(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.accentVioletDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton carré "+" à bordure pointillée (ticket Project #7 #346, point 8,
/// corrigé au ticket #348 point 5) : visuel 32×30 (contre 32×32 — hauteur
/// pixel-exacte de la maquette, `FicheV2Multi5.dc.html.html:164`), zone de
/// tap 44×44 (`SizedBox` englobant centré) — placé APRÈS
/// [ConditionsScrollStrip] par `character_detail_screen.dart` (ordre inversé
/// par le ticket #354, maquette retravaillée — placé AVANT elle jusque-là),
/// pas dedans (cf. sa documentation de classe). Bordure pointillée **violette**
/// [AppColors.accentViolet] (contre `woodLight`, brun — le ticket #346
/// l'avait teintée comme une bordure de carte ordinaire, sans rapport avec
/// la maquette). Glyphe "+" en `Text` 15px/700
/// [AppColors.accentVioletDark] (pas une `Icon` Material, dont la taille/le
/// poids ne sont pas pilotables aussi précisément). Ouvre
/// `showConditionsSheet`, exactement comme un tap sur la ligne défilante
/// elle-même (même callback transmis aux deux par l'appelant).
class ConditionsAddSquareButton extends StatelessWidget {
  const ConditionsAddSquareButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.conditionsAddSemanticsLabel,
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: SizedBox(
                key: const Key('conditionsAddSquareButtonVisual'),
                width: 32,
                height: 30,
                child: CustomPaint(
                  painter: const DashedBorderPainter(
                    color: AppColors.accentViolet,
                    borderRadius: AppRadius.conditionsAddButton,
                  ),
                  child: Center(
                    child: Text(
                      '+',
                      style: AppTypography.body(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentVioletDark,
                        height: 1,
                      ),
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

/// Pastille d'une UNIQUE condition active dans la ligne Repos/États de
/// l'onglet "Personnage" (`_RestAndConditionsRow`,
/// `character_detail_screen.dart`) — ticket Project #7 #350, point 5 : 3e
/// branchement (exactement 1 condition active, contre 0/2+ avant ce
/// correctif) de cette ligne, valeur exacte du fichier source de la
/// maquette (`FicheV2PVBas.dc.html.html:122-138`, condition "Empoisonnée").
/// Même fond/bordure que [ConditionDotChip]
/// ([AppColors.conditionAccentBackground]/[AppColors.accentViolet]) mais
/// avec une icône × (fermeture) APRÈS le libellé, PAS le point coloré
/// AVANT : la maquette ne montre jamais les deux pastilles (point OU croix)
/// en même temps, selon qu'il y a exactement 1 ou 2+ conditions actives.
/// Purement visuel (comme [ConditionDotChip]) : la zone de tap vit sur TOUTE
/// la ligne [_RestAndConditionsRow] (même `onTapConditions` que le reste de
/// la ligne), pas sur cette pastille seule — le × n'est donc pas un bouton
/// de suppression séparé, juste une affordance visuelle reprise de la
/// maquette.
class ConditionSoloChip extends StatelessWidget {
  const ConditionSoloChip({required this.condition, super.key});

  final ConditionType condition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.conditionChipSemanticsLabel(
        condition.label(l10n),
        condition.rule(l10n),
      ),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: AppColors.conditionAccentBackground,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.accentViolet, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                condition.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentVioletDark,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.close,
              size: 14,
              color: AppColors.accentVioletDark,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton "+" fixe (42dp de large, contre le carré 32×30 à bordure
/// pointillée de [ConditionsAddSquareButton]) affiché à côté de
/// [ConditionSoloChip] quand exactement 1 condition est active — ticket
/// Project #7 #350, point 5, même fichier source : fond
/// [AppColors.parchmentCardAlt]/bordure [AppColors.gaugeTrackBorder], même
/// style que `RestButton` (PAS de bordure pointillée violette, PAS de
/// chevron, contrairement au bouton + utilisé pour 0/2+ conditions). Ouvre
/// `showConditionsSheet`, même callback que le reste de la ligne.
///
/// Zone de tap/visuel séparés (correctif ticket Project #7 #352, point 2) :
/// avant ce correctif, `constraints: BoxConstraints(minHeight: 44)` posée
/// directement sur le `Container` visuel le rendait 44dp de haut au lieu de
/// 30 (incohérent avec [RestButton]/[ConditionSoloChip], tous deux à 30dp
/// sur la même ligne `_RestAndConditionsRow`). Même patron que
/// [ConditionsAddSquareButton]/`_LevelBubbleTapTarget`
/// (`character_radial_vitals_hub.dart`) : l'extérieur (zone de tap
/// `minWidth`/`minHeight` 44) devient l'enfant réel de la `Row`, l'intérieur
/// (le `Container` visuel, clé `conditionsAddFixedButtonVisual`) est fixé à
/// 42×30 exactement — pas une hauteur minimale.
class ConditionsAddFixedButton extends StatelessWidget {
  const ConditionsAddFixedButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.conditionsAddSemanticsLabel,
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.conditionsAddButton),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Container(
                key: const Key('conditionsAddFixedButtonVisual'),
                width: 42,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.parchmentCardAlt,
                  borderRadius: BorderRadius.circular(
                    AppRadius.conditionsAddButton,
                  ),
                  border: Border.all(
                    color: AppColors.gaugeTrackBorder,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '+',
                  style: AppTypography.body(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    height: 1,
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

class _MoreChip extends StatelessWidget {
  const _MoreChip({
    required this.hidden,
    required this.compact,
    required this.onTap,
    required this.withListHint,
  });

  final List<ConditionType> hidden;
  final bool compact;
  final VoidCallback? onTap;
  final bool withListHint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ChipShell(
      semanticsLabel: l10n.conditionsMoreChipSemanticsLabel(
        hidden.length,
        hidden.map((c) => c.label(l10n)).join(', '),
      ),
      compact: compact,
      onTap: onTap,
      label: l10n.conditionsMoreChipLabel(hidden.length),
      hint: withListHint ? l10n.conditionsMoreChipHint : null,
      minTapWidth: 44,
    );
  }
}

class _ChipShell extends StatelessWidget {
  const _ChipShell({
    required this.semanticsLabel,
    required this.compact,
    required this.onTap,
    required this.label,
    this.leading,
    this.hint,
    this.minTapWidth = 0,
  });

  final String semanticsLabel;
  final bool compact;
  final VoidCallback? onTap;
  final String label;
  final Widget? leading;
  final String? hint;

  /// Largeur minimale de la zone de tap (44 pour « +N », court sinon).
  final double minTapWidth;

  @override
  Widget build(BuildContext context) {
    final visual = Container(
      constraints: BoxConstraints(minHeight: compact ? 24 : 28),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.xs + 2 : AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.accentBrick),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );

    final tap = onTap;
    return Semantics(
      container: true,
      button: tap != null,
      label: semanticsLabel,
      hint: hint,
      excludeSemantics: true,
      onTap: tap,
      child: tap == null
          ? visual
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: tap,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: 44,
                    minWidth: minTapWidth,
                  ),
                  child: Center(widthFactor: 1, child: visual),
                ),
              ),
            ),
    );
  }
}

/// Bouton discret « + État » (aucune condition active).
class _AddConditionButton extends StatelessWidget {
  const _AddConditionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: l10n.conditionsAddSemanticsLabel,
        excludeSemantics: true,
        onTap: onPressed,
        child: TextButton.icon(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.add, size: 16),
          label: Text(
            l10n.conditionsAddButtonLabel,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton d'édition distinct des pastilles (au moins une condition active),
/// cible 44×44.
class _EditConditionsButton extends StatelessWidget {
  const _EditConditionsButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      button: true,
      label: l10n.conditionsEditSemanticsLabel,
      excludeSemantics: true,
      onTap: onPressed,
      child: SizedBox(
        width: 44,
        height: 44,
        child: IconButton(
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          tooltip: l10n.conditionsEditSemanticsLabel,
          icon: const Icon(
            Icons.edit_outlined,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
