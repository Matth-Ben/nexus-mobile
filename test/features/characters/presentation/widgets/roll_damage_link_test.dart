// Tests du lien "Lancer les dégâts" (ticket "Dé 3D façon Baldur's Gate 3",
// PR 2/2) : gabarit visuel, `RollDamageLink.maybe` (parsing de notation),
// libellé d'accessibilité (4 combinaisons), et ouverture de la feuille au
// tap (vérifiée sur la structure — titre, formule au format attendu —
// jamais sur une valeur de dé précise : ce widget n'expose pas de seam
// `Random`, comme les autres points d'entrée de `showDiceRollSheet` déjà en
// place dans ce dépôt, ex. `character_saving_throws_card.dart`).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_header_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/roll_damage_link.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('fr'),
}) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, widgetChild) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: widgetChild!,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('RollDamageLink.maybe', () {
    test('notation reconnaissable : construit le lien', () {
      final link = RollDamageLink.maybe(label: 'Dégâts', dice: '2d6');
      expect(link, isNotNull);
      expect(link!.count, 2);
      expect(link.sides, 6);
    });

    test('notation absente : null', () {
      expect(RollDamageLink.maybe(label: 'Dégâts', dice: 'aucun dé'), isNull);
    });

    test('chaîne vide : null', () {
      expect(RollDamageLink.maybe(label: 'Dégâts', dice: ''), isNull);
    });

    test('notation à faces non standard ("1d3", donnée legacy/mal saisie '
        'en base) : null, pas de crash — régression PR #330 '
        '(code-reviewer : DieKind.fromSides lève un StateError sans ce '
        'garde-fou en amont)', () {
      expect(RollDamageLink.maybe(label: 'Dégâts', dice: '1d3'), isNull);
    });

    test('toutes les faces standard (4/6/8/10/12/100) sont acceptées', () {
      for (final sides in [4, 6, 8, 10, 12, 100]) {
        final link = RollDamageLink.maybe(label: 'Dégâts', dice: '1d$sides');
        expect(link, isNotNull, reason: 'd$sides');
        expect(link!.sides, sides);
      }
    });

    test('faces non standard hors "1d3" (ex. d2, d3, d7, d1000) : null', () {
      for (final sides in [2, 3, 7, 1000]) {
        expect(
          RollDamageLink.maybe(label: 'Dégâts', dice: '1d$sides'),
          isNull,
          reason: 'd$sides',
        );
      }
    });
  });

  group('rendu', () {
    testWidgets('icône + texte "Lancer les dégâts", zone de tap 44 dp min', (
      tester,
    ) async {
      await _pump(
        tester,
        const RollDamageLink(label: 'Dégâts', count: 1, sides: 8),
      );

      expect(find.text('Lancer les dégâts'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      final box = tester.widget<ConstrainedBox>(
        find.ancestor(
          of: find.text('Lancer les dégâts'),
          matching: find.byType(ConstrainedBox),
        ),
      );
      expect(box.constraints.minHeight, 44);
    });

    testWidgets('anglais : "Roll damage"', (tester) async {
      await _pump(
        tester,
        const RollDamageLink(label: 'Damage', count: 1, sides: 8),
        locale: const Locale('en'),
      );
      expect(find.text('Roll damage'), findsOneWidget);
    });
  });

  group('sémantique', () {
    Future<String> semanticsLabel(
      WidgetTester tester,
      RollDamageLink link,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, link);
      final node = tester.getSemantics(find.byType(RollDamageLink));
      handle.dispose();
      return node.label;
    }

    testWidgets('sans modificateur ni type : "Lancer 1d8"', (tester) async {
      final label = await semanticsLabel(
        tester,
        const RollDamageLink(label: 'Dégâts', count: 1, sides: 8),
      );
      expect(label, 'Lancer 1d8');
    });

    testWidgets('avec modificateur positif : "Lancer 1d8, plus 2"', (
      tester,
    ) async {
      final label = await semanticsLabel(
        tester,
        const RollDamageLink(label: 'Dégâts', count: 1, sides: 8, modifier: 2),
      );
      expect(label, 'Lancer 1d8, plus 2');
    });

    testWidgets('avec modificateur négatif : "moins"', (tester) async {
      final label = await semanticsLabel(
        tester,
        const RollDamageLink(label: 'Dégâts', count: 1, sides: 8, modifier: -1),
      );
      expect(label, 'Lancer 1d8, moins 1');
    });

    testWidgets('avec type seul : "Lancer 1d8, dégâts tranchant"', (
      tester,
    ) async {
      final label = await semanticsLabel(
        tester,
        const RollDamageLink(
          label: 'Dégâts',
          count: 1,
          sides: 8,
          damageType: 'tranchant',
        ),
      );
      expect(label, 'Lancer 1d8, dégâts tranchant');
    });

    testWidgets('modificateur et type : les deux fragments', (tester) async {
      final label = await semanticsLabel(
        tester,
        const RollDamageLink(
          label: 'Dégâts',
          count: 2,
          sides: 6,
          modifier: 3,
          damageType: 'feu',
        ),
      );
      expect(label, 'Lancer 2d6, plus 3, dégâts feu');
    });
  });

  group('ouverture de la feuille', () {
    testWidgets('tap : ouvre la feuille avec le titre et une formule du '
        'bon type de dé/dégâts', (tester) async {
      await _pump(
        tester,
        const RollDamageLink(
          label: 'Dégâts',
          count: 1,
          sides: 8,
          modifier: 2,
          damageType: 'tranchant',
        ),
      );

      await tester.tap(find.text('Lancer les dégâts'));
      await tester.pumpAndSettle();

      expect(find.byType(DiceSheetHeaderBar), findsOneWidget);
      expect(find.text('DÉGÂTS'), findsOneWidget);
      final formulaPattern = RegExp(r'^1d8 \(\d+\) \+2 = \d+ tranchant$');
      final formulaTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where(formulaPattern.hasMatch);
      expect(formulaTexts, hasLength(1));
      // Un seul lancer : pas de bouton "suivant".
      expect(find.byKey(const Key('damageRollNextButton')), findsNothing);
    });
  });

  group('accessibilité : texte agrandi sur petit écran', () {
    // Régression du débordement corrigé en cours de cette PR (ticket "Dé
    // 3D façon Baldur's Gate 3", PR 2/2, voir la doc de `RollDamageLink`) :
    // `Flexible` sans `mainAxisSize: MainAxisSize.min` doit passer à la
    // ligne plutôt que déborder (`RenderFlex overflowed`) à x2,0/x3,0 sur
    // 320 dp, même gabarit que `_ToggleAttunedLink`
    // (`item_info_panel.dart`).
    Future<void> pumpNarrow(WidgetTester tester, double scale) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: const RollDamageLink(
                label: 'Dégâts',
                count: 1,
                sides: 8,
                modifier: 2,
                damageType: 'tranchant',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('x2,0 sur 320 dp : aucun débordement', (tester) async {
      await pumpNarrow(tester, 2.0);
      expect(tester.takeException(), isNull);
      expect(find.text('Lancer les dégâts'), findsOneWidget);
    });

    testWidgets('x3,0 sur 320 dp : aucun débordement', (tester) async {
      await pumpNarrow(tester, 3.0);
      expect(tester.takeException(), isNull);
      expect(find.text('Lancer les dégâts'), findsOneWidget);
    });
  });
}
