import 'package:flutter/foundation.dart' show listEquals;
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
/// défilante + chevron d'affordance" — à UNE différence près depuis le
/// ticket Project #7 #358 : CE chevron n'est plus permanent, voir plus bas),
/// pas de bouton "+ État"/crayon d'édition séparé ici (voir plutôt
/// [ConditionsAddSquareButton], sibling séparé de ce widget dans
/// `character_detail_screen.dart`, contrairement à [ConditionsZone] qui porte
/// son propre bouton d'édition intégré).
///
/// Ticket Project #7 #358 (demande de Matthias du 16/12/2026, "le > doit
/// uniquement être utilisé si... les éléments sortent de l'écran avec le
/// bouton +") change 2 comportements :
/// - **Liste vide** : n'affiche plus rien (ni pastille ni texte
///   "+ État") — [ConditionsAddSquareButton], toujours affiché juste après
///   dans `_RestAndConditionsRow`, porte déjà seul l'affordance d'ajout ;
///   garder le texte ici aurait fait doublon. Un lecteur d'écran atteint
///   directement ce bouton (`l10n.conditionsAddSemanticsLabel`), aucune
///   perte d'information.
/// - **Chevron conditionnel, pas permanent** : affiché UNIQUEMENT quand la
///   largeur naturelle des pastilles dépasse la place laissée par le
///   `Flexible` englobant (`_RestAndConditionsRow`) — PAS à chaque fois que
///   [onTap] est fourni (différence avec `CharacterClassPillsRow`, hors
///   périmètre de ce ticket, qui garde son chevron permanent).
///
/// Mesure de la largeur naturelle : `SingleChildScrollView` (et plus
/// généralement tout widget à base de viewport) occupe TOUJOURS la largeur
/// maximale que lui donnent ses contraintes, quelle que soit la taille
/// réelle de son contenu (c'est voulu quand il est seul dans un `Expanded` —
/// comportement non fiable en intrinsèque, `IntrinsicWidth` ne le fait pas
/// épouser son contenu). Cette bande mesure donc sa largeur naturelle
/// elle-même, via une copie invisible de ses pastilles
/// (`Offstage` + `UnconstrainedBox`, qui donne des contraintes infinies à
/// cette copie pour lire sa taille "voulue" sans affecter la mise en page
/// visible) posée en `GlobalKey` et relue après coup
/// (`addPostFrameCallback`) ; comparée à la largeur disponible (captée par
/// un `LayoutBuilder` à la racine, avant tout habillage Material/Semantics
/// qui ne doit jamais la modifier) :
/// - tant qu'elle tient dans l'espace disponible, la bande visible (dans un
///   `SizedBox` explicitement fixé à cette largeur mesurée) l'épouse — même
///   sémantique `flex:0 1 auto` que le `Flexible` externe.
/// - sinon (ou tant qu'aucune mesure n'est encore disponible, 1re frame),
///   hypothèse pessimiste : la bande visible occupe toute la largeur
///   disponible et devient défilable, chevron affiché — seule option qui ne
///   force jamais un dépassement visible (`SingleChildScrollView` remplit
///   sa largeur sans jamais planter, quel que soit son contenu réel).
class ConditionsScrollStrip extends StatefulWidget {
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
  State<ConditionsScrollStrip> createState() => _ConditionsScrollStripState();
}

class _ConditionsScrollStripState extends State<ConditionsScrollStrip> {
  final GlobalKey _measureKey = GlobalKey();
  double? _naturalWidth;

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant ConditionsScrollStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si la liste de conditions a réellement changé (comparaison de
    // contenu, pas d'identité de référence), la largeur naturelle mesurée
    // pour l'ANCIEN contenu ne dit plus rien du NOUVEAU : la remettre à
    // `null` AVANT de replanifier la mesure, pour que le `build()` qui
    // s'exécute juste après ce changement (avant que la nouvelle mesure
    // post-frame soit disponible) reparte sur l'hypothèse pessimiste
    // (défilant + chevron) plutôt que de réutiliser une largeur périmée
    // comme si elle restait valide pour un contenu différent (ticket
    // Project #7 #358, bug confirmé par qa-testeur : passage de 1 à 14
    // conditions sur un widget déjà monté affichait encore la largeur de
    // l'ancienne pastille unique, sans chevron, alors que le nouveau
    // contenu débordait réellement).
    if (!listEquals(oldWidget.conditions, widget.conditions)) {
      _naturalWidth = null;
    }
    // Toujours reprogrammée (pas seulement si `conditions` diffère) : un
    // changement d'échelle de police ou de largeur d'écran peut changer la
    // largeur naturelle sans changer la liste elle-même.
    _scheduleMeasure();
  }

  /// Planifié en post-frame (jamais pendant un `build`) : la copie invisible
  /// (voir la documentation de classe) vient d'être posée en layout par CE
  /// frame, sa taille réelle n'est lisible qu'une fois celui-ci terminé.
  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _measureKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final width = box.size.width;
      if (width != _naturalWidth) {
        setState(() => _naturalWidth = width);
      }
    });
  }

  Widget _chips(List<ConditionType> sorted) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final condition in sorted) ...[
        ConditionDotChip(condition: condition),
        const SizedBox(width: AppSpacing.xs),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sorted = sortConditionsForDisplay(widget.conditions, l10n);
    final tappable = widget.onTap != null;

    if (sorted.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : (_naturalWidth ?? 0);
        final natural = _naturalWidth;
        final overflowing = natural == null || natural > available;
        final showChevron = tappable && overflowing;
        // Le chevron (s'il est affiché) vit dans LE MÊME budget `available`
        // que la bande défilante — sans cette réservation, la `Row` ci-
        // dessous (largeur = `displayWidth` + chevron) dépasserait son
        // propre `available` dès que le chevron apparaît, provoquant un
        // débordement `RenderFlex` réel (constaté en test).
        final chevronReserve = showChevron ? AppSpacing.xs + 18 : 0.0;
        final displayWidth = overflowing
            ? (available - chevronReserve).clamp(0.0, available)
            : natural;

        final row = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: displayWidth,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _chips(sorted),
              ),
            ),
            if (showChevron) ...[
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
            // Copie invisible, jamais peinte/tappable (voir la documentation
            // de classe) : mesure la largeur naturelle sans jamais
            // l'influencer, ni pour l'utilisateur ni pour la mise en page
            // visible (taille réduite à `Size.zero` dans ce `Row`).
            Offstage(
              child: UnconstrainedBox(
                child: KeyedSubtree(key: _measureKey, child: _chips(sorted)),
              ),
            ),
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

        return Semantics(
          container: true,
          button: true,
          label: l10n.conditionsZoneSemanticsLabel(
            sorted.map((c) => c.label(l10n)).join(', '),
          ),
          excludeSemantics: true,
          onTap: widget.onTap,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                // `widthFactor: 1` (jamais `Align` seul, dont le
                // comportement par défaut sans facteur REMPLIT toute la
                // largeur disponible — même piège déjà documenté dans
                // `RestButton`) : sans lui, cet `Align` annulerait l'effet
                // de `SizedBox(width: displayWidth)` ci-dessus en
                // réétirant tout à la largeur max disponible, repoussant
                // `ConditionsAddSquareButton` au bord droit de la carte
                // peu importe le nombre de conditions (régression visée
                // par ce ticket).
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: row,
                ),
              ),
            ),
          ),
        );
      },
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
