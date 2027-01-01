import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'dashed_border_painter.dart';
import 'sheet_auto_stack.dart';
import 'sheet_glyph.dart';
import 'sheet_split_row.dart';
import 'tap_target_extender.dart';

/// Action propre à la tête d'une [SheetListRow] : tuile d'une arme dont la
/// ligne lance l'attaque (décision de Matthias du 30/12/2026, ticket Project
/// #7 #416), rond de préparation d'un sort (décision du 31/12/2026, #417).
///
/// [tooltip] (« Détails : Marteau de guerre ») nomme le bouton pour un lecteur
/// d'écran et s'affiche à l'appui long. [key] est posée sur la zone de tap.
///
/// [enabled] à `false` : écriture en cours. La tête s'atténue et la zone ne
/// répond plus, sans laisser passer le toucher à la ligne.
class SheetRowLeadingAction {
  const SheetRowLeadingAction({
    required this.tooltip,
    required this.onTap,
    this.enabled = true,
    this.key,
  });

  final String tooltip;
  final VoidCallback onTap;
  final bool enabled;
  final Key? key;
}

/// Ligne de liste d'une carte de la Fiche V3 (T3 de
/// `docs/audit-maquettes-fiche-v3.md`, ticket Project #7 #416).
///
/// Deux formes :
/// - deux lignes ([SheetListRow.new], `V3Sac.dc.html:60-67`,
///   `V3Perso.dc.html:200-207`) : tête ([leading], une [SheetRowIconTile], ou
///   [marker], un [SheetRowMarker]), titre [AppTypography.rowTitle], suivi au
///   besoin de [titleBadge], et sous-titre [AppTypography.rowSubtitle] sur
///   une ligne chacun (ellipse), au besoin [note] sur une troisième ligne,
///   puis [trailing] (pastilles séparées de 5) et [action] (6 après les
///   pastilles). Écart 9, padding vertical 5, ou 4 avec [marker] ;
/// - compacte ([SheetListRow.compact], `V3AptAptitudes.dc.html:56-59`) :
///   hauteur 30, écart 8, titre [AppTypography.rowTitleCompact], puis
///   pastille, puis chevron.
///
/// En grande police ([AppTypography.isStackedText], ×1,5), ou quand les
/// pastilles ne laissent plus assez de place à un titre coupé
/// ([SheetAutoStack]), la forme à deux lignes est empilée : titre, sous-titre
/// et note sur autant de lignes que nécessaire, sans ellipse, pastilles dessous
/// (à 4, calées à gauche, à la ligne si besoin), tête alignée en haut à taille
/// fixe.
///
/// Séparateur bas 1 [AppColors.rowDivider] sauf si [showDivider] est faux
/// (dernière ligne), sans écart. Toute la ligne est la zone de tap
/// (`InkWell` de rayon 0), sans hauteur minimale de 44 : exception assumée
/// à Q2 (décision B de Matthias du 29/12/2026). Avec [leadingAction], la tête
/// en est exceptée.
///
/// Pour un lecteur d'écran, chaque ligne est un élément à part, annoncé comme
/// bouton si [onTap] est fourni : titre, sous-titre et note y sont lus
/// ensemble ([semanticsLabel] les remplace), suivis de [titleBadge] et des
/// pastilles. [leadingAction] et un bouton placé dans [trailing] ou dans
/// [action] restent des éléments distincts.
class SheetListRow extends StatelessWidget {
  const SheetListRow({
    required this.title,
    this.titleBadge,
    this.subtitle,
    this.note,
    this.noteColor = AppColors.accentBrick,
    this.leading,
    this.leadingAction,
    this.marker,
    this.trailing = const [],
    this.action,
    this.showChevron = false,
    this.showDivider = true,
    this.keepsTitleWhole = false,
    this.onTap,
    this.semanticsLabel,
    super.key,
  }) : assert(
         leading == null || marker == null,
         'leading ou marker, pas les deux',
       ),
       assert(leading is! SheetRowMarker, 'un rond se passe dans marker'),
       assert(
         leadingAction == null || leading != null || marker != null,
         'leadingAction demande une tuile leading ou un rond marker',
       ),
       _compact = false;

  SheetListRow.compact({
    required this.title,
    Widget? badge,
    this.showChevron = true,
    this.showDivider = true,
    this.onTap,
    this.semanticsLabel,
    super.key,
  }) : titleBadge = null,
       subtitle = null,
       note = null,
       noteColor = AppColors.accentBrick,
       leading = null,
       leadingAction = null,
       marker = null,
       trailing = badge == null ? const [] : [badge],
       action = null,
       keepsTitleWhole = false,
       _compact = true;

