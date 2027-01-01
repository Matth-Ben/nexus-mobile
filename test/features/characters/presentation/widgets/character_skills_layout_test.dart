// Cotes du volet Compétences de l'onglet Apt. (`V3Apt.dc.html`, ticket Project
// #7 #417, critères 27 à 40 de la spec) : vraies polices, thème de l'app,
// mesures en dp. Le contenu des cartes et la bascule des volets sont dans
// `character_skills_tab_body_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/ability_glyph.dart';
import 'package:personnages/core/widgets/d20_glyph.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_message_card.dart';
import 'package:personnages/core/widgets/sheet_search_field.dart';
import 'package:personnages/core/widgets/sheet_segmented_control.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/core/widgets/wood_header_icon_button.dart';
import 'package:personnages/core/widgets/wood_header_surface.dart';
import 'package:personnages/features/characters/data/proficiency_catalog_repository.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_skill_row.dart';
import 'package:personnages/features/characters/domain/proficiency_catalog.dart';
import 'package:personnages/features/characters/presentation/providers/proficiency_catalog_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_languages_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_chip.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_proficiencies_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_skills_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_skills_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';

/// Compétences de la planche : (nom, caractéristique, maîtrise, bonus).
const _skills = [
  ('Acrobaties', 'dex', 'aucune', '+2'),
  ('Arcanes', 'int', 'competente', '+7'),
  ('Athlétisme', 'str', 'aucune', '+0'),
  ('Discrétion', 'dex', 'aucune', '+2'),
  ('Dressage', 'wis', 'aucune', '+1'),
  ('Escamotage', 'dex', 'aucune', '+2'),
  ('Histoire', 'int', 'expertise', '+10'),
  ('Intimidation', 'cha', 'aucune', '−1'),
  ('Investigation', 'int', 'aucune', '+4'),
  ('Médecine', 'wis', 'aucune', '+1'),
  ('Nature', 'int', 'aucune', '+4'),
  ('Perception', 'wis', 'aucune', '+1'),
  ('Perspicacité', 'wis', 'competente', '+4'),
  ('Persuasion', 'cha', 'aucune', '−1'),
  ('Religion', 'int', 'competente', '+7'),
  ('Représentation', 'cha', 'aucune', '−1'),
  ('Survie', 'wis', 'aucune', '+1'),
  ('Tromperie', 'cha', 'aucune', '−1'),
];

/// Magnus de la planche `V3Apt` (Histoire en expertise, pour ce cas).
CharacterDetail _detail({
  List<String> armor = const ['légère', 'intermédiaire', 'boucliers'],
  List<String> weapons = const ['courantes'],
  List<String> tools = const [
    'Outils de voleur',
    'Outils de bricoleur',
    'Un type d’outils d’artisan au choix',
  ],
  List<String> languages = const ['Commun', 'Abyssal', 'Céleste'],
  List<CharacterClassFeature> features = const [],
  List<String> invocations = const [],
}) => CharacterDetail(
  id: 'c1',
  name: 'Magnus',
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      className: 'Artificier',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 8,
    ),
  ],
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
  skills: [
    for (final (index, (name, ability, proficiency, _)) in _skills.indexed)
      CharacterSkillRow(
        id: index,
        name: name,
        abilityId: ability,
        proficiency: proficiency,
      ),
  ],
  armorProficiencyNames: armor,
  weaponProficiencyNames: weapons,
  toolProficiencyNames: tools,
  knownLanguageNames: languages,
  classFeatures: features,
  knownInvocationNames: invocations,
);

class _EmptyCatalogRepository implements ProficiencyCatalogRepository {
  @override
  Future<ProficiencyCatalog> fetchCatalog() async => const ProficiencyCatalog();
}

