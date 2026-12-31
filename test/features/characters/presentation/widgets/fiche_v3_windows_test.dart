// Fenêtres « Ajuster les PV » et « Repos » de la Fiche V3 (ticket Project #7
// #417, critères 10 à 25 de la spec du lot 2) : cotes de `V3SheetPV.dc.html` et
// `V3SheetRepos.dc.html`, états, petits écrans et grandes polices. Thème et
// polices de l'app. Le cadre lui-même est dans
// `test/core/widgets/sheet_window_test.dart`, les calculs et les textes dans
// `hp_adjustment_sheet_test.dart` et `rest_sheet_test.dart`.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/numeric_amount_stepper.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_info_tile.dart';
import 'package:personnages/core/widgets/sheet_note.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_segmented_control.dart';
import 'package:personnages/core/widgets/sheet_sub_card.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';
import 'package:personnages/features/characters/domain/attunement_prerequisites.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/hit_dice_pool.dart';
import 'package:personnages/features/characters/domain/hp_adjustment.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/presentation/widgets/hp_adjustment_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';

const _widths = [320.0, 360.0, 390.0, 411.0];
const _scales = [1.0, 1.5, 2.0, 3.0];

const _fighter = HitDicePool(
  classId: 1,
  className: 'Guerrier',
  hitDie: 10,
  total: 5,
  spent: 3,
);
const _wizard = HitDicePool(
  classId: 2,
  className: 'Magicien',
  hitDie: 6,
  total: 3,
  spent: 2,
);

HitDicePool _unspent(HitDicePool pool) => HitDicePool(
  classId: pool.classId,
  className: pool.className,
  hitDie: pool.hitDie,
  total: pool.total,
  spent: 0,
);

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  double width = 390,
  double height = 844,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: height);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => open(context),
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

Future<void> _openHp(
  WidgetTester tester, {
  HpState state = const HpState(currentHp: 31, maxHp: 38, temporaryHp: 2),
  double width = 390,
  double height = 844,
  double scale = 1,
}) => _open(
  tester,
  (context) => showHpAdjustmentSheet(context, state: state, onApply: (_) {}),
  width: width,
  height: height,
  scale: scale,
);

/// Repos long de la planche : ni dé dépensé, ni PV temporaires.
Future<void> _openRest(
  WidgetTester tester, {
  int currentHp = 31,
  int maxHp = 38,
  List<HitDicePool>? pools,
  int totalLevel = 5,
  RestType type = RestType.long,
  bool preparesSpells = true,
  bool hasSpellSlots = true,
  bool hasPactMagic = false,
  int temporaryHp = 0,
  RestAttunementOptions? attunement,
  String? attunementItemId,
  ValueChanged<RestSheetResult>? onApply,
  double width = 390,
  double height = 844,
  double scale = 1,
}) => _open(
  tester,
  (context) => showRestSheet(
    context,
    currentHp: currentHp,
    maxHp: maxHp,
    hitDicePools: pools ?? [_unspent(_fighter)],
    totalLevel: totalLevel,
    constitutionModifier: 2,
    initialType: type,
    canChangePreparedSpells: preparesSpells,
    hasPactMagic: hasPactMagic,
    temporaryHp: temporaryHp,
    hasSpellSlots: hasSpellSlots,
    attunement: attunement,
    initialAttunementItemId: attunementItemId,
    onApply: onApply ?? (_) {},
  ),
  width: width,
  height: height,
  scale: scale,
);

CharacterInventoryItem _item(
  String id,
  String name, {
  bool attuned = false,
  AttunementPrerequisites? prerequisites,
}) => CharacterInventoryItem(
  id: id,
  itemId: id.hashCode.abs() % 1000 + 1,
  name: name,
  category: 'objet_magique',
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
  isAttuned: attuned,
  attunementPrerequisites: prerequisites,
);

const _dwarfOnly = AttunementPrerequisites([
  AttunementPrerequisiteTerm(
    type: AttunementTermType.species,
    referenceId: 7,
    referenceName: 'Nain',
  ),
]);

/// Un objet harmonisé, deux à choisir (le second à vérifier avec le MJ), un
/// doublon indisponible.
RestAttunementOptions _attunement() => AttunementRules.restOptionsOf(
  AttunementRules.resolve(
    CharacterDetail(
      id: 'c1',
      name: 'Test',
      classes: const [],
      currentHp: 10,
      maxHp: 10,
      temporaryHp: 0,
      abilityScores: const {},
      inventory: [
        _item('ring', 'Anneau de protection', attuned: true),
        _item('cloak', 'Cape de protection'),
        _item('spear', 'Marteau de guerre', prerequisites: _dwarfOnly),
        CharacterInventoryItem(
          id: 'ring2',
          itemId: 'ring'.hashCode.abs() % 1000 + 1,
          name: 'Second anneau',
          category: 'objet_magique',
          quantity: 1,
          equipped: false,
          requiresAttunement: true,
        ),
      ],
    ),
  ),
);

