// Rond de statut d'une ligne de l'onglet « Sorts » (ticket Project #7 #417,
// § 3.6 de la spec et règles d'appui du 31/12/2026) : quel rond pour quel sort,
// quand il est un bouton, et quand l'ordre « préparés d'abord » se recalcule.
// Les envois sont dans `character_detail_spell_toggle_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/spell_row_finders.dart';

CharacterDetailClassRow _class(int id, String name) => CharacterDetailClassRow(
  classId: id,
  className: name,
  level: 5,
  isPrimary: id == 1,
  savingThrowProficiencies: const [],
  hitDie: 8,
);

const _legacy = RacialInnateSpellTraits(castableWithSlot: true);
const _racial = RacialInnateSpellTraits();

CharacterDetail _detail(
  List<CharacterSpellEntry> spells, {
  String id = '1',
  List<CharacterDetailClassRow>? classes,
  CharacterSpellSlot? pact,
}) => CharacterDetail(
  id: id,
  name: 'Test',
  raceName: 'Tieffelin',
  classes: classes ?? [_class(1, 'Magicien')],
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: const {'int': 16},
  spells: spells,
  pactSpellSlot: pact,
);

Future<CharacterSpellsTabController> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  void Function(CharacterSpellEntry)? onToggle,
  bool actionsDisabled = false,
  CharacterSpellsTabController? controller,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final tabController = controller ?? CharacterSpellsTabController();
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: CharacterSpellsTabBody(
            detail: detail,
            onCastSpell: (_, _) {},
            onTogglePrepared: onToggle ?? (_) {},
            actionsDisabled: actionsDisabled,
            controller: tabController,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tabController;
}

/// Un sort de niveau 1 « à préparer » par sa classe, sauf mention contraire.
CharacterSpellEntry _spell(
  int id,
  String name, {
  int level = 1,
  SpellStatus status = SpellStatus.known,
  bool requiresPreparation = true,
  Set<int> classes = const {1},
  bool? innate,
  RacialInnateSpellTraits? racial,
  SpellGrantSource? grant,
}) => CharacterSpellEntry(
  id: id,
  name: name,
  level: level,
  school: 'Évocation',
  status: status,
  requiresPreparation: requiresPreparation,
  sourceClassIds: classes,
  hasInnateRoute: innate,
  racialInnate: racial,
  grantSource: grant,
);

