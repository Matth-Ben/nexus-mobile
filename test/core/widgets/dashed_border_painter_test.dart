// Tests unitaires de `DashedBorderPainter`, en particulier son paramètre
// `shape` (recettage direction-artistique du 13/09, ajouté pour les
// médaillons circulaires en pointillés des états vides de
// `character_list_screen.dart`/`group_list_screen.dart`).

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';

void main() {
  test('shape par défaut : BoxShape.rectangle (comportement historique '
      'inchangé pour les appelants existants, ex. PortraitFrame/'
      'DashedAddTile/DashedButton)', () {
    const painter = DashedBorderPainter(color: Colors.black);
    expect(painter.shape, BoxShape.rectangle);
  });

  // `borderRadius` — ticket Project #7 #346, point 7 : ajouté pour le
  // bouton "Repos" en pilule (`RestPillButton`).
  test('borderRadius par défaut : 0 (comportement historique inchangé)', () {
    const painter = DashedBorderPainter(color: Colors.black);
    expect(painter.borderRadius, 0);
  });

  group('shouldRepaint', () {
    test('renvoie false quand rien ne change', () {
      const a = DashedBorderPainter(color: Colors.black);
      const b = DashedBorderPainter(color: Colors.black);
      expect(a.shouldRepaint(b), isFalse);
    });

    test('renvoie true quand shape change (rectangle -> circle)', () {
      const rectangle = DashedBorderPainter(color: Colors.black);
      const circle = DashedBorderPainter(
        color: Colors.black,
        shape: BoxShape.circle,
      );
      expect(circle.shouldRepaint(rectangle), isTrue);
    });

    test('renvoie true quand la couleur change (shape inchangée)', () {
      const a = DashedBorderPainter(color: Colors.black);
      const b = DashedBorderPainter(color: Colors.white);
      expect(a.shouldRepaint(b), isTrue);
    });

    test('renvoie true quand borderRadius change', () {
      const a = DashedBorderPainter(color: Colors.black);
      const b = DashedBorderPainter(color: Colors.black, borderRadius: 999);
      expect(a.shouldRepaint(b), isTrue);
    });

    test('renvoie true quand dashCount change', () {
      const a = DashedBorderPainter(color: Colors.black);
      const b = DashedBorderPainter(color: Colors.black, dashCount: 18);
      expect(a.shouldRepaint(b), isTrue);
    });
  });

  group('tirets', () {
    /// Tirets peints dans un carré de [side].
    List<Path> dashes(DashedBorderPainter painter, double side) {
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, Size.square(side));
      return [
        for (final recorded in canvas.invocations)
          if (recorded.invocation.memberName == #drawPath)
            recorded.invocation.positionalArguments.first as Path,
      ];
    }

    double lengthOf(Path path) =>
        path.computeMetrics().fold(0, (total, metric) => total + metric.length);

    test('sans dashCount : écart de 3, dernier tiret coupé au reste', () {
      const painter = DashedBorderPainter(color: Colors.black);
      // Pourtour de 40 : cinq pas de 7, puis 4 et 1 de reste.
      final lengths = dashes(painter, 10).map(lengthOf).toList();
      expect(lengths, hasLength(6));
      expect(lengths, everyElement(closeTo(4, 0.01)));
      expect(dashes(painter, 9.25).map(lengthOf).last, closeTo(2, 0.01));
    });

    for (final side in [24.5, 23.0, 40.0]) {
      test('dashCount : 18 tirets entiers de 3, écarts égaux, cercle de '
          '$side', () {
        final paths = dashes(
          const DashedBorderPainter(
            color: Colors.black,
            shape: BoxShape.circle,
            dashLength: 3,
            dashCount: 18,
          ),
          side,
        );
        expect(paths, hasLength(18));
        // Skia mesure un arc à 0,1 près.
        expect(paths.map(lengthOf), everyElement(closeTo(3, 0.15)));
        // Milieu de chaque tiret : un pas de 20° entre voisins, le dernier et
        // le premier compris.
        final centre = Offset(side / 2, side / 2);
        final angles = [
          for (final path in paths)
            (path.getBounds().center - centre).direction * 180 / math.pi,
        ];
        for (var i = 0; i < angles.length; i++) {
          final step = (angles[(i + 1) % angles.length] - angles[i]) % 360;
          expect(step, closeTo(20, 1.5), reason: 'tiret $i');
        }
      });
    }
  });

  testWidgets(
    'shape: BoxShape.circle ne lève aucune exception au rendu (tracé via '
    'Path.addOval plutôt que Path.addRect)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 88,
                height: 88,
                child: CustomPaint(
                  painter: const DashedBorderPainter(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(CustomPaint), findsWidgets);
    },
  );

  testWidgets(
    'borderRadius: 999 sur un rectangle ne lève aucune exception (contour '
    'en stade "pill", tracé via Path.addRRect)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 120,
                height: 48,
                child: CustomPaint(
                  painter: const DashedBorderPainter(
                    color: Colors.black,
                    borderRadius: 999,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(CustomPaint), findsWidgets);
    },
  );
}
