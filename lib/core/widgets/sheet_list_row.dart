import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'dashed_border_painter.dart';
import 'sheet_split_row.dart';

/// Ligne de liste d'une carte de la Fiche V3 (T3 de
/// `docs/audit-maquettes-fiche-v3.md`, ticket Project #7 #416).
///
/// Deux formes :
/// - deux lignes ([SheetListRow.new], `V3Sac.dc.html:60-67`,
///   `V3Perso.dc.html:200-207`) : tête ([leading], une [SheetRowIconTile], ou
///   [marker], un [SheetRowMarker]), titre [AppTypography.rowTitle], suivi au
///   besoin de [titleBadge], et sous-titre [AppTypography.rowSubtitle] sur
///   une ligne chacun (ellipse), puis [trailing] (pastilles séparées de 5) et
///   [action] (6 après les pastilles). Écart 9, padding vertical 5, ou 4 avec
///   [marker] ;
/// - compacte ([SheetListRow.compact], `V3AptAptitudes.dc.html:56-59`) :
///   hauteur 30, écart 8, titre [AppTypography.rowTitleCompact], puis
///   pastille, puis chevron.
///
/// Séparateur bas 1 [AppColors.rowDivider] sauf si [showDivider] est faux
/// (dernière ligne), sans écart. Toute la ligne est la zone de tap
/// (`InkWell` de rayon 0), sans hauteur minimale de 44 : exception assumée
/// à Q2 (décision B de Matthias du 29/12/2026).
///
/// Pour un lecteur d'écran, chaque ligne est un élément à part, annoncé comme
/// bouton si [onTap] est fourni : titre et sous-titre y sont lus ensemble
/// ([semanticsLabel] les remplace), suivis de [titleBadge] et des pastilles.
/// Un bouton placé dans [trailing] ou dans [action] reste un élément distinct.
class SheetListRow extends StatelessWidget {
  const SheetListRow({
    required this.title,
    this.titleBadge,
    this.subtitle,
    this.leading,
    this.marker,
    this.trailing = const [],
    this.action,
    this.showChevron = false,
    this.showDivider = true,
    this.onTap,
    this.semanticsLabel,
    super.key,
  }) : assert(
         leading == null || marker == null,
         'leading ou marker, pas les deux',
       ),
       assert(leading is! SheetRowMarker, 'un rond se passe dans marker'),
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
       leading = null,
       marker = null,
       trailing = badge == null ? const [] : [badge],
       action = null,
       _compact = true;

  /// Hauteur d'une ligne compacte (`height:30px`) : minimum, la ligne grandit
  /// avec la police système plutôt que de rogner son titre.
  static const double compactHeight = 30;

  /// Écart entre le titre et [titleBadge] : une espace du titre (12,5/700),
  /// comme sur les planches (`Héroïsme <span>C</span>`, `V3Sorts.dc.html:115`).
  static const double titleBadgeGap = 3.575;

  final String title;

  /// Mini-badge collé au titre (`SheetBadge.concentration`,
  /// `SheetBadge.origin` ; `V3Perso.dc.html:251, :259`,
  /// `V3Sorts.dc.html:85, :115`). Il reste entier et c'est le titre qui
  /// s'ellipse, tant que celui-ci garde 2/5 de la place. Son libellé
  /// d'accessibilité est lu après le titre et le sous-titre.
  final Widget? titleBadge;

  final String? subtitle;

  /// Tuile d'icône en tête ([SheetRowIconTile]).
  final Widget? leading;

  /// Rond en tête ([SheetRowMarker], enveloppé ou non) : padding vertical de
  /// 4 au lieu de 5 (`V3Perso.dc.html:200`).
  final Widget? marker;

  /// Pastilles à droite (`SheetBadge`…), séparées de 5. Elles gardent leur
  /// largeur et c'est le titre qui s'ellipse ; si elles laisseraient moins de
  /// 2/5 de la place au titre, une pastille seule s'ellipse, plusieurs
  /// pastilles sont réduites ensemble.
  final List<Widget> trailing;

  /// Bouton à droite des pastilles (6 après elles).
  final Widget? action;

  /// Chevron de navigation en fin de ligne (icône 12 [AppColors.textMuted]).
  final bool showChevron;

  final bool showDivider;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  final bool _compact;

