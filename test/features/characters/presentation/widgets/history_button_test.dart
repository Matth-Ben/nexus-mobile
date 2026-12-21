// Tests de widget de `HistoryButton` (ticket Project #7 #368, chantier
// "Fiche V3") : même carcasse visuelle que `RestButton` (rectangle à coins
// arrondis, bordure PLEINE), icône "livre", TOUJOURS actif (onPressed
// non-nullable).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/presentation/widgets/history_button.dart';

Future<void> _pump(
  WidgetTester tester, {
  String label = 'Histoire',
  required VoidCallback onPressed,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: HistoryButton(label: label, onPressed: onPressed),
      ),
    ),
  );
}

void main() {
  testWidgets('affiche le libellé tel quel (PAS en majuscules, même '
      'convention que RestButton)', (tester) async {
    await _pump(tester, onPressed: () {});

    expect(find.text('Histoire'), findsOneWidget);
    expect(find.text('HISTOIRE'), findsNothing);
  });

  testWidgets('affiche une icône livre', (tester) async {
    await _pump(tester, onPressed: () {});

    expect(find.byIcon(Icons.auto_stories_outlined), findsOneWidget);
  });

  testWidgets(
    'rectangle à coins arrondis, bordure PLEINE, même fond/bordure que '
    'RestButton',
    (tester) async {
      await _pump(tester, onPressed: () {});

      final decoration =
          tester
                  .widgetList<Container>(find.byType(Container))
                  .firstWhere((c) => c.decoration != null)
                  .decoration!
              as BoxDecoration;
      expect(decoration.border, isA<Border>());
      final border = decoration.border! as Border;
      expect(border.top.width, 1.5);
      expect(border.top.color, AppColors.gaugeTrackBorder);
      expect(decoration.color, AppColors.parchmentCardAlt);
      final radius = decoration.borderRadius! as BorderRadius;
      expect(radius.topLeft.x, lessThan(10));
    },
  );

  testWidgets('tap appelle onPressed', (tester) async {
    var taps = 0;
    await _pump(tester, onPressed: () => taps++);

    await tester.tap(find.text('Histoire'));

    expect(taps, 1);
  });

  testWidgets('hauteur minimale 30dp (même valeur pixel que RestButton)', (
    tester,
  ) async {
    await _pump(tester, onPressed: () {});

    final size = tester.getSize(find.byType(HistoryButton));
    expect(size.height, greaterThanOrEqualTo(30));
    expect(size.height, lessThan(48));
  });
}
