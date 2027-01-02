import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_control_surface.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';

Future<void> _pump(WidgetTester tester, {VoidCallback? onPressed}) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SheetRoundButton.gold(
              glyph: SheetGlyph.wand,
              diameter: 26,
              glyphSize: 14,
              semanticLabel: 'Lancer Soins',
              onPressed: onPressed,
            ),
          ),
        ),
      ),
    );

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find.descendant(
                of: find.byType(SheetRoundGlyph),
                matching: find.byType(DecoratedBox),
              ),
            )
            .decoration
        as BoxDecoration;

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(
        of: find.byType(SheetRoundButton),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

void main() {
  group('SheetRoundButton.gold (V3Perso.dc.html:230)', () {
    testWidgets('dégradé or, bordure 1,5 woodLight, dessin woodDark ; appuyé : '
        'or uni', (tester) async {
      var presses = 0;
      await _pump(tester, onPressed: () => presses++);
      expect(
        tester.getSize(find.byType(SheetRoundButton)),
        const Size.square(26),
      );
      expect(_decoration(tester).gradient, AppColors.primaryButtonGradient);
      expect(
        _decoration(tester).border,
        Border.all(color: AppColors.woodLight, width: 1.5),
      );
      expect(
        tester.widget<SheetGlyphIcon>(find.byType(SheetGlyphIcon)).color,
        AppColors.woodDark,
      );

      final gesture = await tester.press(find.byType(SheetRoundButton));
      await tester.pumpAndSettle();
      expect(_decoration(tester).gradient, isNull);
      expect(_decoration(tester).color, AppColors.goldEnd);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_decoration(tester).gradient, AppColors.primaryButtonGradient);
      expect(presses, 1);
    });

    testWidgets('onPressed nul : 0,6', (tester) async {
      await _pump(tester, onPressed: () {});
      expect(_opacity(tester), 1);
      await _pump(tester);
      expect(_opacity(tester), SheetControlSurface.disabledOpacity);
    });
  });
}
