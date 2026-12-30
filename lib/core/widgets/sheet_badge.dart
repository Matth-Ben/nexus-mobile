import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Habillage d'un [SheetBadge] (T4 de `docs/audit-maquettes-fiche-v3.md`),
/// valeurs relevées dans les planches Fiche V3 (`V3Perso.dc.html`,
/// `V3Sac.dc.html`, `V3AptAptitudes.dc.html`).
enum SheetBadgeVariant {
  /// Contour : transparent, bordure 1 [AppColors.dividerMuted], texte
  /// [AppColors.textMuted] (« Niv. 3 », « +2 CA »).
  outline,

  /// Fort : [AppColors.parchmentCard], bordure 1,5 [AppColors.woodLight],
  /// texte [AppColors.textPrimary] (« +7 », « DD 15 »).
  strong,

  /// Plein : [AppColors.parchmentCardAlt], bordure 1
  /// [AppColors.dividerMuted], texte [AppColors.textPrimary] (« 1d8+4 »).
  filled,

  /// Doré : [AppColors.primaryButtonGradient], bordure 1
  /// [AppColors.woodLight], texte [AppColors.woodDark] (« ÉQUIPÉ »).
  gold,

  /// Sarcelle : [AppColors.activeSlotBadgeBackground], bordure 1
  /// [AppColors.accentTeal], texte [AppColors.activeSlotBadgeText]
  /// (« EN MAIN »).
  teal,

  /// Violet : [AppColors.conditionAccentBackground], bordure 1
  /// [AppColors.accentViolet], texte [AppColors.accentVioletDark]
  /// (« HARMONISÉ », « Sort : Lumière »).
  violet,

  /// Brique : [AppColors.alertBannerBackground], bordure 1 et texte
  /// [AppColors.accentBrick] (« INVALIDE »). Hors planche, réservé aux
  /// anomalies (ticket Project #7 #416).
  brick,
}

enum _SheetBadgeSize { regular, concentration, origin }

/// Pastille de texte de la Fiche V3 (T4, ticket Project #7 #416) : Work Sans
/// 10/800 ([AppTypography.badge], jamais la police pixel : T10), padding
/// 6×2, rayon [AppRadius.badge], une seule ligne, largeur et hauteur au
/// contenu (ellipse si son parent la borne, ex. dans un `Flexible`).
///
/// Trois mini-variantes, collées à un titre : [SheetBadge.concentration]
/// (« C », 8/800, violet), [SheetBadge.origin] (« Aasimar », 8,5/700,
/// sarcelle) et [SheetBadge.magic] (« Infusion », 8,5/700, violet).
///
/// Jamais cliquable seule : la ligne qui la porte porte le tap. La
/// sémantique est celle de son texte ; l'appelant l'enveloppe dans un
/// `Semantics` s'il faut un libellé plus explicite.
class SheetBadge extends StatelessWidget {
  const SheetBadge(
    this.label, {
    this.variant = SheetBadgeVariant.outline,
    this.icon,
    this.iconSize = 10,
    super.key,
  }) : _size = _SheetBadgeSize.regular;

  /// Mini-badge « C » de concentration (`V3Sorts.dc.html`) : 8/800
  /// ([AppTypography.badgeMini]), padding 3×0, rayon 3, violet.
  const SheetBadge.concentration(this.label, {super.key})
    : variant = SheetBadgeVariant.violet,
      icon = null,
      iconSize = 0,
      _size = _SheetBadgeSize.concentration;

  /// Mini-badge d'origine d'un sort (« Aasimar », `V3Sorts.dc.html`) :
  /// 8,5/700 ([AppTypography.badgeOrigin]), padding 4×0, rayon 3, sarcelle.
  const SheetBadge.origin(this.label, {super.key})
    : variant = SheetBadgeVariant.teal,
      icon = null,
      iconSize = 0,
      _size = _SheetBadgeSize.origin;

  /// Mini-badge magique d'un titre d'objet (« Infusion ») : gabarit de
  /// [SheetBadge.origin], couleurs de [SheetBadgeVariant.violet]. Hors
  /// planche, décision de Matthias du 30/12/2026 (ticket Project #7 #416).
  const SheetBadge.magic(this.label, {super.key})
    : variant = SheetBadgeVariant.violet,
      icon = null,
      iconSize = 0,
      _size = _SheetBadgeSize.origin;

  final String label;
  final SheetBadgeVariant variant;

  /// Icône facultative devant le libellé, dans la couleur du texte.
  final IconData? icon;
  final double iconSize;

  final _SheetBadgeSize _size;

  /// Épaisseur de bordure : 1,5 pour [SheetBadgeVariant.strong], 1 sinon.
  static double borderWidthOf(SheetBadgeVariant variant) =>
      variant == SheetBadgeVariant.strong ? 1.5 : 1;

  /// Couleur du texte de [variant].
  static Color textColorOf(SheetBadgeVariant variant) => switch (variant) {
    SheetBadgeVariant.outline => AppColors.textMuted,
    SheetBadgeVariant.strong => AppColors.textPrimary,
    SheetBadgeVariant.filled => AppColors.textPrimary,
    SheetBadgeVariant.gold => AppColors.woodDark,
    SheetBadgeVariant.teal => AppColors.activeSlotBadgeText,
    SheetBadgeVariant.violet => AppColors.accentVioletDark,
    SheetBadgeVariant.brick => AppColors.accentBrick,
  };

  static Color? _backgroundOf(SheetBadgeVariant variant) => switch (variant) {
    SheetBadgeVariant.outline => null,
    SheetBadgeVariant.strong => AppColors.parchmentCard,
    SheetBadgeVariant.filled => AppColors.parchmentCardAlt,
    SheetBadgeVariant.gold => null,
    SheetBadgeVariant.teal => AppColors.activeSlotBadgeBackground,
    SheetBadgeVariant.violet => AppColors.conditionAccentBackground,
    SheetBadgeVariant.brick => AppColors.alertBannerBackground,
  };

  static Color _borderOf(SheetBadgeVariant variant) => switch (variant) {
    SheetBadgeVariant.outline => AppColors.dividerMuted,
    SheetBadgeVariant.strong => AppColors.woodLight,
    SheetBadgeVariant.filled => AppColors.dividerMuted,
    SheetBadgeVariant.gold => AppColors.woodLight,
    SheetBadgeVariant.teal => AppColors.accentTeal,
    SheetBadgeVariant.violet => AppColors.accentViolet,
    SheetBadgeVariant.brick => AppColors.accentBrick,
  };

  @override
  Widget build(BuildContext context) {
    final textColor = textColorOf(variant);
    final (padding, radius, style) = switch (_size) {
      _SheetBadgeSize.regular => (
        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        AppRadius.badge,
        AppTypography.badge,
      ),
      _SheetBadgeSize.concentration => (
        const EdgeInsets.symmetric(horizontal: 3),
        AppRadius.sm,
        AppTypography.badgeMini,
      ),
      _SheetBadgeSize.origin => (
        const EdgeInsets.symmetric(horizontal: 4),
        AppRadius.sm,
        AppTypography.badgeOrigin,
      ),
    };

    final text = Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: textColor),
    );
    final icon = this.icon;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _backgroundOf(variant),
        gradient: variant == SheetBadgeVariant.gold
            ? AppColors.primaryButtonGradient
            : null,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _borderOf(variant),
          width: borderWidthOf(variant),
        ),
      ),
      child: icon == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: iconSize, color: textColor),
                const SizedBox(width: 3),
                Flexible(child: text),
              ],
            ),
    );
  }
}
