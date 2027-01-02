// Pastilles de classes (`FicheV2Multi.dc.html:38-53`,
// `FicheV2Multi5.dc.html:38-61`, tickets Project #7 #340 et #420).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_pills_row.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';

CharacterDetailClassRow _class(int id, String name, int level) =>
    CharacterDetailClassRow(
      classId: id,
      hitDie: 8,
      className: name,
      level: level,
      isPrimary: id == 1,
      savingThrowProficiencies: const [],
    );

final _three = [
  _class(1, 'Magicienne', 5),
  _class(2, 'Guerrière', 3),
  _class(3, 'Roublarde', 1),
];
final _five = [
  _class(1, 'Magicien', 5),
  _class(2, 'Guerrier', 3),
  _class(3, 'Roublard', 2),
  _class(4, 'Clerc', 1),
  _class(5, 'Barbare', 1),
];

Future<void> _pump(
  WidgetTester tester,
  List<CharacterDetailClassRow> classes, {
  VoidCallback? onTap,
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: Alignment.topCenter,
              child: CharacterClassPillsRow(
                classes: classes,
                onTap: onTap ?? () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Pastille de la classe affichée [name].
Finder _pill(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(Container)).first;

BoxDecoration _decoration(WidgetTester tester, Finder box) =>
    tester.widget<Container>(box).decoration! as BoxDecoration;

/// Rond du niveau dans la pastille [name].
Finder _level(String name) =>
    find.descendant(of: _pill(name), matching: find.byType(Container)).last;

void main() {
  testWidgets('3 classes : noms entiers, la principale en doré', (
    tester,
  ) async {
    await _pump(tester, _three);

    final primary = _decoration(tester, _pill('Magicienne'));
    expect(primary.gradient, AppColors.primaryButtonGradient);
    expect(
      tester.widget<Text>(find.text('Magicienne')).style,
      AppTypography.classPillName,
    );
    expect(_decoration(tester, _level('Magicienne')).color, AppColors.woodDark);
    expect(
      tester.widget<Text>(find.text('5')).style!.color,
      AppColors.textOnWood,
    );

    for (final (name, level) in [('Guerrière', '3'), ('Roublarde', '1')]) {
      final secondary = _decoration(tester, _pill(name));
      expect(secondary.gradient, isNull);
      expect(secondary.color, AppColors.parchmentCard);
      expect(
        tester.widget<Text>(find.text(name)).style,
        AppTypography.classPillNameSecondary,
      );
      expect(
        _decoration(tester, _level(name)).color,
        AppColors.parchmentCardAlt,
      );
      expect(
        tester.widget<Text>(find.text(level)).style!.color,
        AppColors.abilityModifierPillText,
      );
    }
  });

  testWidgets('cotes à 3 classes : 24 de haut, écarts de 5, rond de 16', (
    tester,
  ) async {
    await _pump(tester, _three);

    final row = tester.getRect(find.byType(CharacterClassPillsRow));
    expect(row.height, 24);
    final pills = [for (final c in _three) tester.getRect(_pill(c.className))];
    expect(pills.first.left, row.left);
    for (final (index, pill) in pills.indexed) {
      final name = _three[index].className;
      expect(pill.height, 24);
      expect(
        _decoration(tester, _pill(name)).border,
        Border.all(color: AppColors.woodLight, width: 1.5),
      );
      if (index > 0) {
        expect(pill.left - pills[index - 1].right, closeTo(5, 0.01));
      }
      final text = tester.getRect(find.text(name));
      final level = tester.getRect(_level(name));
      expect(text.left - pill.left, closeTo(1.5 + 9, 0.01));
      expect(level.size, const Size(16, 16));
      expect(level.left - text.right, closeTo(5, 0.01));
      expect(pill.right - level.right, closeTo(1.5 + 4, 0.01));
    }

    final chevron = findSheetGlyph(SheetGlyph.chevron);
    expect(tester.widget<SheetGlyphIcon>(chevron).size, 12);
    expect(tester.getRect(chevron).right, row.right);
  });

  testWidgets('5 classes : secondaires à 3 lettres, écarts de 4, tout tient à '
      '390', (tester) async {
    await _pump(tester, _five);

    expect(find.text('Magicien'), findsOneWidget);
    for (final short in ['GUE', 'ROU', 'CLE', 'BAR']) {
      expect(find.text(short), findsOneWidget);
    }
    expect(find.text('Guerrier'), findsNothing);

    final names = ['Magicien', 'GUE', 'ROU', 'CLE', 'BAR'];
    final pills = [for (final name in names) tester.getRect(_pill(name))];
    for (final (index, pill) in pills.indexed) {
      if (index > 0) {
        expect(pill.left - pills[index - 1].right, closeTo(4, 0.01));
      }
      expect(
        tester.getRect(find.text(names[index])).left - pill.left,
        closeTo(1.5 + (index == 0 ? 9 : 7), 0.01),
      );
    }
    expect(
      pills.last.right,
      lessThan(tester.getRect(findSheetGlyph(SheetGlyph.chevron)).left),
    );
  });

  testWidgets('toute la ligne est un seul bouton de 44 de zone', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await _pump(tester, _three, onTap: () => taps++);

    await tester.tap(find.text('Magicienne'));
    await tester.tap(findSheetGlyph(SheetGlyph.chevron));
    final row = tester.getRect(find.byType(CharacterClassPillsRow));
    await tester.tapAt(row.topCenter + const Offset(0, -9));
    await tester.tapAt(row.bottomCenter + const Offset(0, 9));
    expect(taps, 4);
    final extender = find.byType(TapTargetExtender);
    expect(
      tester
          .renderObject<RenderTapTargetExtender>(extender)
          .extendedRect
          .height,
      44,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Classes & niveaux')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  for (final scale in [1.5, 2.0, 3.0]) {
    testWidgets('grande police x$scale à 320 : la rangée défile, le niveau '
        'tient dans son rond', (tester) async {
      await _pump(tester, _five, width: 320, scale: scale);
      expect(tester.takeException(), isNull);

      for (final (name, level) in [('Magicien', '5'), ('GUE', '3')]) {
        final circle = tester.getRect(_level(name));
        final text = tester.getRect(
          find.descendant(of: _level(name), matching: find.text(level)),
        );
        expect(circle.width, 16 * scale);
        expect(circle.contains(text.topLeft), isTrue, reason: name);
        expect(circle.contains(text.bottomRight), isTrue, reason: name);
        expect(tester.getRect(_pill(name)).height, circle.height + 3);
      }
      final chevron = tester.getRect(findSheetGlyph(SheetGlyph.chevron));
      expect(chevron.right, closeTo(320 - 16, 0.01));
    });
  }
}
