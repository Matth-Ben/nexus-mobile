import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Fond d'une tuile ou d'un bloc posé sur la page (ticket Project #7 #418) :
/// [AppColors.parchmentCard], sauf dans une fenêtre basse, dont c'est déjà la
/// couleur de fond (voir `AppTheme.sheetWindow`).
class TileSurface extends ThemeExtension<TileSurface> {
  const TileSurface(this.color);

  final Color color;

  static Color of(BuildContext context) =>
      Theme.of(context).extension<TileSurface>()?.color ??
      AppColors.parchmentCard;

  @override
  TileSurface copyWith({Color? color}) => TileSurface(color ?? this.color);

  @override
  TileSurface lerp(TileSurface? other, double t) =>
      other == null ? this : TileSurface(Color.lerp(color, other.color, t)!);
}
