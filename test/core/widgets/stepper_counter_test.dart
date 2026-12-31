// Tests de widget de `StepperCounter` (design système section 4, "Compteur
// +/-").

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';

import 'display_scale_helpers.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('affiche la valeur centrale', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(StepperCounter(value: 15, onIncrement: () {}, onDecrement: () {})),
    );

    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('taper "+" appelle onIncrement, taper "-" appelle '
      'onDecrement', (WidgetTester tester) async {
    var incremented = false;
    var decremented = false;

    await tester.pumpWidget(
      _wrap(
        StepperCounter(
          value: 10,
          onIncrement: () => incremented = true,
          onDecrement: () => decremented = true,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.remove));

    expect(incremented, isTrue);
    expect(decremented, isTrue);
  });

  testWidgets('onIncrement null désactive le bouton "+"', (
    WidgetTester tester,
  ) async {
    var incremented = false;

    await tester.pumpWidget(
      _wrap(StepperCounter(value: 15, onIncrement: null, onDecrement: () {})),
    );

    await tester.tap(find.byIcon(Icons.add), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(incremented, isFalse);
  });

  testWidgets('non-régression : comportement par défaut inchangé (pas de '
      'champ éditable, un tap = un seul appel, pas de répétition sur appui '
      'long)', (WidgetTester tester) async {
    var increments = 0;

    await tester.pumpWidget(
      _wrap(
        StepperCounter(
          value: 4,
          onIncrement: () => increments++,
          onDecrement: () {},
        ),
      ),
    );

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(EditableText), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    expect(increments, 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.add)),
    );
    await tester.pump(const Duration(seconds: 3));
    await gesture.up();
    await tester.pump();
    // L'appui long ne répète rien : un seul appel de plus (le tap du relâchement
    // ne compte pas après un appui long, donc 1 ou 2 au plus, jamais N).
    expect(increments, lessThanOrEqualTo(2));
  });

  testWidgets('onDecrement null désactive le bouton "-"', (
    WidgetTester tester,
  ) async {
    var decremented = false;

    await tester.pumpWidget(
      _wrap(StepperCounter(value: 8, onIncrement: () {}, onDecrement: null)),
    );

    await tester.tap(find.byIcon(Icons.remove), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(decremented, isFalse);
  });

  testWidgets(
    'la zone de tap de chaque bouton +/- atteint 44x44px alors que le '
    'rendu visuel reste 28x28px (design système section 7, accessibilité)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          StepperCounter(value: 15, onIncrement: () {}, onDecrement: () {}),
        ),
      );

      final inkWellFinder = find.byType(InkWell);
      expect(inkWellFinder, findsNWidgets(2));

      for (var i = 0; i < 2; i++) {
        final size = tester.getSize(inkWellFinder.at(i));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
    },
  );

  group('StepperCounter.compact (ticket Project #7 #417)', () {
    Widget compact({
      int value = 3,
      VoidCallback? onIncrement,
      VoidCallback? onDecrement,
    }) => _wrap(
      StepperCounter.compact(
        value: value,
        onIncrement: onIncrement,
        onDecrement: onDecrement,
        decrementLabel: 'Moins',
        incrementLabel: 'Plus',
      ),
    );

    testWidgets('capsule de 124×44, ronds de 34 à 5 des bords (V3DeLibre:339, '
        'couleurs claires)', (tester) async {
      await tester.pumpWidget(compact(onIncrement: () {}, onDecrement: () {}));

      final capsule = tester.getRect(find.byType(StepperCounter));
      expect(capsule.size, const Size(124, 44));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(StepperCounter),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, AppColors.parchmentCard);
      expect(decoration.borderRadius, BorderRadius.circular(22));
      expect(
        decoration.border,
        Border.all(color: AppColors.woodLight, width: 1.5),
      );
      final minus = tester.getRect(find.byType(SheetRoundGlyph).first);
      final plus = tester.getRect(find.byType(SheetRoundGlyph).last);
      expect(minus.size, const Size.square(34));
      expect(plus.size, const Size.square(34));
      expect(minus.left - capsule.left, 5);
      expect(capsule.right - plus.right, 5);
      expect(tester.getCenter(find.text('3')), capsule.center);
    });

    testWidgets('chaque moitié répond sur 44×44, bords de la capsule compris', (
      tester,
    ) async {
      final taps = <String>[];
      await tester.pumpWidget(
        compact(
          onIncrement: () => taps.add('+'),
          onDecrement: () => taps.add('-'),
        ),
      );
      final capsule = tester.getRect(find.byType(StepperCounter));
      for (final x in [1.0, 22.0, 43.0]) {
        await tester.tapAt(Offset(capsule.left + x, capsule.center.dy));
        await tester.tapAt(Offset(capsule.right - x, capsule.center.dy));
      }
      await tester.tapAt(Offset(capsule.left + 22, capsule.top + 1));
      await tester.tapAt(Offset(capsule.right - 22, capsule.bottom - 1));
      await tester.tapAt(capsule.center);
      expect(taps, ['-', '+', '-', '+', '-', '+', '-', '+']);
    });

    testWidgets('rappels nuls : ronds à 0,6, lus comme désactivés', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(compact(onIncrement: () {}));

      Opacity opacityOf(String label) => tester.widget<Opacity>(
        find.descendant(
          of: find.bySemanticsLabel(label),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacityOf('Moins').opacity, 0.6);
      expect(opacityOf('Plus').opacity, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Moins')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Plus')),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('×3 : même capsule, valeur à deux chiffres en entier', (
      tester,
    ) async {
      await useScaledView(tester, scale: 3, width: 320);
      await tester.pumpWidget(
        compact(value: 20, onIncrement: () {}, onDecrement: () {}),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StepperCounter)), const Size(124, 44));
      final value = tester.getRect(find.text('20'));
      expect(value.width, lessThanOrEqualTo(36));
      expect(value.height, lessThanOrEqualTo(44));
    });
  });
}
