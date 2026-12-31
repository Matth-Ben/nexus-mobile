// Contrôles V3 branchés sur les écrans (ticket Project #7 #417, critères 5, 8,
// 13, 14, 17, 20 et 23 à 25 de la spec) : onglet Compétences, fenêtres PV, Repos
// et États, pastilles de la carte « Préparation des sorts », bandeau de pacte.
// Thème et polices de l'app. Les autres fenêtres sont dans
// `test/features/sheet_footer_windows_test.dart`.
//
// Les cotes des composants eux-mêmes sont dans `test/core/widgets/`. Le critère
// 26 (même liste, filtre mémorisé) est couvert par
// `character_spells_tab_body_test.dart`.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/numeric_amount_stepper.dart';
import 'package:personnages/core/widgets/pill_filter_chips.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_search_field.dart';
import 'package:personnages/core/widgets/sheet_segmented_control.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/hit_dice_pool.dart';
import 'package:personnages/features/characters/domain/hp_adjustment.dart';
import 'package:personnages/features/characters/domain/prepared_spells_limit.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/spell_preparation_filter.dart';
import 'package:personnages/features/characters/presentation/widgets/character_skills_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_section.dart';
import 'package:personnages/features/characters/presentation/widgets/conditions_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/hp_adjustment_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_preparation_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: 844);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(body: body),
    ),
  );
}

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  double width = 390,
  double scale = 1,
}) async {
  await _pump(
    tester,
    Builder(
      builder: (context) =>
          TextButton(onPressed: () => open(context), child: const Text('go')),
    ),
    width: width,
    scale: scale,
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

void _openHp(BuildContext context) => showHpAdjustmentSheet(
  context,
  state: const HpState(currentHp: 31, maxHp: 38, temporaryHp: 2),
  onApply: (_) {},
);

void _openRest(BuildContext context) => showRestSheet(
  context,
  currentHp: 31,
  maxHp: 38,
  hitDicePools: const [
    HitDicePool(
      classId: 1,
      className: 'Artificier',
      hitDie: 8,
      total: 5,
      spent: 0,
    ),
  ],
  totalLevel: 5,
  constitutionModifier: 2,
  initialType: RestType.long,
  canChangePreparedSpells: true,
  onApply: (_) {},
);

void _openConditions(
  BuildContext context, {
  List<ConditionType> initial = const [ConditionType.poisoned],
  Future<String?> Function(List<ConditionType>)? onSave,
}) => showConditionsSheet(
  context,
  initial: initial,
  onSave: onSave ?? (_) async => null,
  announcer: (_, _) {},
);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(SheetButton));

/// Sélecteur qui porte le segment [label].
Finder _control(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is SheetSegmentedControl),
);

