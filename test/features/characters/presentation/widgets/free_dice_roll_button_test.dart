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
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';
import 'package:personnages/core/widgets/d20_glyph.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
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
        floatingActionButtonLocation: FreeDiceRollButton.location,
      ),
    ),
  );
}

void main() {
  group('rendu', () {
    testWidgets('disque doré de 50, bord de 2,5, d20 brun de 26 '
        '(V3Perso:292)', (tester) async {
      await _pump(tester);

      final button = find.byType(FreeDiceRollButton);
      expect(button, findsOneWidget);
      expect(tester.getSize(button), const Size.square(50));

      final d20 = find.descendant(of: button, matching: find.byType(D20Glyph));
      expect(tester.getSize(d20), const Size.square(26));
      expect(tester.getCenter(d20), tester.getCenter(button));
      expect(tester.widget<D20Glyph>(d20).body, AppColors.woodLight);

      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: button,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.gradient, AppColors.primaryButtonGradient);
      expect(
        decoration.border,
        Border.all(color: AppColors.woodLight, width: 2.5),
      );
      expect(decoration.boxShadow, const [
        BoxShadow(color: AppColors.primaryButtonShadow, offset: Offset(0, 3)),
      ]);
    });

    testWidgets('l\'encre de l\'appui est peinte par-dessus le décor', (
      tester,
    ) async {
      await _pump(tester);

      // Le `Material` qui peint l'encre est dans le décor, pas autour.
      expect(
        find.descendant(
          of: find.descendant(
            of: find.byType(FreeDiceRollButton),
            matching: find.byType(DecoratedBox),
          ),
          matching: find.byType(InkWell),
        ),
        findsOneWidget,
      );
    });

    for (final inset in [0.0, 34.0]) {
      testWidgets('à 14 du bord droit et 16 au-dessus du trait de la barre '
          'd\'onglets, inset bas de ${inset.toInt()}', (tester) async {
        tester.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1
          ..viewPadding = FakeViewPadding(bottom: inset)
          ..padding = FakeViewPadding(bottom: inset);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              bottomNavigationBar: BottomTabBar<int>(
                options: const [
                  BottomTabBarOption(
                    value: 0,
                    icon: SheetGlyph.person,
                    label: 'PERSO',
                  ),
                  BottomTabBarOption(
                    value: 1,
                    icon: SheetGlyph.bag,
                    label: 'SAC',
                  ),
                ],
                value: 0,
                onChanged: (_) {},
              ),
              floatingActionButton: const FreeDiceRollButton(),
              floatingActionButtonLocation: FreeDiceRollButton.location,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final button = tester.getRect(find.byType(FreeDiceRollButton));
        expect(390 - button.right, 14);
        expect(
          tester.getTopLeft(find.byType(BottomTabBar<int>)).dy - button.bottom,
          16,
        );
        // `bottom:70px` de la planche, sans inset.
        expect(844 - button.bottom, 70 + inset);
      });
    }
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
