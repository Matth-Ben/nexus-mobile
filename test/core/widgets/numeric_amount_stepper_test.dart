import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/numeric_amount_stepper.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';

import '../../support/sheet_glyph_finders.dart';
import 'display_scale_helpers.dart';

class _Host extends StatefulWidget {
  const _Host({
    this.max = 100,
    this.initial = 0,
    this.margin = 0,
    this.onValue,
    super.key,
  });

  final int max;
  final int initial;
  final double margin;
  final ValueChanged<int>? onValue;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: widget.margin),
          child: NumericAmountStepper(
            value: value,
            max: widget.max,
            decrementLabel: 'Diminuer',
            incrementLabel: 'Augmenter',
            onChanged: (v) {
              widget.onValue?.call(v);
              setState(() => value = v);
            },
          ),
        ),
      ),
    );
  }
}

TextEditingValue _fieldValue(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.value;

void main() {
  testWidgets('saisie au clavier : 27 -> valeur 27', (tester) async {
    int? last;
    await tester.pumpWidget(_Host(onValue: (v) => last = v));
    await tester.enterText(find.byType(TextField), '27');
    expect(last, 27);
  });

  testWidgets('saisie écrêtée à max', (tester) async {
    int? last;
    await tester.pumpWidget(_Host(max: 50, onValue: (v) => last = v));
    await tester.enterText(find.byType(TextField), '99');
    await tester.pump();
    expect(last, 50);
    expect(find.text('50'), findsOneWidget);
  });

  testWidgets('chiffres seulement : lettres et espaces filtrés', (
    tester,
  ) async {
    int? last;
    await tester.pumpWidget(_Host(max: 9999, onValue: (v) => last = v));
    await tester.enterText(find.byType(TextField), '1 2a3');
    expect(last, 123);
  });

  testWidgets('champ vidé = 0', (tester) async {
    int? last;
    await tester.pumpWidget(_Host(initial: 12, onValue: (v) => last = v));
    await tester.enterText(find.byType(TextField), '');
    expect(last, 0);
  });

  testWidgets('maximum ramené sous le montant saisi : le champ affiche la '
      'nouvelle valeur', (tester) async {
    Future<String> textWith({required int value, required int max}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: NumericAmountStepper(
                value: value,
                max: max,
                decrementLabel: 'Diminuer',
                incrementLabel: 'Augmenter',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      return _fieldValue(tester).text;
    }

    expect(await textWith(value: 500, max: 999999), '500');
    expect(await textWith(value: 15, max: 15), '15');
    expect(await textWith(value: 0, max: 0), isEmpty);
  });

  testWidgets('frappe : curseur gardé au milieu du nombre, zéro en tête '
      'retiré', (tester) async {
    int? last;
    await tester.pumpWidget(
      _Host(initial: 125, max: 9999, onValue: (v) => last = v),
    );
    await tester.showKeyboard(find.byType(TextField));
    Future<void> type(String text, int offset) async {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: offset),
        ),
      );
      await tester.pump();
    }

    await type('1725', 2);
    expect(last, 1725);
    expect(_fieldValue(tester).text, '1725');
    expect(_fieldValue(tester).selection.baseOffset, 2);

    await type('0725', 1);
    expect(last, 725);
    expect(_fieldValue(tester).text, '725');
  });

  testWidgets('tap sur + / - : un pas de 1, sans dépasser les bornes', (
    tester,
  ) async {
    int? last;
    await tester.pumpWidget(_Host(max: 1, onValue: (v) => last = v));
    await tester.tap(findSheetGlyph(SheetGlyph.plus));
    await tester.pump();
    expect(last, 1);
    // À max : "+" inerte.
    last = null;
    await tester.tap(findSheetGlyph(SheetGlyph.plus), warnIfMissed: false);
    await tester.pump();
    expect(last, isNull);
    await tester.tap(findSheetGlyph(SheetGlyph.minus));
    await tester.pump();
    expect(last, 0);
    last = null;
    await tester.tap(findSheetGlyph(SheetGlyph.minus), warnIfMissed: false);
    await tester.pump();
    expect(last, isNull);
  });

  testWidgets('appui long sur + : répétition accélérée, arrêt au '
      'relâchement', (tester) async {
    int? last;
    await tester.pumpWidget(_Host(max: 9999, onValue: (v) => last = v));
    final gesture = await tester.startGesture(
      tester.getCenter(findSheetGlyph(SheetGlyph.plus)),
    );
    await tester.pump(const Duration(milliseconds: 600)); // long press
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(last, greaterThan(30)); // accéléré : bien plus que 1 par tick
    await gesture.up();
    await tester.pump();
    final atRelease = last;
    await tester.pump(const Duration(seconds: 3));
    expect(last, atRelease);
  });

  testWidgets('appui long sur - ne descend pas sous 0', (tester) async {
    int? last;
    await tester.pumpWidget(
      _Host(initial: 3, max: 9999, onValue: (v) => last = v),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(findSheetGlyph(SheetGlyph.minus)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pump();
    expect(last, 0);
  });

  testWidgets('appui long sur - : la répétition s\'arrête à la borne 0', (
    tester,
  ) async {
    var changes = 0;
    await tester.pumpWidget(
      _Host(initial: 3, max: 9999, onValue: (_) => changes++),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(findSheetGlyph(SheetGlyph.minus)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Valeur retombée à 0 : plus de Timer actif alors que le doigt est
    // toujours posé (le framework échouerait sinon en fin de test).
    expect(tester.hasRunningAnimations, isFalse);
    expect(changes, lessThanOrEqualTo(3));
    await tester.pump(const Duration(seconds: 2));
    expect(changes, lessThanOrEqualTo(3));
    await gesture.up();
    await tester.pump();
  });

  testWidgets('appui long sur + : la répétition s\'arrête à max', (
    tester,
  ) async {
    int? last;
    var changes = 0;
    await tester.pumpWidget(
      _Host(
        max: 5,
        onValue: (v) {
          last = v;
          changes++;
        },
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(findSheetGlyph(SheetGlyph.plus)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(last, 5);
    final atMax = changes;
    await tester.pump(const Duration(seconds: 2));
    expect(changes, atMax);
    await gesture.up();
    await tester.pump();
  });

  testWidgets('libellé d\'accessibilité porté par le bouton (Semantics)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const _Host(initial: 5));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Augmenter')),
      matchesSemantics(
        label: 'Augmenter',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('appui long : rond pressé, puis retour au repos', (tester) async {
    await tester.pumpWidget(const _Host());
    final plus = findSheetGlyph(SheetGlyph.plus);
    bool pressed() => tester
        .widget<SheetRoundGlyph>(
          find.ancestor(of: plus, matching: find.byType(SheetRoundGlyph)),
        )
        .pressed;

    expect(pressed(), isFalse);
    final gesture = await tester.startGesture(tester.getCenter(plus));
    await tester.pump();
    expect(pressed(), isTrue);
    await gesture.up();
    await tester.pump();
    expect(pressed(), isFalse);
  });

  testWidgets('retour haptique à chaque changement de palier de pas', (
    tester,
  ) async {
    var haptics = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const _Host(max: 9999));
    final gesture = await tester.startGesture(
      tester.getCenter(findSheetGlyph(SheetGlyph.plus)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pump();
    // Paliers 1 -> 5 puis 5 -> 10 : exactement deux retours haptiques.
    expect(haptics, 2);
  });

  testWidgets('démontage pendant un appui long : aucun Timer en attente', (
    tester,
  ) async {
    await tester.pumpWidget(const _Host(max: 9999));
    await tester.startGesture(
      tester.getCenter(findSheetGlyph(SheetGlyph.plus)),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    // Le framework échoue en fin de test s'il reste un Timer actif.
  });

  testWidgets('cibles tactiles >= 44 px', (tester) async {
    await tester.pumpWidget(const _Host());
    final size = tester.getSize(
      find
          .ancestor(
            of: findSheetGlyph(SheetGlyph.plus),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  group('largeur du champ (V3SheetPV:310, min-width 96)', () {
    setUpAll(loadAppFonts);

    Future<double> fieldWidth(WidgetTester tester, int value) async {
      await tester.pumpWidget(
        _Host(key: ValueKey(value), max: 999999, initial: value),
      );
      return tester.getSize(find.byType(TextField)).width;
    }

    testWidgets("96 jusqu'à 4 chiffres, plus large ensuite", (tester) async {
      for (final value in [0, 8, 99, 4444, 9999]) {
        expect(await fieldWidth(tester, value), 96, reason: '$value');
      }
      final five = await fieldWidth(tester, 10000);
      expect(five, greaterThan(96));
      expect(await fieldWidth(tester, 999999), greaterThan(five));
      // Ne change pas d'un chiffre à l'autre : les ronds ne sautent pas.
      expect(
        await fieldWidth(tester, 111111),
        await fieldWidth(tester, 444444),
      );
    });

    for (final scale in [1.0, 3.0]) {
      testWidgets('999999 entier, 320×568, ×$scale, ronds compris', (
        tester,
      ) async {
        await useScaledView(tester, scale: scale, width: 320, height: 568);
        await tester.pumpWidget(
          const _Host(max: 999999, initial: 999999, margin: 18),
        );

        expect(tester.takeException(), isNull);
        final field = tester.getRect(find.byType(TextField));
        final editable = tester.state<EditableTextState>(
          find.byType(EditableText),
        );
        final value = editable.renderEditable;
        // Le texte tient dans la place qu'il a : rien ne défile dedans.
        expect(value.maxScrollExtent, 0);
        expect(
          value.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(value.size.width),
        );
        // À ×3 la valeur est agrandie autant que la place le permet.
        final style = editable.widget.style.fontSize!;
        final fontSize = value.textScaler.scale(style);
        expect(fontSize, scale == 1 ? 30 : greaterThan(30));

        final stepper = tester.getRect(find.byType(NumericAmountStepper));
        expect(stepper.left, greaterThanOrEqualTo(18));
        expect(stepper.right, lessThanOrEqualTo(320 - 18));
        expect(field.center.dx, closeTo(160, 0.01));
        for (final round
            in find.byType(SheetRoundGlyph).evaluate().map((e) => e.size)) {
          expect(round, const Size.square(40));
        }
      });
    }
  });
}