  /// Hauteur d'une ligne compacte (`height:30px`) : minimum, la ligne grandit
  /// avec la police système plutôt que de rogner son titre.
  static const double compactHeight = 30;

  /// Écart entre le titre et [titleBadge] : une espace du titre (12,5/700),
  /// comme sur les planches (`Héroïsme <span>C</span>`, `V3Sorts.dc.html:115`).
  static const double titleBadgeGap = 3.575;

  /// Zone de tap de [leadingAction], centrée sur la tuile, son écart de 9 et
  /// les marges verticales de la ligne (39×40). La ligne garde ce qu'elle
  /// dessine à droite : seuls les 5 dp de gauche, dans la marge de la carte,
  /// s'ajoutent, soit 44 de large.
  static const Size _leadingTapSize = Size(49, 44);

  /// De même pour un rond de statut et son écart (35×36) : 9 dp à gauche.
  static const Size _markerTapSize = Size(53, 44);

  final String title;

  /// Mini-badge collé au titre (`SheetBadge.concentration`,
  /// `SheetBadge.origin` ; `V3Perso.dc.html:251, :259`,
  /// `V3Sorts.dc.html:85, :115`). Il reste entier et c'est le titre qui
  /// s'ellipse, tant que celui-ci garde 2/5 de la place. Son libellé
  /// d'accessibilité est lu après le titre et le sous-titre.
  final Widget? titleBadge;

  final String? subtitle;

  /// Troisième ligne [AppTypography.rowNote] en [noteColor], réservée aux
  /// anomalies (« Non maîtrisé »).
  final String? note;
  final Color noteColor;

  /// Tuile d'icône en tête ([SheetRowIconTile]).
  final Widget? leading;

  /// Rend [leading] ou [marker] cliquable à part de la ligne. Zone de 44 de
  /// large sous un `TapTargetHost` (`SheetCard`), 39 ou 35 sinon.
  final SheetRowLeadingAction? leadingAction;

  /// Rond en tête ([SheetRowMarker], enveloppé ou non) : padding vertical de
  /// 4 au lieu de 5 (`V3Perso.dc.html:200`).
  final Widget? marker;

  /// Pastilles à droite (`SheetBadge`…), séparées de 5. Elles gardent leur
  /// largeur et c'est le titre qui s'ellipse ; si elles lui laisseraient moins
  /// de 2/5 de la place, une pastille seule s'ellipse, plusieurs pastilles sont
  /// réduites ensemble. Sous le texte quand la ligne est empilée.
  final List<Widget> trailing;

  /// Bouton à droite des pastilles (6 après elles).
  final Widget? action;

  /// Chevron de navigation en fin de ligne (icône 12 [AppColors.textMuted]).
  final bool showChevron;

  final bool showDivider;

  /// `true` : un titre trop long s'empile au lieu d'être coupé. Pour une ligne
  /// qui n'ouvre aucun détail où le lire en entier.
  final bool keepsTitleWhole;

  final VoidCallback? onTap;
  final String? semanticsLabel;

