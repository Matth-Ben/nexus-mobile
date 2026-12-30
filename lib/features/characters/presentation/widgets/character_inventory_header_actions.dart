import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/display_text.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../l10n/app_localizations.dart';

/// Relie les icônes de l'en-tête bois à l'onglet Sac affiché dessous
/// (`CharacterInventoryTabBody.controller`), même principe que
/// `CharacterSkillsSearchController`. Sans onglet monté, ne fait rien.
class CharacterInventoryTabController {
  CharacterInventoryTabActions? _target;

  void attach(CharacterInventoryTabActions target) => _target = target;

  void detach(CharacterInventoryTabActions target) {
    if (identical(_target, target)) _target = null;
  }

  /// Loupe : remonte la page et ouvre le champ de recherche.
  void openSearch() => _target?.openSearch();

  /// « + » : objet du catalogue, objet personnalisé ou récompense.
  void openAddSheet() => _target?.openAddSheet();
}

/// Actions de l'onglet Sac déclenchées depuis l'en-tête, voir
/// [CharacterInventoryTabController].
abstract interface class CharacterInventoryTabActions {
  void openSearch();
  void openAddSheet();
}

/// Titre « SAC » de l'en-tête bois (`V3Sac.dc.html:23`), à passer dans
/// `WoodBackHeader.titleContent`.
class CharacterInventoryHeaderTitle extends StatelessWidget {
  const CharacterInventoryHeaderTitle({super.key});

  @override
  Widget build(BuildContext context) => DisplayText(
    AppLocalizations.of(context)!.characterDetailTabInventoryTitle,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.pixelHeaderTitle.copyWith(color: AppColors.textOnWood),
  );
}

/// Loupe et « + » de l'en-tête bois de l'onglet Sac (`V3Sac.dc.html:25`,
/// ticket Project #7 #416), à passer dans `WoodBackHeader.trailing` avec
/// `flushTrailing: true`.
///
/// Deux zones de tap de 44×44 contiguës, collées au bord droit. Les dessins
/// restent aux places de la planche : centre du « + » à 25 du bord droit,
/// loupe à 57. Sans « + » (vue partagée), la loupe prend sa place.
class CharacterInventoryHeaderActions extends StatelessWidget {
  const CharacterInventoryHeaderActions({
    required this.controller,
    required this.showSearch,
    this.showAdd = true,
    this.addEnabled = true,
    super.key,
  });

  static const Key searchKey = Key('inventoryHeaderSearch');
  static const Key addKey = Key('inventoryHeaderAdd');

  final CharacterInventoryTabController controller;

  /// `false` : inventaire vide, rien à chercher.
  final bool showSearch;

  /// `false` : vue en lecture seule.
  final bool showAdd;

  /// `false` pendant une écriture de l'onglet.
  final bool addEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSearch)
          _HeaderIconButton(
            key: searchKey,
            glyph: SheetGlyph.search,
            tooltip: l10n.characterDetailSearchTooltip,
            // 57 - 44 (zone du « + ») - 9 (demi-glyphe) = 4.
            glyphRight: showAdd ? 4 : _edgeGlyphRight,
            onPressed: controller.openSearch,
          ),
        if (showAdd)
          _HeaderIconButton(
            key: addKey,
            glyph: SheetGlyph.plus,
            tooltip: l10n.characterInventoryHeaderAddTooltip,
            glyphRight: _edgeGlyphRight,
            onPressed: addEnabled ? controller.openAddSheet : null,
          ),
      ],
    );
  }

  /// Marge droite de la page : centre du glyphe à 16 + 9 = 25.
  static const double _edgeGlyphRight = 16;
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.glyph,
    required this.tooltip,
    required this.glyphRight,
    required this.onPressed,
    super.key,
  });

  final SheetGlyph glyph;
  final String tooltip;
  final double glyphRight;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 44,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: glyphRight),
        icon: Opacity(
          opacity: onPressed == null ? 0.6 : 1,
          child: SheetGlyphIcon(glyph, size: 18, color: AppColors.textOnWood),
        ),
      ),
    );
  }
}
