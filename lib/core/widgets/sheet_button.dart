import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'sheet_control_surface.dart';

/// Rôle d'un [SheetButton], qui fixe ses couleurs.
enum SheetButtonRole {
  /// ANNULER, FERMER (`V3SheetPV.dc.html:316`).
  secondary,

  /// L'action qui fait avancer la fenêtre (`V3SheetPV.dc.html:316`).
  primary,

  /// Retrait ou suppression (`V3SheetObjet.dc.html:205`).
  destructive,
}

/// Bouton des fenêtres de la Fiche V3 (T8 de
/// `docs/audit-maquettes-fiche-v3.md`, ticket Project #7 #417) : 46 de haut,
/// bordure 2, rayon 6, libellé pixel 8,5 en majuscules.
///
/// Dans un pied de fenêtre, toujours passer par `SheetFooter`, qui place un ou
/// deux boutons. Seul, il prend toute la largeur offerte : bouton posé dans le
/// contenu d'une fenêtre.
///
/// 46 est un minimum : un libellé sur plusieurs lignes agrandit le bouton, il
/// n'est jamais coupé.
class SheetButton extends StatelessWidget {
  const SheetButton({
    required this.label,
    required this.role,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
    this.autofocus = false,
    this.surface = SheetControlSurface.parchment,
    super.key,
  });

  /// Hauteur minimale, bordure comprise.
  static const double minHeight = 46;

  /// Côté de l'icône et écart avec le libellé (`V3SheetSort.dc.html:218`).
  static const double _iconSize = 14;
  static const double _iconGap = 8;

  /// Bordure et marge minimale de 4 autour du contenu.
  static const double _frame = AppBorders.card + 4;

  static const double _loaderSize = 20;

  /// Interligne d'un libellé sur plusieurs lignes, réparti également dessus et
  /// dessous (`Main.dc.html:143`) : sans effet sur une ligne seule.
  static const TextStyle labelLeading = TextStyle(
    height: 1.4,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Libellé, affiché en majuscules.
  final String label;

  final SheetButtonRole role;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  /// Icône facultative avant le libellé, ramenée à 14 et à la couleur du texte
  /// par un [IconTheme].
  final Widget? icon;

  /// Remplace le contenu par un indicateur et désactive le bouton. Sa hauteur et
  /// le libellé lu par un lecteur d'écran ne changent pas.
  final bool isLoading;

  /// Texte lu à la place de [label] pendant le chargement (« Dissolution en
  /// cours… »). Jamais affiché : la mise en page reste celle de [label].
  final String? loadingLabel;

  /// Focus clavier initial : ANNULER d'une confirmation sensible, pour qu'un
  /// appui sur Entrée ne confirme rien.
  final bool autofocus;

  /// Ne change que le rôle [SheetButtonRole.secondary].
  final SheetControlSurface surface;

  /// Place laissée au libellé par un bouton large de [width].
  double labelWidthIn(double width) =>
      width - 2 * _frame - (icon == null ? 0 : _iconSize + _iconGap);

  /// Hauteur d'un bouton dont le libellé fait [labelHeight] de haut.
  static double heightFor(double labelHeight) =>
      math.max(minHeight, labelHeight + 2 * _frame);

  /// Copie non tapable, clé comprise : l'autre bouton du pied charge.
  SheetButton blocked() => SheetButton(
    key: key,
    label: label,
    role: role,
    onPressed: null,
    icon: icon,
    autofocus: autofocus,
    surface: surface,
  );

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(AppRadius.tile);
    final isDark = surface == SheetControlSurface.dark;
    final textColor = switch (role) {
      SheetButtonRole.secondary =>
        isDark ? AppColors.textOnWood : AppColors.textSecondary,
      SheetButtonRole.primary => AppColors.woodDark,
      SheetButtonRole.destructive => AppColors.accentBrick,
    };

    return Semantics(
      container: true,
      button: true,
      enabled: isEnabled,
      child: Opacity(
        opacity: isEnabled ? 1 : SheetControlSurface.disabledOpacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: switch (role) {
              SheetButtonRole.secondary =>
                isDark
                    ? AppColors.darkSecondaryButton
                    : AppColors.parchmentCardAlt,
              SheetButtonRole.primary || SheetButtonRole.destructive => null,
            },
            gradient: role == SheetButtonRole.primary
                ? AppColors.primaryButtonGradient
                : null,
            borderRadius: radius,
            border: Border.all(
              color: role == SheetButtonRole.destructive
                  ? AppColors.accentBrick
                  : AppColors.woodLight,
              width: AppBorders.card,
            ),
            boxShadow: role == SheetButtonRole.primary
                ? AppShadows.hardPop(AppColors.primaryButtonShadow, offsetY: 3)
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              autofocus: autofocus,
              onTap: isEnabled ? onPressed : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: minHeight),
                child: Center(
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(_frame),
                    child: isLoading
                        ? Stack(
                            alignment: Alignment.center,
                            children: [
                              // Garde sa place (hauteur) et son libellé lu.
                              Semantics(
                                label: loadingLabel,
                                excludeSemantics: loadingLabel != null,
                                child: Opacity(
                                  opacity: 0,
                                  alwaysIncludeSemantics: true,
                                  child: _content(textColor),
                                ),
                              ),
                              ExcludeSemantics(
                                child: SizedBox.square(
                                  dimension: _loaderSize,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : _content(textColor),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(Color color) {
    final text = DisplayText(
      label.toUpperCase(),
      tier: DisplayTier.control,
      textAlign: TextAlign.center,
      style: AppTypography.pixelButton
          .merge(labelLeading)
          .copyWith(color: color),
    );
    final icon = this.icon;
    if (icon == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _iconGap,
      children: [
        SizedBox.square(
          dimension: _iconSize,
          child: IconTheme.merge(
            data: IconThemeData(size: _iconSize, color: color),
            child: icon,
          ),
        ),
        Flexible(child: text),
      ],
    );
  }
}
