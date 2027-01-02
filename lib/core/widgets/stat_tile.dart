import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sheet_glyph.dart';

/// État visuel d'une [StatTile].
enum StatTileVariant {
  /// Bordure [AppColors.woodLight], valeur [AppColors.textPrimary].
  standard,

  /// Emphase dorée (INSPIRATION active, PIÈCES D'OR) : bordure 2 et valeur
  /// [AppColors.goldEnd], comme les planches (`V3Perso.dc.html:45-47`,
  /// `V3Sac.dc.html:30-32`).
  ///
  /// DÉROGATION AA ASSUMÉE (décision A de Matthias du 29/12/2026, dette D405
  /// de `docs/dette-technique.md`) : l'or `#C9962C` sur `#FBF3E0` ne fait
  /// qu'environ 2,4:1, sous le seuil 4,5:1. La planche est reproduite telle
  /// quelle ; ne pas « corriger » cette couleur sans relire la décision.
  emphasized,

  /// Alerte (harmonisation invalide ou plafond dépassé) : bordure et valeur
  /// [AppColors.accentBrick].
  alert,

  /// Plein (plafond atteint) : bordure [AppColors.accentViolet].
  full,

  /// Discret (rien à signaler, ex. 0 objet harmonisé) : valeur
  /// [AppColors.textMuted].
  muted,
}

/// Tuile de stat de la Fiche V3 (T5 de `docs/audit-maquettes-fiche-v3.md`,
/// ticket Project #7 #416) : `V3Perso.dc.html:33-48`, `V3Equip.dc.html:30-45`,
/// `V3Sac.dc.html:30-41`, `V3Sorts.dc.html:30-41`.
///
/// Hauteur fixe [height] (44), fond [AppColors.parchmentCard], bordure 2,
/// rayon [AppRadius.card], aucune ombre, aucun padding vertical. Libellé en
/// haut ([AppTypography.statLabel]), valeur dessous ([AppTypography.statValue]
/// pour un nombre ou une abréviation, [AppTypography.statValueText] si
/// [textValue] pour un mot ou une unité), écart 1, centrés.
///
/// À grande taille de police, libellé et valeur sont réduits (`FittedBox`)
/// pour tenir dans la hauteur fixe et la largeur de la tuile, jamais
/// tronqués ni débordants.
///
/// Pour un lecteur d'écran, chaque tuile est un élément à part, annoncé comme
/// bouton seulement si [onTap] est fourni.
///
/// Rangée : `Row` d'`Expanded` séparés de [AppSpacing.statTileGap].
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    this.valueGlyph,
    this.textValue = false,
    this.valueSuffix,
    this.variant = StatTileVariant.standard,
    this.onTap,
    this.semanticsLabel,
    this.width,
    super.key,
  });

  /// Hauteur fixe d'une tuile (`height:44px`).
  static const double height = 44;

  final String label;
  final String value;

  /// Glyphe dessiné à la place de [value], qui n'est plus que le texte lu par
  /// un lecteur d'écran (ticket Project #7 #420).
  final SheetGlyph? valueGlyph;

  /// `true` : valeur en mot ou unité (13/800) plutôt qu'en nombre (15/800).
  final bool textValue;

  /// Suffixe signé à droite de la valeur (bonus manuel de CA) : 11/700
  /// [AppColors.accentTeal].
  final String? valueSuffix;

  final StatTileVariant variant;

  /// Tap sur toute la tuile (`InkWell` de rayon [AppRadius.card]) ; `null`
  /// : tuile purement informative, rendu identique.
  final VoidCallback? onTap;

  /// Libellé lu à la place de « libellé + valeur » (`null` : lecture par
  /// défaut).
  final String? semanticsLabel;

  /// Largeur fixe (rangée défilante) ; `null` : la contrainte du parent
  /// (`Expanded`) fait foi.
  final double? width;

  Color get _borderColor => switch (variant) {
    StatTileVariant.emphasized => AppColors.goldEnd,
    StatTileVariant.alert => AppColors.accentBrick,
    StatTileVariant.full => AppColors.accentViolet,
    _ => AppColors.woodLight,
  };

  Color get _valueColor => switch (variant) {
    // Or sur crème : dérogation AA, voir [StatTileVariant.emphasized].
    StatTileVariant.emphasized => AppColors.goldEnd,
    StatTileVariant.alert => AppColors.accentBrick,
    StatTileVariant.muted => AppColors.textMuted,
    _ => AppColors.textPrimary,
  };

  @override
  Widget build(BuildContext context) {
    final valueStyle =
        (textValue ? AppTypography.statValueText : AppTypography.statValue)
            .copyWith(color: _valueColor);
    final suffix = valueSuffix;

    Widget tile = Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: _borderColor, width: AppBorders.card),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // `Flexible` + `FittedBox` : chaque ligne reçoit une hauteur
          // bornée, donc se réduit aussi en hauteur (et pas seulement en
          // largeur) quand la police système est agrandie ; à x1,0, rendu
          // au contenu, centré.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: AppTypography.statLabel,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Flexible(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (valueGlyph case final glyph?)
                    _glyphValue(context, glyph, valueStyle)
                  else
                    Text(value, maxLines: 1, style: valueStyle),
                  if (suffix != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Text(suffix, maxLines: 1, style: AppTypography.statSuffix),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final handler = onTap;
    if (handler != null) {
      tile = Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: handler,
          child: tile,
        ),
      );
    }

    // `container` même sans [onTap] : sinon une tuile informative se fond avec
    // sa voisine cliquable, dont l'action s'étend alors à toute la rangée.
    final semanticsLabel = this.semanticsLabel;
    final replaced = semanticsLabel != null;
    return Semantics(
      label: semanticsLabel,
      container: true,
      excludeSemantics: replaced,
      button: handler != null,
      // Sans libellé de remplacement, l'action vient de l'`InkWell`.
      onTap: replaced ? handler : null,
      child: tile,
    );
  }

  /// [glyph] au corps du texte qu'il remplace, centré dans une ligne de même
  /// hauteur : le libellé reste aligné sur celui des tuiles voisines. À 15, la
  /// coche a la largeur de celle de la planche, un caractère dont le dessin
  /// dépend de la police de repli (`V3Perso.dc.html:47`).
  Widget _glyphValue(BuildContext context, SheetGlyph glyph, TextStyle style) {
    return Semantics(
      label: value,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Donne à la ligne la hauteur d'un vrai texte (un texte vide est
          // arrondi autrement).
          Text(' ', style: style),
          SheetGlyphIcon(
            glyph,
            size: MediaQuery.textScalerOf(context).scale(style.fontSize!),
            color: _valueColor,
          ),
        ],
      ),
    );
  }
}
