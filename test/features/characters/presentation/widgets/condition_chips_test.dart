// Zone d'état et pastilles de conditions (P6) : règles T1, T2, T8, T9 et T11
// de la spec de la direction artistique.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/pixel_icon.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/presentation/widgets/condition_chips.dart';
import 'package:personnages/features/characters/presentation/widgets/condition_texts.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/l10n/app_localizations_en.dart';
import 'package:personnages/l10n/app_localizations_fr.dart';

import '../../../../support/sheet_glyph_finders.dart';
import '../../../../support/tap_zone.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
  Locale locale = const Locale('fr'),
  Size surface = const Size(360, 800),
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      home: Scaffold(
        body: Padding(
          // Largeur utile d'une carte de la fiche à 360 dp : 360 - 2 x 22
          // (marge de page) - 2 x 16 (padding de carte).
          padding: const EdgeInsets.all(38),
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
}

const _five = [
  ConditionType.blinded,
  ConditionType.poisoned,
  ConditionType.prone,
  ConditionType.stunned,
  ConditionType.unconscious,
];

void main() {
  group('T1 : aucune condition', () {
    testWidgets('aucune pastille, un seul bouton discret >= 44, sans titre', (
      tester,
    ) async {
      await _pump(tester, ConditionsZone(conditions: const [], onEdit: () {}));
      expect(find.byType(ConditionChip), findsNothing);
      expect(find.byType(PixelIcon), findsNothing);
      expect(find.text('État'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byType(TextButton), findsOneWidget);
      expect(
        tester.getSize(find.byType(TextButton)).height,
        greaterThanOrEqualTo(44),
      );
      expect(find.textContaining('ÉTAT'), findsNothing);
    });

    testWidgets('tap sur le bouton appelle onEdit', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        ConditionsZone(conditions: const [], onEdit: () => taps++),
      );
      await tester.tap(find.text('État'));
      expect(taps, 1);
    });

    testWidgets('lecture seule : rien du tout (hauteur nulle)', (tester) async {
      await _pump(tester, const ConditionsZone(conditions: []));
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(ConditionChip), findsNothing);
      expect(tester.getSize(find.byType(ConditionsZone)), Size.zero);
    });
  });

  group('T2 : pastilles et plafond « +N »', () {
    for (final count in [1, 2, 3]) {
      testWidgets('$count condition(s) : $count pastille(s), pas de « +N »', (
        tester,
      ) async {
        await _pump(
          tester,
          ConditionsZone(
            conditions: _five.take(count).toList(),
            onEdit: () {},
            maxFullChips: 3,
          ),
        );
        expect(find.byType(ConditionChip), findsNWidgets(count));
        expect(find.textContaining('+'), findsNothing);
        expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      });
    }

    testWidgets('5 conditions à 360 dp : 3 pastilles + « +2 »', (tester) async {
      await _pump(
        tester,
        ConditionsZone(conditions: _five, onEdit: () {}, maxFullChips: 3),
      );
      expect(find.byType(ConditionChip), findsNWidgets(3));
      expect(find.text('+2'), findsOneWidget);
      // Ordre alphabétique FR : les trois premières restent visibles, les
      // deux dernières (Étourdi, Inconscient) sont masquées par « +2 ».
      expect(find.text('À terre'), findsOneWidget);
      expect(find.text('Aveuglé'), findsOneWidget);
      expect(find.text('Empoisonné'), findsOneWidget);
      expect(find.text('Étourdi'), findsNothing);
      expect(find.text('Inconscient'), findsNothing);
    });

    testWidgets('carte membre MJ (max 2) : 2 pastilles + « +N »', (
      tester,
    ) async {
      await _pump(
        tester,
        const ConditionsZone(conditions: _five, maxFullChips: 2, compact: true),
      );
      expect(find.byType(ConditionChip), findsNWidgets(2));
      expect(find.text('+3'), findsOneWidget);
    });

    testWidgets('grande police : pas de plafond, tout passe à la ligne', (
      tester,
    ) async {
      await _pump(
        tester,
        ConditionsZone(conditions: _five, onEdit: () {}, maxFullChips: 3),
        scale: 2,
      );
      expect(find.byType(ConditionChip), findsNWidgets(5));
      expect(find.textContaining('+'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tap sur une pastille, sur « +N » ou sur le bouton ouvre le '
        'sélecteur (onEdit)', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        ConditionsZone(
          conditions: _five,
          onEdit: () => taps++,
          maxFullChips: 3,
        ),
      );
      await tester.tap(find.text('Aveuglé'));
      await tester.tap(find.text('+2'));
      await tester.tap(find.byIcon(Icons.edit_outlined));
      expect(taps, 3);
    });

    testWidgets('pastille éditable : zone de tap >= 44, hauteur visuelle 28', (
      tester,
    ) async {
      await _pump(
        tester,
        ConditionsZone(
          conditions: const [ConditionType.blinded],
          onEdit: () {},
        ),
      );
      expect(
        tester.getSize(find.byType(InkWell).first).height,
        greaterThanOrEqualTo(44),
      );
      final visual = find.descendant(
        of: find.byType(InkWell).first,
        matching: find.byType(Container),
      );
      expect(tester.getSize(visual.first).height, 28);
      expect(tester.getSize(find.byType(IconButton)), const Size(44, 44));
    });

    testWidgets('lecture seule : aucune zone de tap, hauteur compacte 24', (
      tester,
    ) async {
      await _pump(
        tester,
        const ConditionsZone(
          conditions: [ConditionType.blinded],
          compact: true,
        ),
      );
      expect(find.byType(InkWell), findsNothing);
      expect(find.byType(IconButton), findsNothing);
      final visual = find.descendant(
        of: find.byType(ConditionChip),
        matching: find.byType(Container),
      );
      expect(tester.getSize(visual.first).height, 24);
    });
  });

  // V3-4 : le crayon d'édition ne doit jamais tomber seul sur une 2e ligne
  // (3 pastilles à 411 dp) ; il reste aligné en fin de 1re ligne, cible 44.
  group('V3-4 : bouton d’édition en fin de 1re ligne', () {
    for (final entry in {
      'x1,0 sur 411 dp': (1.0, 411.0),
      'x1,3 sur 411 dp': (1.3, 411.0),
      'x2,0 sur 320 dp': (2.0, 320.0),
    }.entries) {
      testWidgets('3 pastilles, ${entry.key}', (tester) async {
        final (scale, width) = entry.value;
        await _pump(
          tester,
          ConditionsZone(
            conditions: const [
              ConditionType.blinded,
              ConditionType.poisoned,
              ConditionType.prone,
            ],
            onEdit: () {},
          ),
          scale: scale,
          surface: Size(width, 800),
        );
        expect(tester.takeException(), isNull);
        final zone = tester.getRect(find.byType(ConditionsZone));
        final edit = tester.getRect(find.byType(IconButton));
        expect(edit.width, greaterThanOrEqualTo(44));
        expect(edit.height, greaterThanOrEqualTo(44));
        // 1re ligne : le bouton est en haut de la zone, collé à droite.
        expect(edit.top, zone.top);
        expect(edit.right, zone.right);
        // Aucune pastille ne passe sous le bord gauche du bouton sur sa ligne.
        for (final r
            in find
                .byType(ConditionChip)
                .evaluate()
                .map((e) => tester.getRect(find.byWidget(e.widget)))) {
          if (r.top < edit.bottom) {
            expect(r.right, lessThanOrEqualTo(edit.left));
          }
        }
      });
    }
  });

  group('T8 : police x2,0 sur 360 dp', () {
    testWidgets('les 14 pastilles ne débordent pas, aucun texte sous 11 px', (
      tester,
    ) async {
      await _pump(
        tester,
        ConditionsZone(
          conditions: ConditionType.values,
          onEdit: () {},
          maxFullChips: 3,
        ),
        scale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(ConditionChip), findsNWidgets(14));
      final paragraphs = tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(ConditionsZone),
          matching: find.byType(RichText),
        ),
      );
      for (final paragraph in paragraphs) {
        final size = paragraph.text.style?.fontSize ?? 14;
        expect(paragraph.textScaler.scale(size), greaterThanOrEqualTo(11));
      }
    });

    testWidgets('mode « + État » à x2,0 : aucun débordement', (tester) async {
      await _pump(
        tester,
        ConditionsZone(conditions: const [], onEdit: () {}),
        scale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('T9 : textes FR/EN, tokens', () {
    const frLabels = {
      ConditionType.blinded: 'Aveuglé',
      ConditionType.charmed: 'Charmé',
      ConditionType.deafened: 'Assourdi',
      ConditionType.frightened: 'Effrayé',
      ConditionType.grappled: 'Agrippé',
      ConditionType.incapacitated: 'Neutralisé',
      ConditionType.invisible: 'Invisible',
      ConditionType.paralyzed: 'Paralysé',
      ConditionType.petrified: 'Pétrifié',
      ConditionType.poisoned: 'Empoisonné',
      ConditionType.prone: 'À terre',
      ConditionType.restrained: 'Entravé',
      ConditionType.stunned: 'Étourdi',
      ConditionType.unconscious: 'Inconscient',
    };
    const enLabels = {
      ConditionType.blinded: 'Blinded',
      ConditionType.charmed: 'Charmed',
      ConditionType.deafened: 'Deafened',
      ConditionType.frightened: 'Frightened',
      ConditionType.grappled: 'Grappled',
      ConditionType.incapacitated: 'Incapacitated',
      ConditionType.invisible: 'Invisible',
      ConditionType.paralyzed: 'Paralyzed',
      ConditionType.petrified: 'Petrified',
      ConditionType.poisoned: 'Poisoned',
      ConditionType.prone: 'Prone',
      ConditionType.restrained: 'Restrained',
      ConditionType.stunned: 'Stunned',
      ConditionType.unconscious: 'Unconscious',
    };

    test(
      'libellés FR et EN attendus, règles non vides, FR <= 90 caractères',
      () {
        final fr = AppLocalizationsFr();
        final en = AppLocalizationsEn();
        for (final type in ConditionType.values) {
          expect(type.label(fr), frLabels[type], reason: type.name);
          expect(type.label(en), enLabels[type], reason: type.name);
          expect(type.rule(fr).trim(), isNotEmpty, reason: type.name);
          expect(type.rule(en).trim(), isNotEmpty, reason: type.name);
          expect(
            type.rule(fr).length,
            lessThanOrEqualTo(90),
            reason: type.name,
          );
          expect(type.rule(fr), isNot(type.rule(en)), reason: type.name);
        }
      },
    );

    test(
      'ordre alphabétique FR (accents et casse ignorés), pas sur la clé',
      () {
        final sorted = sortConditionsForDisplay(
          ConditionType.values,
          AppLocalizationsFr(),
        ).map((c) => c.label(AppLocalizationsFr())).toList();
        expect(sorted, [
          'À terre',
          'Agrippé',
          'Assourdi',
          'Aveuglé',
          'Charmé',
          'Effrayé',
          'Empoisonné',
          'Entravé',
          'Étourdi',
          'Inconscient',
          'Invisible',
          'Neutralisé',
          'Paralysé',
          'Pétrifié',
        ]);
      },
    );

    test('ordre alphabétique EN', () {
      final en = AppLocalizationsEn();
      final sorted = sortConditionsForDisplay(
        ConditionType.values,
        en,
      ).map((c) => c.label(en)).toList();
      expect(sorted, [
        'Blinded',
        'Charmed',
        'Deafened',
        'Frightened',
        'Grappled',
        'Incapacitated',
        'Invisible',
        'Paralyzed',
        'Petrified',
        'Poisoned',
        'Prone',
        'Restrained',
        'Stunned',
        'Unconscious',
      ]);
    });

    testWidgets('pastille en anglais : libellé EN', (tester) async {
      await _pump(
        tester,
        const ConditionChip(condition: ConditionType.prone),
        locale: const Locale('en'),
      );
      expect(find.text('Prone'), findsOneWidget);
    });

    testWidgets('couleurs de la pastille : uniquement des tokens', (
      tester,
    ) async {
      await _pump(
        tester,
        const ConditionChip(condition: ConditionType.charmed),
      );
      final decoration =
          tester
                  .widget<Container>(
                    find
                        .descendant(
                          of: find.byType(ConditionChip),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.color, AppColors.parchmentCardAlt);
      expect((decoration.border! as Border).top.color, AppColors.accentBrick);
      expect((decoration.border! as Border).top.width, 1);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(PixelIcon),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as PixelIconPainter;
      expect(painter.color, AppColors.accentBrick);
      final text = tester.widget<Text>(find.text('Charmé'));
      expect(text.style!.color, AppColors.textPrimary);
    });

    test('contraste accent.brick sur parchment.card-alt >= 3:1', () {
      double lum(Color c) => c.computeLuminance();
      final a = lum(AppColors.parchmentCardAlt);
      final b = lum(AppColors.accentBrick);
      expect((a + 0.05) / (b + 0.05), greaterThanOrEqualTo(3));
    });
  });

  group('T11 : Semantics', () {
    testWidgets('zone, pastille (bouton), « +N » et boutons', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        ConditionsZone(conditions: _five, onEdit: () {}, maxFullChips: 3),
      );

      // Zone : liste de tous les noms, ordre alphabétique.
      expect(
        find.bySemanticsLabel(
          'États actifs : À terre, Aveuglé, Empoisonné, Étourdi, Inconscient',
        ),
        findsOneWidget,
      );
      // Pastille : « Libellé : règle », bouton.
      final chip = tester.getSemantics(
        find.bySemanticsLabel(
          'Aveuglé : Ne voit pas ; ses attaques ont le désavantage, celles '
          "contre lui l'avantage.",
        ),
      );
      expect(chip.flagsCollection.isButton, isTrue);
      // « +N » : liste les noms masqués.
      expect(
        find.bySemanticsLabel('2 autres états : Étourdi, Inconscient'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Modifier les états'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('bouton « Ajouter un état » quand aucune condition', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, ConditionsZone(conditions: const [], onEdit: () {}));
      final node = tester.getSemantics(
        find.bySemanticsLabel('Ajouter un état'),
      );
      expect(node.flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('lecture seule : pastille sans rôle de bouton', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const ConditionsZone(conditions: [ConditionType.blinded]),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Aveuglé :')),
      );
      expect(node.flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('V3-5 : onTapMore rend « +N » seul tappable (lecture seule)', (
      tester,
    ) async {
      var more = 0;
      await _pump(
        tester,
        ConditionsZone(
          conditions: _five,
          maxFullChips: 2,
          onTapMore: () => more++,
        ),
      );
      expect(find.byType(InkWell), findsOneWidget);
      await tester.tap(find.text('Aveuglé'));
      expect(more, 0);
      await tester.tap(find.text('+3'));
      expect(more, 1);
    });

    testWidgets('V3-5 : sans onTapMore ni onEdit, « +N » n’est pas un bouton', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const ConditionsZone(conditions: _five, maxFullChips: 2),
      );
      expect(find.byType(InkWell), findsNothing);
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^3 autres états')),
      );
      expect(node.flagsCollection.isButton, isFalse);
      expect(node.hint, isEmpty);
      handle.dispose();
    });

    testWidgets('V3-5 : onTapMore prime sur onEdit pour « +N » seulement', (
      tester,
    ) async {
      var more = 0;
      var edit = 0;
      await _pump(
        tester,
        ConditionsZone(
          conditions: _five,
          maxFullChips: 3,
          onEdit: () => edit++,
          onTapMore: () => more++,
        ),
      );
      await tester.tap(find.text('+2'));
      expect(more, 1);
      expect(edit, 0);
      await tester.tap(find.text('Aveuglé'));
      expect(edit, 1);
      expect(more, 1);
    });

    testWidgets('PixelIcon exclu de l arbre sémantique', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const ConditionChip(condition: ConditionType.blinded),
      );
      expect(
        find.descendant(
          of: find.byType(PixelIcon),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  // `ConditionsScrollStrip` — ticket Project #7 #340 (composite radial de
  // l'onglet "Personnage") : ligne unique défilante, jamais de pastille
  // "+N" (contrairement à `ConditionsZone`, rendu inchangé ci-dessus pour
  // ses autres appelants). Depuis le ticket Project #7 #358 : plus rien
  // (ni pastille ni texte "+ État") sans condition, et chevron conditionnel
  // (uniquement en cas de débordement réel), voir le groupe dédié plus bas.
  group('ConditionsScrollStrip', () {
    testWidgets('sans condition ni onTap : aucune zone (taille nulle)', (
      tester,
    ) async {
      await _pump(tester, const ConditionsScrollStrip(conditions: []));
      expect(find.byType(ConditionsScrollStrip), findsOneWidget);
      expect(tester.getSize(find.byType(ConditionsScrollStrip)), Size.zero);
    });

    testWidgets(
      'sans condition, éditable : toujours rien du tout (ticket #358, '
      'point 4 — `ConditionsAddSquareButton`, sibling séparé, porte seul '
      "l'affordance d'ajout, évite le doublon \"+ État\"/\"+\")",
      (tester) async {
        await _pump(
          tester,
          ConditionsScrollStrip(conditions: const [], onTap: () {}),
        );
        await tester.pumpAndSettle();
        expect(find.text('État'), findsNothing);
        expect(findSheetGlyph(SheetGlyph.chevron), findsNothing);
        expect(tester.getSize(find.byType(ConditionsScrollStrip)), Size.zero);
      },
    );

    testWidgets(
      'conditions présentes, jamais de pastille "+N" (toutes défilent)',
      (tester) async {
        await _pump(
          tester,
          ConditionsScrollStrip(conditions: _five, onTap: () {}),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ConditionDotChip), findsNWidgets(_five.length));
        expect(find.textContaining('+'), findsNothing);
      },
    );

    testWidgets('tap n\'importe où sur la ligne ouvre la feuille (un seul '
        'geste)', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        ConditionsScrollStrip(
          conditions: const [ConditionType.blinded],
          onTap: () => taps++,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ConditionDotChip));
      expect(taps, 1);
    });

    testWidgets('lecture seule (onTap null) : pastilles visibles, sans '
        'chevron ni tap', (tester) async {
      await _pump(
        tester,
        const ConditionsScrollStrip(conditions: [ConditionType.poisoned]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ConditionDotChip), findsOneWidget);
      expect(findSheetGlyph(SheetGlyph.chevron), findsNothing);
    });

    testWidgets('éditable : zone de toucher de 44 pour 30 de dessin', (
      tester,
    ) async {
      await _pump(
        tester,
        TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ConditionsScrollStrip(
              conditions: const [ConditionType.blinded],
              onTap: () {},
            ),
          ),
        ),
      );
      final strip = tester.getRect(find.byType(ConditionsScrollStrip));
      expect(strip.height, 30);
      final extender = tester.renderObject<RenderTapTargetExtender>(
        find.byType(TapTargetExtender),
      );
      expect(extender.extendedRect.height, 44);
    });

    testWidgets('pastilles séparées de 6, la bande finit avec la dernière', (
      tester,
    ) async {
      await _pump(
        tester,
        ConditionsScrollStrip(
          conditions: const [ConditionType.poisoned, ConditionType.prone],
          onTap: () {},
        ),
      );
      final strip = tester.getRect(find.byType(ConditionsScrollStrip));
      final first = tester.getRect(find.byType(ConditionDotChip).first);
      final last = tester.getRect(find.byType(ConditionDotChip).last);
      expect(first.left, strip.left);
      expect(last.left - first.right, closeTo(6, 0.01));
      expect(strip.right, closeTo(last.right, 0.01));
    });
  });

  // Ticket Project #7 #358, point 4 : "le > doit uniquement être utilisé
  // si... les éléments sortent de l'écran avec le bouton +" — le chevron de
  // `ConditionsScrollStrip` ne doit apparaître QUE si son contenu déborde
  // réellement la largeur disponible, jamais comme simple affordance
  // permanente de tap.
  group('ConditionsScrollStrip : chevron conditionnel (ticket #358)', () {
    testWidgets(
      'peu de conditions (tient largement dans 284dp de large utiles) : '
      'pas de chevron',
      (tester) async {
        await _pump(
          tester,
          ConditionsScrollStrip(
            conditions: const [ConditionType.poisoned, ConditionType.prone],
            onTap: () {},
          ),
        );
        await tester.pumpAndSettle();
        expect(findSheetGlyph(SheetGlyph.chevron), findsNothing);
        expect(find.byType(ConditionDotChip), findsNWidgets(2));
      },
    );

    testWidgets(
      'les 14 conditions (ne tiennent pas dans 284dp de large utiles) : '
      'chevron de 12 à 6 de la bande, qui défile',
      (tester) async {
        await _pump(
          tester,
          ConditionsScrollStrip(conditions: ConditionType.values, onTap: () {}),
        );
        await tester.pumpAndSettle();
        final chevron = findSheetGlyph(SheetGlyph.chevron);
        expect(chevron, findsOneWidget);
        final icon = tester.widget<SheetGlyphIcon>(chevron);
        expect(icon.size, 12);
        expect(icon.color, AppColors.textSecondary);
        final strip = tester.getRect(find.byType(ConditionsScrollStrip));
        final scroll = tester.getRect(find.byType(SingleChildScrollView));
        expect(strip.width, 284);
        expect(tester.getRect(chevron).left - scroll.right, closeTo(6, 0.01));
        expect(tester.getRect(chevron).right, closeTo(strip.right, 0.01));
        expect(
          find.byType(ConditionDotChip),
          findsNWidgets(ConditionType.values.length),
        );

        final last = find.byType(ConditionDotChip).last;
        expect(tester.getRect(last).right, greaterThan(scroll.right));
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(-3000, 0),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(last).right, closeTo(scroll.right, 0.01));
      },
    );

    testWidgets(
      'lecture seule (onTap null) : jamais de chevron, même en débordement '
      '(affordance de tap réservée au mode éditable)',
      (tester) async {
        await _pump(
          tester,
          const ConditionsScrollStrip(conditions: ConditionType.values),
        );
        await tester.pumpAndSettle();
        expect(findSheetGlyph(SheetGlyph.chevron), findsNothing);
      },
    );
  });

  // Régression ticket Project #7 #358 : des états qui changent sur un écran
  // déjà monté (synchro, MJ, retour d'une fenêtre) ne doivent pas montrer une
  // seule image avec l'ancienne largeur, sans chevron.
  testWidgets('ConditionsScrollStrip : de 1 à 14 états sur un widget monté, '
      'chevron et largeur justes dès l\'image suivante', (tester) async {
    var conditions = const [ConditionType.poisoned];
    late StateSetter setConditions;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setter) {
          setConditions = setter;
          return ConditionsScrollStrip(conditions: conditions, onTap: () {});
        },
      ),
    );
    expect(findSheetGlyph(SheetGlyph.chevron), findsNothing);
    expect(
      tester.getSize(find.byType(ConditionsScrollStrip)).width,
      lessThan(284),
    );

    setConditions(() => conditions = ConditionType.values);
    // Une seule image, pas `pumpAndSettle`.
    await tester.pump();
    expect(findSheetGlyph(SheetGlyph.chevron), findsOneWidget);
    expect(tester.getSize(find.byType(ConditionsScrollStrip)).width, 284);
  });

  // `ConditionDotChip` — ticket Project #7 #346, point 8, corrigé au ticket
  // #348 point 5 : remplace le pictogramme pixel art de `ConditionChip` par
  // un point coloré + libellé, UNIQUEMENT pour `ConditionsScrollStrip` (voir
  // le groupe ci-dessus).
  group('ConditionDotChip', () {
    testWidgets('affiche le libellé, sans PixelIcon ni icône', (tester) async {
      await _pump(
        tester,
        const ConditionDotChip(condition: ConditionType.charmed),
      );
      expect(find.text('Charmé'), findsOneWidget);
      expect(find.byType(PixelIcon), findsNothing);
    });

    testWidgets(
      'le point (6×6) et le texte sont dans UNE SEULE couleur violette, '
      'quel que soit le type de condition (ticket #348 point 5 : le mapping '
      'par catégorie D&D du ticket #346 est retiré)',
      (tester) async {
        for (final condition in [
          ConditionType.poisoned,
          ConditionType.prone,
          ConditionType.blinded,
          ConditionType.incapacitated,
        ]) {
          await _pump(tester, ConditionDotChip(condition: condition));
          final dot = tester
              .widgetList<Container>(find.byType(Container))
              .firstWhere(
                (c) =>
                    c.constraints ==
                    const BoxConstraints.tightFor(width: 6, height: 6),
              );
          final decoration = dot.decoration! as BoxDecoration;
          expect(decoration.shape, BoxShape.circle, reason: condition.name);
          expect(
            decoration.color,
            AppColors.accentViolet,
            reason: condition.name,
          );

          final chipDecoration =
              tester
                      .widget<Container>(
                        find
                            .descendant(
                              of: find.byType(ConditionDotChip),
                              matching: find.byType(Container),
                            )
                            .first,
                      )
                      .decoration!
                  as BoxDecoration;
          expect(
            chipDecoration.color,
            AppColors.conditionAccentBackground,
            reason: condition.name,
          );
          expect(
            (chipDecoration.border! as Border).top.color,
            AppColors.accentViolet,
            reason: condition.name,
          );
          expect(
            chipDecoration.borderRadius,
            BorderRadius.circular(6),
            reason: condition.name,
          );
          final chip = tester.getRect(find.byType(ConditionDotChip));
          final label = tester.getRect(
            find.text(condition.label(AppLocalizationsFr())),
          );
          expect(chip.height, 30, reason: condition.name);
          // `padding:0 9px`, bordure de 1,5, point de 6 et écart de 6.
          expect(label.left - chip.left, closeTo(22.5, 0.01));
          expect(chip.right - label.right, closeTo(10.5, 0.01));

          final text = tester.widget<Text>(
            find.text(condition.label(AppLocalizationsFr())),
          );
          expect(
            text.style,
            AppTypography.actionChip.copyWith(
              color: AppColors.accentVioletDark,
            ),
            reason: condition.name,
          );
        }
      },
    );

    testWidgets('sémantique : libellé + règle, pas de rôle de bouton', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const ConditionDotChip(condition: ConditionType.prone),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^À terre :')),
      );
      expect(node.flagsCollection.isButton, isFalse);
      handle.dispose();
    });
  });

  // « + » après les états (`V3Perso.dc.html:124`, tickets Project #7 #348 et
  // #420).
  group('ConditionsAddSquareButton', () {
    testWidgets('dessin de 32×30, zone de toucher de 44×44', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ConditionsAddSquareButton(onPressed: () => taps++),
          ),
        ),
      );

      final button = find.byType(ConditionsAddSquareButton);
      expect(tester.getSize(button), const Size(32, 30));
      expect(tapZone(tester, button).height, 44);
      expect(tapZoneAcross(tester, button).width, 44);
      await tester.tap(button);
      expect(taps, 1);
    });

    testWidgets('pointillé violet rentré dans le dessin, glyphe de 12', (
      tester,
    ) async {
      await _pump(tester, ConditionsAddSquareButton(onPressed: () {}));

      final dashes = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is DashedBorderPainter,
      );
      final painter =
          tester.widget<CustomPaint>(dashes).painter! as DashedBorderPainter;
      expect(painter.color, AppColors.accentViolet);
      expect(painter.strokeWidth, 1.5);
      expect(painter.dashLength, 3);
      expect(painter.borderRadius, 5.25);
      // Trait à cheval sur le tracé : son bord extérieur est celui du bouton.
      expect(
        tester.getRect(dashes),
        tester.getRect(find.byType(ConditionsAddSquareButton)).deflate(0.75),
      );

      final plus = tester.widget<SheetGlyphIcon>(
        findSheetGlyph(SheetGlyph.plus),
      );
      expect(plus.size, 12);
      expect(plus.color, AppColors.accentVioletDark);
    });

    testWidgets('sémantique : bouton "Ajouter un état"', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, ConditionsAddSquareButton(onPressed: () {}));
      final node = tester.getSemantics(
        find.bySemanticsLabel('Ajouter un état'),
      );
      expect(node.flagsCollection.isButton, isTrue);
      handle.dispose();
    });
  });
}
