import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_control_surface.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_glyph_link.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';

import 'display_scale_helpers.dart';

Future<void> _pump(WidgetTester tester, {VoidCallback? onTap}) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TapTargetHost(
            child: Center(
              child: SheetGlyphLink(
                glyph: SheetGlyph.swap,
                label: 'Changer de forme',
                onTap: onTap,
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  setUpAll(loadAppFonts);
  final link = find.byType(SheetGlyphLink);

  testWidgets('glyphe de 12 à 4 du libellé, sans marge (V3Perso.dc.html:180)', (
    tester,
  ) async {
    await _pump(tester, onTap: () {});
    final glyph = find.byType(SheetGlyphIcon);
    final label = find.text('Changer de forme');
    expect(tester.widget<SheetGlyphIcon>(glyph).color, AppColors.textSecondary);
    expect(tester.getSize(glyph), const Size.square(12));
    expect(tester.getRect(label).left - tester.getRect(glyph).right, 4);
    expect(
      tester.widget<Text>(label).style,
      AppTypography.cardMeta.copyWith(color: AppColors.textSecondary),
    );
    expect(tester.getRect(link).left, tester.getRect(glyph).left);
    expect(tester.getRect(link).right, tester.getRect(label).right);
  });

  testWidgets('zone de tap de 44 de haut', (tester) async {
    var taps = 0;
    await _pump(tester, onTap: () => taps++);
    final center = tester.getCenter(link);
    for (final dy in [-21.0, 0.0, 21.0]) {
      await tester.tapAt(center + Offset(0, dy));
    }
    expect(taps, 3);
    await tester.tapAt(center + const Offset(0, 24));
    expect(taps, 3);
  });

  testWidgets(
    'bouton pour un lecteur d’écran ; onTap nul : atténué, désactivé',
    (tester) async {
      final handle = tester.ensureSemantics();
      for (final enabled in [true, false]) {
        await _pump(tester, onTap: enabled ? () {} : null);
        expect(
          tester.getSemantics(find.text('Changer de forme')),
          isSemantics(
            label: 'Changer de forme',
            isButton: true,
            isEnabled: enabled,
            hasTapAction: enabled,
          ),
        );
        expect(
          tester
              .widget<Opacity>(
                find.descendant(of: link, matching: find.byType(Opacity)),
              )
              .opacity,
          enabled ? 1 : SheetControlSurface.disabledOpacity,
        );
      }
      handle.dispose();
    },
  );
}
