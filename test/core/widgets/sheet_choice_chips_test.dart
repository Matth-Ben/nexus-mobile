// Puces à choix exclusif des fenêtres (`V3SheetPV.dc.html:313`, ticket Project
// #7 #418). Rendu dans « Ajuster les PV » : `fiche_v3_windows_test.dart`.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/currency_picker_chips.dart';
import 'package:personnages/core/widgets/sheet_choice_chips.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';

import 'display_scale_helpers.dart';

Finder _chip(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Ink));

BoxDecoration _decoration(WidgetTester tester, String label) =>
    tester.widget<Ink>(_chip(label)).decoration! as BoxDecoration;

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 60),
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    ),
  );

  group('monnaies, une seule rangée', () {
    testWidgets('choisie en doré, les autres en parchemin', (tester) async {
      await pump(
        tester,
        CurrencyPickerChips(value: CurrencyKind.gold, onChanged: (_) {}),
      );

      for (final currency in CurrencyKind.values) {
        final decoration = _decoration(tester, currency.unitLabel);
        final border = decoration.border! as Border;
        final chosen = currency == CurrencyKind.gold;
        expect(border.top.width, 1.5);
        expect(
          border.top.color,
          chosen ? AppColors.woodLight : AppColors.dividerMuted,
        );
        expect(
          decoration.gradient,
          chosen ? AppColors.primaryButtonGradient : isNull,
        );
        expect(decoration.color, chosen ? isNull : AppColors.parchmentBg);
        expect(tester.getSize(_chip(currency.unitLabel)).height, 30);
      }
    });

    testWidgets('bouton annoncé, avec son état', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        CurrencyPickerChips(value: CurrencyKind.gold, onChanged: (_) {}),
      );

      for (final currency in CurrencyKind.values) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(currency.unitLabel)),
          matchesSemantics(
            label: currency.unitLabel,
            isButton: true,
            hasSelectedState: true,
            isSelected: currency == CurrencyKind.gold,
            hasTapAction: true,
          ),
        );
      }
      semantics.dispose();
    });

    testWidgets('répond sur 44 de haut, dessinée sur 30', (tester) async {
      final chosen = <CurrencyKind>[];
      await pump(
        tester,
        CurrencyPickerChips(value: CurrencyKind.gold, onChanged: chosen.add),
      );

      final rect = tester.getRect(_chip('PA'));
      await tester.tapAt(rect.topCenter - const Offset(0, 6.5));
      await tester.tapAt(rect.bottomCenter + const Offset(0, 6.5));
      expect(chosen, [CurrencyKind.silver, CurrencyKind.silver]);
      await tester.tapAt(rect.topCenter - const Offset(0, 8));
      expect(chosen, hasLength(2));
    });
  });

  group('avec un nombre de colonnes', () {
    Widget chips(List<String> labels, {ValueChanged<String>? onSelected}) =>
        SheetChoiceChips<String>(
          options: [
            for (final label in labels)
              SheetChoiceChipOption(value: label, label: label),
          ],
          selected: labels.first,
          onSelected: onSelected ?? (_) {},
          columns: 4,
        );

    testWidgets('même grille quel que soit le nombre de puces', (tester) async {
      await useScaledView(tester, scale: 1, width: 390);
      const labels = ['PO · 47', 'PA · 30', 'PC · 12', 'PP · 0'];
      final lefts = <int, List<double>>{};
      for (final count in [2, 4]) {
        await pump(tester, chips(labels.sublist(0, count)));
        lefts[count] = [
          for (final label in labels.take(count))
            tester.getRect(_chip(label)).left,
        ];
        for (final label in labels.take(count)) {
          final size = tester.getSize(_chip(label));
          expect(size.width, closeTo((390 - 36 - 3 * 8) / 4, 0.01));
          expect(size.height, 30);
        }
      }
      expect(lefts[2], lefts[4]!.sublist(0, 2));
    });

    for (final scale in [1.0, 3.0]) {
      testWidgets('320, ×$scale : libellés longs entiers, zones de toucher '
          'séparées', (tester) async {
        await useScaledView(tester, scale: scale, width: 320, height: 568);
        const labels = ['PP · 120', 'PO · 12500', 'PA · 999999', 'PC · 12'];
        final chosen = <String>[];
        await pump(tester, chips(labels, onSelected: chosen.add));

        expect(tester.takeException(), isNull);
        final rects = [
          for (final label in labels) tester.getRect(_chip(label)),
        ];
        for (final (i, label) in labels.indexed) {
          // Taille de police gardée : le `FittedBox` n'a rien réduit.
          final text = tester.getRect(find.text(label));
          expect(
            text.size.height,
            closeTo(tester.getSize(find.text(label)).height, 0.01),
          );
          expect(rects[i].left, greaterThanOrEqualTo(18));
          expect(rects[i].right, lessThanOrEqualTo(302.01));
          expect(text.width, lessThanOrEqualTo(rects[i].width));
          // Bas de la zone de 44, ou de la puce (son bord compris, qui ne répond
          // pas) si elle est plus haute.
          final reach = math.max(0.0, (44 - rects[i].height) / 2) - 2;
          await tester.tapAt(rects[i].bottomCenter + Offset(0, reach));
          expect(chosen.last, label);
        }
      });
    }
  });
}
