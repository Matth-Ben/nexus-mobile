import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'dashed_border_painter.dart';

/// "Cadre de portrait" du design système
/// (`docs/cahier-des-charges/10-design-system.md` section 4) : bordure 3px
/// `wood.light` + halo 1px `wood.dark`, coins à `radius.md`, autour d'une
/// image libre — utilisé par la carte personnage de la liste d'accueil, et
/// destiné à être réutilisé en tête de fiche personnage.
///
/// Sans [portraitUrl], affiche un motif pointillé neutre `color.text.muted`
/// (voir maquette `01_liste_personnages.png`, personnage "Sylvi
/// Aubefeuille"), sauf si [classThemeColor] est fourni : dans ce cas, un
/// fond uni de cette couleur avec une silhouette claire par-dessus est
/// affiché à la place (voir mapping classe → couleur documenté sur
/// [CharacterCard], recettage direction artistique du 13/09).
///
/// [fallbackIcon] (`Icons.person_outline` par défaut, comportement inchangé
/// pour tous les appelants existants) permet de réutiliser ce même cadre pour
/// une couverture d'histoire (`Icons.auto_stories`, voir le flux "Rejoindre
/// une histoire" et la carte "Aventures" de la fiche personnage) plutôt
/// qu'une silhouette humaine, sans toucher à aucun autre token visuel.
class PortraitFrame extends StatelessWidget {
  const PortraitFrame({
    required this.portraitUrl,
    this.portraitBytes,
    this.size = 64,
    this.fallbackIcon = Icons.person_outline,
    this.classThemeColor,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  final String? portraitUrl;

  /// Image locale pas encore envoyée (ex. portrait choisi dans l'assistant
  /// de création) — prioritaire sur [portraitUrl].
  final Uint8List? portraitBytes;
  final double size;
  final IconData fallbackIcon;

  /// Couleur thématique de la classe du personnage, utilisée uniquement
  /// comme fond du placeholder affiché en l'absence de [portraitUrl] (voir
  /// [_ThemedPortraitPlaceholder]). `null` conserve le motif pointillé
  /// neutre existant.
  final Color? classThemeColor;

  /// `BoxShape.circle` pour le composite radial de l'onglet "Personnage"
  /// (ticket Project #7 #340, portrait rond 77r de la spec visuelle
  /// direction-artistique) — `BoxShape.rectangle` par défaut, comportement
  /// inchangé pour tous les appelants existants (coins `radius.md`). Les
  /// coins ([AppRadius.md]) ne s'appliquent qu'en [BoxShape.rectangle] : un
  /// `BoxDecoration` ne peut pas porter les deux en même temps.
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final isCircle = shape == BoxShape.circle;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: isCircle ? null : BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.woodLight,
          width: AppBorders.cardEmphasis,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.woodDark,
            blurRadius: 0,
            spreadRadius: AppBorders.cardEmphasisHalo,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: portraitBytes != null
          ? Image.memory(portraitBytes!, fit: BoxFit.cover)
          : portraitUrl == null
          ? _buildEmptyPlaceholder()
          : Image.network(
              portraitUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildEmptyPlaceholder(),
            ),
    );
  }

  Widget _buildEmptyPlaceholder() {
    final themeColor = classThemeColor;
    if (themeColor != null) {
      return _ThemedPortraitPlaceholder(icon: fallbackIcon, color: themeColor);
    }
    // `BoxShape.circle` (ticket Project #7 #346, point 5) : le portrait rond
    // du composite radial (`CharacterRadialVitalsHub`) n'appelle jamais
    // [classThemeColor] — sans lui, il tombait sur le même motif pointillé
    // que le cadre rectangulaire, alors que la maquette "FicheV2Multi" montre
    // un disque plein. `BoxShape.rectangle` garde le rendu pointillé
    // inchangé pour tous les autres appelants (liste de personnages, carte
    // "Aventures"...).
    return shape == BoxShape.circle
        ? _CircleEmptyPortraitPlaceholder(icon: fallbackIcon)
        : _EmptyPortraitPlaceholder(icon: fallbackIcon);
  }
}

/// Motif pointillé neutre affiché quand le personnage/l'histoire n'a pas de
/// portrait/couverture.
class _EmptyPortraitPlaceholder extends StatelessWidget {
  const _EmptyPortraitPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedBorderPainter(color: AppColors.textMuted),
      child: Center(child: Icon(icon, color: AppColors.textMuted)),
    );
  }
}

/// Placeholder "disque plein" pour le portrait rond (ticket Project #7 #346,
/// point 5) : fond [AppColors.woodDark] uni + silhouette pleine (jamais le
/// motif pointillé de [_EmptyPortraitPlaceholder], pensé pour le cadre
/// rectangulaire). [icon] outline (`Icons.person_outline`, défaut de
/// [PortraitFrame.fallbackIcon]) est remplacé par son équivalent plein
/// (`Icons.person`) ; tout autre [icon] (ex. `Icons.auto_stories`, déjà
/// plein) est conservé tel quel.
class _CircleEmptyPortraitPlaceholder extends StatelessWidget {
  const _CircleEmptyPortraitPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final resolvedIcon = icon == Icons.person_outline ? Icons.person : icon;
    return ColoredBox(
      color: AppColors.woodDark,
      child: Center(
        child: Icon(resolvedIcon, color: AppColors.textOnWoodMuted),
      ),
    );
  }
}

/// Placeholder "dégradé thématique par classe" (recettage direction
/// artistique du 13/09) : fond uni de [color] avec une silhouette claire
/// (`AppColors.textOnWood`) par-dessus, affiché à la place de
/// [_EmptyPortraitPlaceholder] quand [PortraitFrame.classThemeColor] est
/// renseigné.
class _ThemedPortraitPlaceholder extends StatelessWidget {
  const _ThemedPortraitPlaceholder({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color),
      child: Center(child: Icon(icon, color: AppColors.textOnWood)),
    );
  }
}
