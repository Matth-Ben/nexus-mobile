// Tests de widget de la ligne d'un sort inné dans l'onglet « Sorts »
// (`presentation/widgets/character_spells_section.dart`, D08, habillage du
// ticket #417) : pastille d'origine à côté du nom (la race, ou « Inné »),
// marqueur d'usage à droite d'un sort de niveau >= 1 (point / « Épuisé »),
// rond de statut, sémantique.
//
// Monté via `CharacterSpellsTabBody` (la ligne `_SpellRow` est privée), comme
// `character_spells_tab_body_test.dart`. App en portrait uniquement.
//
// `CharacterSpellsTabBody` lit `sharedPreferencesProvider`
// (`spell_preparation_filter_preference_provider.dart`) dès son `initState` —
// `ProviderScope` + `SharedPreferences.setMockInitialValues`, même convention
// que `character_spells_tab_body_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_section.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_action_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/l10n/app_localizations_en.dart';
import 'package:personnages/l10n/app_localizations_fr.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/sheet_button_finders.dart';
import '../../../support/spell_row_finders.dart';
import '../../../support/sheet_glyph_finders.dart';

const _availableLabel =
    'Sort inné, sans emplacement, 1 utilisation restante sur 1, repos long';
const _spentLabel = 'Sort inné, épuisé, disponible après un repos long';

const _clerc = CharacterDetailClassRow(
  classId: 5,
  className: 'Clerc',
  level: 3,
  isPrimary: true,
  savingThrowProficiencies: [],
  hitDie: 8,
);

const _innate = CharacterSpellEntry(
  id: 10,
  name: 'Ténèbres',
  level: 2,
  school: 'Évocation',
  status: SpellStatus.innate,
);
const _innateSpent = CharacterSpellEntry(
  id: 10,
  name: 'Ténèbres',
  level: 2,
  school: 'Évocation',
  status: SpellStatus.innate,
  innateUsesSpent: 1,
);
const _innateCantrip = CharacterSpellEntry(
  id: 11,
  name: 'Lumières dansantes',
  level: 0,
  school: 'Évocation',
  status: SpellStatus.innate,
);
// Encadrent « Ténèbres » dans l'ordre alphabétique du niveau 2.
const _preparedBefore = CharacterSpellEntry(
  id: 12,
  name: 'Aide',
  level: 2,
  school: 'Abjuration',
  status: SpellStatus.prepared,
);
const _preparedAfter = CharacterSpellEntry(
  id: 13,
  name: 'Zone de vérité',
  level: 2,
  school: 'Enchantement',
  status: SpellStatus.prepared,
);
const _unprepared = CharacterSpellEntry(
  id: 14,
  name: 'Silence',
  level: 2,
  school: 'Illusion',
  status: SpellStatus.known,
);

CharacterDetail _detail(
  List<CharacterSpellEntry> spells, {
  List<CharacterSpellSlot> spellSlots = const [],
  String? raceName,
}) => CharacterDetail(
  id: '1',
  name: 'Test',
  raceName: raceName,
  classes: const [_clerc],
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: const {},
  spells: spells,
  spellSlots: spellSlots,
);

Future<void> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  CastSpellCallback? onCastSpell,
  bool actionsDisabled = false,
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: CharacterSpellsTabBody(
            detail: detail,
            onCastSpell: onCastSpell ?? (_, _) {},
            onTogglePrepared: (_) {},
            actionsDisabled: actionsDisabled,
          ),
        ),
      ),
    ),
  );
}