typedef _Case = ({
  String label,
  CharacterSpellEntry spell,
  SheetGlyph glyph,
  bool button,
});

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('quel rond', () {
    final cases = <_Case>[
      (
        label: 'sort mineur',
        spell: _spell(1, 'Sort', level: 0),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'sort mineur passé à « préparé » en base',
        spell: _spell(1, 'Sort', level: 0, status: SpellStatus.prepared),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'sort connu d’une classe qui ne prépare pas',
        spell: _spell(1, 'Sort', requiresPreparation: false),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'sort de sous-classe',
        spell: _spell(
          1,
          'Sort',
          status: SpellStatus.prepared,
          grant: SpellGrantSource.subclass,
        ),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'sort inné racial',
        spell: _spell(
          1,
          'Sort',
          status: SpellStatus.innate,
          classes: const {},
          racial: _racial,
        ),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'sort inné importé, sans ligne de race',
        spell: _spell(1, 'Sort', status: SpellStatus.innate, classes: const {}),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'préparé par sa classe',
        spell: _spell(1, 'Sort', status: SpellStatus.prepared),
        glyph: SheetGlyph.bookmark,
        button: true,
      ),
      (
        label: 'non préparé',
        spell: _spell(1, 'Sort'),
        glyph: SheetGlyph.bookmarkOutline,
        button: true,
      ),
      (
        label: 'double route (D43), préparé par sa classe',
        spell: _spell(
          1,
          'Sort',
          status: SpellStatus.prepared,
          innate: true,
          racial: _racial,
        ),
        glyph: SheetGlyph.bookmark,
        button: true,
      ),
      (
        label: 'double route (D43), non préparé par sa classe',
        spell: _spell(1, 'Sort', innate: true, racial: _racial),
        glyph: SheetGlyph.bookmarkOutline,
        button: true,
      ),
      (
        label: 'Legs fiélon 2024, non préparé par sa classe',
        spell: _spell(1, 'Sort', innate: true, racial: _legacy),
        glyph: SheetGlyph.lock,
        button: false,
      ),
      (
        label: 'Legs fiélon 2024, préparé par sa classe',
        spell: _spell(
          1,
          'Sort',
          status: SpellStatus.prepared,
          innate: true,
          racial: _legacy,
        ),
        glyph: SheetGlyph.bookmark,
        button: true,
      ),
    ];

    for (final (:label, :spell, :glyph, :button) in cases) {
      testWidgets('$label : ${glyph.name}, '
          '${button ? 'prépare ou dé-prépare' : 'ouvre la ligne'}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final toggled = <CharacterSpellEntry>[];
        await _pump(tester, _detail([spell]), onToggle: toggled.add);

        expect(spellMarkerGlyph(tester, 'Sort'), glyph);
        expect(
          inSpellRow('Sort', find.byType(Opacity)),
          findsNothing,
          reason: 'aucun sort grisé',
        );
        final meaning = switch (glyph) {
          SheetGlyph.lock => 'Toujours prêt',
          SheetGlyph.bookmark => 'Préparé',
          _ => 'Non préparé',
        };
        expect(
          find.bySemanticsLabel(RegExp(meaning)),
          findsWidgets,
          reason: meaning,
        );

        await tester.tapAt(
          tester.getCenter(inSpellRow('Sort', find.byType(SheetRowMarker))),
        );
        await tester.pumpAndSettle();
        expect(toggled, button ? [spell] : isEmpty);
        expect(
          find.byType(BottomSheet),
          button ? findsNothing : findsOneWidget,
        );
        handle.dispose();
      });
    }

    testWidgets('multiclasse et pacte : chaque sort suit sa classe', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(
          [
            _spell(1, 'Bouclier', status: SpellStatus.prepared),
            _spell(2, 'Soins', classes: const {2}),
            _spell(
              3,
              'Maléfice',
              classes: const {3},
              requiresPreparation: false,
            ),
          ],
          classes: [
            _class(1, 'Magicien'),
            _class(2, 'Clerc'),
            _class(3, 'Occultiste'),
          ],
          pact: const CharacterSpellSlot(
            level: 3,
            total: 2,
            used: 0,
            isPact: true,
          ),
        ),
      );

      expect(spellMarkerGlyph(tester, 'Bouclier'), SheetGlyph.bookmark);
      expect(spellMarkerGlyph(tester, 'Soins'), SheetGlyph.bookmarkOutline);
      expect(spellMarkerGlyph(tester, 'Maléfice'), SheetGlyph.lock);
      expect(spellToggleEnabled(tester, 'Maléfice'), isNull);
    });
  });

  group('bouton', () {
    final spells = [
      _spell(1, 'Bouclier', status: SpellStatus.prepared),
      _spell(2, 'Soins'),
    ];

    testWidgets('lecteur d’écran : bouton distinct de la ligne, nommé d’après '
        'le sort', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _detail(spells));

      for (final (id, tooltip) in [
        (1, 'Ne plus préparer Bouclier'),
        (2, 'Préparer Soins'),
      ]) {
        expect(
          tester.getSemantics(find.byTooltip(tooltip)),
          isSemantics(
            tooltip: tooltip,
            isButton: true,
            isEnabled: true,
            hasEnabledState: true,
            hasTapAction: true,
          ),
          reason: '$id',
        );
      }
      handle.dispose();
    });

    testWidgets('actionsDisabled (repos, lancer, vue partagée) : aucun bouton, '
        'l’appui sur le rond ouvre la ligne', (tester) async {
      final toggled = <CharacterSpellEntry>[];
      await _pump(
        tester,
        _detail(spells),
        onToggle: toggled.add,
        actionsDisabled: true,
      );
      for (final name in ['Bouclier', 'Soins']) {
        expect(spellToggleEnabled(tester, name), isNull);
      }
      expect(find.byTooltip('Préparer Soins'), findsNothing);

      await tester.tapAt(
        tester.getCenter(inSpellRow('Soins', find.byType(SheetRowMarker))),
      );
      await tester.pumpAndSettle();
      expect(toggled, isEmpty);
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });

  group('tri « préparés d’abord » figé', () {
    // Relevé : B et C préparés, A et D non. Puis A est préparé, B ne l'est
    // plus.
    List<CharacterSpellEntry> before() => [
      _spell(1, 'A'),
      _spell(2, 'B', status: SpellStatus.prepared),
      _spell(3, 'C', status: SpellStatus.prepared),
      _spell(4, 'D'),
    ];
    List<CharacterSpellEntry> after() => [
      _spell(1, 'A', status: SpellStatus.prepared),
      _spell(2, 'B'),
      _spell(3, 'C', status: SpellStatus.prepared),
      _spell(4, 'D'),
    ];
    const frozen = ['B', 'C', 'A', 'D'];
    const sorted = ['A', 'C', 'B', 'D'];

    /// Affiche [before], puis [after] sous le même onglet.
    Future<CharacterSpellsTabController> pumpBoth(WidgetTester tester) async {
      final controller = await _pump(tester, _detail(before()));
      expect(spellNamesInOrder(tester), frozen);
      await _pump(tester, _detail(after()), controller: controller);
      expect(spellNamesInOrder(tester), frozen);
      expect(spellMarkerGlyph(tester, 'A'), SheetGlyph.bookmark);
      return controller;
    }

    testWidgets('changer de filtre de préparation le refait', (tester) async {
      await pumpBoth(tester);
      await tester.tap(find.text('Préparés'));
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), ['A', 'C']);
      await tester.tap(find.text('Tous'));
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), sorted);
    });

    testWidgets('changer la recherche le refait ; ouvrir le champ, non', (
      tester,
    ) async {
      final controller = await pumpBoth(tester);
      controller.openSearch();
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), frozen);

      await tester.enterText(find.byType(TextField), 'zz');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), sorted);
    });

    testWidgets('changer un filtre avancé le refait', (tester) async {
      final controller = await pumpBoth(tester);
      controller.openSearch();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('spellFilterButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('spellFilterOption-level-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('APPLIQUER'));
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), sorted);
    });

    testWidgets('un sort ajouté ou retiré le refait', (tester) async {
      final controller = await pumpBoth(tester);
      await _pump(
        tester,
        _detail([...after(), _spell(5, 'E', status: SpellStatus.prepared)]),
        controller: controller,
      );
      expect(spellNamesInOrder(tester), ['A', 'C', 'E', 'B', 'D']);

      await _pump(
        tester,
        _detail([
          _spell(1, 'A'),
          _spell(2, 'B', status: SpellStatus.prepared),
          _spell(3, 'C', status: SpellStatus.prepared),
        ]),
        controller: controller,
      );
      expect(spellNamesInOrder(tester), ['B', 'C', 'A']);
    });

    testWidgets('un autre personnage le refait, à sorts identiques', (
      tester,
    ) async {
      final controller = await pumpBoth(tester);
      await _pump(tester, _detail(after(), id: '2'), controller: controller);
      expect(spellNamesInOrder(tester), sorted);
    });

    testWidgets('revenir sur l’onglet le refait', (tester) async {
      await pumpBoth(tester);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _detail(after()));
      expect(spellNamesInOrder(tester), sorted);
    });
  });
}
