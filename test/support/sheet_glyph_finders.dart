import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';

/// Icône dessinée [glyph] ([SheetGlyphIcon]), équivalent de `find.byIcon`.
Finder findSheetGlyph(SheetGlyph glyph) => find.byWidgetPredicate(
  (widget) => widget is SheetGlyphIcon && widget.glyph == glyph,
  description: 'glyphe ${glyph.name}',
);
