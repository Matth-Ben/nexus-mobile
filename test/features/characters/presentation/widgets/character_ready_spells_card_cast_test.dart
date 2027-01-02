// Bouton doré « lancer » de la carte « SORTS PRÊTS » (`V3Perso.dc.html:230`,
// ticket Project #7 #420) : présence, états, zones de tap, double appui. Les
// écritures sont vérifiées sur l'écran réel dans
// `character_detail_ready_spells_cast_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_control_surface.dart';
import 'package:personnages/core/widgets/sheet_dialog.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/elyra_detail.dart';
import '../../../../support/sheet_button_finders.dart';
import '../../../../support/spell_row_finders.dart';

typedef _Cast = ({String spell, int? slot});

/// Une pause de plus que celle des boutons dorés après un appui.
const _afterPause = Duration(milliseconds: 700);

const _level1Only = [CharacterSpellSlot(level: 1, total: 4, used: 1)];
const _spent = [
  CharacterSpellSlot(level: 1, total: 4, used: 4),
  CharacterSpellSlot(level: 2, total: 2, used: 2),
];

Finder _button(String name) => inSpellRow(name, find.byType(SheetRoundButton));
final _window = find.byType(SheetWindow);

double _opacity(WidgetTester tester, String name) => tester
    .widget<Opacity>(
      find.descendant(of: _button(name), matching: find.byType(Opacity)).first,
    )
    .opacity;

Future<List<_Cast>> _pump(
  WidgetTester tester, {
  required CharacterDetail detail,
  bool castable = true,
  bool actionsDisabled = false,
  ValueChanged<CharacterSpellEntry>? onTogglePrepared,
  Locale locale = const Locale('fr'),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final casts = <_Cast>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CharacterReadySpellsCard(
              detail: detail,
              onTapManage: () {},
              onCastSpell: castable
                  ? (spell, slot) =>
                        casts.add((spell: spell.name, slot: slot?.level))
                  : null,
              onTogglePrepared: onTogglePrepared,
              actionsDisabled: actionsDisabled,
            ),
          ],
        ),
      ),
    ),
  );
  return casts;
}

/// Sort du Legs fiélon 2024 : un lancer gratuit par repos long, et tout
/// emplacement de son niveau.
const _ray = CharacterSpellEntry(
  id: 90,
  name: 'Rayon empoisonné',
  level: 1,
  school: '',
  status: SpellStatus.innate,
  hasInnateRoute: true,
  racialInnate: RacialInnateSpellTraits(
    castableWithSlot: true,
    fromLineage: true,
    abilityRule: 'int|wis|cha',
    spellcasting: InnateSpellcasting(
      abilityKey: 'cha',
      attackBonus: 5,
      saveDc: 13,
    ),
  ),
);

/// Sort à double route (D43) : préparé par la classe et inné.
const _dual = CharacterSpellEntry(
  id: 91,
  name: 'Lueurs féeriques',
  level: 1,
  school: '',
  status: SpellStatus.prepared,
  hasInnateRoute: true,
  racialInnate: RacialInnateSpellTraits(),
);

/// Sort dont la description ne tient pas dans « Infos ».
final _long = CharacterSpellEntry(
  id: 92,
  name: 'Nuage de brouillard',
  level: 1,
  school: '',
  status: SpellStatus.prepared,
  description: 'Une brume épaisse se répand autour du point choisi. ' * 80,
);

CharacterDetail _tiefling(
  CharacterSpellEntry spell,
  List<CharacterSpellSlot> slots,
) => elyraDetail.copyWith(
  raceId: 9,
  edition: '2024',
  spellSlots: slots,
  spells: [spell],
);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<SheetButton>(button).onPressed != null;

