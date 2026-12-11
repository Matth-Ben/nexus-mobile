// Tests de `KeyboardSafeSheetHeight` (ticket GitHub Project #7, "Bug clavier
// global : recouvre le champ de texte en bas d'écran") : clavier fermé,
// hauteur strictement identique à `FractionallySizedBox(heightFactor: ...)`
// (remplacement direct) ; clavier ouvert, la hauteur de contenu reste
// inchangée (padding bas invisible qui absorbe le clavier) tant que l'espace
// le permet, puis se réduit au besoin pour ne jamais passer sous le clavier.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/keyboard_safe_sheet_height.dart';

Future<void> pump(
  WidgetTester tester, {
  required double heightFactor,
  Size physicalSize = const Size(400, 800),
  double keyboardInset = 0,
}) async {
  tester.view.physicalSize = physicalSize;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboardInset);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: KeyboardSafeSheetHeight(
        heightFactor: heightFactor,
        child: const ColoredBox(color: Colors.red),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'clavier fermé : hauteur = heightFactor * hauteur écran, aucun padding',
    (tester) async {
      await pump(tester, heightFactor: 0.7);

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.height, 560); // 0.7 * 800

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, EdgeInsets.zero);
    },
  );

  testWidgets('clavier ouvert, assez de place au-dessus : hauteur de contenu '
      'inchangée, padding bas = hauteur du clavier', (tester) async {
    await pump(tester, heightFactor: 0.7, keyboardInset: 100);

    final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
    // 560 de contenu (inchangé) + 100 de clavier absorbés en padding.
    expect(sizedBox.height, 660);

    final padding = tester.widget<Padding>(find.byType(Padding));
    expect(padding.padding, const EdgeInsets.only(bottom: 100));
  });

  testWidgets(
    'clavier ouvert, espace insuffisant : la hauteur de contenu se réduit '
    'pour ne jamais passer sous le haut du clavier',
    (tester) async {
      // heightFactor 0.9 * 800 = 720 voulu, mais le clavier (500) ne laisse
      // que 300 de libre au-dessus : le contenu se limite à 300.
      await pump(tester, heightFactor: 0.9, keyboardInset: 500);

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      // 300 de contenu (réduit) + 500 de clavier = hauteur d'écran exacte :
      // le contenu s'arrête bien au ras du clavier, jamais dessous.
      expect(sizedBox.height, 800);

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, const EdgeInsets.only(bottom: 500));
    },
  );

  testWidgets(
    'clavier couvrant tout l\'écran (cas limite) : hauteur de contenu nulle, '
    'jamais négative',
    (tester) async {
      await pump(tester, heightFactor: 0.9, keyboardInset: 900);

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(sizedBox.height, 900);

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, const EdgeInsets.only(bottom: 900));
      expect(tester.takeException(), isNull);
    },
  );
}