void _useScreen(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Pastilles pleines `goldEnd` (cercle), où qu'elles soient.
Finder _goldDots() => find.byWidgetPredicate((widget) {
  if (widget is! Container) return false;
  final decoration = widget.decoration;
  return decoration is BoxDecoration &&
      decoration.shape == BoxShape.circle &&
      decoration.color == AppColors.goldEnd;
});

/// Marqueur « disponible » d'un sort inné : les points pleins `goldEnd` hors
/// points d'emplacements ([SpellSlotDots]).
Finder _usageDotsOutsideSlotDots(WidgetTester tester) {
  final insideSlotDots = find
      .descendant(of: find.byType(SpellSlotDots), matching: _goldDots())
      .evaluate()
      .toSet();
  return find.byElementPredicate(
    (element) =>
        _goldDots().evaluate().contains(element) &&
        !insideSlotDots.contains(element),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ligne d\'un sort inné de niveau >= 1', () {
    testWidgets('disponible : pastille « Inné » collée au nom, point de 9 à '
        'droite avant le chevron, cadenas', (tester) async {
      await _pump(tester, _detail(const [_innate]));

      final badge = find.byKey(const ValueKey('spellOriginBadge'));
      expect(tester.widget<SheetBadge>(badge).label, 'Inné');
      expect(
        tester.getRect(badge).left -
            tester.getRect(find.text('Ténèbres')).right,
        inInclusiveRange(3, 5),
      );

      final dots = _usageDotsOutsideSlotDots(tester);
      expect(dots, findsOneWidget);
      expect(tester.getSize(dots), const Size(9, 9));
      final chevron = tester.getRect(
        inSpellRow('Ténèbres', findSheetGlyph(SheetGlyph.chevron)),
      );
      expect(chevron.left - tester.getRect(dots).right, 6);
      expect(find.text('Épuisé'), findsNothing);
      expect(spellMarkerGlyph(tester, 'Ténèbres'), SheetGlyph.lock);
      expect(spellToggleEnabled(tester, 'Ténèbres'), isNull);
    });

    testWidgets(
      'épuisé : pastille brique « Épuisé » à la place du point, ligne '
      'non atténuée',
      (tester) async {
        await _pump(tester, _detail(const [_innateSpent]));

        expect(find.text('Inné'), findsOneWidget);
        expect(_usageDotsOutsideSlotDots(tester), findsNothing);
        final spent = tester.widget<SheetBadge>(
          find.ancestor(
            of: find.text('Épuisé'),
            matching: find.byType(SheetBadge),
          ),
        );
        expect(spent.variant, SheetBadgeVariant.brick);
        expect(inSpellRow('Ténèbres', find.byType(Opacity)), findsNothing);
        expect(spellMarkerGlyph(tester, 'Ténèbres'), SheetGlyph.lock);
      },
    );

    testWidgets('origine : nom de la race quand la ligne de race est connue, '
        '« Inné » sinon', (tester) async {
      const racial = CharacterSpellEntry(
        id: 30,
        name: 'Lumière',
        level: 0,
        school: 'Évocation',
        status: SpellStatus.innate,
        racialInnate: RacialInnateSpellTraits(),
      );
      String label() => tester
          .widget<SheetBadge>(find.byKey(const ValueKey('spellOriginBadge')))
          .label;

      // Sort mineur compris.
      await _pump(tester, _detail(const [racial], raceName: 'Aasimar'));
      expect(label(), 'Aasimar');
      await _pump(tester, _detail(const [racial]));
      expect(label(), 'Inné');
      // Import XML : sort inné sans ligne de race correspondante.
      await _pump(tester, _detail(const [_innate], raceName: 'Aasimar'));
      expect(label(), 'Inné');
    });

    testWidgets('épuisé : garde sa place alphabétique dans son groupe, entre '
        'les sorts préparés (pas relégué avec les sorts non préparés)', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(const [
          _preparedAfter,
          _unprepared,
          _innateSpent,
          _preparedBefore,
        ]),
      );

      double topOf(String name) => tester.getRect(find.text(name)).top;
      expect(topOf('Aide'), lessThan(topOf('Ténèbres')));
      expect(topOf('Ténèbres'), lessThan(topOf('Zone de vérité')));
      expect(topOf('Zone de vérité'), lessThan(topOf('Silence')));
    });

    testWidgets(
      'sort mineur inné : pastille d\'origine, sans marqueur d\'usage',
      (tester) async {
        await _pump(tester, _detail(const [_innateCantrip]));

        expect(
          inSpellRow('Lumières dansantes', find.text('Inné')),
          findsOneWidget,
        );
        expect(find.text('Épuisé'), findsNothing);
        expect(_usageDotsOutsideSlotDots(tester), findsNothing);
      },
    );

    testWidgets('sort ordinaire : ni pastille d\'origine, ni marqueur', (
      tester,
    ) async {
      await _pump(tester, _detail(const [_preparedBefore]));

      expect(find.byKey(const ValueKey('spellOriginBadge')), findsNothing);
      expect(_usageDotsOutsideSlotDots(tester), findsNothing);
    });

    testWidgets('les points d\'emplacements sont les mêmes que le sort inné '
        'soit disponible ou épuisé', (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      const slots = [CharacterSpellSlot(level: 2, total: 2, used: 1)];

      for (final spell in const [_innate, _innateSpent]) {
        await _pump(tester, _detail([spell], spellSlots: slots));
        expect(
          find.bySemanticsLabel('Niveau 2 : 1 sur 2 emplacements disponibles'),
          findsOneWidget,
        );
      }

      semanticsHandle.dispose();
    });
  });

  group('sémantique', () {
    testWidgets('disponible : marqueur lu une fois', (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      await _pump(tester, _detail(const [_innate]));

      expect(find.bySemanticsLabel(RegExp(_availableLabel)), findsOneWidget);

      semanticsHandle.dispose();
    });

    testWidgets('épuisé : libellé dédié, « Épuisé » non annoncé en double', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      await _pump(tester, _detail(const [_innateSpent]));

      expect(find.bySemanticsLabel(RegExp(_spentLabel)), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(_availableLabel)), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^Épuisé')), findsNothing);

      semanticsHandle.dispose();
    });
  });

  group('filtre de préparation', () {
    for (final spell in const [_innate, _innateSpent]) {
      final state = spell.innateUsesSpent == 0 ? 'disponible' : 'épuisé';

      testWidgets('sort inné $state : présent dans « Tous » et « Préparés », '
          'absent de « Non préparés »', (tester) async {
        await _pump(tester, _detail([spell, _preparedBefore, _unprepared]));

        expect(find.text('Ténèbres'), findsOneWidget);

        await tester.tap(find.text('Préparés'));
        await tester.pumpAndSettle();
        expect(find.text('Ténèbres'), findsOneWidget);
        expect(find.text('Silence'), findsNothing);

        await tester.tap(find.text('Non préparés'));
        await tester.pumpAndSettle();
        expect(find.text('Ténèbres'), findsNothing);
        expect(find.text('Silence'), findsOneWidget);
      });
    }
  });

  group('grandes polices', () {
    const longNamed = CharacterSpellEntry(
      id: 20,
      name: 'Protection contre le mal et le bien et toutes les autres choses',
      level: 2,
      school: 'Abjuration',
      status: SpellStatus.innate,
      description: 'Inflige 8d6 dégâts de feu.',
    );
    const longNamedSpent = CharacterSpellEntry(
      id: 20,
      name: 'Protection contre le mal et le bien et toutes les autres choses',
      level: 2,
      school: 'Abjuration',
      status: SpellStatus.innate,
      description: 'Inflige 8d6 dégâts de feu.',
      innateUsesSpent: 1,
    );

    for (final textScale in [1.0, 1.3, 2.0, 3.0]) {
      for (final spell in const [longNamed, longNamedSpent]) {
        final state = spell.innateUsesSpent == 0 ? 'disponible' : 'épuisé';

        testWidgets('320x568, échelle $textScale, $state, nom très long avec '
            'dé : rien ne déborde, pastilles et dé dans l\'écran', (
          tester,
        ) async {
          _useScreen(tester, const Size(320, 568), textScale);
          await _pump(tester, _detail([spell]));
          await tester.scrollUntilVisible(
            inSpellRow(spell.name, find.text('8d6')),
            100,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);

          for (final finder in [
            find.byKey(const ValueKey('spellOriginBadge')),
            find.text('8d6'),
            if (spell.innateUsesSpent > 0)
              find.text('Épuisé')
            else
              _usageDotsOutsideSlotDots(tester),
          ]) {
            expect(tester.getRect(finder).right, lessThanOrEqualTo(320));
          }
        });
      }
    }

    testWidgets('empilée : le nom garde toutes ses lignes, sans ellipse', (
      tester,
    ) async {
      _useScreen(tester, const Size(320, 1600), 2);
      await _pump(tester, _detail(const [longNamed]));

      final name = tester.widget<Text>(find.text(longNamed.name));
      expect(name.maxLines, isNull);
    });
  });

  group('lancer depuis la ligne', () {
    testWidgets('tap puis « Lancer » : aucun choix d\'emplacement malgré des '
        'emplacements éligibles, lancer sans emplacement', (tester) async {
      final casts = <(CharacterSpellEntry, CharacterSpellSlot?)>[];
      await _pump(
        tester,
        _detail(
          const [_innate],
          spellSlots: const [
            CharacterSpellSlot(level: 2, total: 2, used: 0),
            CharacterSpellSlot(level: 3, total: 1, used: 0),
          ],
        ),
        onCastSpell: (spell, slot) => casts.add((spell, slot)),
      );

      await tester.tap(find.text('Ténèbres'));
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();

      expect(
        find.text("Choisissez le niveau d'emplacement à utiliser."),
        findsNothing,
      );
      // Sort inné à charge limitée : confirmation avant l'appel réel (décision
      // utilisateur du 09/10/2026, voir
      // `cast_innate_spell_confirmation_dialog.dart`).
      expect(find.text('Lancer Ténèbres ?'), findsOneWidget);
      expect(casts, isEmpty);
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();

      expect(casts, [(_innate, null)]);
    });

    testWidgets('tap puis « Lancer », confirmation annulée : aucun appel à '
        'onCastSpell (le bouton "Lancer" du panneau "Infos" ferme déjà ce '
        'dernier avant la confirmation)', (tester) async {
      final casts = <(CharacterSpellEntry, CharacterSpellSlot?)>[];
      await _pump(
        tester,
        _detail(
          const [_innate],
          spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        ),
        onCastSpell: (spell, slot) => casts.add((spell, slot)),
      );

      await tester.tap(find.text('Ténèbres'));
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();
      expect(find.text('Lancer Ténèbres ?'), findsOneWidget);

      await tester.tap(secondarySheetButton('ANNULER'));
      await tester.pumpAndSettle();

      expect(casts, isEmpty);
      expect(find.text('Lancer Ténèbres ?'), findsNothing);
    });

    testWidgets('lecture seule (vue partagée, actionsDisabled) : pastille et '
        'marqueur affichés, le tap ouvre le panneau "Infos" en lecture seule '
        '(sans bouton "Lancer")', (tester) async {
      final casts = <CharacterSpellEntry>[];
      await _pump(
        tester,
        _detail(const [_innateSpent]),
        onCastSpell: (spell, slot) => casts.add(spell),
        actionsDisabled: true,
      );

      expect(find.text('Inné'), findsOneWidget);
      expect(find.text('Épuisé'), findsOneWidget);

      await tester.tap(find.text('Ténèbres'));
      await tester.pumpAndSettle();
      expect(find.text('TÉNÈBRES'), findsOneWidget);
      expect(primarySheetButton('LANCER'), findsNothing);
      expect(casts, isEmpty);
    });
  });

  group('sort à double route (D43, docs/dette-technique.md : inné ET '
      'connu/préparé)', () {
    const dualRoute = CharacterSpellEntry(
      id: 15,
      name: 'Thaumaturgie',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.prepared,
      hasInnateRoute: true,
    );
    const dualRouteUnprepared = CharacterSpellEntry(
      id: 15,
      name: 'Thaumaturgie',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.known,
      hasInnateRoute: true,
    );

    testWidgets('préparé par sa classe : pastille « Inné », usage et rond '
        'doré qui dé-prépare la route ordinaire', (tester) async {
      await _pump(tester, _detail(const [dualRoute]));

      expect(inSpellRow('Thaumaturgie', find.text('Inné')), findsOneWidget);
      expect(_usageDotsOutsideSlotDots(tester), findsOneWidget);
      expect(spellMarkerGlyph(tester, 'Thaumaturgie'), SheetGlyph.bookmark);
      expect(spellToggleEnabled(tester, 'Thaumaturgie'), isTrue);
    });

    testWidgets('non préparé par sa classe : rond pointillé, la route innée ne '
        'dépend pas de la préparation', (tester) async {
      await _pump(tester, _detail(const [dualRouteUnprepared]));

      expect(inSpellRow('Thaumaturgie', find.text('Inné')), findsOneWidget);
      expect(_usageDotsOutsideSlotDots(tester), findsOneWidget);
      expect(
        spellMarkerGlyph(tester, 'Thaumaturgie'),
        SheetGlyph.bookmarkOutline,
      );
      expect(spellToggleEnabled(tester, 'Thaumaturgie'), isTrue);
    });

    testWidgets('tap puis « Lancer (sort inné) » : lance sans emplacement, '
        'sans toucher à la route ordinaire', (tester) async {
      final casts = <(CharacterSpellEntry, CharacterSpellSlot?)>[];
      await _pump(
        tester,
        _detail(
          const [dualRoute],
          spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        ),
        onCastSpell: (spell, slot) => casts.add((spell, slot)),
      );

      await tester.tap(find.text('Thaumaturgie'));
      await tester.pumpAndSettle();
      await tester.tap(
        // `SheetButton` affiche son libellé en majuscules.
        secondarySheetButton('LANCER (SORT INNÉ)'),
      );
      await tester.pumpAndSettle();

      // Confirmation affichée par-dessus le panneau "Infos" encore ouvert
      // (décision utilisateur du 09/10/2026, voir
      // `cast_innate_spell_confirmation_dialog.dart`) : scopée au `Dialog`
      // plutôt qu'à son libellé seul, le panneau "Infos" étant encore
      // ouvert derrière avec son propre bouton principal "LANCER"
      // (ambigu sinon, deux candidats).
      expect(find.text('Lancer Thaumaturgie ?'), findsOneWidget);
      expect(casts, isEmpty);
      final dialog = find.ancestor(
        of: find.text('Lancer Thaumaturgie ?'),
        matching: find.byType(Dialog),
      );
      await tester.tap(
        find.descendant(of: dialog, matching: primarySheetButton('LANCER')),
      );
      await tester.pumpAndSettle();

      expect(casts, [(dualRoute, null)]);
    });
  });

  testWidgets('note d\'aide de la carte de préparation : entrée « Sans '
      'préparation » complétée pour les sorts innés', (tester) async {
    await _pump(tester, _detail(const [_innate, _unprepared]));

    await tester.tap(
      find.byTooltip('Comment fonctionne la préparation des sorts ?'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sans préparation'), findsOneWidget);
    expect(find.text('Toujours disponibles'), findsNothing);
    expect(
      find.textContaining(
        'Un sort inné de niveau 1 ou plus se lance sans emplacement, une '
        'fois par repos long.',
      ),
      findsOneWidget,
    );
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('pastille « Innate » et marqueur en anglais', (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await _pump(tester, _detail(const [_innate]), locale: const Locale('en'));

      expect(find.text('Innate'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(
            'Innate spell, no slot required, 1 use remaining out of 1, '
            'long rest',
          ),
        ),
        findsOneWidget,
      );

      semanticsHandle.dispose();
    });

    testWidgets('marqueur « Spent » en anglais', (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await _pump(
        tester,
        _detail(const [_innateSpent]),
        locale: const Locale('en'),
      );

      expect(find.text('Spent'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Innate spell, spent, available after a long rest'),
        ),
        findsOneWidget,
      );

      semanticsHandle.dispose();
    });
  });

  test('semantic label de disponibilité : forme plurielle (remaining > 1, non '
      'atteignable en pratique — usesPerLongRest vaut toujours 1 — mais '
      'vérifiée directement pour couvrir la forme ICU plural manquante)', () {
    final fr = AppLocalizationsFr();
    final en = AppLocalizationsEn();

    expect(
      fr.characterSpellsSectionInnateAvailableSemanticLabel(1, 1),
      'Sort inné, sans emplacement, 1 utilisation restante sur 1, repos '
      'long',
    );
    expect(
      en.characterSpellsSectionInnateAvailableSemanticLabel(1, 1),
      'Innate spell, no slot required, 1 use remaining out of 1, long '
      'rest',
    );
    // Forme plurielle (jamais atteignable via un vrai widget, voir
    // ci-dessus).
    expect(
      fr.characterSpellsSectionInnateAvailableSemanticLabel(3, 3),
      'Sort inné, sans emplacement, 3 utilisations restantes sur 3, repos '
      'long',
    );
    expect(
      en.characterSpellsSectionInnateAvailableSemanticLabel(3, 3),
      'Innate spell, no slot required, 3 uses remaining out of 3, long '
      'rest',
    );
  });
}