void main() {
  setUpAll(loadAppFonts);

  final oneLevel = elyraDetail.copyWith(spellSlots: _level1Only);

  group('présence et dessin', () {
    testWidgets('un bouton par sort de niveau 1 ou plus, aucun pour un sort '
        'mineur', (tester) async {
      await _pump(tester, detail: elyraDetail);
      for (final name in [
        'Absorption des éléments',
        'Héroïsme',
        'Soins',
        'Arme magique',
      ]) {
        expect(_button(name), findsOneWidget, reason: name);
      }
      for (final name in ['Acide fusant', 'Aspersion empoisonnée']) {
        expect(_button(name), findsNothing, reason: name);
      }
    });

    testWidgets('sans lancer possible (vue partagée) : aucun bouton, « Infos » '
        'en lecture seule', (tester) async {
      await _pump(tester, detail: elyraDetail, castable: false);
      expect(find.byType(SheetRoundButton), findsNothing);

      await tester.tap(find.text('Soins'));
      await tester.pumpAndSettle();
      expect(_window, findsOneWidget);
      expect(primarySheetButton('LANCER'), findsNothing);
    });

    testWidgets('rond de 26 doré, bordure 1,5, baguette de 14, à 6 des dés et '
        'au bord de la ligne', (tester) async {
      await _pump(tester, detail: elyraDetail);
      final button = _button('Absorption des éléments');
      final rect = tester.getRect(button);
      expect(rect.size, const Size.square(26));
      expect(
        rect.left -
            tester
                .getRect(
                  find
                      .ancestor(
                        of: inSpellRow(
                          'Absorption des éléments',
                          find.text('1d6'),
                        ),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .right,
        closeTo(6, 0.01),
      );
      expect(
        rect.right,
        tester.getRect(spellRow('Absorption des éléments')).right,
      );
      final glyph = tester.widget<SheetGlyphIcon>(
        find.descendant(of: button, matching: find.byType(SheetGlyphIcon)),
      );
      expect(
        (glyph.glyph, glyph.size, glyph.color),
        (SheetGlyph.wand, 14, AppColors.woodDark),
      );
      final decoration = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: button, matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .single;
      expect(decoration.gradient, AppColors.primaryButtonGradient);
      expect(
        decoration.border,
        Border.all(color: AppColors.woodLight, width: 1.5),
      );
    });

    testWidgets(
      'lecteur d’écran : « Lancer Soins », bouton à part de la ligne',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, detail: elyraDetail);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Lancer Soins')),
          isSemantics(
            label: 'Lancer Soins',
            isButton: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );

        await _pump(tester, detail: elyraDetail.copyWith(spellSlots: _spent));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Lancer Soins')),
          isSemantics(
            label: 'Lancer Soins',
            isButton: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('anglais', (tester) async {
      await _pump(tester, detail: elyraDetail, locale: const Locale('en'));
      expect(
        tester.widget<SheetRoundButton>(_button('Soins')).semanticLabel,
        'Cast Soins',
      );
    });
  });

  group('lancer', () {
    testWidgets('un seul niveau d’emplacement possible : lancé aussitôt, sans '
        'fenêtre', (tester) async {
      final casts = await _pump(tester, detail: oneLevel);
      await tester.tap(_button('Soins'));
      await tester.pumpAndSettle();
      expect(casts, [(spell: 'Soins', slot: 1)]);
      expect(_window, findsNothing);
    });

    testWidgets('plusieurs niveaux possibles : fenêtre de choix, rien si elle '
        'est annulée', (tester) async {
      final casts = await _pump(tester, detail: elyraDetail);
      await tester.tap(_button('Soins'));
      await tester.pumpAndSettle();
      expect(_window, findsOneWidget);
      expect(casts, isEmpty);

      await tester.tap(secondarySheetButton());
      await tester.pumpAndSettle();
      expect(_window, findsNothing);
      expect(casts, isEmpty);

      // Le bouton répond de nouveau après la fermeture.
      await tester.pump(_afterPause);
      await tester.tap(_button('Soins'));
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();
      expect(casts, [(spell: 'Soins', slot: 1)]);
    });

    testWidgets('magie de pacte : l’emplacement de pacte est dépensé', (
      tester,
    ) async {
      CharacterSpellSlot? spent;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterReadySpellsCard(
                detail: elyraDetail.copyWith(
                  spellSlots: const [],
                  pactSpellSlot: const CharacterSpellSlot(
                    level: 2,
                    total: 2,
                    used: 0,
                    isPact: true,
                  ),
                ),
                onTapManage: () {},
                onCastSpell: (_, slot) => spent = slot,
              ),
            ),
          ),
        ),
      );
      await tester.tap(_button('Soins'));
      await tester.pumpAndSettle();
      expect((spent?.level, spent?.isPact), (2, true));
    });
  });

  group('sort avec un lancer gratuit et une route « emplacement »', () {
    final innateButton = secondarySheetButton('LANCER (SORT INNÉ)');

    for (final (kind, free, spentFree) in [
      ('Legs fiélon 2024', _ray, _ray.copyWithInnateUsesSpent(1)),
      ('double route (D43)', _dual, _dual.copyWithInnateUsesSpent(1)),
    ]) {
      group(kind, () {
        testWidgets('gratuit et emplacement disponibles : ouvre « Infos » et '
            'ses deux boutons, ne dépense rien', (tester) async {
          final casts = await _pump(
            tester,
            detail: _tiefling(free, _level1Only),
          );
          expect(_opacity(tester, free.name), 1);
          await tester.tap(_button(free.name));
          await tester.pumpAndSettle();
          expect(casts, isEmpty);
          expect(_enabled(tester, primarySheetButton('LANCER')), isTrue);
          expect(_enabled(tester, innateButton), isTrue);

          await tester.pump(_afterPause);
          await tester.tap(primarySheetButton('LANCER'));
          await tester.pumpAndSettle();
          expect(casts, [(spell: free.name, slot: 1)]);
        });

        testWidgets('le lancer gratuit se choisit dans « Infos »', (
          tester,
        ) async {
          final casts = await _pump(
            tester,
            detail: _tiefling(free, _level1Only),
          );
          await tester.tap(_button(free.name));
          await tester.pumpAndSettle();
          await tester.pump(_afterPause);
          await tester.tap(innateButton);
          await tester.pumpAndSettle();
          expect(find.byType(SheetDialog), findsOneWidget);
          await tester.tap(primarySheetButton('LANCER').last);
          await tester.pumpAndSettle();
          expect(casts, [(spell: free.name, slot: null)]);
          expect(_window, findsNothing);
        });

        testWidgets('gratuit dépensé : lance avec l’emplacement, sans '
            'fenêtre', (tester) async {
          final casts = await _pump(
            tester,
            detail: _tiefling(spentFree, _level1Only),
          );
          await tester.tap(_button(free.name));
          await tester.pumpAndSettle();
          expect(casts, [(spell: free.name, slot: 1)]);
          expect(_window, findsNothing);
        });

        testWidgets('gratuit dépensé, plusieurs niveaux : fenêtre de choix', (
          tester,
        ) async {
          await _pump(
            tester,
            detail: _tiefling(spentFree, elyraDetail.spellSlots),
          );
          await tester.tap(_button(free.name));
          await tester.pumpAndSettle();
          expect(_window, findsOneWidget);
          expect(innateButton, findsNothing);
        });

        testWidgets('emplacements épuisés, gratuit disponible : pas grisé, '
            'ouvre « Infos » où seul le gratuit répond', (tester) async {
          final casts = await _pump(tester, detail: _tiefling(free, _spent));
          expect(_opacity(tester, free.name), 1);
          await tester.tap(_button(free.name));
          await tester.pumpAndSettle();
          expect(casts, isEmpty);
          expect(_enabled(tester, primarySheetButton('LANCER')), isFalse);
          expect(_enabled(tester, innateButton), isTrue);
        });

        testWidgets('tout épuisé : grisé', (tester) async {
          await _pump(tester, detail: _tiefling(spentFree, _spent));
          expect(
            _opacity(tester, free.name),
            SheetControlSurface.disabledOpacity,
          );
        });
      });
    }

    testWidgets('sans route « emplacement » : inchangé, confirmation puis '
        'usage gratuit', (tester) async {
      final casts = await _pump(tester, detail: _tiefling(_ray, const []));
      expect(
        tester.widget<SheetRoundButton>(_button(_ray.name)).semanticLabel,
        'Lancer Rayon empoisonné',
      );
      await tester.tap(_button(_ray.name));
      await tester.pumpAndSettle();
      expect(find.byType(SheetDialog), findsOneWidget);
      expect(_window, findsNothing);
      expect(casts, isEmpty);

      await tester.pump(_afterPause);
      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();
      expect(casts, [(spell: _ray.name, slot: null)]);
    });

    testWidgets(
      'libellé lu : « Choisir comment lancer », seulement tant que le '
      'gratuit est disponible',
      (tester) async {
        for (final (spell, locale, label) in [
          (_ray, 'fr', 'Choisir comment lancer Rayon empoisonné'),
          (_ray, 'en', 'Choose how to cast Rayon empoisonné'),
          (_ray.copyWithInnateUsesSpent(1), 'fr', 'Lancer Rayon empoisonné'),
        ]) {
          await _pump(
            tester,
            detail: _tiefling(spell, _level1Only),
            locale: Locale(locale),
          );
          expect(
            tester.widget<SheetRoundButton>(_button(spell.name)).semanticLabel,
            label,
          );
        }
      },
    );

    testWidgets('écriture en cours : grisé et inerte', (tester) async {
      await _pump(
        tester,
        detail: _tiefling(_ray, _level1Only),
        actionsDisabled: true,
      );
      expect(_opacity(tester, _ray.name), SheetControlSurface.disabledOpacity);
      await tester.tap(_button(_ray.name));
      await tester.pumpAndSettle();
      expect(_window, findsNothing);
    });
  });

  group('double appui : un seul lancer', () {
    for (final gap in [0, 16, 100, 300, 550]) {
      testWidgets('second appui après $gap ms', (tester) async {
        final casts = await _pump(tester, detail: oneLevel);
        final center = tester.getCenter(_button('Soins'));
        await tester.tapAt(center);
        if (gap > 0) await tester.pump(Duration(milliseconds: gap));
        await tester.tapAt(center);
        await tester.pumpAndSettle();
        expect(casts, hasLength(1));
        expect(_window, findsNothing);
      });
    }

    testWidgets('sur deux sorts différents dans la même image', (tester) async {
      final casts = await _pump(tester, detail: oneLevel);
      await tester.tap(_button('Soins'));
      await tester.tap(_button('Héroïsme'));
      await tester.pumpAndSettle();
      expect(casts, [(spell: 'Soins', slot: 1)]);
    });

    testWidgets('pause finie : un nouvel appui lance de nouveau', (
      tester,
    ) async {
      final casts = await _pump(tester, detail: oneLevel);
      await tester.tap(_button('Soins'));
      // Le bouton garde son dessin pendant la pause.
      await tester.pump();
      expect(_opacity(tester, 'Soins'), 1);
      await tester.pump(_afterPause);
      await tester.tap(_button('Soins'));
      await tester.pumpAndSettle();
      expect(casts, hasLength(2));
    });

    testWidgets('sort à plusieurs niveaux : une seule fenêtre', (tester) async {
      await _pump(tester, detail: elyraDetail);
      final center = tester.getCenter(_button('Soins'));
      await tester.tapAt(center);
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(_window, findsOneWidget);
    });

    for (final (label, detail, spell) in [
      ('« Infos »', _tiefling(_ray, _level1Only), _ray.name),
      ('choix de l’emplacement', elyraDetail, 'Soins'),
    ]) {
      testWidgets('fenêtre qui s’ouvre ($label) : le second appui ne touche '
          'aucun de ses boutons et ne la referme pas', (tester) async {
        // Places des cibles une fois la fenêtre ouverte.
        await _pump(tester, detail: detail);
        final gold = tester.getCenter(_button(spell));
        await tester.tapAt(gold);
        await tester.pumpAndSettle();
        final targets = [
          gold,
          const Offset(4, 4),
          for (final button in find.byType(SheetButton).evaluate())
            tester.getCenter(find.byElementPredicate((e) => e == button)),
        ];
        expect(targets, hasLength(4));
        await tester.pumpWidget(const SizedBox());

        for (final target in targets) {
          for (final gap in [16, 100, 200, 300, 500]) {
            final casts = await _pump(tester, detail: detail);
            await tester.tapAt(gold);
            // La fenêtre se construit à l'image suivante, puis s'anime.
            await tester.pump();
            await tester.pump(Duration(milliseconds: gap));
            await tester.tapAt(target);
            await tester.pumpAndSettle();
            final reason = '$target, $gap ms';
            expect(casts, isEmpty, reason: reason);
            expect(_window, findsOneWidget, reason: reason);
            expect(find.byType(SheetDialog), findsNothing, reason: reason);
            await tester.pumpWidget(const SizedBox());
            expect(tester.takeException(), isNull);
          }
        }
      });
    }

    for (final (label, detail, spell) in [
      ('« Infos »', _tiefling(_ray, _level1Only), _ray.name),
      ('choix de l’emplacement', elyraDetail, 'Soins'),
    ]) {
      testWidgets('retour système sous le voile ($label) : la fenêtre se '
          'ferme, rien n’est lancé, la page répond de nouveau', (tester) async {
        final casts = await _pump(tester, detail: detail);
        await tester.tap(_button(spell));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(_window, findsNothing);
        expect(casts, isEmpty);

        await tester.pump(_afterPause);
        // Toute la page, pas seulement les boutons dorés.
        await tester.tap(find.text(spell));
        await tester.pumpAndSettle();
        expect(_window, findsOneWidget);
        expect(casts, isEmpty);
      });
    }

    group('appui sur la ligne', () {
      final row = find.text('Soins');
      final unprepare = find.text('Ne plus préparer');

      testWidgets('le second appui ne touche ni « Lancer », ni « Ne plus '
          'préparer », et ne referme pas « Infos »', (tester) async {
        // Places des cibles une fois la fenêtre ouverte.
        await _pump(tester, detail: oneLevel);
        final first = tester.getCenter(row);
        await tester.tapAt(first);
        await tester.pumpAndSettle();
        final targets = {
          'la ligne': first,
          'le fond': const Offset(4, 4),
          '« Ne plus préparer »': tester.getCenter(unprepare),
          '« Lancer »': tester.getCenter(primarySheetButton('LANCER')),
        };
        await tester.pumpWidget(const SizedBox());

        for (final MapEntry(key: label, value: target) in targets.entries) {
          for (final gap in [0, 16, 80, 150, 200, 300, 500, 580]) {
            final toggled = <String>[];
            final casts = await _pump(
              tester,
              detail: oneLevel,
              onTogglePrepared: (spell) => toggled.add(spell.name),
            );
            await tester.tapAt(first);
            if (gap > 0) {
              // La fenêtre se construit à l'image suivante, puis s'anime.
              await tester.pump();
              await tester.pump(Duration(milliseconds: gap));
            }
            await tester.tapAt(target);
            await tester.pumpAndSettle();
            final reason = '$label, $gap ms';
            expect(casts, isEmpty, reason: reason);
            expect(toggled, isEmpty, reason: reason);
            expect(_window, findsOneWidget, reason: reason);
            await tester.pumpWidget(const SizedBox());
            expect(tester.takeException(), isNull);
          }
        }
      });

      testWidgets('rafale : aucun appui ne passe, même après 600 ms ; un appui '
          'posé ensuite répond', (tester) async {
        final toggled = <String>[];
        final casts = await _pump(
          tester,
          detail: oneLevel,
          onTogglePrepared: (spell) => toggled.add(spell.name),
        );
        await tester.tap(row);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final cast = tester.getCenter(primarySheetButton('LANCER'));
        for (var i = 0; i < 6; i++) {
          await tester.tapAt(cast);
          await tester.pump(const Duration(milliseconds: 150));
        }
        await tester.pumpAndSettle();
        expect(casts, isEmpty);
        expect(_window, findsOneWidget);

        await tester.pump(_afterPause);
        await tester.tap(unprepare);
        await tester.pumpAndSettle();
        expect(toggled, ['Soins']);
      });

      testWidgets('glissements rapprochés dès l’ouverture : « Infos » finit '
          'par défiler, sans rien lancer', (tester) async {
        final casts = await _pump(
          tester,
          detail: _tiefling(_long, _level1Only),
        );
        await tester.tap(find.text(_long.name));
        await tester.pump();
        final position = tester
            .stateList<ScrollableState>(
              find.descendant(of: _window, matching: find.byType(Scrollable)),
            )
            .map((state) => state.position)
            .singleWhere((position) => position.maxScrollExtent > 0);

        // Un geste toutes les 400 ms, dont 100 de glissement.
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 300));
          // Pendant la pause, le voile retient encore le geste.
          expect(position.pixels, i < 2 ? 0 : greaterThan(0), reason: '$i');
          final gesture = await tester.startGesture(const Offset(195, 500));
          for (var step = 0; step < 5; step++) {
            await tester.pump(const Duration(milliseconds: 20));
            await gesture.moveBy(const Offset(0, -30));
          }
          await gesture.up();
        }
        await tester.pumpAndSettle();
        expect(casts, isEmpty);
        expect(_window, findsOneWidget);
      });

      testWidgets('retour système sous le voile : « Infos » se ferme et la '
          'page répond aussitôt', (tester) async {
        final casts = await _pump(tester, detail: oneLevel);
        await tester.tap(row);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(_window, findsNothing);

        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(_window, findsOneWidget);
        expect(casts, isEmpty);
      });
    });

    testWidgets('fenêtre et page retirées ensemble : le voile part aussi', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  taps++;
                  Navigator.of(context).push(
                    PageRouteBuilder<void>(
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                      pageBuilder: (_, _, _) => Scaffold(
                        body: SingleChildScrollView(
                          child: CharacterReadySpellsCard(
                            detail: oneLevel,
                            onTapManage: () {},
                            onCastSpell: (_, _) => fail('rien à lancer'),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      final navigator = Navigator.of(tester.element(find.text('Soins')));
      await tester.tap(find.text('Soins'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      navigator.popUntil((route) => route.isFirst);
      await tester.pumpAndSettle();
      expect(find.byType(CharacterReadySpellsCard), findsNothing);

      await tester.tap(find.text('ouvrir'));
      expect(taps, 2);
    });

    testWidgets('page fermée sous le voile : il part avec elle', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  taps++;
                  Navigator.of(context).push(
                    // Sans transition : la page part avant la fin de la pause.
                    PageRouteBuilder<void>(
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                      pageBuilder: (_, _, _) => Scaffold(
                        body: SingleChildScrollView(
                          child: CharacterReadySpellsCard(
                            detail: elyraDetail,
                            onTapManage: () {},
                            onCastSpell: (_, _) => fail('rien à lancer'),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Soins'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // La fenêtre, puis la page.
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CharacterReadySpellsCard), findsNothing);

      await tester.tap(find.text('ouvrir'));
      expect(taps, 2);
    });

    testWidgets('sur « Lancer » d’une fenêtre : le second appui, qui tombe sur '
        'la page quand elle se ferme, ne lance rien', (tester) async {
      for (final gap in [0, 16, 100, 200, 300, 500]) {
        final casts = await _pump(tester, detail: elyraDetail);
        final behind = tester.getCenter(_button('Absorption des éléments'));
        await tester.tap(_button('Soins'));
        await tester.pumpAndSettle();
        // Le temps de choisir, plus long que la pause du premier appui.
        await tester.pump(_afterPause);
        await tester.tap(primarySheetButton('LANCER'));
        if (gap > 0) await tester.pump(Duration(milliseconds: gap));
        await tester.tapAt(behind);
        await tester.pumpAndSettle();
        expect(casts, [(spell: 'Soins', slot: 1)], reason: '$gap ms');
        expect(_window, findsNothing, reason: '$gap ms');
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('zones de tap', () {
    testWidgets('44 autour du bouton : lance, sans ouvrir la ligne ; au-delà, '
        'la ligne répond', (tester) async {
      final casts = await _pump(tester, detail: oneLevel);
      final center = tester.getCenter(_button('Soins'));
      for (final offset in const [
        Offset.zero,
        Offset(-21, 0),
        Offset(21, 0),
        Offset(0, -17),
        Offset(0, 17),
      ]) {
        casts.clear();
        await tester.tapAt(center + offset);
        await tester.pumpAndSettle();
        expect(casts, [(spell: 'Soins', slot: 1)], reason: '$offset');
        expect(_window, findsNothing, reason: '$offset');
        await tester.pump(_afterPause);
      }

      casts.clear();
      await tester.tapAt(center + const Offset(-23, 0));
      await tester.pumpAndSettle();
      expect(casts, isEmpty);
      expect(_window, findsOneWidget);
    });

    testWidgets('le long de la colonne des boutons : toujours un lancer, '
        'jamais une fenêtre', (tester) async {
      final casts = await _pump(tester, detail: oneLevel);
      final x = tester.getCenter(_button('Soins')).dx;
      // « Arme magique » n'a pas d'emplacement ici : hors du parcours.
      final top = tester.getRect(_button('Absorption des éléments')).top - 9;
      final bottom = tester.getRect(_button('Soins')).bottom + 5;
      final cast = <String>{};
      for (var y = top + 0.5; y < bottom; y += 2.5) {
        casts.clear();
        await tester.tapAt(Offset(x, y));
        await tester.pumpAndSettle();
        expect(casts, hasLength(1), reason: 'à $y');
        expect(_window, findsNothing, reason: 'à $y');
        cast.add(casts.single.spell);
        await tester.pump(_afterPause);
      }
      expect(cast, {'Absorption des éléments', 'Héroïsme', 'Soins'});
    });

    testWidgets('toucher le texte, le rond ou les dés ouvre « Infos » et ne '
        'lance rien', (tester) async {
      final casts = await _pump(tester, detail: oneLevel);
      const name = 'Absorption des éléments';
      for (final target in [
        find.text(name),
        inSpellRow(name, find.text('1')),
        inSpellRow(name, find.text('Réaction')),
        inSpellRow(name, find.text('1d6')),
      ]) {
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(_window, findsOneWidget, reason: '$target');
        expect(casts, isEmpty);
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(_window, findsNothing);
      }
    });
  });

  group('plus d’emplacement', () {
    testWidgets(
      'grisé à 0,6 ; le toucher, zone de 44 comprise, ouvre « Infos » '
      'qui dit la raison',
      (tester) async {
        final casts = await _pump(
          tester,
          detail: elyraDetail.copyWith(spellSlots: _spent),
        );
        expect(_opacity(tester, 'Soins'), SheetControlSurface.disabledOpacity);
        final center = tester.getCenter(_button('Soins'));
        for (final offset in const [Offset.zero, Offset(-20, 0)]) {
          await tester.tapAt(center + offset);
          await tester.pumpAndSettle();
          expect(_window, findsOneWidget, reason: '$offset');
          expect(
            find.descendant(of: _window, matching: find.text('SOINS')),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: _window,
              matching: find.textContaining('emplacement'),
            ),
            findsWidgets,
          );
          expect(casts, isEmpty);
          await tester.tapAt(const Offset(4, 4));
          await tester.pumpAndSettle();
          await tester.pump(_afterPause);
        }
      },
    );

    testWidgets('seul le sort sans emplacement de son niveau est grisé', (
      tester,
    ) async {
      await _pump(tester, detail: oneLevel);
      expect(_opacity(tester, 'Soins'), 1);
      expect(
        _opacity(tester, 'Arme magique'),
        SheetControlSurface.disabledOpacity,
      );
    });
  });

  for (final (label, detail) in [
    ('', elyraDetail),
    (', plus d’emplacement', elyraDetail.copyWith(spellSlots: _spent)),
  ]) {
    testWidgets('écriture en cours$label : boutons grisés qui prennent le '
        'toucher, « Infos » en lecture seule par la ligne', (tester) async {
      final casts = await _pump(tester, detail: detail, actionsDisabled: true);
      expect(_opacity(tester, 'Soins'), SheetControlSurface.disabledOpacity);
      final center = tester.getCenter(_button('Soins'));
      for (final offset in const [Offset.zero, Offset(-20, 0), Offset(0, 16)]) {
        await tester.tapAt(center + offset);
        await tester.pumpAndSettle();
        expect(casts, isEmpty);
        expect(_window, findsNothing, reason: '$offset');
      }

      await tester.tap(find.text('Soins'));
      await tester.pumpAndSettle();
      expect(_window, findsOneWidget);
      expect(primarySheetButton('LANCER'), findsNothing);
    });
  }
}