final _sheet = find
    .descendant(
      of: find.byType(SheetWindow),
      matching: find.byType(DecoratedBox),
    )
    .first;

/// Position de [finder] depuis le haut de la fenêtre.
Rect _inSheet(WidgetTester tester, Finder finder) =>
    tester.getRect(finder).shift(-tester.getTopLeft(_sheet));

void _expectY(
  WidgetTester tester,
  Finder finder,
  double top,
  double bottom, {
  double tolerance = 1,
}) {
  final rect = _inSheet(tester, finder);
  expect(rect.top, closeTo(top, tolerance), reason: 'haut de $finder');
  expect(rect.bottom, closeTo(bottom, tolerance), reason: 'bas de $finder');
}

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(SheetButton));

Finder _control(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is SheetSegmentedControl),
);

Finder _chip(int amount) => find.byKey(Key('hpQuickAmount$amount'));

Finder _tile(String label) => find.byWidgetPredicate(
  (widget) => widget is SheetInfoTile && widget.label == label,
);

Map<String, String> _tilesOf(WidgetTester tester) => {
  for (final tile in tester.widgetList<SheetInfoTile>(
    find.byType(SheetInfoTile),
  ))
    tile.label: tile.value,
};

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Aucun débordement, aucun texte coupé (ni ellipse, ni mot en deux, ni sortie
/// de la fenêtre), tuiles et ronds compris.
void _expectReadable(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  final width = tester.view.physicalSize.width;
  final texts = find.descendant(
    of: find.byType(SheetWindow),
    matching: find.byType(RichText),
  );
  expect(texts, findsWidgets);
  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    expect(paragraph.didExceedMaxLines, isFalse, reason: text);
    expectNoSplitWord(paragraph);
    final rect = MatrixUtils.transformRect(
      paragraph.getTransformTo(null),
      Offset.zero & paragraph.size,
    );
    expect(rect.left, greaterThanOrEqualTo(17.5), reason: text);
    expect(rect.right, lessThanOrEqualTo(width - 17.5), reason: text);
  }
}

/// Montants de l'aperçu : (texte, couleur, graisse).
List<(String, Color, FontWeight)> _preview(WidgetTester tester) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byKey(const Key('hpAdjustmentPreviewPrimary')),
      matching: find.byType(RichText),
    ),
  );
  final spans = <(String, Color, FontWeight)>[];
  void visit(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span is! TextSpan) return;
    if (span.text case final text?) {
      spans.add((text, style.color!, style.fontWeight!));
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(paragraph.text, const TextStyle());
  return spans;
}

