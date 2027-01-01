// Ligne Repos, Histoire, états et « + » (`V3Perso.dc.html:118-125`, tickets
// Project #7 #358 et #420).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/presentation/widgets/character_rest_and_conditions_row.dart';
import 'package:personnages/features/characters/presentation/widgets/condition_chips.dart';
import 'package:personnages/features/characters/presentation/widgets/history_button.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_button.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';
import '../../../../support/tap_zone.dart';

final _rest = find.byType(RestButton);
final _history = find.byType(HistoryButton);
final _strip = find.byType(ConditionsScrollStrip);
final _add = find.byType(ConditionsAddSquareButton);
final _divider = find.byWidgetPredicate(
  (w) => w is Container && w.color == AppColors.dividerMuted,
  description: 'filet',
);

/// Ligne à sa place dans une page de [width] : 16 de marge de chaque côté.
Future<void> _pump(
  WidgetTester tester, {
  List<ConditionType> conditions = const [ConditionType.poisoned],
  double width = 390,
  double scale = 1,
  bool readOnly = false,
  Locale locale = const Locale('fr'),
  VoidCallback? onTapConditions,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TapTargetHost(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: SizedBox(
                width: double.infinity,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CharacterRestAndConditionsRow(
                    conditions: conditions,
                    onTapConditions: readOnly ? null : onTapConditions ?? () {},
                    onTapRest: readOnly ? null : () {},
                    onTapHistory: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void _expectSameLine(WidgetTester tester, List<Finder> items) {
  for (final item in items.skip(1)) {
    expect(
      tester.getRect(item).center.dy,
      closeTo(tester.getRect(items.first).center.dy, 0.01),
    );
  }
}

void main() {
  testWidgets('à 390 : une ligne de 30, éléments à 6, filet de 1×22', (
    tester,
  ) async {
    await _pump(tester);

    _expectSameLine(tester, [_rest, _history, _strip, _add]);
    final rects = [
      for (final item in [_rest, _history, _strip, _add]) tester.getRect(item),
    ];
    for (final rect in rects) {
      expect(rect.height, 30);
    }
    expect(rects[0].left, 16);
    expect(rects[1].left - rects[0].right, closeTo(6, 0.01));
    expect(rects[3].left - rects[2].right, closeTo(6, 0.01));

    final line = tester.getRect(
      find.descendant(of: _divider, matching: find.byType(ColoredBox)),
    );
    expect(line.size, const Size(1, 22));
    // 6 d'écart et 1 de marge de chaque côté.
    expect(line.left - rects[1].right, closeTo(7, 0.01));
    expect(rects[2].left - line.right, closeTo(7, 0.01));
  });

  testWidgets('sans état : le filet puis le « + »', (tester) async {
    await _pump(tester, conditions: const []);

    expect(_strip, findsNothing);
    _expectSameLine(tester, [_rest, _history, _divider, _add]);
    expect(
      tester.getRect(_add).left - tester.getRect(_divider).right,
      closeTo(6, 0.01),
    );
  });

  testWidgets('trois états à 390 : la bande défile et le « + » reste au bord '
      'droit', (tester) async {
    await _pump(
      tester,
      conditions: const [
        ConditionType.poisoned,
        ConditionType.prone,
        ConditionType.charmed,
      ],
    );

    _expectSameLine(tester, [_rest, _history, _strip, _add]);
    expect(findSheetGlyph(SheetGlyph.chevron), findsOneWidget);
    expect(tester.getRect(_add).right, closeTo(390 - 16, 0.01));
  });

  testWidgets(
    'à 320 : états et « + » sur une deuxième ligne, à 6, sans filet',
    (tester) async {
      await _pump(tester, width: 320);

      _expectSameLine(tester, [_rest, _history]);
      _expectSameLine(tester, [_strip, _add]);
      expect(_divider, findsNothing);
      final rest = tester.getRect(_rest);
      final strip = tester.getRect(_strip);
      expect(strip.left, rest.left);
      expect(strip.top - rest.bottom, closeTo(6, 0.01));
      expect(tester.getRect(_add).left - strip.right, closeTo(6, 0.01));
    },
  );

  testWidgets('à 320 sans état : tout reste sur une ligne', (tester) async {
    await _pump(tester, width: 320, conditions: const []);
    _expectSameLine(tester, [_rest, _history, _divider, _add]);
  });

  testWidgets('zones de toucher de 44 à 390', (tester) async {
    var taps = 0;
    await _pump(tester, onTapConditions: () => taps++);

    for (final button in [_rest, _history, _add]) {
      expect(tapZone(tester, button).height, 44);
    }
    // 32 de dessin, et 6 de chaque côté : aucune cible voisine n'y est.
    expect(tapZoneAcross(tester, _add).width, 44);
    final strip = tester.getRect(_strip);
    await tester.tapAt(strip.topCenter + const Offset(0, -6));
    await tester.tapAt(strip.bottomCenter + const Offset(0, 6));
    expect(taps, 2);
  });

  // Deux lignes à 6 l'une de l'autre : chacune prend 7 vers l'extérieur et la
  // moitié de l'écart.
  testWidgets(
    'zones de toucher à 320, sur deux lignes : sans trou entre elles',
    (tester) async {
      await _pump(tester, width: 320);

      final rest = tapZone(tester, _rest);
      final history = tapZone(tester, _history);
      final add = tapZone(tester, _add);
      expect(rest.height, greaterThanOrEqualTo(40));
      expect(history.bottom, closeTo(add.top, 0.5));
      expect(add.height, greaterThanOrEqualTo(40));
    },
  );

  for (final locale in const [Locale('fr'), Locale('en')]) {
    for (final scale in [1.5, 2.0, 3.0]) {
      testWidgets('grande police x$scale à 320 (${locale.languageCode}) : rien '
          'ne dépasse, le premier état est entier', (tester) async {
        await _pump(
          tester,
          width: 320,
          scale: scale,
          locale: locale,
          conditions: const [ConditionType.poisoned],
        );
        expect(tester.takeException(), isNull);

        for (final item in [_rest, _history, _strip, _add]) {
          final rect = tester.getRect(item);
          expect(rect.left, greaterThanOrEqualTo(16));
          expect(rect.right, lessThanOrEqualTo(320 - 16));
        }
        expect(tester.getRect(_strip).overlaps(tester.getRect(_rest)), isFalse);
        expect(
          tester.getRect(_strip).overlaps(tester.getRect(_history)),
          isFalse,
        );
        if (scale < 3 || locale.languageCode == 'fr') {
          expect(findSheetGlyph(SheetGlyph.chevron), findsNothing);
        }
      });
    }
  }

  testWidgets('vue partagée : états sans « + », rien après « Histoire » sans '
      'état', (tester) async {
    await _pump(tester, readOnly: true);
    expect(_strip, findsOneWidget);
    expect(_divider, findsOneWidget);
    expect(_add, findsNothing);

    await _pump(tester, readOnly: true, conditions: const []);
    _expectSameLine(tester, [_rest, _history]);
    expect(_strip, findsNothing);
    expect(_divider, findsNothing);
    expect(_add, findsNothing);
  });
}
