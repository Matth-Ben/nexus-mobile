// Tests de widget de `RestButton` (ticket Project #7 #348, point 4, qui
// remplace `RestPillButton` du ticket #346 point 7) : rectangle à coins
// arrondis, bordure PLEINE, icône lune, texte non majuscule.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_button.dart';

Future<void> _pump(
  WidgetTester tester, {
  String label = 'Repos',
  VoidCallback? onPressed,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: RestButton(label: label, onPressed: onPressed),
      ),
    ),
  );
}

void main() {
  testWidgets('affiche le libellé tel quel (PAS en majuscules, contrairement '
      'à SecondaryButton)', (tester) async {
    await _pump(tester);

    expect(find.text('Repos'), findsOneWidget);
    expect(find.text('REPOS'), findsNothing);
  });

  testWidgets('affiche une icône lune', (tester) async {
    await _pump(tester);

    expect(find.byIcon(Icons.bedtime), findsOneWidget);
  });

  testWidgets(
    'rectangle à coins arrondis, bordure PLEINE (pas pointillée, ticket '
    '#348 point 4 : contre RestPillButton, pilule pointillée)',
    (tester) async {
      await _pump(tester);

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
      // `radius.md` (4-5px du design système), pas 999 (pilule).
      final radius = decoration.borderRadius! as BorderRadius;
      expect(radius.topLeft.x, lessThan(10));
    },
  );

  testWidgets('tap appelle onPressed quand non null', (tester) async {
    var taps = 0;
    await _pump(tester, onPressed: () => taps++);

    await tester.tap(find.text('Repos'));

    expect(taps, 1);
  });

  testWidgets('onPressed null : désactivé (aucune exception au tap, zone '
      'visuellement atténuée)', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Repos'), warnIfMissed: false);
    expect(tester.takeException(), isNull);

    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, lessThan(1));
  });

  testWidgets('hauteur minimale 30dp (contre 48 avant ce correctif, valeur '
      'pixel-exacte de la maquette)', (tester) async {
    await _pump(tester, onPressed: () {});

    final size = tester.getSize(find.byType(RestButton));
    expect(size.height, greaterThanOrEqualTo(30));
    expect(size.height, lessThan(48));
  });
}
