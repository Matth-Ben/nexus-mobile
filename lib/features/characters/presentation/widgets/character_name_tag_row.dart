import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import 'character_name_tag_chip.dart';

/// Ligne « icône, libellé, puces de noms » des cartes MAÎTRISES et LANGUES
/// CONNUES (`V3Apt.dc.html:175-186, :193-196`, ticket Project #7 #417) :
/// libellé dans une colonne de 66 à gauche, puces à droite.
///
/// En grande police ([AppTypography.isStackedText]), le libellé passe au-dessus
/// des puces, à 4.
class CharacterNameTagRow extends StatelessWidget {
  const CharacterNameTagRow({
    required this.glyph,
    required this.label,
    required this.names,
    this.onTapName,
    this.showDivider = true,
    super.key,
  });

  /// Largeur de la colonne du libellé à la taille de police ×1, icône et écart
  /// compris.
  static const double _labelWidth = 66;

  final SheetGlyph glyph;
  final String label;

  /// Noms tels que reçus de la fiche. Leur première lettre est mise en
  /// majuscule à l'affichage seulement (« légère » donne « Légère »).
  final List<String> names;

  /// Appelé avec le nom d'origine, sans la majuscule d'affichage. `null` :
  /// puces non cliquables.
  final ValueChanged<String>? onTapName;

  /// `false` pour la dernière ligne de la carte.
  final bool showDivider;

  static String _capitalized(String name) {
    final characters = name.characters;
    return '${characters.take(1).toUpperCase()}${characters.skip(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final stacked = AppTypography.isStackedText(context);
    final onTapName = this.onTapName;
    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        SheetGlyphIcon(glyph, size: 12, color: AppColors.textSecondary),
        Text(label, style: AppTypography.tagRowLabel),
      ],
    );
    final chips = Wrap(
      spacing: AppSpacing.chipGap,
      runSpacing: AppSpacing.chipGap,
      children: [
        for (final name in names)
          CharacterNameTagChip(
            name: _capitalized(name),
            onTap: onTapName == null ? null : () => onTapName(name),
          ),
      ],
    );
    // Nœud à part : le libellé est lu avec ses puces, pas avec ceux des autres
    // lignes.
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.rowDivider)),
              )
            : null,
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [labelRow, chips],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth:
                          _labelWidth * AppTypography.textScaleOf(context),
                    ),
                    child: Padding(
                      // Au niveau du texte de la première rangée de puces.
                      padding: const EdgeInsets.only(top: 3),
                      child: labelRow,
                    ),
                  ),
                  Expanded(child: chips),
                ],
              ),
      ),
    );
  }
}
