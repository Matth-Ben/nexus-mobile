// Tests de widget de `CharacterProficienciesCard` (ticket Project #7 #417) :
// lignes affichées, majuscule d'affichage, câblage du tap sur une puce vers
// `onTapArmor`/`onTapWeapon`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_chip.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_proficiencies_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';

Future<void> _pump(
  WidgetTester tester, {
  List<String> armor = const [],
  List<String> weapons = const [],
  List<String> tools = const [],
  ValueChanged<String>? onTapArmor,
  ValueChanged<String>? onTapWeapon,
  Locale locale = const Locale('fr'),
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Scaffold(
      body: CharacterProficienciesCard(
        armorNames: armor,
        weaponNames: weapons,
        toolNames: tools,
        onTapArmor: onTapArmor ?? (_) {},
        onTapWeapon: onTapWeapon ?? (_) {},
      ),
    ),
  ),
);

/// Puces de la ligne [label], dans l'ordre.
List<String> _chipsOf(WidgetTester tester, String label) => [
  for (final chip in tester.widgetList<CharacterNameTagChip>(
    find.descendant(
      of: find.widgetWithText(CharacterNameTagRow, label),
      matching: find.byType(CharacterNameTagChip),
    ),
  ))
    chip.name,
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('une puce par nom, dans la ligne de sa catégorie, avec son '
      'glyphe', (tester) async {
    await _pump(
      tester,
      armor: const ['légère', 'boucliers'],
      weapons: const ['courantes', 'martiales'],
      tools: const ['Outils de forgeron', 'Luth'],
    );

    expect(find.text('MAÎTRISES'), findsOneWidget);
    expect(_chipsOf(tester, 'Armures'), ['Légère', 'Boucliers']);
    expect(_chipsOf(tester, 'Armes'), ['Courantes', 'Martiales']);
    expect(_chipsOf(tester, 'Outils'), ['Outils de forgeron', 'Luth']);
    expect(
      [
        for (final row in tester.widgetList<CharacterNameTagRow>(
          find.byType(CharacterNameTagRow),
        ))
          (row.glyph, row.label),
      ],
      [
        (SheetGlyph.tunic, 'Armures'),
        (SheetGlyph.sword, 'Armes'),
        (SheetGlyph.tool, 'Outils'),
      ],
    );
  });

  testWidgets('critère 36 : ligne vide masquée, séparateur sauf sous la '
      'dernière affichée', (tester) async {
    await _pump(tester, armor: const ['légère'], weapons: const ['courantes']);

    expect(find.text('Outils'), findsNothing);
    expect(
      [
        for (final row in tester.widgetList<CharacterNameTagRow>(
          find.byType(CharacterNameTagRow),
        ))
          (row.label, row.showDivider),
      ],
      [('Armures', true), ('Armes', false)],
    );

    await _pump(tester, tools: const ['Luth']);
    expect(find.text('Armures'), findsNothing);
    expect(find.text('Armes'), findsNothing);
    expect(_chipsOf(tester, 'Outils'), ['Luth']);
  });

  testWidgets('affiche quand même le titre quand tout est vide (appelant '
      'responsable de ne pas monter cette carte, voir '
      'character_skills_tab_body.dart)', (tester) async {
    await _pump(tester);

    expect(find.text('MAÎTRISES'), findsOneWidget);
    expect(find.byType(CharacterNameTagRow), findsNothing);
  });

  testWidgets('critère 37 : taper une puce d’armure ou d’arme transmet le '
      'jeton exact, sans la majuscule d’affichage', (tester) async {
    final armor = <String>[];
    final weapons = <String>[];
    await _pump(
      tester,
      armor: const ['légère', 'boucliers (non métalliques)'],
      weapons: const ['courantes', 'dagues'],
      onTapArmor: armor.add,
      onTapWeapon: weapons.add,
    );

    await tester.tap(find.text('Boucliers (non métalliques)'));
    expect(armor, ['boucliers (non métalliques)']);
    await tester.tap(find.text('Légère'));
    expect(armor, ['boucliers (non métalliques)', 'légère']);
    expect(weapons, isEmpty);

    await tester.tap(find.text('Dagues'));
    expect(weapons, ['dagues']);
    await tester.tap(find.text('Courantes'));
    expect(weapons, ['dagues', 'courantes']);
    expect(armor, hasLength(2));
  });

  testWidgets('outils : puces non cliquables', (tester) async {
    await _pump(tester, tools: const ['Outils de voleur']);

    expect(
      find.descendant(
        of: find.byType(CharacterNameTagRow),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('majuscule d’affichage : seulement la première lettre, accents '
      'compris', (tester) async {
    await _pump(
      tester,
      weapons: const ['épées longues', 'arbalètes de poing', 'Bâtons'],
    );

    expect(_chipsOf(tester, 'Armes'), [
      'Épées longues',
      'Arbalètes de poing',
      'Bâtons',
    ]);
  });

  testWidgets(
    'deux chips courts restent côte à côte, pas chacun sur sa propre ligne '
    '(régression du 2026-10-03 : un `Center` à l\'intérieur du `Wrap` '
    'forçait chaque chip à occuper toute la largeur disponible)',
    (tester) async {
      await _pump(tester, weapons: const ['courantes', 'martiales']);

      final firstTop = tester.getTopLeft(find.text('Courantes')).dy;
      final secondTop = tester.getTopLeft(find.text('Martiales')).dy;
      expect(
        firstTop,
        secondTop,
        reason:
            'les deux chips doivent être sur la même ligne horizontale, '
            'pas empilés verticalement',
      );

      final firstRight = tester.getTopRight(find.text('Courantes')).dx;
      final secondLeft = tester.getTopLeft(find.text('Martiales')).dx;
      expect(
        secondLeft,
        greaterThan(firstRight),
        reason: 'le second chip doit être à droite du premier, pas dessous',
      );
    },
  );

  testWidgets('lecteur d’écran : le libellé est lu avec les noms de sa ligne', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      armor: const ['légère'],
      tools: const ['Outils de voleur', 'Luth'],
    );

    expect(find.semantics.byLabel('Armures'), findsOne);
    expect(find.semantics.byLabel('Légère, voir le détail'), findsOne);
    expect(find.semantics.byLabel('Outils\nOutils de voleur\nLuth'), findsOne);
    handle.dispose();
  });

  testWidgets('locale anglaise : titre et libellés', (tester) async {
    await _pump(
      tester,
      armor: const ['légère'],
      weapons: const ['courantes'],
      tools: const ['Outils de forgeron'],
      locale: const Locale('en'),
    );

    expect(find.text('PROFICIENCIES'), findsOneWidget);
    expect(find.text('Armor'), findsOneWidget);
    expect(find.text('Weapons'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    // Les puces des trois lignes partent de la même colonne.
    final lefts = {
      for (final name in ['Légère', 'Courantes', 'Outils de forgeron'])
        tester.getTopLeft(find.widgetWithText(CharacterNameTagChip, name)).dx,
    };
    expect(lefts, hasLength(1));
  });
}