  final bool _compact;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      constraints: _compact
          ? const BoxConstraints(minHeight: compactHeight)
          : null,
      decoration: showDivider
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.rowDivider, width: 1),
              ),
            )
          : null,
      child: _compact
          ? _content(stacked: false)
          : SheetAutoStack(
              keepsTitleWhole: keepsTitleWhole,
              builder: (stacked) => _content(stacked: stacked),
            ),
    );
    final handler = onTap;
    // `container` et non `MergeSemantics` : les textes se fondent dans la
    // ligne, mais un bouton de [trailing] ou d'[action] garde son propre nœud
    // au lieu de perdre son action.
    return Semantics(
      container: true,
      button: handler != null,
      child: handler == null
          ? content
          : Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: handler, child: content),
            ),
    );
  }

  /// Contenu de la ligne, dans l'une ou l'autre disposition. Les
  /// [SheetAutoStackAside] disent à [SheetAutoStack] ce que le titre partage.
  Widget _content({required bool stacked}) {
    final head = leading ?? marker;
    final action = this.action;
    final titleBadge = this.titleBadge;
    final subtitle = this.subtitle;
    final hasSubtitle = subtitle != null && subtitle.isNotEmpty;
    final note = this.note;
    final maxLines = stacked ? null : 1;
    final overflow = stacked ? null : TextOverflow.ellipsis;
    final gap = _compact ? 8.0 : 9.0;
    final insets = EdgeInsets.symmetric(
      vertical: _compact
          ? 0
          : marker == null
          ? 5
          : 4,
    );

    // Le titre porte à lui seul le libellé de la ligne : [titleBadge] garde
    // ainsi le sien.
    Widget titleLine = SheetAutoStackTitle(
      child: Semantics(
        label:
            semanticsLabel ??
            [title, if (hasSubtitle) subtitle, ?note].join(', '),
        excludeSemantics: true,
        child: Text(
          title,
          maxLines: maxLines,
          overflow: overflow,
          style: _compact
              ? AppTypography.rowTitleCompact
              : AppTypography.rowTitle,
        ),
      ),
    );
    if (titleBadge != null) {
      // Centré sur le titre, puis un demi-point plus bas : à 0,3 dp près, la
      // ligne de base relevée de 1 des planches (`vertical-align:1px`).
      final badge = SheetAutoStackAside(
        gap: titleBadgeGap,
        child: Padding(
          padding: const EdgeInsets.only(top: 1),
          child: titleBadge,
        ),
      );
      titleLine = stacked
          ? Wrap(
              spacing: titleBadgeGap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [titleLine, badge],
            )
          : SheetSplitRow(
              packed: true,
              gap: titleBadgeGap,
              priority: SheetSplitPriority.end,
              start: titleLine,
              end: badge,
            );
    }

    final badgeList = [
      for (final (index, badge) in trailing.indexed)
        SheetAutoStackAside(gap: index == 0 ? gap : 5, child: badge),
    ];
    final label = _compact
        ? titleLine
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              titleLine,
              if (hasSubtitle)
                ExcludeSemantics(
                  child: Text(
                    subtitle,
                    maxLines: maxLines,
                    overflow: overflow,
                    style: AppTypography.rowSubtitle,
                  ),
                ),
              if (note != null)
                ExcludeSemantics(
                  child: Text(
                    note,
                    maxLines: maxLines,
                    overflow: overflow,
                    style: AppTypography.rowNote.copyWith(color: noteColor),
                  ),
                ),
              if (stacked && badgeList.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: badgeList,
                  ),
                ),
            ],
          );
    final Widget? badges = switch (badgeList) {
      _ when stacked => null,
      [] => null,
      [final only] => only,
      _ => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: badgeList,
        ),
      ),
    };
    // 6 après une pastille ou un bouton, l'écart de la ligne après le texte
    // (`V3Sorts.dc.html:80, :88`).
    final actionGap = trailing.isEmpty ? gap : 6.0;
    final chevronGap = _compact || (trailing.isEmpty && action == null)
        ? gap
        : 6.0;
    // Les marges verticales sont sur chaque bloc, pas sur la ligne : la zone de
    // tap de [leadingAction] les comprend.
    return Row(
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (head != null)
          SheetAutoStackAside(
            child: _RowHead(
              action: leadingAction,
              tapSize: marker == null ? _leadingTapSize : _markerTapSize,
              // Un rond qui agit : 1 de plus en haut et en bas, sa zone fait
              // toute la hauteur de la ligne (36).
              padding: leadingAction != null && marker != null && !stacked
                  ? EdgeInsets.fromLTRB(
                      0,
                      insets.top + 1,
                      gap,
                      insets.bottom + 1,
                    )
                  : insets.copyWith(right: gap),
              child: head,
            ),
          ),
        Expanded(
          child: Padding(
            padding: insets,
            child: badges == null
                ? label
                : SheetSplitRow(
                    gap: gap,
                    priority: SheetSplitPriority.end,
                    start: label,
                    end: badges,
                  ),
          ),
        ),
        if (action != null)
          SheetAutoStackAside(
            child: Padding(
              padding: insets.copyWith(left: actionGap),
              child: Semantics(container: true, child: action),
            ),
          ),
        if (showChevron)
          SheetAutoStackAside(
            child: Padding(
              padding: insets.copyWith(left: chevronGap),
              child: const SheetGlyphIcon(
                SheetGlyph.chevron,
                size: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Tête d'une [SheetListRow], marges comprises. Avec [action] : un bouton posé
/// par-dessus (son effet d'encre reste visible sur la tuile), qui gagne sur la
/// ligne.
class _RowHead extends StatelessWidget {
  const _RowHead({
    required this.action,
    required this.tapSize,
    required this.padding,
    required this.child,
  });

  static const double _disabledOpacity = 0.6;

  final SheetRowLeadingAction? action;
  final Size tapSize;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    final head = Padding(padding: padding, child: child);
    if (action == null) return head;
    return TapTargetExtender(
      minSize: tapSize,
      child: Semantics(
        container: true,
        button: true,
        enabled: action.enabled,
        child: Tooltip(
          message: action.tooltip,
          child: Stack(
            children: [
              if (action.enabled)
                head
              else
                Opacity(opacity: _disabledOpacity, child: head),
              Positioned.fill(
                child: action.enabled
                    ? Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          key: action.key,
                          borderRadius: BorderRadius.circular(AppRadius.tile),
                          onTap: action.onTap,
                        ),
                      )
                    // Prend le toucher et n'en fait rien : sinon il ouvrirait
                    // la ligne.
                    : GestureDetector(
                        key: action.key,
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: () {},
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tuile d'icône en tête d'une [SheetListRow] : 30×30, rayon
/// [AppRadius.tile], fond d'accent ([AppColors.accentBrick],
/// [AppColors.accentBlue], [AppColors.accentViolet], [AppColors.accentTeal],
/// [AppColors.goldEnd]), dessin [AppColors.textOnWood].
///
/// - [SheetRowIconTile.glyph] : glyphe de la planche, 17
///   (`V3Perso.dc.html:164`) ;
/// - [SheetRowIconTile.new] : icône Material, 14 (elle remplit davantage son
///   carré qu'un glyphe) ;
/// - [SheetRowIconTile.dashed] : objet créé par le joueur, fond
///   [AppColors.parchmentCardAlt], contour pointillé 2 [AppColors.placeholder],
///   icône 14 ou glyphe 17 dans la couleur donnée
///   (`FicheInventaire.dc.html:118-119`) ;
/// - [SheetRowIconTile.subCard] : 28×28, icône 16
///   (`V3AptAptitudes.dc.html:41`).
class SheetRowIconTile extends StatelessWidget {
  const SheetRowIconTile({
    required IconData this.icon,
    required this.color,
    super.key,
  }) : glyph = null,
       isDashed = false,
       size = 30,
       iconSize = _materialIconSize;

  const SheetRowIconTile.glyph({
    required SheetGlyph this.glyph,
    required this.color,
    super.key,
  }) : icon = null,
       isDashed = false,
       size = 30,
       iconSize = _glyphSize;

  const SheetRowIconTile.dashed({
    required this.color,
    this.icon,
    this.glyph,
    super.key,
  }) : assert(
         (icon == null) != (glyph == null),
         'icon ou glyph, jamais les deux',
       ),
       isDashed = true,
       size = 30,
       iconSize = glyph == null ? _materialIconSize : _glyphSize;

  const SheetRowIconTile.subCard({
    required IconData this.icon,
    required this.color,
    super.key,
  }) : glyph = null,
       isDashed = false,
       size = 28,
       iconSize = 16;

  /// [icon] ou [glyph], jamais les deux.
  final IconData? icon;
  final SheetGlyph? glyph;

  /// Couleur du fond, ou de l'icône d'une tuile [SheetRowIconTile.dashed].
  final Color color;
  final bool isDashed;
  final double size;
  final double iconSize;

  static const double _glyphSize = 17;
  static const double _materialIconSize = 14;
  static const double _dashWidth = 2;

  @override
  Widget build(BuildContext context) {
    final glyph = this.glyph;
    if (isDashed) {
      // Le peintre trace à cheval sur le bord : rentré d'un demi-trait.
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.parchmentCardAlt,
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_dashWidth / 2),
          child: CustomPaint(
            painter: const DashedBorderPainter(
              color: AppColors.placeholder,
              strokeWidth: _dashWidth,
              borderRadius: AppRadius.tile - _dashWidth / 2,
            ),
            child: Center(
              child: glyph == null
                  ? Icon(icon, size: iconSize, color: color)
                  : SheetGlyphIcon(glyph, size: iconSize, color: color),
            ),
          ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: glyph == null
          ? Icon(icon, size: iconSize, color: AppColors.textOnWood)
          : SheetGlyphIcon(glyph, size: iconSize, color: AppColors.textOnWood),
    );
  }
}

enum _SheetRowMarkerKind { minorSpell, level, gold, teal, dashed }

/// Rond en tête d'une [SheetListRow] (`V3Perso.dc.html:195`,
/// `V3Sorts.dc.html`) :
/// - [SheetRowMarker.minorSpell] : 22, [AppColors.parchmentCardAlt],
///   bordure 1,5 [AppColors.woodLight], texte 9/800
///   [AppColors.abilityModifierPillText] (« M ») ;
/// - [SheetRowMarker.level] : 22, [AppColors.accentBlue], bordure 1,5
///   [AppColors.accentBlueDark], texte 10/800 [AppColors.textOnWood] ;
/// - [SheetRowMarker.gold] : 26, [AppColors.primaryButtonGradient], bordure
///   1,5 [AppColors.woodLight], glyphe 13 [AppColors.woodDark] ;
/// - [SheetRowMarker.teal] : 26, [AppColors.activeSlotBadgeBackground],
///   bordure 1,5 [AppColors.accentTeal], glyphe 12
///   [AppColors.activeSlotBadgeText] ;
/// - [SheetRowMarker.dashed] : 26, sans fond, bordure 1,5 de 18 tirets de 3 et
///   glyphe 13 [AppColors.placeholder].
///
/// Le texte brut (« M », « 1 ») n'est jamais lu par un lecteur d'écran :
/// [semanticsLabel] dit ce que le rond signifie (« Sort mineur », « Niveau
/// 1 »), `null` s'il n'apporte rien.
class SheetRowMarker extends StatelessWidget {
  const SheetRowMarker.minorSpell(
    String this.label, {
    this.semanticsLabel,
    super.key,
  }) : glyph = null,
       _kind = _SheetRowMarkerKind.minorSpell;

  const SheetRowMarker.level(
    String this.label, {
    this.semanticsLabel,
    super.key,
  }) : glyph = null,
       _kind = _SheetRowMarkerKind.level;

  const SheetRowMarker.gold(
    SheetGlyph this.glyph, {
    this.semanticsLabel,
    super.key,
  }) : label = null,
       _kind = _SheetRowMarkerKind.gold;

  const SheetRowMarker.teal(
    SheetGlyph this.glyph, {
    this.semanticsLabel,
    super.key,
  }) : label = null,
       _kind = _SheetRowMarkerKind.teal;

  const SheetRowMarker.dashed({this.glyph, this.semanticsLabel, super.key})
    : label = null,
      _kind = _SheetRowMarkerKind.dashed;

  final String? label;
  final SheetGlyph? glyph;
  final String? semanticsLabel;
  final _SheetRowMarkerKind _kind;

  /// Diamètre du rond (22 pour un texte, 26 pour un statut).
  double get diameter => switch (_kind) {
    _SheetRowMarkerKind.minorSpell || _SheetRowMarkerKind.level => 22,
    _ => 26,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    excludeSemantics: true,
    child: _circle(),
  );

  Widget _circle() {
    final (background, gradient, border, foreground) = switch (_kind) {
      _SheetRowMarkerKind.minorSpell => (
        AppColors.parchmentCardAlt,
        null,
        AppColors.woodLight,
        AppColors.abilityModifierPillText,
      ),
      _SheetRowMarkerKind.level => (
        AppColors.accentBlue,
        null,
        AppColors.accentBlueDark,
        AppColors.textOnWood,
      ),
      _SheetRowMarkerKind.gold => (
        null,
        AppColors.primaryButtonGradient,
        AppColors.woodLight,
        AppColors.woodDark,
      ),
      _SheetRowMarkerKind.teal => (
        AppColors.activeSlotBadgeBackground,
        null,
        AppColors.accentTeal,
        AppColors.activeSlotBadgeText,
      ),
      _SheetRowMarkerKind.dashed => (
        null,
        null,
        AppColors.placeholder,
        AppColors.placeholder,
      ),
    };

    final label = this.label;
    final glyph = this.glyph;
    final Widget? content = label != null
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: _kind == _SheetRowMarkerKind.level
                  ? AppTypography.markerLevel
                  : AppTypography.markerMinorSpell,
            ),
          )
        : glyph != null
        ? SheetGlyphIcon(
            glyph,
            size: _kind == _SheetRowMarkerKind.teal ? 12 : 13,
            color: foreground,
          )
        : null;

    if (_kind == _SheetRowMarkerKind.dashed) {
      return SizedBox.square(
        dimension: diameter,
        // Trait centré sur son tracé : la moitié de son épaisseur le garde dans
        // le rond, comme la bordure des autres variantes.
        child: Padding(
          padding: const EdgeInsets.all(0.75),
          child: CustomPaint(
            painter: DashedBorderPainter(
              color: border,
              shape: BoxShape.circle,
              dashLength: 3,
              dashCount: 18,
            ),
            child: Center(child: content),
          ),
        ),
      );
    }
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        gradient: gradient,
        border: Border.all(color: border, width: 1.5),
      ),
      child: content,
    );
  }
}
