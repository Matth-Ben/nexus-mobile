import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'sheet_glyph.dart';
import 'sheet_round_button.dart';
import 'sheet_split_row.dart';

/// Lignes d'un menu d'actions (`V3SheetPortrait.dc.html:302-318`, ticket
/// Project #7 #418) ou d'une fiche de détail (`V3SheetAide.dc.html:304`) dans
/// une fenêtre basse : un trait de 1 [AppColors.rowDivider] sous chacune, sauf
/// la dernière.
///
/// Un enfant peut réunir une [SheetMenuRow] et son explication : le trait passe
/// alors sous l'explication.
class SheetMenu extends StatelessWidget {
  const SheetMenu({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed)
        if (index == children.length - 1)
          child
        else
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.rowDivider)),
            ),
            child: child,
          ),
    ],
  );
}

/// Action d'un [SheetMenu] : pastille ronde de 34, libellé
/// [AppTypography.menuItem], chevron. Toute la ligne se touche.
///
/// - [glyph], ou [icon] pour une action que les planches ne dessinent pas.
/// - [destructive] : icône et libellé [AppColors.accentBrick]
///   (`V3Menu.dc.html:300`). À mettre en dernier.
/// - [enabled] à `false` : ligne estompée et inerte, sans chevron ;
///   [trailingText] en donne la raison.
///
/// Le libellé n'est jamais coupé. En grande police
/// ([AppTypography.isStackedText]), [trailingText] passe dessous.
class SheetMenuRow extends StatelessWidget {
  const SheetMenuRow({
    required this.label,
    required this.onTap,
    this.glyph,
    this.icon,
    this.subtitle,
    this.trailingText,
    this.destructive = false,
    this.enabled = true,
    super.key,
  });

  static const double _badgeDiameter = 34;
  static const double _gap = 12;

  /// Début du libellé : de quoi aligner une explication sous la ligne.
  static const double labelInset = _badgeDiameter + _gap;

  final String label;
  final VoidCallback onTap;
  final SheetGlyph? glyph;
  final IconData? icon;
  final String? subtitle;
  final String? trailingText;
  final bool destructive;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final row = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              spacing: _gap,
              children: [
                SheetRoundGlyph(
                  glyph: glyph,
                  icon: icon,
                  diameter: _badgeDiameter,
                  glyphSize: 16,
                  color: destructive
                      ? AppColors.accentBrick
                      : AppColors.textSecondary,
                ),
                Expanded(child: _buildText(context)),
                if (enabled)
                  const SheetGlyphIcon(
                    SheetGlyph.chevron,
                    size: 12,
                    color: AppColors.woodLight,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return enabled ? row : Opacity(opacity: 0.45, child: row);
  }

  Widget _buildText(BuildContext context) {
    final subtitle = this.subtitle;
    final trailingText = this.trailingText;
    final stacked = AppTypography.isStackedText(context);
    final trailing = trailingText == null
        ? null
        : Text(
            trailingText,
            textAlign: stacked ? TextAlign.start : TextAlign.end,
            style: AppTypography.sheetHint,
          );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          style: destructive
              ? AppTypography.menuItem.copyWith(color: AppColors.accentBrick)
              : AppTypography.menuItem,
        ),
        if (subtitle != null) Text(subtitle, style: AppTypography.rowSubtitle),
        if (stacked) ?trailing,
      ],
    );
    return trailing == null || stacked
        ? text
        : SheetSplitRow(gap: _gap, start: text, end: trailing);
  }
}
