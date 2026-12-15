// Tests de widget de `RestPillButton` (ticket Project #7 #346, point 7) :
// composant dédié du bouton "Repos" de l'onglet "Personnage" — pilule,
// bordure pointillée, icône lune, texte non majuscule.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_pill_button.dart';

Future<void> _pump(
  WidgetTester tester, {
  String label = 'Repos',
  VoidCallback? onPressed,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: RestPillButton(label: label, onPressed: onPressed),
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

  testWidgets('bordure pointillée en pilule (DashedBorderPainter, '
      'borderRadius: 999)', (tester) async {
    await _pump(tester);

    final painter =
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (widget) =>
                        widget is CustomPaint &&
                        widget.painter is DashedBorderPainter,
                  ),
                )
                .painter!
            as DashedBorderPainter;
    expect(painter.borderRadius, 999);
  });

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

  testWidgets('hauteur minimale 48dp', (tester) async {
    await _pump(tester, onPressed: () {});

    final size = tester.getSize(find.byType(RestPillButton));
    expect(size.height, greaterThanOrEqualTo(48));
  });
}
