// Tests du bouton rond flottant "dé libre fixe" (ticket "Bouton dé libre
// fixe (lancer un dé hors sort/arme)", feu vert de Matthias, 11/12/2026) :
// rendu (icône d20, sémantique), ouverture de `showFreeDiceRollSheet` au tap.
// Le placement sur les 3 écrans concernés (fiche personnage, groupe, vue
// partagée) est couvert par leurs propres fichiers de test respectifs
// (`character_detail_screen_test.dart`, `group_screen_test.dart`,
// `shared_character_view_screen_test.dart`) : ce fichier ne teste que le
// widget lui-même, isolé.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/dice_type_badge.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_header_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, {Locale locale = const Locale('fr')}) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: const Scaffold(
        floatingActionButton: FreeDiceRollButton(),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    ),
  );
}

void main() {
  group('rendu', () {
    testWidgets('icône de dé (d20) à 56×56', (tester) async {
      await _pump(tester);

      expect(find.byType(FreeDiceRollButton), findsOneWidget);
      final painterFinder = find.descendant(
        of: find.byType(FreeDiceRollButton),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is DiceShapePainter,
        ),
      );
      expect(painterFinder, findsOneWidget);
      final painter =
          tester.widget<CustomPaint>(painterFinder).painter!
              as DiceShapePainter;
      expect(painter.sides, 20);

      final size = tester.getSize(find.byType(FreeDiceRollButton));
      expect(size.width, 56);
      expect(size.height, 56);
    });

    testWidgets('posé au-dessus d\'un bottomNavigationBar via '
        'FloatingActionButtonLocation.endFloat', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            bottomNavigationBar: const SizedBox(
              height: 62,
              child: ColoredBox(key: Key('bottomBar'), color: Colors.brown),
            ),
            floatingActionButton: const FreeDiceRollButton(),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final buttonBottom = tester
          .getBottomLeft(find.byType(FreeDiceRollButton))
          .dy;
      final barTop = tester.getTopLeft(find.byKey(const Key('bottomBar'))).dy;
      expect(buttonBottom, lessThanOrEqualTo(barTop));
    });
  });

  group('sémantique', () {
    testWidgets('français : "Lancer un dé"', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      final node = tester.getSemantics(find.byType(FreeDiceRollButton));
      expect(node.label, 'Lancer un dé');
      handle.dispose();
    });

    testWidgets('anglais : "Roll a die"', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, locale: const Locale('en'));
      final node = tester.getSemantics(find.byType(FreeDiceRollButton));
      expect(node.label, 'Roll a die');
      handle.dispose();
    });
  });

  group('ouverture de la feuille', () {
    testWidgets('tap : ouvre la feuille "LANCER UN DÉ"', (tester) async {
      await _pump(tester);

      await tester.tap(find.byType(FreeDiceRollButton));
      await tester.pumpAndSettle();

      expect(find.byType(DiceSheetHeaderBar), findsOneWidget);
      expect(find.text('LANCER UN DÉ'), findsOneWidget);
    });
  });
}
