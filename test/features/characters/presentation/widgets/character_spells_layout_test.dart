// Cotes de l'onglet « Sorts » (`V3Sorts.dc.html`, ticket Project #7 #417,
// critères 27 à 29 et 41 à 57 de la spec) : vraies polices, thème de l'app,
// mesures en dp. Les ronds de statut sont dans `character_spells_round_test.dart`,
// les filtres dans `character_spells_filters_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/sheet_message_card.dart';
import 'package:personnages/core/widgets/stat_tile.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/core/widgets/wood_header_icon_button.dart';
import 'package:personnages/core/widgets/wood_header_surface.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spell_slots_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spellcasting_tiles.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_preparation_card.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';
import '../../../../support/spell_row_finders.dart';

CharacterDetailClassRow _class(int id, String name, [int level = 5]) =>
    CharacterDetailClassRow(
      classId: id,
      className: name,
      level: level,
      isPrimary: id == 1,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

CharacterSpellEntry _spell(
  int id,
  String name,
  int level,
  String school,
  String time,
  String range, {
  SpellStatus status = SpellStatus.known,
  bool concentration = false,
  bool ritual = false,
  String? dice,
  SpellGrantSource? grant,
  RacialInnateSpellTraits? racial,
  int spent = 0,
}) => CharacterSpellEntry(
  id: id,
  name: name,
  level: level,
  school: school,
  castingTime: time,
  range: range,
  status: status,
  concentration: concentration,
  ritual: ritual,
  description: dice == null ? '' : 'La cible subit $dice dégâts.',
  grantSource: grant,
  racialInnate: racial,
  innateUsesSpent: spent,
);

const _prepared = SpellStatus.prepared;

/// Magnus de la planche `V3Sorts`.
CharacterDetail _detail({
  List<CharacterDetailClassRow>? classes,
  List<CharacterSpellEntry>? spells,
  List<CharacterSpellSlot> slots = const [
    CharacterSpellSlot(level: 1, total: 4, used: 1),
    CharacterSpellSlot(level: 2, total: 2, used: 0),
  ],
  CharacterSpellSlot? pact,
}) => CharacterDetail(
  id: '1',
  name: 'Magnus',
  raceName: 'Aasimar',
  classes: classes ?? [_class(1, 'Artificier')],
  currentHp: 31,
  maxHp: 38,
  temporaryHp: 0,
  abilityScores: const {
    'str': 10,
    'dex': 14,
    'con': 14,
    'int': 18,
    'wis': 12,
    'cha': 8,
  },
  spellSlots: slots,
  pactSpellSlot: pact,
  spells:
      spells ??
      [
        _spell(
          1,
          'Acide fusant',
          0,
          'Invocation',
          '1 action',
          '18 mètres',
          dice: '2d6',
        ),
        _spell(
          2,
          'Lumière',
          0,
          'Évocation',
          '1 action',
          'Contact',
          status: SpellStatus.innate,
          racial: const RacialInnateSpellTraits(),
        ),
        _spell(
          3,
          'Absorption des éléments',
          1,
          'Abjuration',
          '1 réaction',
          'Personnelle',
          status: _prepared,
          dice: '1d6',
        ),
        _spell(
          4,
          'Bouclier',
          1,
          'Abjuration',
          '1 réaction',
          'Personnelle',
          status: _prepared,
          grant: SpellGrantSource.subclass,
        ),
        _spell(
          5,
          'Détection de la magie',
          1,
          'Divination',
          '1 action',
          'Personnelle',
          concentration: true,
          ritual: true,
        ),
        _spell(6, 'Graisse', 1, 'Invocation', '1 action', '18 mètres'),
        _spell(
          7,
          'Représailles infernales',
          1,
          'Évocation',
          '1 réaction',
          '18 mètres',
          status: SpellStatus.innate,
          racial: const RacialInnateSpellTraits(),
          spent: 1,
          dice: '2d10',
        ),
        _spell(
          8,
          'Flou',
          2,
          'Illusion',
          '1 action',
          'Personnelle',
          status: _prepared,
          concentration: true,
        ),
        _spell(
          9,
          'Invisibilité',
          2,
          'Illusion',
          '1 action',
          'Contact',
          status: _prepared,
          concentration: true,
        ),
        _spell(
          10,
          'Vision dans le noir',
          2,
          'Transmutation',
          '1 action',
          'Contact',
          status: _prepared,
        ),
      ],
);

/// Onglet Sorts comme sur la fiche : en-tête avec sa loupe, dé flottant.
Future<void> _pump(
  WidgetTester tester, {
  CharacterDetail? detail,
  double width = 390,
  double height = 2400,
  double scale = 1,
  VoidCallback? onCorrect,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: height);
  final controller = CharacterSpellsTabController();
  final shown = detail ?? _detail();
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: WoodHeaderColumn(
            children: [
              WoodBackHeader(
                title: 'SORTS',
                onBack: () {},
                trailing: shown.spells.isEmpty
                    ? null
                    : WoodHeaderIconButton(
                        glyph: SheetGlyph.search,
                        tooltip: 'Rechercher',
                        onPressed: controller.openSearch,
                      ),
              ),
              Expanded(
                child: CharacterSpellsTabBody(
                  detail: shown,
                  onCastSpell: (_, _) {},
                  onTogglePrepared: (_) {},
                  onCorrectSlots: onCorrect ?? () {},
                  controller: controller,
                ),
              ),
            ],
          ),
          floatingActionButton: const FreeDiceRollButton(),
          floatingActionButtonLocation: FreeDiceRollButton.location,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _loupe = findWoodHeaderButton(SheetGlyph.search);
final _tiles = find.byType(CharacterSpellcastingTiles);
final _slots = find.byType(CharacterSpellSlotsCard);
final _preparation = find.byType(SpellPreparationCard);
final _filterButton = find.byKey(const Key('spellFilterButton'));
final _list = find.byType(ListView);

/// Cartes de niveau, de haut en bas.
Finder _levelCard(int index) =>
    find.descendant(of: _list, matching: find.byType(SheetCard)).at(2 + index);

bool _hits(WidgetTester tester, Offset point, Finder target) {
  final expected = tester.renderObject(target);
  return tester
      .hitTestOnBinding(point)
      .path
      .any((entry) => entry.target == expected);
}

Rect _painted(RenderParagraph paragraph) => MatrixUtils.transformRect(
  paragraph.getTransformTo(null),
  Offset.zero & paragraph.size,
);

/// Paragraphes de la page, en-tête et dé flottant à part.
Iterable<RenderParagraph> _pageParagraphs() sync* {
  for (final element
      in find
          .descendant(of: _list, matching: find.byType(RichText))
          .evaluate()) {
    yield element.renderObject! as RenderParagraph;
  }
}

/// Rien hors de l'écran ni des cartes, sauf les puces de filtre, qui défilent.
/// En rangée simple, un nom ou un sous-titre de sort a droit à l'ellipse ;
/// empilé, rien ne l'a.
void _expectReadable(
  WidgetTester tester, {
  required bool stacked,
  required bool wholeWords,
}) {
  expect(tester.takeException(), isNull);
  final width = tester.view.physicalSize.width;
  final rowTexts = <String>{
    if (!stacked)
      for (final element
          in find
              .byWidgetPredicate((widget) => widget is SheetListRow)
              .evaluate()) ...[
        (element.widget as SheetListRow).title,
        (element.widget as SheetListRow).subtitle ?? '',
      ],
  };
  const chips = {'Tous', 'Préparés', 'Non préparés'};
  var count = 0;
  for (final paragraph in _pageParagraphs()) {
    final text = paragraph.text.toPlainText();
    // Icônes Material.
    if (text.length == 1 && text.codeUnitAt(0) > 0xE000) continue;
    count++;
    if (!rowTexts.contains(text)) {
      expect(paragraph.didExceedMaxLines, isFalse, reason: text);
      if (wholeWords) expectNoSplitWord(paragraph);
    }
    if (chips.contains(text)) continue;
    final rect = _painted(paragraph);
    expect(rect.left, greaterThanOrEqualTo(16), reason: text);
    expect(rect.right, lessThanOrEqualTo(width - 16), reason: text);
  }
  expect(count, greaterThan(30));
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('critères 27, 41 : blocs de la planche, à 16 des bords, 12 sous '
      'l’en-tête, 10 entre deux', (tester) async {
    await _pump(tester);
    final wood = woodBottom(tester);
    final blocks = [
      tester.getRect(_tiles),
      tester.getRect(_slots),
      tester.getRect(_preparation),
      for (var i = 0; i < 3; i++) tester.getRect(_levelCard(i)),
    ];
    // En-tête de la planche : 89.
    const board = [(101, 145), (155, 193.5), (203.5, 282.5), (292.5, null)];
    for (final (index, (top, bottom)) in board.indexed) {
      expect(
        blocks[index].top - wood + 89,
        closeTo(top, 0.75),
        reason: 'bloc $index',
      );
      if (bottom != null) {
        expect(
          blocks[index].bottom - wood + 89,
          closeTo(bottom, 0.75),
          reason: 'bloc $index',
        );
      }
    }
    for (final (index, block) in blocks.indexed) {
      expect(block.left, 16, reason: 'bloc $index');
      expect(block.right, 374, reason: 'bloc $index');
      if (index > 0) {
        expect(
          block.top - blocks[index - 1].bottom,
          closeTo(10, 0.01),
          reason: 'bloc $index',
        );
      }
    }
    expect(find.byType(TextField), findsNothing);
    expect(_filterButton, findsNothing);
  });

  testWidgets('critère 27 : en bas de liste, la dernière carte s’arrête 16 '
      'au-dessus du dé flottant', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await _pump(tester, height: 600, scale: scale);
      await tester.drag(_list, const Offset(0, -9000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(FreeDiceRollButton)).top -
            tester.getRect(find.byType(SheetCard).last).bottom,
        closeTo(16, 0.01),
        reason: 'x$scale',
      );
    }
  });

  testWidgets('critère 28 : loupe de 18, centre à 25 du bord droit, zone de '
      '44×45, seul bouton d’en-tête avec le retour', (tester) async {
    await _pump(tester);
    final glyph = tester.getRect(
      find.descendant(of: _loupe, matching: find.byType(SheetGlyphIcon)),
    );
    expect(glyph.size, const Size.square(18));
    expect(390 - glyph.center.dx, 25);
    expect(tester.getSize(_loupe), const Size(44, 45));
    expect(tester.getRect(_loupe).right, 390);
  });

  testWidgets('critère 29 : police pixel dans l’en-tête seulement, recherche '
      'ouverte et états vides compris', (tester) async {
    Future<void> expectHeaderOnly() async => expect(
      [for (final p in displayParagraphs(tester)) p.text.toPlainText()],
      ['SORTS'],
    );
    await _pump(tester);
    await expectHeaderOnly();
    await tester.tap(_loupe);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun sort pour « zzz ».'), findsOneWidget);
    await expectHeaderOnly();

    await _pump(tester, detail: _detail(spells: const []));
    await expectHeaderOnly();
  });

  group('critère 42 : tuiles', () {
    testWidgets('valeurs de la planche', (tester) async {
      await _pump(tester);
      expect(
        [
          for (final tile in tester.widgetList<StatTile>(find.byType(StatTile)))
            (tile.label, tile.value),
        ],
        [
          ('ATTAQUE', '+7'),
          ('DD DE SAUVEGARDE', '15'),
          ('CARACTÉRISTIQUE', 'INT'),
        ],
      );
    });

    testWidgets('Clerc et Druide : une rangée sans libellé', (tester) async {
      await _pump(
        tester,
        detail: _detail(classes: [_class(1, 'Clerc'), _class(2, 'Druide')]),
      );
      expect(find.byType(StatTile), findsNWidgets(3));
      expect(
        find.descendant(of: _tiles, matching: find.byType(SheetCardGroupLabel)),
        findsNothing,
      );
      expect(
        tester.widgetList<StatTile>(find.byType(StatTile)).last.value,
        'SAG',
      );
    });

    testWidgets('Magicien, Clerc et Druide : deux rangées libellées, 10 entre '
        'elles', (tester) async {
      await _pump(
        tester,
        detail: _detail(
          classes: [
            _class(1, 'Magicien'),
            _class(2, 'Clerc'),
            _class(3, 'Druide'),
          ],
        ),
      );
      expect(find.byType(StatTile), findsNWidgets(6));
      final labels = [
        for (final label in tester.widgetList<SheetCardGroupLabel>(
          find.descendant(
            of: _tiles,
            matching: find.byType(SheetCardGroupLabel),
          ),
        ))
          label.label.toUpperCase(),
      ];
      expect(labels, ['MAGICIEN', 'CLERC · DRUIDE']);
      final first = tester.getRect(find.byType(StatTile).at(0));
      final second = tester.getRect(find.byType(StatTile).at(3));
      final label = tester.getRect(find.byType(SheetCardGroupLabel).at(1));
      expect(label.top - first.bottom, closeTo(10, 0.01));
      expect(second.top - label.bottom, closeTo(3, 0.01));
      expect(first.size, second.size);
    });

    testWidgets('non-lanceur : ni tuile, ni emplacements, ni loupe', (
      tester,
    ) async {
      await _pump(
        tester,
        detail: _detail(
          classes: [_class(1, 'Guerrier')],
          spells: const [],
          slots: const [],
        ),
      );
      expect(find.byType(StatTile), findsNothing);
      expect(_slots, findsNothing);
      expect(_preparation, findsNothing);
      expect(_loupe, findsNothing);
      final message = tester.getRect(find.byType(SheetMessageCard));
      expect(message.top - woodBottom(tester), closeTo(12, 0.01));
      expect(find.text('Ce personnage ne lance pas de sorts.'), findsOneWidget);
    });
  });

  group('critères 43 à 45 : emplacements', () {
    testWidgets('deux niveaux sur une rangée, crayon à droite, zone de 44', (
      tester,
    ) async {
      var opened = 0;
      await _pump(tester, onCorrect: () => opened++);
      final title = tester.getRect(find.text('EMPLACEMENTS'));
      final one = tester.getRect(find.text('Niv. 1'));
      final two = tester.getRect(find.text('Niv. 2'));
      expect(one.center.dy, closeTo(title.center.dy, 0.5));
      expect(two.center.dy, closeTo(title.center.dy, 0.5));
      expect(two.left, greaterThan(one.right));

      final pencil = find.byKey(CharacterSpellSlotsCard.correctionKey);
      final glyph = tester.getRect(
        find.descendant(of: pencil, matching: find.byType(SheetGlyphIcon)),
      );
      expect(glyph.size, const Size.square(13));
      expect(tester.getRect(_slots).right - glyph.right, closeTo(14, 0.5));
      expect(glyph.center.dy, closeTo(title.center.dy, 0.5));
      final zone = Rect.fromCenter(
        center: glyph.center,
        width: 44,
        height: 44,
      ).deflate(1);
      for (final point in [
        zone.topLeft,
        zone.topRight,
        zone.bottomLeft,
        zone.bottomRight,
      ]) {
        expect(_hits(tester, point, pencil), isTrue, reason: '$point');
      }
      await tester.tapAt(zone.topRight);
      expect(opened, 1);
    });

    testWidgets('neuf niveaux et le pacte : rien ne déborde, un niveau jamais '
        'coupé de ses points', (tester) async {
      final detail = _detail(
        slots: [
          for (final (index, total) in [4, 3, 3, 3, 3, 2, 2, 1, 1].indexed)
            CharacterSpellSlot(level: index + 1, total: total, used: 0),
        ],
        pact: const CharacterSpellSlot(
          level: 5,
          total: 4,
          used: 1,
          isPact: true,
        ),
      );
      for (final scale in [1.0, 1.5, 2.0, 3.0]) {
        await _pump(
          tester,
          detail: detail,
          width: 320,
          scale: scale,
          height: 6000,
        );
        expect(tester.takeException(), isNull, reason: 'x$scale');
        final card = tester.getRect(_slots);
        for (final label in [
          for (var level = 1; level <= 9; level++) 'Niv. $level',
          'Pacte niv. 5',
        ]) {
          final text = tester.getRect(find.text(label));
          expect(card.contains(text.topLeft), isTrue, reason: label);
          expect(text.right, lessThan(card.right - 12), reason: label);
          // À x3,0, le pacte et ses quatre points sont plus larges que la
          // carte : le libellé passe à la ligne entre deux mots.
          if (scale < 3) {
            expect(text.height, lessThan(17 * scale), reason: label);
          }
        }
      }
    });
  });

  testWidgets('critère 46 : carte des sorts préparés, décompte calé à droite '
      'sur la ligne du titre', (tester) async {
    await _pump(tester);
    final card = tester.getRect(_preparation);
    final title = tester.getRect(find.text('SORTS\u00A0PRÉPARÉS'));
    final count = tester.getRect(
      find.textContaining('4 / 6', findRichText: true),
    );
    expect(count.right, closeTo(card.right - 14, 0.5));
    expect(count.center.dy, closeTo(title.center.dy, 1));
    expect(
      find.textContaining('encore 2 à choisir', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('critère 48 : titres et totaux des cartes de niveau, lignes de '
      '37 et 36 pour la dernière', (tester) async {
    await _pump(tester);
    for (final (index, (title, meta)) in [
      ('SORTS MINEURS', 'toujours prêts'),
      ('NIVEAU 1', '4 emplacements'),
      ('NIVEAU 2', '2 emplacements'),
    ].indexed) {
      for (final text in [title, meta]) {
        expect(
          find.descendant(of: _levelCard(index), matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
    }
    expect(tester.getSize(spellRow('Acide fusant')).height, 37);
    expect(tester.getSize(spellRow('Lumière')).height, 36);
  });

  for (final scale in [2.0, 3.0]) {
    testWidgets('320 dp, x$scale : titres de groupe sur une ligne, sans mot '
        'coupé', (tester) async {
      await _pump(tester, width: 320, scale: scale, height: 9000);
      final heights = <double>{};
      for (final title in ['SORTS\u00A0MINEURS', 'NIVEAU\u00A01']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(title),
            matching: find.byType(RichText),
          ),
        );
        expectNoSplitWord(paragraph);
        heights.add(paragraph.size.height);
      }
      expect(heights, hasLength(1));
      expect(heights.single, lessThan(10 * scale * 1.5));
    });
  }

  testWidgets('critère 51 : sous-titres abrégés', (tester) async {
    await _pump(tester);
    expect(
      {
        for (final name in [
          'Acide fusant',
          'Lumière',
          'Bouclier',
          'Détection de la magie',
          'Absorption des éléments',
        ])
          name: spellSubtitle(tester, name),
      },
      {
        'Acide fusant': 'Invocation · action · 18 m',
        'Lumière': 'Évocation · action · contact',
        'Bouclier': 'Abjuration · réaction · sous-classe',
        'Détection de la magie': 'Divination · action · rituel',
        'Absorption des éléments': 'Abjuration · réaction',
      },
    );
  });

  testWidgets('critère 52 : race collée au nom, « Épuisé » à droite', (
    tester,
  ) async {
    await _pump(tester);
    for (final name in ['Lumière', 'Représailles infernales']) {
      expect(inSpellRow(name, find.text('Aasimar')), findsOneWidget);
    }
    expect(
      inSpellRow('Représailles infernales', find.text('Épuisé')),
      findsOneWidget,
    );
    expect(inSpellRow('Lumière', find.text('Épuisé')), findsNothing);
  });

  group('critère 53 : la loupe', () {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0), (320.0, 3.0)]) {
      testWidgets('${width.toInt()} dp, x$scale : depuis le bas de la page, '
          'champ en premier bloc et saisi', (tester) async {
        await _pump(tester, width: width, scale: scale, height: 640);
        await tester.drag(_list, const Offset(0, -9000));
        await tester.pumpAndSettle();
        await tester.tap(_loupe);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(tester.widget<ListView>(_list).controller!.offset, 0);
        tester.testTextInput.enterText('flou');
        await tester.pumpAndSettle();
        expect(spellNamesInOrder(tester), ['Flou']);

        final field = tester.getRect(find.byType(TextField));
        final button = tester.getRect(_filterButton);
        final wood = woodBottom(tester);
        expect(button.size, const Size.square(34));
        expect(button.right, width - 16);
        expect(button.left, greaterThan(field.right));
        expect(field.top - wood, lessThan(12 + 34 * scale));
      });
    }

    testWidgets('le champ précède les tuiles et s’efface avec elles', (
      tester,
    ) async {
      await _pump(tester);
      final before = tester.getRect(_tiles).top;
      await tester.tap(_loupe);
      await tester.pumpAndSettle();
      expect(tester.getRect(_tiles).top, closeTo(before + 44, 0.01));
      await tester.tap(find.byTooltip('Fermer la recherche'));
      await tester.pumpAndSettle();
      expect(tester.getRect(_tiles).top, before);
    });
  });

  group('critère 56 : états vides, avec leur sortie', () {
    testWidgets('lanceur sans sort : tuiles et emplacements restent', (
      tester,
    ) async {
      await _pump(tester, detail: _detail(spells: const []));
      expect(_tiles, findsOneWidget);
      expect(_slots, findsOneWidget);
      expect(_preparation, findsNothing);
      expect(find.text('Aucun sort'), findsOneWidget);
      expect(_loupe, findsNothing);
    });

    testWidgets('filtre de préparation vide : « Tout afficher »', (
      tester,
    ) async {
      final onlyPrepared = _detail(
        spells: [
          _spell(
            1,
            'Bouclier',
            1,
            'Abjuration',
            '1 réaction',
            'Personnelle',
            status: _prepared,
          ),
        ],
      );
      await _pump(tester, detail: onlyPrepared);
      await tester.tap(find.text('Non préparés'));
      await tester.pumpAndSettle();
      expect(find.text('Aucun sort non préparé.'), findsOneWidget);

      await tester.tap(find.text('Tout afficher'));
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), ['Bouclier']);
      expect(find.byType(SheetMessageCard), findsNothing);
    });
  });

  group('critère 57 : écrans étroits et grande police', () {
    final details = {
      'une classe': _detail(),
      'multiclasse et pacte': _detail(
        classes: [
          _class(1, 'Magicien'),
          _class(2, 'Clerc'),
          _class(3, 'Occultiste', 3),
        ],
        pact: const CharacterSpellSlot(
          level: 2,
          total: 2,
          used: 1,
          isPact: true,
        ),
      ),
    };
    for (final MapEntry(key: label, value: detail) in details.entries) {
      for (final width in [320.0, 360.0, 390.0, 411.0]) {
        for (final scale in [1.0, 1.5, 2.0, 3.0]) {
          testWidgets('$label, ${width.toInt()} dp, x$scale : rien ne '
              'déborde, nombres et statuts entiers', (tester) async {
            await _pump(
              tester,
              detail: detail,
              width: width,
              scale: scale,
              height: 9000,
            );
            _expectReadable(
              tester,
              stacked: scale >= 1.5,
              wholeWords: width > 320 || scale < 3,
            );

            await tester.tap(_loupe);
            await tester.pumpAndSettle();
            await tester.enterText(find.byType(TextField), 'zzz');
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.text('Effacer'), findsOneWidget);
          });
        }
      }
    }
  });
}
