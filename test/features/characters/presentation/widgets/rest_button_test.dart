// `RestButton` et `HistoryButton` (`V3Perso.dc.html:120-121`, tickets Project #7
// #348, #368 et #420) : même dessin, à l'icône et au libellé près.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/presentation/widgets/history_button.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_button.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';
import '../../../../support/tap_zone.dart';

Future<void> _pump(WidgetTester tester, Widget button) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: TapTargetHost(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Align(alignment: Alignment.topLeft, child: button),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadAppFonts);

  for (final (label, glyph, width, build) in [
    (
      'Repos',
      SheetGlyph.moon,
      74.0,
      (VoidCallback onPressed) =>
          RestButton(label: 'Repos', onPressed: onPressed),
    ),
    (
      'Histoire',
      SheetGlyph.story,
      83.7,
      (VoidCallback onPressed) =>
          HistoryButton(label: 'Histoire', onPressed: onPressed),
    ),
  ]) {
    group(label, () {
      testWidgets('dessin de la planche', (tester) async {
        await _pump(tester, build(() {}));

        final button = find.byWidgetPredicate(
          (w) => w is RestButton || w is HistoryButton,
        );
        final size = tester.getSize(button);
        expect(size.height, 30);
        expect(size.width, closeTo(width, 0.5));

        final box = tester.widget<Container>(
          find.descendant(of: button, matching: find.byType(Container)),
        );
        final decoration = box.decoration! as BoxDecoration;
        expect(decoration.color, AppColors.parchmentCardAlt);
        expect(decoration.borderRadius, BorderRadius.circular(6));
        expect(
          decoration.border,
          Border.all(color: AppColors.woodLight, width: 1.5),
        );

        final icon = tester.widget<SheetGlyphIcon>(findSheetGlyph(glyph));
        expect(icon.size, 12);
        expect(icon.color, AppColors.textSecondary);
        // Tel quel, sans majuscules.
        final text = find.text(label);
        expect(tester.widget<Text>(text).style, AppTypography.actionChip);
        expect(
          tester.getRect(text).left -
              tester.getRect(findSheetGlyph(glyph)).right,
          closeTo(6, 0.01),
        );
      });

      testWidgets('zone de toucher de 44 sans agrandir le dessin', (
        tester,
      ) async {
        var taps = 0;
        await _pump(tester, build(() => taps++));
        expect(tapZone(tester, find.byType(TapTargetExtender)).height, 44);
        await tester.tap(find.text(label));
        expect(taps, 1);
      });
    });
  }

  testWidgets('grande police : le bouton grandit avec son texte', (
    tester,
  ) async {
    await useScaledView(tester, scale: 2, width: 320);
    await _pump(tester, RestButton(label: 'Repos', onPressed: () {}));
    expect(tester.takeException(), isNull);
    final button = tester.getRect(find.byType(RestButton));
    final text = tester.getRect(find.text('Repos'));
    expect(button.height, greaterThan(30));
    expect(text.top, greaterThanOrEqualTo(button.top + 4));
    expect(text.bottom, lessThanOrEqualTo(button.bottom - 4));
  });

  testWidgets('« Repos » sans action : atténué et inerte', (tester) async {
    await _pump(tester, const RestButton(label: 'Repos', onPressed: null));

    await tester.tap(find.text('Repos'), warnIfMissed: false);
    expect(tester.takeException(), isNull);
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.6);
    expect(
      tester.widget<TapTargetExtender>(find.byType(TapTargetExtender)).enabled,
      isFalse,
    );
  });
}