  @override
  Widget build(BuildContext context) {
    final head = leading ?? marker;
    final action = this.action;
    final titleBadge = this.titleBadge;
    final subtitle = this.subtitle;
    final hasSubtitle = subtitle != null && subtitle.isNotEmpty;
    final verticalPadding = marker == null ? 5.0 : 4.0;

    // Le titre porte à lui seul le libellé de la ligne : [titleBadge] garde
    // ainsi le sien.
    Widget titleLine = Semantics(
      label: semanticsLabel ?? [title, if (hasSubtitle) subtitle].join(', '),
      excludeSemantics: true,
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _compact
            ? AppTypography.rowTitleCompact
            : AppTypography.rowTitle,
      ),
    );
    if (titleBadge != null) {
      titleLine = SheetSplitRow(
        packed: true,
        gap: titleBadgeGap,
        priority: SheetSplitPriority.end,
        start: titleLine,
        // Centré sur le titre, puis un demi-point plus bas : à 0,3 dp près,
        // la ligne de base relevée de 1 des planches (`vertical-align:1px`).
        end: Padding(padding: const EdgeInsets.only(top: 1), child: titleBadge),
      );
    }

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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.rowSubtitle,
                  ),
                ),
            ],
          );
    final gap = _compact ? 8.0 : 9.0;
    final Widget? badges = switch (trailing) {
      [] => null,
      [final only] => only,
      _ => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: trailing,
        ),
      ),
    };
    final row = Row(
      children: [
        if (head != null) ...[head, SizedBox(width: gap)],
        Expanded(
          child: badges == null
              ? label
              : SheetSplitRow(
                  gap: gap,
                  priority: SheetSplitPriority.end,
                  start: label,
                  end: badges,
                ),
        ),
        if (action != null) ...[
          SizedBox(width: trailing.isEmpty ? gap : 6),
          Semantics(container: true, child: action),
        ],
        if (showChevron) ...[
          // 6 après une pastille ou un bouton, l'écart de la ligne après le
          // texte (`V3Sorts.dc.html:80, :88`).
          SizedBox(
            width: _compact || (trailing.isEmpty && action == null) ? gap : 6,
          ),
          const Icon(Icons.chevron_right, size: 12, color: AppColors.textMuted),
        ],
      ],
    );

    Widget content = Container(
      constraints: _compact
          ? const BoxConstraints(minHeight: compactHeight)
          : null,
      padding: _compact
          ? null
          : EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: showDivider
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.rowDivider, width: 1),
              ),
            )
          : null,
      child: row,
    );

    final handler = onTap;
    if (handler != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: handler, child: content),
      );
    }
    // `container` et non `MergeSemantics` : les textes se fondent dans la
    // ligne, mais un bouton de [trailing] ou d'[action] garde son propre nœud
    // au lieu de perdre son action.
    return Semantics(container: true, button: handler != null, child: content);
  }
}

/// Tuile d'icône en tête d'une [SheetListRow] : 30×30, rayon
/// [AppRadius.tile], fond d'accent ([AppColors.accentBrick],
/// [AppColors.accentBlue], [AppColors.accentViolet], [AppColors.accentTeal],
/// [AppColors.goldEnd]), icône 17 [AppColors.textOnWood]
/// (`V3Perso.dc.html:164`). [SheetRowIconTile.subCard] : 28×28, icône 16
/// (`V3AptAptitudes.dc.html:41`).
class SheetRowIconTile extends StatelessWidget {
  const SheetRowIconTile({required this.icon, required this.color, super.key})
    : size = 30,
      iconSize = 17;

  const SheetRowIconTile.subCard({
    required this.icon,
    required this.color,
    super.key,
  }) : size = 28,
       iconSize = 16;

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Icon(icon, size: iconSize, color: AppColors.textOnWood),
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
///   1,5 [AppColors.woodLight], icône 13 [AppColors.woodDark] ;
/// - [SheetRowMarker.teal] : 26, [AppColors.activeSlotBadgeBackground],
///   bordure 1,5 [AppColors.accentTeal], icône 12
///   [AppColors.activeSlotBadgeText] ;
/// - [SheetRowMarker.dashed] : 26, sans fond, bordure 1,5 pointillée
///   [AppColors.placeholder].
///
/// Le texte brut (« M », « 1 ») n'est jamais lu par un lecteur d'écran :
/// [semanticsLabel] dit ce que le rond signifie (« Sort mineur », « Niveau
/// 1 »), `null` s'il n'apporte rien.
class SheetRowMarker extends StatelessWidget {
  const SheetRowMarker.minorSpell(
    String this.label, {
    this.semanticsLabel,
    super.key,
  }) : icon = null,
       _kind = _SheetRowMarkerKind.minorSpell;

  const SheetRowMarker.level(
    String this.label, {
    this.semanticsLabel,
    super.key,
  }) : icon = null,
       _kind = _SheetRowMarkerKind.level;

  const SheetRowMarker.gold(
    IconData this.icon, {
    this.semanticsLabel,
    super.key,
  }) : label = null,
       _kind = _SheetRowMarkerKind.gold;

  const SheetRowMarker.teal(
    IconData this.icon, {
    this.semanticsLabel,
    super.key,
  }) : label = null,
       _kind = _SheetRowMarkerKind.teal;

  const SheetRowMarker.dashed({this.icon, this.semanticsLabel, super.key})
    : label = null,
      _kind = _SheetRowMarkerKind.dashed;

  final String? label;
  final IconData? icon;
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
    final icon = this.icon;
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
        : icon != null
        ? Icon(
            icon,
            size: _kind == _SheetRowMarkerKind.teal ? 12 : 13,
            color: foreground,
          )
        : null;

    if (_kind == _SheetRowMarkerKind.dashed) {
      return SizedBox.square(
        dimension: diameter,
        child: CustomPaint(
          painter: DashedBorderPainter(color: border, shape: BoxShape.circle),
          child: Center(child: content),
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