bool _isActive(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.color == AppColors.woodDark;

double _fontSizeOf(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.fontSize!;

/// Critère 8 : un appui à 1 dp au-dessus, à 1 dp au-dessous et dans l'écart
/// entre deux segments sélectionne un segment.
Future<void> _expectTapZone(WidgetTester tester, List<String> labels) async {
  final control = _control(labels.first);
  expect(tester.getSize(control).height, 40);

  // La piste est relue à chaque appui : le texte d'aide sous un sélecteur change
  // de hauteur avec la sélection, et la fenêtre avec lui.
  Future<void> tapAndExpect(
    Offset Function(Rect track) position,
    String label,
  ) async {
    final offset = position(tester.getRect(control));
    await tester.tapAt(offset);
    await tester.pumpAndSettle();
    expect(_isActive(tester, label), isTrue, reason: '$label, $offset');
  }

  double x(String label) => tester.getCenter(find.text(label)).dx;
  // Milieu de l'écart de 3 entre les deux premiers segments.
  Offset boundary(Rect track) => Offset(
    track.left + 5 + (track.width - 10 + 3) / labels.length - 3 / 2,
    track.center.dy,
  );
  final (first, last) = (labels.first, labels.last);

  await tapAndExpect((track) => Offset(x(last), track.top - 1), last);
  await tapAndExpect((track) => Offset(x(first), track.bottom + 1), first);
  await tapAndExpect((track) => Offset(x(last), track.bottom + 1), last);
  await tapAndExpect((track) => Offset(x(first), track.top - 1), first);
  await tapAndExpect((t) => boundary(t) + const Offset(0.5, 0), labels[1]);
  await tapAndExpect((t) => boundary(t) - const Offset(0.5, 0), first);
}

void main() {
  setUpAll(loadAppFonts);

  group('critères 5 et 8 : sélecteurs', () {
    testWidgets('onglet Compétences : 7,5, zone de tap de 44, liste à la même '
        'place', (tester) async {
      await _pump(
        tester,
        CharacterSkillsTabBody(
          detail: const CharacterDetail(
            id: '1',
            name: 'Test',
            classes: [],
            currentHp: 10,
            maxHp: 10,
            temporaryHp: 0,
            abilityScores: {'dex': 16, 'int': 10},
          ),
          onUseFeature: (_) {},
          onUseFeat: (_) {},
        ),
      );

      expect(_fontSizeOf(tester, 'COMPÉTENCES'), 7.5);
      final track = tester.getRect(_control('COMPÉTENCES'));
      // Marges de la page (V3Apt:28, critère 27).
      expect(track, const Rect.fromLTWH(16, 12, 390 - 32, 40));
      expect(
        tester.getTopLeft(find.byType(SheetSearchField)).dy - track.bottom,
        10,
      );
      await _expectTapZone(tester, ['COMPÉTENCES', 'APTITUDES']);
    });

    testWidgets('fenêtre PV : 7,5, 16 sous la piste, zone de tap de 44', (
      tester,
    ) async {
      await _open(tester, _openHp);

      expect(_fontSizeOf(tester, 'PV TEMP.'), 7.5);
      expect(
        tester.getRect(find.byType(NumericAmountStepper)).top -
            tester.getRect(_control('PV TEMP.')).bottom,
        16,
      );
      await _expectTapZone(tester, ['DÉGÂTS', 'SOINS', 'PV TEMP.']);
    });

    testWidgets('fenêtre Repos : 7,5 et 6,5, zone de tap de 44', (
      tester,
    ) async {
      await _open(tester, _openRest);

      expect(_fontSizeOf(tester, 'REPOS LONG'), 7.5);
      expect(_fontSizeOf(tester, 'GARDER MA LISTE'), 6.5);
      expect(_fontSizeOf(tester, 'CHANGER MES SORTS'), 6.5);
      await _expectTapZone(tester, ['GARDER MA LISTE', 'CHANGER MES SORTS']);
      await _expectTapZone(tester, ['REPOS COURT', 'REPOS LONG']);

      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      expect(_fontSizeOf(tester, 'LANCER LES DÉS'), 7.5);
      await _expectTapZone(tester, ['LANCER LES DÉS', 'VALEUR MOYENNE']);
    });

    testWidgets('fenêtre Repos : 6 au-dessus et au-dessous du deuxième '
        'sélecteur (V3SheetRepos:309, :314)', (tester) async {
      await _open(tester, _openRest);

      final track = tester.getRect(_control('GARDER MA LISTE'));
      final title = tester.getRect(
        find
            .ancestor(
              of: find.text('SORTS PRÉPARÉS'),
              matching: find.byType(Row),
            )
            .first,
      );
      final help = tester.getRect(
        find.text('Vos sorts préparés restent les mêmes après le repos.'),
      );
      expect(track.top - title.bottom, 6);
      expect(help.top - track.bottom, 6);
    });
  });

  group('critères 13 et 14 : pied', () {
    testWidgets('PV : ANNULER / INFLIGER, 14 sous l’aperçu', (tester) async {
      await _open(tester, _openHp);
      await tester.tap(find.byKey(const Key('hpQuickAmount8')));
      await tester.pumpAndSettle();

      final cancel = tester.getRect(_button('ANNULER'));
      final apply = tester.getRect(_button('INFLIGER'));
      expect(cancel.size, const Size(172, 46));
      expect(apply.size, const Size(172, 46));
      expect(apply.left - cancel.right, 10);
      final preview = tester.getRect(
        find.byKey(const Key('hpAdjustmentPreviewPrimary')),
      );
      expect(apply.top - preview.bottom, 14);
      expect(844 - apply.bottom, 24);
    });

    testWidgets('Repos : ANNULER / APPLIQUER, 14 sous le contenu', (
      tester,
    ) async {
      await _open(tester, _openRest);

      final cancel = tester.getRect(_button('ANNULER'));
      final apply = tester.getRect(_button('APPLIQUER'));
      expect(cancel.top, apply.top);
      expect(apply.left - cancel.right, 10);
      final help = tester.getRect(
        find.text('Vos sorts préparés restent les mêmes après le repos.'),
      );
      expect(apply.top - help.bottom, 14);
      expect(844 - apply.bottom, 24);
    });

    testWidgets('États : ANNULER / ENREGISTRER, 14 sous la liste, « Tout '
        'décocher » dessous, 22 en bas', (tester) async {
      await _open(tester, _openConditions);

      final cancel = tester.getRect(_button('ANNULER'));
      final save = tester.getRect(_button('ENREGISTRER'));
      expect(cancel.size, const Size(168, 46));
      expect(save.size, const Size(168, 46));
      expect(cancel.top, save.top);
      expect(save.left - cancel.right, 10);
      expect(save.top - tester.getRect(find.byType(ListView)).bottom, 14);
      final clear = tester.getRect(
        find.widgetWithText(TextButton, 'Tout décocher'),
      );
      expect(clear.top, greaterThanOrEqualTo(save.bottom));
      expect(844 - clear.bottom, 22);

      // En fin de liste, 14 aussi entre la dernière ligne et les boutons.
      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      final lastRow = tester.getRect(
        find
            .ancestor(of: find.text('Pétrifié'), matching: find.byType(InkWell))
            .first,
      );
      expect(save.top - lastRow.bottom, moreOrLessEquals(14, epsilon: 0.5));
    });

    testWidgets('États, sans case cochée : 22 sous les boutons', (
      tester,
    ) async {
      await _open(
        tester,
        (context) => _openConditions(context, initial: const []),
      );
      expect(844 - tester.getRect(_button('ENREGISTRER')).bottom, 22);
    });

    testWidgets('États, enregistrement en cours : hauteur inchangée, aucun '
        'des deux boutons ne répond', (tester) async {
      final gate = Completer<String?>();
      var saves = 0;
      await _open(
        tester,
        (context) => _openConditions(
          context,
          onSave: (_) {
            saves++;
            return gate.future;
          },
        ),
      );
      await tester.tap(find.text('À terre'));
      await tester.pump();
      final before = tester.getRect(_button('ENREGISTRER'));
      await tester.tap(_button('ENREGISTRER'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.getRect(_button('ENREGISTRER')), before);
      await tester.tap(_button('ENREGISTRER'));
      await tester.tap(_button('ANNULER'));
      await tester.pump();
      expect(saves, 1);
      expect(find.byType(SheetFooter), findsOneWidget);
      gate.complete(null);
      await tester.pumpAndSettle();
      expect(find.byType(SheetFooter), findsNothing);
    });

    testWidgets('critère 17 : États en rangée sur 390 à ×2,0, empilé sur 320 à '
        '×1,3, ENREGISTRER en haut', (tester) async {
      await _open(tester, _openConditions, scale: 2);
      expect(
        tester.getRect(_button('ANNULER')).top,
        tester.getRect(_button('ENREGISTRER')).top,
      );

      // Repart d'une app neuve, fenêtre fermée.
      await tester.pumpWidget(const SizedBox.shrink());
      await _open(tester, _openConditions, width: 320, scale: 1.3);
      final save = tester.getRect(_button('ENREGISTRER'));
      final cancel = tester.getRect(_button('ANNULER'));
      expect(cancel.top - save.bottom, 10);
      expect(save.width, 320 - 44);
      expect(cancel.width, save.width);
    });
  });

  group('critère 20 : aucun débordement, aucun mot coupé', () {
    for (final (name, open) in [
      ('PV', _openHp),
      ('Repos', _openRest),
      ('États', _openConditions),
    ]) {
      for (final width in [390.0, 320.0]) {
        testWidgets('$name, écran ${width.toInt()}, de ×1 à ×3', (
          tester,
        ) async {
          for (final scale in [1.0, 1.3, 2.0, 3.0]) {
            await _open(tester, open, width: width, scale: scale);
            expect(
              expectDisplayTextSane(tester, minSize: 6.5),
              greaterThanOrEqualTo(2),
              reason: '×$scale',
            );
            expect(find.byType(SheetFooter), findsOneWidget);
            // Chaque montage repart d'une app neuve, fenêtre fermée.
            await tester.pumpWidget(const SizedBox.shrink());
          }
        });
      }
    }
  });

  // La ligne « Magie de pacte » débordait à droite en grande police.
  group('bandeau de pacte : le libellé passe à la ligne', () {
    for (final (width, scale) in [
      (390.0, 1.0),
      (320.0, 1.3),
      (360.0, 2.0),
      (320.0, 3.0),
    ]) {
      testWidgets('×$scale sur ${width.toInt()}', (tester) async {
        await _pump(
          tester,
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: CharacterSpellsSection(
              groups: const [],
              spellSlots: const [],
              pactSlot: const CharacterSpellSlot(
                level: 2,
                total: 2,
                used: 0,
                isPact: true,
              ),
              onCastSpell: (_, _) {},
              onTogglePrepared: (_) {},
            ),
          ),
          width: width,
          scale: scale,
        );

        expect(tester.takeException(), isNull);
        final dots = tester.getRect(find.byType(SpellSlotDots));
        expect(
          dots.right,
          lessThanOrEqualTo(width - AppSpacing.lg - AppSpacing.md),
        );
        expect(
          tester.getRect(find.textContaining('Magie de pacte')).right,
          lessThan(dots.left),
        );
      });
    }
  });

  group('critères 23 à 25 : pastilles de la carte de préparation', () {
    Finder chip(SpellPreparationFilter filter) =>
        find.byKey(ValueKey('spellPreparationFilterChip-${filter.name}'));

    ClassPreparedSpells limit(Object id, String name) => ClassPreparedSpells(
      classId: id,
      className: name,
      limit: 6,
      preparedCount: 4,
    );

    Future<List<SpellPreparationFilter>> pumpCard(
      WidgetTester tester, {
      List<ClassPreparedSpells>? limits,
      double width = 390,
      double scale = 1,
    }) async {
      final calls = <SpellPreparationFilter>[];
      await _pump(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SpellPreparationCard(
              filter: SpellPreparationFilter.all,
              onFilterChanged: calls.add,
              classLimits: limits ?? [limit(1, 'Artificier')],
            ),
          ),
        ),
        width: width,
        scale: scale,
      );
      await tester.pumpAndSettle();
      return calls;
    }

    testWidgets('Tous, Préparés, Non préparés, dans cet ordre, plus de '
        'sélecteur segmenté', (tester) async {
      await pumpCard(tester);

      expect(
        tester
            .widget<PillFilterChips<SpellPreparationFilter>>(
              find.byType(PillFilterChips<SpellPreparationFilter>),
            )
            .options
            .map((option) => option.label),
        ['Tous', 'Préparés', 'Non préparés'],
      );
      expect(
        tester.getSemantics(chip(SpellPreparationFilter.all)),
        isSemantics(isButton: true, isSelected: true),
      );
      expect(
        find.byWidgetPredicate((widget) => widget is SheetSegmentedControl),
        findsNothing,
      );
    });

    testWidgets('21,3 de haut, écart 6, à 12 du bord intérieur, 8 sous le '
        'compteur, 10 sous les pastilles', (tester) async {
      await pumpCard(tester);

      final chips = [
        for (final filter in SpellPreparationFilter.values)
          tester.getRect(chip(filter)),
      ];
      final card = tester.getRect(find.byType(SheetCard)).deflate(2);
      for (final rect in chips) {
        expect(rect.height, moreOrLessEquals(21.3, epsilon: 1));
      }
      expect(chips[1].left - chips[0].right, moreOrLessEquals(6));
      expect(chips[2].left - chips[1].right, moreOrLessEquals(6));
      expect(chips.first.left - card.left, 12);
      final counter = tester.getRect(find.byType(PreparedSpellsCounter));
      expect(chips.first.top - counter.bottom, moreOrLessEquals(8));
      expect(card.bottom - chips.first.bottom, moreOrLessEquals(10));
    });

    testWidgets('multiclassé : 16 entre les compteurs, 8 sous le dernier', (
      tester,
    ) async {
      await pumpCard(tester, limits: [limit(1, 'Clerc'), limit(2, 'Paladin')]);

      final counters = find.byType(PreparedSpellsCounter);
      final first = tester.getRect(counters.at(0));
      final last = tester.getRect(counters.at(1));
      expect(last.top - first.bottom, moreOrLessEquals(16));
      expect(
        tester.getRect(chip(SpellPreparationFilter.all)).top - last.bottom,
        moreOrLessEquals(8),
      );
    });

    testWidgets('aucun compteur : rien de plus que l’écart de l’en-tête', (
      tester,
    ) async {
      await pumpCard(tester, limits: const []);

      expect(
        tester.getRect(chip(SpellPreparationFilter.all)).top,
        tester.getRect(find.byType(SheetCardHeader)).bottom,
      );
    });

    testWidgets('zone de tap de 44 autour de chaque pastille', (tester) async {
      final calls = await pumpCard(tester);

      for (final filter in [
        SpellPreparationFilter.prepared,
        SpellPreparationFilter.unprepared,
      ]) {
        final center = tester.getCenter(chip(filter));
        for (final dy in [-21.0, 21.0]) {
          await tester.tapAt(center + Offset(0, dy));
          await tester.pump();
        }
      }
      expect(calls, [
        SpellPreparationFilter.prepared,
        SpellPreparationFilter.prepared,
        SpellPreparationFilter.unprepared,
        SpellPreparationFilter.unprepared,
      ]);
    });

    testWidgets('de ×1 à ×3 sur 320 : aucun débordement, la rangée défile', (
      tester,
    ) async {
      for (final scale in [1.0, 1.3, 2.0, 3.0]) {
        await pumpCard(tester, width: 320, scale: scale);
        expect(tester.takeException(), isNull, reason: '×$scale');
      }
      final state = tester.state<PillFilterChipsState<SpellPreparationFilter>>(
        find.byType(PillFilterChips<SpellPreparationFilter>),
      );
      expect(state.showsEndFade, isTrue);
    });
  });
}
