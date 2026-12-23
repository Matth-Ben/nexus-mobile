// Ticket Project #7 #378 (revue direction-artistique du 23/12/2026) : en
// grande police, la feuille de jet de d20 fait défiler sa zone jusqu'au
// résultat une fois le dé posé (`D20RollSheetMixin.resultKey`), sans effet
// quand il est déjà visible.

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/d20_roll_widgets.dart';
import 'package:personnages/features/characters/presentation/widgets/dice_roll_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

class _Seq implements Random {
  _Seq(this._values);

  final List<int> _values;
  int drawn = 0;

  @override
  int nextInt(int max) => _values[drawn++] - 1;

  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0;
}

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

Future<void> _open(
  WidgetTester tester, {
  required double scale,
  String Function(int total)? useResultLabel,
}) async {
  tester.view.physicalSize = const Size(360, 640);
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
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDiceRollSheet(
              context,
              label: 'Athlétisme',
              modifier: 3,
              useResultLabel: useResultLabel,
              random: _Seq([7]),
              announcer: (_, _) {},
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void _expectResultVisible(WidgetTester tester) {
  final result = find.text('d20 (7) +3 = 10');
  final viewport = tester.getRect(
    find
        .ancestor(of: result, matching: find.byType(SingleChildScrollView))
        .first,
  );
  final rect = tester.getRect(result);
  expect(rect.top, greaterThanOrEqualTo(viewport.top - 0.5));
  expect(rect.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));
  // Bas de la région du résultat visible quand elle tient dans la zone.
  final region = tester.getRect(find.byType(DiceResultLiveRegion));
  if (region.height <= viewport.height) {
    expect(region.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));
  }
}

void main() {
  setUpAll(() async {
    await _loadFont('WorkSans', 'assets/fonts/WorkSans-VariableFont_wght.ttf');
    await _loadFont('PressStart2P', 'assets/fonts/PressStart2P-Regular.ttf');
  });

  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('×$scale sur 360 × 640 : résultat visible après la pose', (
      tester,
    ) async {
      await _open(tester, scale: scale);
      expect(tester.takeException(), isNull);
      _expectResultVisible(tester);
    });

    testWidgets('×$scale avec pied fixe (« Utiliser ») : résultat visible', (
      tester,
    ) async {
      await _open(tester, scale: scale, useResultLabel: (t) => 'Utiliser $t');
      expect(tester.takeException(), isNull);
      _expectResultVisible(tester);
    });
  }
}