/// Onglet Apt. comme sur la fiche : en-tête avec sa loupe, dé flottant.
Future<void> _pump(
  WidgetTester tester, {
  CharacterDetail? detail,
  double width = 390,
  double height = 2400,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: height);
  final controller = CharacterSkillsSearchController();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        proficiencyCatalogRepositoryProvider.overrideWithValue(
          _EmptyCatalogRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: WoodHeaderColumn(
            children: [
              WoodBackHeader(
                title: 'APTITUDES',
                onBack: () {},
                trailing: WoodHeaderIconButton(
                  glyph: SheetGlyph.search,
                  tooltip: 'Rechercher une compétence',
                  onPressed: controller.requestFocus,
                ),
              ),
              Expanded(
                child: CharacterSkillsTabBody(
                  detail: detail ?? _detail(),
                  searchController: controller,
                  onUseFeature: (_) {},
                  onUseFeat: (_) {},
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

const _abbreviations = {
  'str': 'FOR',
  'dex': 'DEX',
  'int': 'INT',
  'wis': 'SAG',
  'cha': 'CHA',
};

final _loupe = findWoodHeaderButton(SheetGlyph.search);
final _selector = find.byWidgetPredicate(
  (widget) => widget is SheetSegmentedControl,
);
final _field = find.byType(SheetSearchField);
final _skillsCard = find.byType(CharacterSkillsCard);
final _proficiencies = find.byType(CharacterProficienciesCard);
final _languages = find.byType(CharacterLanguagesCard);

/// Liste défilante du volet affiché.
final _list = find.byType(ListView);

final _aptitudesSegment = find.descendant(
  of: _selector,
  matching: find.text('APTITUDES'),
);

Finder _row(int index) => find.byKey(ValueKey('skillRow-$index'));

Finder _inRow(int index, Finder matching) =>
    find.descendant(of: _row(index), matching: matching);

/// Point de maîtrise de la ligne [index].
BoxDecoration _dot(WidgetTester tester, int index) => tester
    .widgetList<DecoratedBox>(_inRow(index, find.byType(DecoratedBox)))
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .singleWhere((decoration) => decoration.shape == BoxShape.circle);

Rect _dotRect(WidgetTester tester, int index) => tester.getRect(
  _inRow(
    index,
    find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape == BoxShape.circle,
    ),
  ),
);

Rect _rollRect(WidgetTester tester, int index) => tester.getRect(
  find
      .ancestor(
        of: _inRow(index, find.byType(D20Glyph)),
        matching: find.byType(Container),
      )
      .first,
);

BoxDecoration? _rowDecoration(WidgetTester tester, int index) =>
    tester
            .widgetList<Container>(_inRow(index, find.byType(Container)))
            .first
            .decoration
        as BoxDecoration?;

TextStyle _style(WidgetTester tester, Finder text) =>
    tester.widget<Text>(text).style!;

bool _hasFocus(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

/// `true` si toucher [point] atteint [target].
bool _hits(WidgetTester tester, Offset point, Finder target) {
  final expected = tester.renderObject(target);
  return tester
      .hitTestOnBinding(point)
      .path
      .any((entry) => entry.target == expected);
}

/// Aucun texte du corps coupé, tronqué ou hors des cartes. L'invite du champ,
/// sur une ligne, a droit à l'ellipse ; à x3,0 sur 320 dp, certains mots des
/// puces et des titres sont plus larges que la carte.
void _expectReadable(WidgetTester tester, {required bool wholeWords}) {
  expect(tester.takeException(), isNull);
  final width = tester.view.physicalSize.width;
  for (final card in [_skillsCard, _proficiencies, _languages]) {
    final texts = find.descendant(of: card, matching: find.byType(RichText));
    expect(texts, findsWidgets);
    for (final element in texts.evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      expect(paragraph.didExceedMaxLines, isFalse, reason: text);
      if (wholeWords) expectNoSplitWord(paragraph);
      final rect = MatrixUtils.transformRect(
        paragraph.getTransformTo(null),
        Offset.zero & paragraph.size,
      );
      expect(rect.left, greaterThanOrEqualTo(29.5), reason: text);
      expect(rect.right, lessThanOrEqualTo(width - 29.5), reason: text);
    }
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('critère 27 : blocs à 16 des bords, premier à 12 sous l’en-tête, '
      '10 entre deux', (tester) async {
    await _pump(tester);

    final wood = woodBottom(tester);
    final blocks = [
      tester.getRect(_selector),
      tester.getRect(_field),
      tester.getRect(_skillsCard),
      tester.getRect(_proficiencies),
      tester.getRect(_languages),
    ];
    expect(blocks.first.top - wood, 12);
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
    // Ordonnées de la planche, en-tête à part.
    expect([for (final b in blocks.take(3)) b.top - wood], [12, 62, 106]);
    expect(
      [for (final b in blocks.take(3)) b.height],
      [40, 34, closeTo(538, 1)],
    );
  });

  testWidgets('critère 27 : en bas de liste, la dernière ligne s’arrête 16 '
      'au-dessus du dé flottant', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await _pump(tester, height: 844, scale: scale);
      await tester.drag(_list, const Offset(0, -9000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(FreeDiceRollButton)).top -
            tester.getRect(_languages).bottom,
        closeTo(16, 0.01),
        reason: 'x$scale',
      );
    }
  });

  testWidgets('critère 28 : loupe de 18, centre à 25 du bord droit, zone de '
      '44×45', (tester) async {
    await _pump(tester);

    final glyph = tester.getRect(
      find.descendant(of: _loupe, matching: find.byType(SheetGlyphIcon)),
    );
    expect(glyph.size, const Size.square(18));
    expect(390 - glyph.center.dx, 25);
    expect(tester.getSize(_loupe), const Size(44, 45));
    expect(tester.getRect(_loupe).right, 390);
  });

  testWidgets('critère 29 : police pixel dans le sélecteur seulement', (
    tester,
  ) async {
    await _pump(tester);
    expect(
      [for (final p in displayParagraphs(tester)) p.text.toPlainText()],
      // Le sélecteur, puis le titre de l'en-tête.
      ['COMPÉTENCES', 'APTITUDES', 'APTITUDES'],
    );

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(displayParagraphs(tester), hasLength(3));
  });

  testWidgets('critère 30 : sélecteur fixe, champ qui défile, croix seulement '
      's’il y a du texte', (tester) async {
    await _pump(tester, height: 844);
    final cross = find.descendant(of: _field, matching: find.byType(InkWell));
    expect(tester.getSize(_field), const Size(358, 34));
    expect(cross, findsNothing);

    final selectorTop = tester.getTopLeft(_selector).dy;
    final fieldTop = tester.getTopLeft(_field).dy;
    await tester.drag(_list, const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_selector).dy, selectorTop);
    expect(tester.getTopLeft(_field).dy, lessThan(fieldTop - 20));
    await tester.drag(_list, const Offset(0, 200));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'arc');
    await tester.pumpAndSettle();
    expect(cross, findsOneWidget);
    expect(find.text('Arcanes'), findsOneWidget);
    expect(find.text('Histoire'), findsNothing);
    // Zone de tap de 44×44 autour de la croix.
    final zone = Rect.fromCenter(
      center: tester.getCenter(cross),
      width: 44,
      height: 44,
    ).deflate(0.5);
    for (final point in [
      zone.topLeft,
      zone.topRight,
      zone.bottomLeft,
      zone.bottomRight,
    ]) {
      expect(_hits(tester, point, cross), isTrue, reason: '$point');
    }

    await tester.tap(cross);
    await tester.pumpAndSettle();
    expect(cross, findsNothing);
    expect(find.text('Histoire'), findsOneWidget);
    // Champ permanent.
    expect(_field, findsOneWidget);
  });

  group('critère 31 : la loupe montre Compétences en haut de liste, champ '
      'saisi', () {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0), (320.0, 3.0)]) {
      final where = '${width.toInt()} dp, x$scale';

      Future<void> expectSearching(WidgetTester tester) async {
        expect(tester.takeException(), isNull);
        expect(_field, findsOneWidget);
        expect(tester.widget<ListView>(_list).controller!.offset, 0);
        expect(_hasFocus(tester), isTrue);
        // La saisie arrive bien dans le champ, sans le toucher.
        tester.testTextInput.enterText('arc');
        await tester.pumpAndSettle();
        expect(find.text('Arcanes'), findsOneWidget);
        expect(find.text('Histoire'), findsNothing);
      }

      testWidgets('$where : liste défilée tout en bas, champ plus construit', (
        tester,
      ) async {
        await _pump(tester, width: width, scale: scale, height: 640);
        await tester.drag(_list, const Offset(0, -9000));
        await tester.pumpAndSettle();
        expect(_field, findsNothing);
        expect(
          tester.widget<ListView>(_list).controller!.offset,
          greaterThan(300),
        );

        await tester.tap(_loupe);
        await tester.pumpAndSettle();
        await expectSearching(tester);
      });

      testWidgets('$where : depuis Aptitudes, liste défilée ou non', (
        tester,
      ) async {
        for (final scrolled in [false, true]) {
          await tester.pumpWidget(const SizedBox());
          await _pump(tester, width: width, scale: scale, height: 640);
          if (scrolled) {
            await tester.drag(_list, const Offset(0, -9000));
            await tester.pumpAndSettle();
          }
          await tester.tap(_aptitudesSegment);
          await tester.pumpAndSettle();
          expect(_field, findsNothing);

          await tester.tap(_loupe);
          await tester.pumpAndSettle();
          await expectSearching(tester);
        }
      });
    }
  });

  testWidgets('critère 32 : 18 lignes de 28, séparateur sauf sous la '
      'dernière, colonnes de la planche', (tester) async {
    await _pump(tester);
    final card = tester.getRect(_skillsCard);
    expect(
      tester
          .widget<SheetCard>(
            find.descendant(of: _skillsCard, matching: find.byType(SheetCard)),
          )
          .padding,
      SheetCardPadding.tight,
    );

    for (final (index, (name, _, _, bonus)) in _skills.indexed) {
      final row = tester.getRect(_row(index));
      expect(row.height, 28, reason: name);
      expect(row.left - card.left, 14, reason: name);
      expect(card.right - row.right, 14, reason: name);
      if (index > 0) {
        expect(row.top, tester.getRect(_row(index - 1)).bottom, reason: name);
      }
      expect(
        _rowDecoration(tester, index)?.border,
        index == 17
            ? isNull
            : const Border(bottom: BorderSide(color: AppColors.rowDivider)),
        reason: name,
      );

      final dot = _dotRect(tester, index);
      expect(dot.size, const Size.square(9), reason: name);
      expect(dot.left, row.left, reason: name);
      expect(
        tester.getRect(_inRow(index, find.text(name))).left,
        row.left + 17,
      );

      final roll = _rollRect(tester, index);
      expect(roll.size, const Size(32, 22), reason: name);
      expect(roll.right, row.right, reason: name);
      expect(
        tester.getSize(_inRow(index, find.byType(D20Glyph))),
        const Size.square(14),
      );

      // Bloc bonus de 26, aligné à droite, à 8 du bouton.
      final bonusRect = tester.getRect(_inRow(index, find.text(bonus)));
      expect(bonusRect.right, closeTo(roll.left - 8, 0.01), reason: name);
      expect(bonusRect.width, closeTo(26, 0.01), reason: name);
      // Bloc caractéristique de 42, à 8 du bonus.
      final glyph = tester.getRect(_inRow(index, find.byType(AbilityGlyph)));
      expect(glyph.size, const Size.square(9), reason: name);
      expect(glyph.left, closeTo(bonusRect.left - 50, 0.01), reason: name);
      // Abréviation : ligne de 10, centrée sur le pictogramme.
      final label = tester.getRect(
        _inRow(index, find.text(_abbreviations[_skills[index].$2]!)),
      );
      expect(label.height, 10, reason: name);
      expect(label.center.dy, glyph.center.dy, reason: name);
    }
  });

  testWidgets('critère 33 : nom gras et point doré si maîtrisée (expertise '
      'comprise), bonus négatif en brique, abréviations en majuscules', (
    tester,
  ) async {
    await _pump(tester);

    for (final (index, (name, ability, proficiency, bonus))
        in _skills.indexed) {
      final mastered = proficiency != 'aucune';
      final style = _style(tester, _inRow(index, find.text(name)));
      expect(style.fontSize, 12.5, reason: name);
      expect(
        style.fontWeight,
        mastered ? FontWeight.w700 : FontWeight.w500,
        reason: name,
      );
      final dot = _dot(tester, index);
      expect(dot.color, mastered ? AppColors.goldEnd : isNull, reason: name);
      expect(
        dot.border,
        Border.all(
          color: mastered ? AppColors.woodLight : AppColors.placeholder,
          width: 1.5,
        ),
        reason: name,
      );

      final bonusStyle = _style(tester, _inRow(index, find.text(bonus)));
      expect(
        bonusStyle.color,
        bonus.startsWith('−') ? AppColors.accentBrick : AppColors.textPrimary,
        reason: name,
      );
      expect(bonusStyle.fontSize, 13);
      expect(bonusStyle.fontWeight, FontWeight.w800);

      final abbreviation = _inRow(index, find.text(_abbreviations[ability]!));
      expect(_style(tester, abbreviation), AppTypography.skillAbility);
    }
  });

  testWidgets('critère 34 : toute la ligne ouvre le jet de la compétence', (
    tester,
  ) async {
    await _pump(tester);

    for (final index in [0, 7]) {
      final (name, _, _, _) = _skills[index];
      final row = tester.getRect(_row(index));
      for (final point in [
        row.centerLeft + const Offset(2, 0),
        row.center,
        // Bouton d20.
        row.centerRight - const Offset(10, 0),
        row.topRight + const Offset(-60, 1),
      ]) {
        await tester.tapAt(point);
        await tester.pumpAndSettle();
        expect(
          find.text(name.toUpperCase()),
          findsOneWidget,
          reason: '$name, $point',
        );
        Navigator.of(tester.element(find.text(name.toUpperCase()))).pop();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('critère 35 : lecteur d’écran, une ligne par compétence, '
      '« maîtrisée » dite après le nom', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    expect(
      tester.getSemantics(_row(1)),
      isSemantics(
        label: 'Arcanes, maîtrisée\nInt\n+7',
        isButton: true,
        hasTapAction: true,
      ),
    );
    // Expertise.
    expect(
      tester.getSemantics(_row(6)).label,
      startsWith('Histoire, maîtrisée'),
    );
    expect(
      tester.getSemantics(_row(0)),
      isSemantics(
        label: 'Acrobaties\nDex\n+2',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  group('critères 36 à 38 : maîtrises et langues', () {
    testWidgets('colonnes de la planche', (tester) async {
      await _pump(tester);

      final card = tester.getRect(_proficiencies);
      final rows = find.byType(CharacterNameTagRow);
      expect(rows, findsNWidgets(4));
      for (final (index, label) in [
        'Armures',
        'Armes',
        'Outils',
        'Parlées',
      ].indexed) {
        final row = tester.getRect(rows.at(index));
        expect(row.left, card.left + 14, reason: label);
        final icon = tester.getRect(
          find.descendant(
            of: rows.at(index),
            matching: find.byType(SheetGlyphIcon),
          ),
        );
        expect(icon.size, const Size.square(12), reason: label);
        expect(icon.left, row.left, reason: label);
        final text = find.text(label);
        expect(tester.getRect(text).left, icon.right + 5, reason: label);
        expect(_style(tester, text), AppTypography.tagRowLabel);
        final chip = tester.getRect(
          find
              .descendant(
                of: rows.at(index),
                matching: find.byType(CharacterNameTagChip),
              )
              .first,
        );
        expect(chip.left, row.left + 66 + 8, reason: label);
        expect(chip.top, row.top + 6, reason: label);
        // Libellé au niveau de sa première rangée de puces.
        expect(
          tester.getCenter(text).dy,
          closeTo(chip.center.dy, 1.5),
          reason: label,
        );
      }
    });

    testWidgets('36 : lignes vides masquées, carte absente si tout est vide', (
      tester,
    ) async {
      await _pump(
        tester,
        detail: _detail(armor: const [], tools: const []),
      );
      expect(find.text('MAÎTRISES'), findsOneWidget);
      expect(find.text('Armures'), findsNothing);
      expect(find.text('Outils'), findsNothing);
      expect(find.text('Courantes'), findsOneWidget);

      await _pump(
        tester,
        detail: _detail(armor: const [], tools: const [], weapons: const []),
      );
      expect(_proficiencies, findsNothing);
      expect(find.text('MAÎTRISES'), findsNothing);
      // Langues juste sous les compétences.
      expect(
        tester.getRect(_languages).top - tester.getRect(_skillsCard).bottom,
        closeTo(10, 0.01),
      );
    });

    testWidgets('37 : « Légère » ouvre le panneau du jeton « légère »', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text('légère'), findsNothing);

      for (final (chip, title) in [
        ('Légère', 'ARMURES LÉGÈRES'),
        ('Boucliers', 'BOUCLIERS'),
        ('Courantes', 'ARMES COURANTES'),
      ]) {
        await tester.tap(find.text(chip));
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        Navigator.of(tester.element(find.text(title))).pop();
        await tester.pumpAndSettle();
      }
    });
  });

  testWidgets('critère 39 : sans résultat, seule la carte des compétences est '
      'remplacée ; « Effacer » la rend', (tester) async {
    await _pump(tester);
    final card = tester.getRect(_skillsCard);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(_skillsCard, findsNothing);
    final message = tester.getRect(find.byType(SheetMessageCard));
    expect(message.topLeft, card.topLeft);
    expect(message.width, card.width);
    expect(find.text('Aucune compétence pour « zzz ».'), findsOneWidget);
    expect(_proficiencies, findsOneWidget);
    expect(_languages, findsOneWidget);
    expect(
      tester.getRect(_proficiencies).top - message.bottom,
      closeTo(10, 0.01),
    );

    await tester.tap(find.byKey(const Key('skillsSearchClear')));
    await tester.pumpAndSettle();
    expect(tester.getRect(_skillsCard), card);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );
  });

  testWidgets('critère 40 : volet Aptitudes, marges de la page', (
    tester,
  ) async {
    await _pump(
      tester,
      height: 844,
      detail: _detail(
        features: [
          for (var i = 0; i < 24; i++)
            CharacterClassFeature(
              id: i,
              name: 'Aptitude $i',
              level: 1,
              description: 'Description.',
            ),
        ],
        invocations: const ['Armure des ombres'],
      ),
    );
    await tester.tap(_aptitudesSegment);
    await tester.pumpAndSettle();

    final first = tester.getRect(find.byType(SheetCard).first);
    final selector = tester.getRect(_selector);
    expect(first.left, 16);
    expect(first.right, 374);
    expect(first.top - selector.bottom, closeTo(10, 0.01));

    await tester.drag(_list, const Offset(0, -9000));
    await tester.pumpAndSettle();
    final cards = find.byType(SheetCard);
    final last = tester.getRect(cards.last);
    expect(
      last.top - tester.getRect(cards.at(cards.evaluate().length - 2)).bottom,
      closeTo(10, 0.01),
    );
    expect(
      tester.getRect(find.byType(FreeDiceRollButton)).top - last.bottom,
      closeTo(16, 0.01),
    );
  });

  group('écrans étroits et grande police', () {
    for (final width in [320.0, 360.0, 390.0, 411.0]) {
      for (final scale in [1.0, 1.5, 2.0, 3.0]) {
        testWidgets('${width.toInt()} dp, x$scale : rien de coupé, colonnes '
            'alignées, tout reste tappable', (tester) async {
          await _pump(tester, width: width, scale: scale, height: 6000);
          _expectReadable(tester, wholeWords: width > 320 || scale < 3);

          final stacked = scale >= 1.5;
          for (final (index, (name, _, _, bonus)) in _skills.indexed) {
            final row = tester.getRect(_row(index));
            expect(row.left, 30, reason: name);
            expect(row.right, width - 30, reason: name);
            final nameRect = tester.getRect(_inRow(index, find.text(name)));
            final roll = _rollRect(tester, index);
            final bonusRect = tester.getRect(_inRow(index, find.text(bonus)));
            expect(nameRect.left, row.left + 17, reason: name);
            expect(roll.size, const Size(32, 22), reason: name);
            expect(roll.right, row.right, reason: name);
            // Bonus alignés d'une ligne à l'autre.
            expect(bonusRect.right, closeTo(roll.left - 8, 0.01));
            expect(
              bonusRect.width,
              greaterThanOrEqualTo(26 * scale - 0.01),
              reason: name,
            );
            final glyph = tester.getRect(
              _inRow(index, find.byType(AbilityGlyph)),
            );
            if (stacked) {
              expect(
                bonusRect.top,
                greaterThanOrEqualTo(nameRect.bottom),
                reason: name,
              );
              expect(glyph.left, nameRect.left, reason: name);
              expect(row.height, greaterThan(44), reason: name);
            } else {
              expect(row.height, 28, reason: name);
              expect(
                bonusRect.center.dy,
                closeTo(nameRect.center.dy, 1),
                reason: name,
              );
            }
          }

          final label = tester.getRect(find.text('Armures'));
          final chip = tester.getRect(
            find.widgetWithText(CharacterNameTagChip, 'Légère'),
          );
          if (stacked) {
            expect(chip.top - label.bottom, closeTo(4, 0.01));
            expect(chip.left, 30);
          } else {
            expect(chip.left, 30 + 66 + 8);
          }
        });
      }
    }

    for (final scale in [1.2, 1.3]) {
      testWidgets('x$scale sur 320 dp : seules les lignes dont le nom ne tient '
          'plus passent sur deux rangées, sans réduire aucun nom', (
        tester,
      ) async {
        await _pump(tester, width: 320, scale: scale);
        _expectReadable(tester, wholeWords: true);

        final stacked = <String>[];
        for (final (index, (name, _, _, bonus)) in _skills.indexed) {
          final text = _inRow(index, find.text(name));
          final rect = tester.getRect(text);
          expect(
            rect.height,
            closeTo(tester.getSize(text).height, 0.01),
            reason: '$name réduit',
          );
          final bonusRect = tester.getRect(_inRow(index, find.text(bonus)));
          if (bonusRect.top >= rect.bottom) stacked.add(name);
        }
        expect(stacked, contains('Représentation'));
        expect(stacked, isNot(contains('Survie')));
      });
    }

    testWidgets('x3,0 sur 320 dp : « Représentation », plus large que la '
        'ligne, est réduit au lieu d’être coupé', (tester) async {
      await _pump(tester, width: 320, scale: 3, height: 6000);
      final text = _inRow(15, find.text('Représentation'));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(tester.getRect(text).right, lessThanOrEqualTo(290.01));
      expect(tester.getRect(text).width, greaterThan(230));
    });
  });
}
