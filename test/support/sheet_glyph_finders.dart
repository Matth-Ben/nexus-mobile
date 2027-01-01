import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/wood_header_icon_button.dart';
import 'package:personnages/core/widgets/wood_header_surface.dart';

/// Icône dessinée [glyph] ([SheetGlyphIcon]), équivalent de `find.byIcon`.
Finder findSheetGlyph(SheetGlyph glyph) => find.byWidgetPredicate(
  (widget) => widget is SheetGlyphIcon && widget.glyph == glyph,
  description: 'glyphe ${glyph.name}',
);

/// Bouton de l'en-tête bois ([WoodHeaderIconButton]) portant [glyph].
Finder findWoodHeaderButton(SheetGlyph glyph) => find.byWidgetPredicate(
  (widget) => widget is WoodHeaderIconButton && widget.glyph == glyph,
  description: 'bouton d\'en-tête ${glyph.name}',
);

/// Bas du bois de l'en-tête, d'où se comptent les marges hautes des planches :
/// le trait est peint par-dessus le contenu.
double woodBottom(WidgetTester tester) =>
    tester.getRect(find.byType(WoodHeaderSurface)).bottom -
    WoodHeaderSurface.traitHeight;
