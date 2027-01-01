import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'sheet_glyph.dart';
import 'wood_back_button.dart';
import 'wood_header_icon_button.dart';
import 'wood_header_surface.dart';

/// En-tête bois d'un écran : flèche de retour, titre et actions
/// (`V3Perso.dc.html:20-29`, ticket Project #7 #419). Mêmes cotes partout, y
/// compris hors Fiche V3.
///
/// À placer en tête d'une [WoodHeaderColumn]. Sous la barre d'état, il mesure
/// 3 + 28 (titre) + 11 + 3 (trait) = 45, et s'adapte à un [titleContent] ou à
/// un titre plus haut. Le retour et [trailing] sont touchables sur toute cette
/// hauteur.
class WoodBackHeader extends StatelessWidget {
  const WoodBackHeader({
    required this.title,
    required this.onBack,
    this.trailing,
    this.titleContent,
    this.bottom,
    super.key,
  });

  /// Zone de tap du retour : jusqu'au titre.
  static const double _backWidth = 48;

  /// Libellé affiché à droite de la flèche retour, déjà en majuscules
  /// (`font.display` ne transforme pas la casse automatiquement — voir
  /// `AppTypography`). Reste utilisé comme étiquette d'accessibilité
  /// (`Semantics.label`) même quand [titleContent] est fourni — voir
  /// [titleContent].
  final String title;

  final VoidCallback onBack;

  /// Actions de droite, jusqu'au bord de l'écran : un [WoodHeaderIconButton] ou
  /// une `Row` (`CrossAxisAlignment.stretch`) de ces boutons, qui portent la
  /// marge droite. Étirées à la hauteur de l'en-tête.
  final Widget? trailing;

  /// Contenu optionnel qui remplace le titre, à la même position — ticket
  /// Project #7, onglet "Personnage" (nom du personnage + sous-titre
  /// Race/Classe/Niveau, voir `character_detail_screen.dart`). [title] reste
  /// l'étiquette d'accessibilité annoncée pour tout le bandeau, que
  /// [titleContent] soit fourni ou non — décision de Matthias du 14/12/2026 :
  /// le nom/sous-titre visuels ne remplacent pas l'annonce "FICHE" pour un
  /// lecteur d'écran.
  final Widget? titleContent;

  /// Suite du bandeau sous le titre, au-dessus du trait (identité du profil,
  /// `Profil.dc.html:20-30`).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final bottom = this.bottom;
    // `IntrinsicHeight` : la hauteur vient du titre, les boutons s'y étirent.
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WoodHeaderIconButton(
            key: WoodBackButton.buttonKey,
            glyph: SheetGlyph.back,
            glyphSize: WoodBackButton.glyphSize,
            width: _backWidth,
            glyphRight:
                _backWidth - AppSpacing.pageSide - WoodBackButton.glyphSize,
            onPressed: onBack,
          ),
          Expanded(
            child: Padding(
              padding: WoodHeaderIconButton.paddingFor(
                glyphRight: trailing == null ? AppSpacing.pageSide : 0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: titleContent != null
                    ? Semantics(
                        container: true,
                        label: title,
                        excludeSemantics: true,
                        child: titleContent,
                      )
                    : _Title(title),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    return WoodHeaderSurface(
      extendUnderTrait: bottom == null,
      child: bottom == null
          ? row
          : Column(mainAxisSize: MainAxisSize.min, children: [row, bottom]),
    );
  }
}

/// Titre d'onglet (`V3Apt.dc.html:23`, `padding:9px 0 8px`). Une ligne ; deux
/// dès que la police du système est agrandie, pour ne pas couper un titre qui
/// tenait.
class _Title extends StatelessWidget {
  const _Title(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 9, bottom: 8),
    child: DisplayText(
      title,
      maxLines: AppTypography.textScaleOf(context) > 1 ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.pixelHeaderTitle.copyWith(
        color: AppColors.textOnWood,
        height: 1.5,
      ),
      // Interligne entre les deux lignes seulement : une ligne seule garde les
      // 11 de la planche.
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      ),
    ),
  );
}