Future<void> _enter(WidgetTester tester, int amount) async {
  await tester.enterText(find.byType(TextField), '$amount');
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  group('PV', () {
    testWidgets('critère 10 : cotes de V3SheetPV, bas de la fenêtre à 333,7', (
      tester,
    ) async {
      await _openHp(tester);
      await tester.tap(_chip(8));
      await tester.pumpAndSettle();

      _expectY(tester, _control('DÉGÂTS'), 67, 107, tolerance: 0.5);
      final field = _inSheet(tester, find.byType(TextField));
      expect(field.size, const Size(96, 56));
      expect(field.top, closeTo(123, 0.5));
      expect(field.center.dx, closeTo(195, 0.5));

      final rounds = [
        for (final element
            in find
                .descendant(
                  of: find.byType(NumericAmountStepper),
                  matching: find.byType(SheetRoundGlyph),
                )
                .evaluate())
          _inSheet(tester, find.byElementPredicate((e) => e == element)),
      ];
      expect(rounds, hasLength(2));
      for (final round in rounds) {
        expect(round.size, const Size.square(40));
        expect(round.top, closeTo(131, 0.5));
      }
      expect(field.left - rounds.first.right, 18);
      expect(rounds.last.left - field.right, 18);
      expect(rounds.last.right - rounds.first.left, 212);

      const amounts = [1, 5, 8, 10, 20];
      final chips = [for (final n in amounts) _inSheet(tester, _chip(n))];
      expect(chips.first.left, closeTo(18, 0.5));
      expect(chips.last.right, closeTo(372, 0.5));
      for (final chip in chips) {
        expect(chip.top, closeTo(191, 0.5));
        expect(chip.size.width, closeTo(64.4, 0.1));
        expect(chip.size.height, 30);
      }
      expect(chips[1].left - chips[0].right, closeTo(8, 0.01));

      final preview = find.byKey(const Key('hpAdjustmentPreviewPrimary'));
      _expectY(tester, preview, 235, 249.7);
      _expectY(tester, _button('ANNULER'), 263.7, 309.7);
      _expectY(tester, _button('INFLIGER'), 263.7, 309.7);
      expect(tester.getSize(_sheet).height, closeTo(333.7, 1));
      expect(844 - tester.getRect(_button('INFLIGER')).bottom, 24);
    });

    testWidgets('critère 10 : valeur de 30 centrée dans son champ', (
      tester,
    ) async {
      await _openHp(tester);
      for (final amount in [8, 20, 9999]) {
        await _enter(tester, amount);
        final value = _valueRect(tester);
        final field = tester.getRect(find.byType(TextField));
        expect(value.center.dx, closeTo(field.center.dx, 0.5));
        expect(value.center.dy, closeTo(field.center.dy, 0.5));
        // Cadre peint, et non la seule place réservée au champ.
        expect(_paintedFrame(tester).height, closeTo(56, 0.5));
        expect(_paintedFrame(tester).width, 96);
      }
      await _enter(tester, 0);
      final zero = find.descendant(
        of: find.byType(TextField),
        matching: find.text('0'),
      );
      expect(tester.widget<Text>(zero).style!.color, AppColors.textMuted);
      expect(tester.widget<Text>(zero).style!.fontSize, 30);
      expect(
        tester.getCenter(zero).dx,
        closeTo(tester.getCenter(find.byType(TextField)).dx, 0.5),
      );
    });

    for (final width in _widths) {
      for (final scale in _scales) {
        testWidgets('critère 11 : ${width.toInt()}, ×$scale : cinq montants '
            'sur une rangée, rien de coupé', (tester) async {
          await _openHp(tester, width: width, scale: scale);
          await _tap(tester, _chip(20));
          _expectReadable(tester);

          final chips = [
            for (final n in const [1, 5, 8, 10, 20]) tester.getRect(_chip(n)),
          ];
          for (final chip in chips) {
            expect(chip.top, chips.first.top);
            expect(chip.height, chips.first.height);
            expect(chip.height, greaterThanOrEqualTo(30));
            expect(chip.width, closeTo((width - 36 - 32) / 5, 0.01));
          }
          expect(chips.first.left, 18);
          expect(chips.last.right, closeTo(width - 18, 0.01));
          for (final n in const [10, 20]) {
            final chip = tester.getRect(_chip(n));
            final number = tester.getRect(
              find.descendant(of: _chip(n), matching: find.text('$n')),
            );
            expect(number.width, lessThanOrEqualTo(chip.width - 3));
            expect(number.height, lessThanOrEqualTo(chip.height - 3));
          }
        });
      }
    }

    testWidgets('critère 12 : montant 8 choisi, seul en doré, sans ombre, '
        'champ à 8 ; hors liste, aucun', (tester) async {
      await _openHp(tester);
      BoxDecoration decorationOf(int amount) =>
          tester
                  .widget<Ink>(
                    find.descendant(
                      of: _chip(amount),
                      matching: find.byType(Ink),
                    ),
                  )
                  .decoration!
              as BoxDecoration;
      void expectSelected(int? selected) {
        for (final amount in const [1, 5, 8, 10, 20]) {
          final decoration = decorationOf(amount);
          final isSelected = amount == selected;
          expect(
            decoration.gradient,
            isSelected ? AppColors.primaryButtonGradient : null,
            reason: '$amount',
          );
          expect(
            decoration.color,
            isSelected ? null : AppColors.parchmentBg,
            reason: '$amount',
          );
          expect(
            decoration.border,
            Border.all(
              color: isSelected ? AppColors.woodLight : AppColors.dividerMuted,
              width: 1.5,
            ),
            reason: '$amount',
          );
          expect(decoration.boxShadow, isNull);
        }
      }

      expectSelected(null);
      await tester.tap(_chip(8));
      await tester.pumpAndSettle();
      expectSelected(8);
      expect(find.widgetWithText(TextField, '8'), findsOneWidget);
      await _enter(tester, 9);
      expectSelected(null);
    });

    const start = AppColors.textSecondary;
    const note = AppColors.textMuted;
    const bold = FontWeight.w800;
    const regular = FontWeight.w400;
    const red = AppColors.accentBrick;
    const green = AppColors.hpHealthyEnd;
    const blue = AppColors.accentBlueDark;
    final rows =
        <
          (
            String,
            (int, int, int),
            String,
            int,
            List<(String, Color, FontWeight)>,
          )
        >[
          (
            'montant 0',
            (31, 38, 2),
            'DÉGÂTS',
            0,
            [('Saisissez un montant · Max 9999', note, regular)],
          ),
          (
            'dégâts sans PV temporaires',
            (31, 38, 0),
            'DÉGÂTS',
            8,
            [('31 PV', start, regular), (' → 23 PV', red, bold)],
          ),
          (
            // Critère 13 : 25, et non le 23 de la planche.
            'dégâts, PV temporaires emportés',
            (31, 38, 2),
            'DÉGÂTS',
            8,
            [
              ('31 PV', start, regular),
              (' → 25 PV', red, bold),
              (" · les 2 PV temporaires partent d'abord", note, regular),
            ],
          ),
          (
            'dégâts absorbés',
            (31, 38, 8),
            'DÉGÂTS',
            4,
            [
              ('31 PV (inchangés)', start, regular),
              (' · 4 PV temporaires absorbés (8 → 4)', note, regular),
            ],
          ),
          (
            'dégâts à 0 PV',
            (0, 38, 0),
            'DÉGÂTS',
            4,
            [('0 PV (inchangés)', start, regular)],
          ),
          (
            'soins',
            (31, 38, 0),
            'SOINS',
            5,
            [('31 PV', start, regular), (' → 36 PV', green, bold)],
          ),
          (
            'soins plafonnés',
            (31, 38, 0),
            'SOINS',
            20,
            [
              ('31 PV', start, regular),
              (' → 38 PV', green, bold),
              (' · Maximum atteint (38)', note, regular),
            ],
          ),
          (
            'soins au maximum',
            (38, 38, 0),
            'SOINS',
            5,
            [('38 PV (déjà au maximum)', start, regular)],
          ),
          (
            'PV temporaires en hausse',
            (31, 38, 2),
            'PV TEMP.',
            8,
            [('PV temporaires : 2', start, regular), (' → 8', blue, bold)],
          ),
          (
            'PV temporaires sans effet',
            (31, 38, 8),
            'PV TEMP.',
            5,
            [('PV temporaires : 8 (inchangés)', start, regular)],
          ),
        ];
    for (final (name, (hp, max, temp), mode, amount, expected) in rows) {
      testWidgets('critères 13 et 14 : aperçu, $name', (tester) async {
        await _openHp(
          tester,
          state: HpState(currentHp: hp, maxHp: max, temporaryHp: temp),
        );
        await tester.tap(find.text(mode));
        await tester.pump();
        if (amount > 0) await _enter(tester, amount);

        expect(_preview(tester), expected);
        final explanation = find.byKey(
          const Key('hpAdjustmentPreviewSecondary'),
        );
        if (name == 'PV temporaires sans effet') {
          final style = tester.widget<Text>(explanation).style!;
          expect(style.fontSize, 11);
          expect(style.color, note);
          expect(
            tester.getRect(explanation).top -
                tester
                    .getRect(
                      find.byKey(const Key('hpAdjustmentPreviewPrimary')),
                    )
                    .bottom,
            4,
          );
        } else {
          expect(explanation, findsNothing);
        }
      });
    }

    for (final width in _widths) {
      for (final scale in _scales) {
        testWidgets('critère 15 : 9999 en entier à ${width.toInt()}, ×$scale, '
            'champ ×1,5 au plus', (tester) async {
          await _openHp(tester, width: width, scale: scale);
          await _enter(tester, 9999);
          _expectReadable(tester);

          final field = tester.getRect(find.byType(TextField));
          final factor = math.min(scale, 1.5);
          expect(field.size, const Size(96, 56) * factor);
          expect(_paintedFrame(tester).height, closeTo(56 * factor, 0.5));
          expect(
            _editable(tester).renderEditable.maxScrollExtent,
            0,
            reason: 'valeur plus large que le champ',
          );
          final value = _valueRect(tester);
          expect(value.left, greaterThanOrEqualTo(field.left + 2));
          expect(value.right, lessThanOrEqualTo(field.right - 2));
          expect(value.height, lessThanOrEqualTo(field.height - 4));
          final stepper = tester.getRect(find.byType(NumericAmountStepper));
          expect(stepper.left, greaterThanOrEqualTo(18));
          expect(stepper.right, lessThanOrEqualTo(width - 18));
        });
      }
    }

    testWidgets('critère 16 : appui long sur + puis −, répétition accélérée', (
      tester,
    ) async {
      await _openHp(tester);
      int value() => tester
          .widget<NumericAmountStepper>(find.byType(NumericAmountStepper))
          .value;
      Future<List<int>> hold(String label) async {
        final gesture = await tester.startGesture(
          tester.getCenter(find.bySemanticsLabel(label)),
        );
        final values = [value()];
        for (var i = 0; i < 3; i++) {
          for (var j = 0; j < 80; j++) {
            await tester.pump(const Duration(milliseconds: 25));
          }
          values.add(value());
        }
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));
        expect(value(), values.last, reason: 'arrêt au relâchement');
        return values;
      }

      final up = await hold('Augmenter');
      expect(up[1], greaterThan(1));
      expect(up[3] - up[2], greaterThan(up[1] - up[0]));
      final down = await hold('Diminuer');
      expect(down.last, lessThan(down.first));
    });

    testWidgets('ouverture sans clavier ; toucher la valeur l\'ouvre et la '
        'sélectionne, jusqu\'au bord du champ', (tester) async {
      await _openHp(tester);
      expect(tester.testTextInput.isVisible, isFalse);

      await tester.tap(_chip(20));
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(TextField));
      await tester.tapAt(field.topLeft + const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isTrue);
      const all = TextSelection(baseOffset: 0, extentOffset: 2);
      expect(_editable(tester).textEditingValue.selection, all);

      // Clavier ouvert : un appui place le curseur.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(_editable(tester).textEditingValue.selection.isCollapsed, isTrue);

      // Refermé sans perdre le focus : un nouvel appui sélectionne tout.
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(_editable(tester).textEditingValue.selection, all);
    });

    for (final scale in _scales) {
      testWidgets('critère 9 : clavier ouvert, 320×568, ×$scale : INFLIGER '
          's\'atteint', (tester) async {
        await _openHp(tester, width: 320, height: 568, scale: scale);
        await _enter(tester, 8);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getTopLeft(_sheet).dy, greaterThanOrEqualTo(20));
        await _tap(tester, _button('INFLIGER'));
        expect(find.byType(SheetWindow), findsNothing);
      });
    }

    testWidgets('ronds : opacité 0,6 à 0 et au maximum', (tester) async {
      await _openHp(tester);
      double opacityOf(String label) => tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.descendant(
                    of: find.bySemanticsLabel(label),
                    matching: find.byType(SheetRoundGlyph),
                  ),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      expect(opacityOf('Diminuer'), 0.6);
      expect(opacityOf('Augmenter'), 1);
      await _enter(tester, 9999);
      expect(opacityOf('Diminuer'), 1);
      expect(opacityOf('Augmenter'), 0.6);
    });
  });

  group('Repos long', () {
    testWidgets('critère 17 : cotes de V3SheetRepos, bas de la fenêtre à 402', (
      tester,
    ) async {
      await _openRest(tester);

      _expectY(tester, find.text('PV actuels : 31 / 38'), 63, 76.5);
      _expectY(tester, _control('REPOS LONG'), 88.5, 128.5);
      _expectY(
        tester,
        find.text(
          'Restaure les PV au maximum, réinitialise les emplacements de sorts '
          'et recharge toutes les aptitudes.',
        ),
        140.5,
        176.5,
      );
      expect(_tilesOf(tester), {
        'PV après repos': '38 / 38',
        'Emplacements': 'Tous récupérés',
      });
      final hp = _inSheet(tester, _tile('PV après repos'));
      final slots = _inSheet(tester, _tile('Emplacements'));
      _expectY(tester, _tile('PV après repos'), 186.5, 227.1);
      expect(hp.width, 173);
      expect(slots.size, hp.size);
      expect(slots.left - hp.right, 8);
      _expectY(tester, find.text('SORTS PRÉPARÉS'), 241.1, 253.1);
      _expectY(tester, _control('GARDER MA LISTE'), 259.1, 299.1);
      _expectY(
        tester,
        find.text('Vos sorts préparés restent les mêmes après le repos.'),
        305.1,
        318,
      );
      _expectY(tester, _button('APPLIQUER'), 332, 378);
      expect(tester.getSize(_sheet).height, closeTo(402, 1));
      expect(844 - tester.getRect(_button('APPLIQUER')).bottom, 24);
    });

    testWidgets('critère 18 : police pixel réservée au titre, aux segments et '
        'aux boutons', (tester) async {
      await _openRest(
        tester,
        pools: const [_fighter, _wizard],
        totalLevel: 8,
        temporaryHp: 5,
        attunement: _attunement(),
      );
      for (final title in ['SORTS PRÉPARÉS', 'DÉS DE VIE', 'HARMONISATION']) {
        for (final element in find.text(title).evaluate()) {
          final paragraph = tester.renderObject(
            find.descendant(
              of: find.byElementPredicate((e) => e == element),
              matching: find.byType(RichText),
            ),
          ) as RenderParagraph;
          expect(paragraph.text.style!.fontFamily, 'WorkSans', reason: title);
        }
      }
      expect(
        {for (final p in displayParagraphs(tester)) p.text.toPlainText()},
        {
          'REPOS',
          'REPOS COURT',
          'REPOS LONG',
          'GARDER MA LISTE',
          'CHANGER MES SORTS',
          'ANNULER',
          'APPLIQUER',
        },
      );
    });

    testWidgets('critère 19 : sans emplacement de sorts, ni tuile ni mention', (
      tester,
    ) async {
      await _openRest(tester, preparesSpells: false, hasSpellSlots: false);

      expect(_tilesOf(tester), {'PV après repos': '38 / 38'});
      expect(find.textContaining('emplacement'), findsNothing);
      expect(
        find.text(
          'Restaure les PV au maximum et recharge toutes les aptitudes.',
        ),
        findsOneWidget,
      );
      // Seule de sa rangée : toute la largeur.
      expect(tester.getSize(_tile('PV après repos')).width, 354);
    });

    testWidgets('critère 20 : un dé dépensé et des PV temporaires', (
      tester,
    ) async {
      await _openRest(
        tester,
        temporaryHp: 5,
        pools: const [
          HitDicePool(
            classId: 1,
            className: 'Guerrier',
            hitDie: 10,
            total: 5,
            spent: 1,
          ),
        ],
      );
      expect(_tilesOf(tester), {
        'PV après repos': '38 / 38',
        'Emplacements': 'Tous récupérés',
        'Dés de vie': '1 récupéré',
        'PV temporaires': 'Retirés',
      });
      final rows = [
        for (final label in _tilesOf(tester).keys) tester.getRect(_tile(label)),
      ];
      expect(rows[0].top, rows[1].top);
      expect(rows[2].top, rows[3].top);
      expect(rows[2].top - rows[0].bottom, 8);
    });

    testWidgets('critère 23 : répartition, bornes, reste et tuile à jour, '
        'nombre envoyé', (tester) async {
      RestSheetResult? applied;
      await _openRest(
        tester,
        pools: const [_fighter, _wizard],
        totalLevel: 8,
        preparesSpells: false,
        onApply: (result) => applied = result,
      );
      int counter(int index) => tester
          .widget<StepperCounter>(find.byType(StepperCounter).at(index))
          .value;
      bool enabled(String label, int index) =>
          tester
              .widget<SheetRoundButton>(
                find.descendant(
                  of: find.byType(StepperCounter).at(index),
                  matching: find.byWidgetPredicate(
                    (w) => w is SheetRoundButton && w.semanticLabel == label,
                  ),
                ),
              )
              .onPressed !=
          null;

      // 4 récupérés pour 5 dépensés : 3 au Guerrier, 1 au Magicien.
      expect([counter(0), counter(1)], [3, 1]);
      expect(find.text('Reste à répartir : 0'), findsOneWidget);
      expect(_tilesOf(tester)['Dés de vie'], '4 récupérés');
      expect(enabled('Augmenter', 0), isFalse);
      expect(enabled('Augmenter', 1), isFalse);

      await tester.tap(find.bySemanticsLabel('Diminuer').at(0));
      await tester.pumpAndSettle();
      expect(find.text('Reste à répartir : 1'), findsOneWidget);
      expect(_tilesOf(tester)['Dés de vie'], '3 récupérés');
      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      expect([counter(0), counter(1)], [2, 2]);
      expect(find.text('Reste à répartir : 0'), findsOneWidget);
      expect(enabled('Augmenter', 1), isFalse);

      await tester.tap(_button('APPLIQUER'));
      await tester.pumpAndSettle();
      expect(applied!.hitDiceRecoveredByClassId, {'1': 2, '2': 2});
    });

    testWidgets('sections dans l\'ordre, 14 entre elles', (tester) async {
      await _openRest(
        tester,
        height: 1600,
        pools: const [_fighter, _wizard],
        totalLevel: 8,
        attunement: _attunement(),
      );
      // `last` : « DÉS DE VIE » est aussi le libellé d'une tuile, au-dessus.
      double top(String title) => _inSheet(tester, find.text(title).last).top;
      expect(top('SORTS PRÉPARÉS'), lessThan(top('DÉS DE VIE')));
      expect(top('DÉS DE VIE'), lessThan(top('HARMONISATION')));

      final helper = _inSheet(
        tester,
        find.text('Vos sorts préparés restent les mêmes après le repos.'),
      );
      // Le glyphe de 12 dépasse de 0,1 le texte du titre.
      expect(top('DÉS DE VIE') - helper.bottom, closeTo(14, 0.5));
      final lastCard = _inSheet(tester, find.byType(SheetSubCard).last);
      expect(top('HARMONISATION') - lastCard.bottom, closeTo(14, 0.5));
    });
  });

  group('Repos court', () {
    testWidgets('critère 21 : un dé dépensé met à jour les deux tuiles, le '
        'compteur ne bouge pas dans la fenêtre', (tester) async {
      await _openRest(tester, currentHp: 10, maxHp: 30, type: RestType.short);
      expect(_tilesOf(tester), {
        'PV après repos': '10 / 30',
        'PV restaurés': 'Aucun',
      });
      final counter = _inSheet(tester, find.byType(StepperCounter));
      expect(counter.size, const Size(124, 44));

      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      expect(_inSheet(tester, find.byType(StepperCounter)), counter);
      await tester.tap(find.text('VALEUR MOYENNE'));
      await tester.pumpAndSettle();
      expect(_inSheet(tester, find.byType(StepperCounter)), counter);
      // d10 en moyenne : 6, plus 2 de Constitution.
      expect(_tilesOf(tester), {
        'PV après repos': '18 / 30',
        'PV restaurés': '+8',
      });
    });

    testWidgets('critère 22 : multiclasse, un groupe de résultats par classe, '
        'une seule méthode, relance', (tester) async {
      await _openRest(
        tester,
        type: RestType.short,
        pools: [_unspent(_fighter), _unspent(_wizard)],
      );
      expect(find.text('Dés à dépenser'), findsOneWidget);
      expect(find.byType(SheetSubCard), findsNWidgets(2));
      final cards = [
        for (var i = 0; i < 2; i++)
          tester.getRect(find.byType(SheetSubCard).at(i)),
      ];
      expect(cards[1].top - cards[0].bottom, 8);
      expect(find.text('Guerrier (d10)'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Augmenter').at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      expect(find.text('Guerrier (d10)'), findsOneWidget);
      expect(find.text('Magicien (d6)'), findsOneWidget);
      expect(_control('LANCER LES DÉS'), findsOneWidget);
      final reroll = find.ancestor(
        of: find.text('Relancer les dés'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(reroll).height, 44);
      expect(tester.getCenter(reroll).dx, closeTo(195, 0.5));

      await tester.tap(find.text('VALEUR MOYENNE'));
      await tester.pumpAndSettle();
      expect(find.text('Relancer les dés'), findsNothing);
      expect(
        find.text('(moitié du dé arrondie au supérieur, +1, par dé)'),
        findsOneWidget,
      );
    });

    testWidgets('critère 22 : aucun dé disponible, message 6 sous la carte, '
        'compteur désactivé', (tester) async {
      await _openRest(
        tester,
        type: RestType.short,
        pools: const [
          HitDicePool(
            classId: 1,
            className: 'Guerrier',
            hitDie: 10,
            total: 5,
            spent: 5,
          ),
        ],
      );
      final message = find.textContaining('Aucun dé de vie disponible');
      expect(
        tester.getRect(message).top -
            tester.getRect(find.byType(SheetSubCard)).bottom,
        6,
      );
      final counter = tester.widget<StepperCounter>(
        find.byType(StepperCounter),
      );
      expect(counter.onIncrement, isNull);
      expect(counter.onDecrement, isNull);
    });

    testWidgets('critère 22 : PV au maximum, note sous la formule, 8 au-dessus '
        'et 14 avant le pied', (tester) async {
      await _openRest(tester, type: RestType.short, currentHp: 38);
      expect(find.byType(SheetNote), findsNothing);
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('VALEUR MOYENNE'));
      await tester.pumpAndSettle();

      final note = tester.getRect(find.byType(SheetNote));
      final formula = tester.getRect(find.textContaining('moitié du dé'));
      expect(note.top - formula.bottom, 8);
      expect(tester.getRect(_button('APPLIQUER')).top - note.bottom, 14);
      expect(_tilesOf(tester)['PV restaurés'], 'Aucun');
    });

    testWidgets('critère 22 : magie de pacte dans l\'aide', (tester) async {
      await _openRest(tester, type: RestType.short, hasPactMagic: true);
      expect(find.textContaining('magie de pacte'), findsOneWidget);
    });
  });

  group('critère 24 : harmonisation', () {
    Finder row(String id) =>
        find.byKey(ValueKey('restSheetAttunementTile-$id'));

    /// Rond coché d'une ligne.
    bool isChecked(WidgetTester tester, Finder row) => find
        .descendant(
          of: row,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color ==
                    AppColors.accentViolet,
          ),
        )
        .evaluate()
        .isNotEmpty;

    testWidgets('un seul objet choisi, toute la ligne répond, avertissement et '
        'raison', (tester) async {
      RestSheetResult? applied;
      await _openRest(
        tester,
        height: 1600,
        attunement: _attunement(),
        onApply: (result) => applied = result,
      );
      expect(find.text('Objets harmonisés : 1 / 3'), findsOneWidget);
      expect(find.text('Non disponibles à ce repos :'), findsOneWidget);
      expect(find.text('Second anneau'), findsOneWidget);
      expect(
        find.text(
          'Vous êtes déjà harmonisé à un autre exemplaire de cet objet.',
        ),
        findsOneWidget,
      );
      expect(isChecked(tester, row('cloak')), isFalse);

      // Au bord gauche, puis au bord droit : la ligne fait 354 de large.
      final cloak = tester.getRect(row('cloak'));
      expect(cloak.width, 354);
      expect(cloak.height, greaterThanOrEqualTo(44));
      await tester.tapAt(cloak.centerLeft + const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(isChecked(tester, row('cloak')), isTrue);
      expect(find.byType(SheetNote), findsNothing);

      final spear = tester.getRect(row('spear'));
      await tester.tapAt(spear.centerRight - const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(isChecked(tester, row('spear')), isTrue);
      expect(isChecked(tester, row('cloak')), isFalse);
      expect(find.byType(SheetNote), findsOneWidget);

      await tester.tap(_button('APPLIQUER'));
      await tester.pumpAndSettle();
      expect(applied!.attuneInventoryId, 'spear');
    });

    testWidgets('présélection, titres alignés, filet sauf sur la dernière', (
      tester,
    ) async {
      await _openRest(
        tester,
        height: 1600,
        type: RestType.short,
        attunement: _attunement(),
        attunementItemId: 'cloak',
      );
      expect(isChecked(tester, row('cloak')), isTrue);
      expect(
        tester.getTopLeft(find.text('Aucun objet')).dx,
        tester.getTopLeft(find.text('Cape de protection')).dx,
      );
      bool hasDivider(String id) =>
          tester
              .widget<Container>(
                find
                    .descendant(of: row(id), matching: find.byType(Container))
                    .first,
              )
              .decoration !=
          null;
      expect(hasDivider('cloak'), isTrue);
      expect(hasDivider('spear'), isFalse);
    });
  });

  group('critère 25 : petits écrans et grandes polices', () {
    for (final width in _widths) {
      for (final scale in _scales) {
        testWidgets('${width.toInt()}, ×$scale : repos long complet puis repos '
            'court complet', (tester) async {
          await _openRest(
            tester,
            width: width,
            scale: scale,
            pools: const [_fighter, _wizard],
            totalLevel: 8,
            temporaryHp: 5,
            hasPactMagic: true,
            attunement: _attunement(),
            attunementItemId: 'spear',
            currentHp: 38,
          );
          _expectReadable(tester);
          final tiles = [
            for (final label in _tilesOf(tester).keys)
              tester.getRect(_tile(label)),
          ];
          expect(tiles, hasLength(4));
          final columns = scale >= 1.5 ? 1 : 2;
          expect(tiles.map((tile) => tile.left).toSet(), hasLength(columns));
          for (final tile in tiles) {
            expect(tile.width, (width - 36 - 8 * (columns - 1)) / columns);
          }
          // Compteur sous le texte, calé à gauche.
          final card = tester.getRect(find.byType(SheetSubCard).first);
          final counter = tester.getRect(find.byType(StepperCounter).first);
          final title = tester.getRect(find.text('Guerrier (d10)'));
          if (scale >= 1.5) {
            expect(counter.left, title.left);
            expect(counter.top, greaterThan(title.bottom));
          } else {
            expect(card.right - counter.right, closeTo(9.5, 0.01));
          }

          await _tap(tester, find.text('REPOS COURT'));
          for (var i = 0; i < 2; i++) {
            await _tap(tester, find.bySemanticsLabel('Augmenter').at(0));
          }
          _expectReadable(tester);
          await _tap(tester, find.text('VALEUR MOYENNE'));
          expect(find.byType(SheetNote), findsNWidgets(2));
          _expectReadable(tester);
        });
      }
    }

    testWidgets('320×568, ×3 : APPLIQUER s\'atteint en défilant', (
      tester,
    ) async {
      RestSheetResult? applied;
      await _openRest(
        tester,
        width: 320,
        height: 568,
        scale: 3,
        attunement: _attunement(),
        onApply: (result) => applied = result,
      );
      await _tap(tester, _button('APPLIQUER'));
      expect(applied, isNotNull);
      expect(tester.takeException(), isNull);
    });
  });
}

EditableTextState _editable(WidgetTester tester) =>
    tester.state<EditableTextState>(find.byType(EditableText));

/// Boîte de la valeur affichée dans le champ de montant.
Rect _valueRect(WidgetTester tester) {
  final render = _editable(tester).renderEditable;
  final length = _editable(tester).textEditingValue.text.length;
  final box = render
      .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: length))
      .single
      .toRect();
  return box.shift(render.localToGlobal(Offset.zero));
}

/// Fond et bordure du champ de montant.
Rect _paintedFrame(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(InputDecorator),
        matching: find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_BorderContainer',
        ),
      )
      .first,
);
