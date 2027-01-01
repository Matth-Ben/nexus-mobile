// Bouton doré « lancer » de la carte « SORTS PRÊTS » (`V3Perso.dc.html:230`,
// ticket Project #7 #420) : présence, états, zones de tap, double appui. Les
// écritures sont vérifiées sur l'écran réel dans
// `character_detail_ready_spells_cast_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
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
              actionsDisabled: actionsDisabled,
            ),
          ],
        ),
      ),
    ),
  );
  return casts;
}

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

    testWidgets('sort du legs sans emplacement de son niveau : confirmation, '
        'puis l’usage gratuit', (tester) async {
      const ray = CharacterSpellEntry(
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
      final casts = await _pump(
        tester,
        detail: elyraDetail.copyWith(
          raceId: 9,
          edition: '2024',
          spellSlots: const [],
          spells: const [ray],
        ),
      );
      await tester.tap(_button('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(find.byType(SheetDialog), findsOneWidget);
      expect(casts, isEmpty);

      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();
      expect(casts, [(spell: 'Rayon empoisonné', slot: null)]);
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
