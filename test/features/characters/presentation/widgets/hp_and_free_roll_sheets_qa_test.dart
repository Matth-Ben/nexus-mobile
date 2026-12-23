// Ticket Project #7 #378 (QA) : cas complémentaires des feuilles PV et
// lancer libre non couverts par les tests livrés avec le ticket :
// - PV : montants rapides + aperçu à ×2,0 sur 320 dp (la ligne secondaire la
//   plus longue, « ne se cumulent pas »), sans débordement ;
// - lancer libre : aperçu de plage en anglais et à ×1,3 sur 320 dp (dès ×1,5,
//   les tuiles de type de dé, préexistantes, débordent : hors #378) ;
// - lancer libre de bout en bout : le total négatif est conservé (pas de
//   plancher à 0, décision de Matthias du 23/12/2026) — 1d4 − 5 donne
//   toujours un total entre −4 et −1, quel que soit le dé tiré.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/hp_adjustment.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/hp_adjustment_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  Locale locale = const Locale('fr'),
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                open(context);
              },
              child: const Text('Ouvrir'),
            );
          },
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

String _rangePreview(WidgetTester tester) {
  return tester
      .widget<Text>(find.byKey(const Key('freeDiceRollRangePreview')))
      .textSpan!
      .toPlainText();
}

void main() {
  group('feuille PV : grande police', () {
    testWidgets('×2,0 sur 320 dp : puces et aperçu « ne se cumulent pas » '
        'sans débordement', (tester) async {
      final applied = <HpState>[];
      await _open(
        tester,
        (context) {
          showHpAdjustmentSheet(
            context,
            state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 8),
            onApply: applied.add,
          );
        },
        size: const Size(320, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('PV TEMP.'));
      await tester.pumpAndSettle();
      final chip = find.byKey(const Key('hpQuickAmount5'));
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('PV temporaires : 8 (inchangés)'), findsOneWidget);
      expect(
        find.byKey(const Key('hpAdjustmentPreviewSecondary')),
        findsOneWidget,
      );
      expect(applied, isEmpty);

      final twenty = find.byKey(const Key('hpQuickAmount20'));
      await tester.ensureVisible(twenty);
      await tester.pumpAndSettle();
      await tester.tap(twenty);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('PV temporaires : 8 → 20'), findsOneWidget);
    });
  });

  group('lancer libre', () {
    testWidgets('anglais : « 1d20 — result between 1 and 20 »', (tester) async {
      await _open(tester, showFreeDiceRollSheet, locale: const Locale('en'));
      expect(_rangePreview(tester), '1d20 — result between 1 and 20');
    });

    testWidgets(
      '×1,3 sur 320 dp : aperçu sans débordement (dès ×1,5 : tuiles de dé '
      'préexistantes en débordement, hors #378)',
      (tester) async {
        await _open(
          tester,
          showFreeDiceRollSheet,
          size: const Size(320, 640),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(_rangePreview(tester), '1d20 — résultat entre 1 et 20');
        expect(find.byKey(const Key('freeDiceRollButton')), findsOneWidget);
      },
    );

    testWidgets('de bout en bout : 1d4 − 5 garde un total négatif, sans '
        'mention de plancher', (tester) async {
      await _open(tester, showFreeDiceRollSheet);
      await tester.tap(find.text('d4'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.bySemanticsLabel('Diminuer le modificateur'));
        await tester.pump();
      }
      expect(_rangePreview(tester), '1d4 − 5 — résultat entre -4 et -1');

      await tester.tap(find.byKey(const Key('freeDiceRollButton')));
      await tester.pumpAndSettle();

      expect(find.textContaining(RegExp(r'−5 = -[1-4]$')), findsOneWidget);
      expect(
        find.text('Les dégâts ne descendent jamais sous 0.'),
        findsNothing,
      );
    });
  });
}
