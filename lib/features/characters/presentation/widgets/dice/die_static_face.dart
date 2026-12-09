import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';

/// Emphase visuelle de la bordure d'une [DieStaticFace] : dorée pour un 20
/// naturel, brique pour un 1 naturel (mêmes tokens que le reste de la fiche
/// pour signaler une réussite/un échec marquant). Concept propre au d20 (RAW :
/// seul un jet de d20 a un résultat "naturel") — tout autre type de dé reste
/// à [none].
enum DieStaticFaceEmphasis { none, naturalTwenty, naturalOne }

/// Pastille statique d'un résultat de dé — repli « niveau 2 » du dé animé
/// 3D si son rendu échoue, **quel que soit le type de dé** (d4..d20 ; un
/// d100 affiche sa paire de pastilles, une par d10 — voir
/// `d100_tens_labels.dart`) : fond `parchmentCard`, bordure `wood.light` par
/// défaut, typographie et taille ~88 dp/36 px identiques pour tous. Taille
/// minimale (et non fixe) : le chiffre grandit avec la police système.
class DieStaticFace extends StatelessWidget {
  const DieStaticFace({
    required this.value,
    this.emphasis = DieStaticFaceEmphasis.none,
    super.key,
  });

  /// Résultat affiché (jamais la face du modèle 3D, toujours la valeur
  /// tirée).
  final int value;
  final DieStaticFaceEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (emphasis) {
      DieStaticFaceEmphasis.naturalTwenty => AppColors.goldEnd,
      DieStaticFaceEmphasis.naturalOne => AppColors.accentBrick,
      DieStaticFaceEmphasis.none => AppColors.woodLight,
    };

    return Container(
      constraints: const BoxConstraints(minWidth: 88, minHeight: 88),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: borderColor, width: AppBorders.cardEmphasis),
      ),
      // `Center` à facteurs 1 : la pastille épouse le chiffre mais ne descend
      // jamais sous 88 (et ne s'étire pas dans son parent).
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          '$value',
          style: AppTypography.body(fontSize: 36, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
