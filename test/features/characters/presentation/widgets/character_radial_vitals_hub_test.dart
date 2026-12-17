// Tests de widget du composite radial de l'onglet "Personnage"
// (`CharacterRadialVitalsHub`, ticket Project #7 #340) : portrait, anneau
// PV, bulle de niveau, pastille PV flottante, 6 cercles de caractéristiques.
// Couvre les 4 états réels demandés par le ticket (mono-classe PV haut, PV
// bas/critique avec un état actif — la zone d'état elle-même est testée
// séparément, voir `condition_chips_test.dart` — multiclasse, voir
// `character_class_pills_row_test.dart`/`character_classes_sheet_test.dart`
// pour le reste du composite) à l'échelle de CE widget : la couverture
// multi-états bout en bout vit dans `character_detail_screen_test.dart`.
//
// Ticket Project #7 #350 ajoute 3 groupes : la pastille de bonus/malus en
// pilule superposée (point 1), l'anneau PV en arc PROPORTIONNEL au ratio
// (point 2 — vérifié par un échantillonnage de pixels réels sur l'image
// rendue, pas seulement une lecture du code), et le repositionnement de la
// pastille PV flottante DANS le canevas mis à l'échelle (point 3).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_shadows.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/widgets/zero_hp_indicator.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_radial_vitals_hub.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _baseDetail = CharacterDetail(
  id: '1',
  name: 'Halltesse',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Magicienne',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['int', 'wis'],
    ),
  ],
  currentHp: 24,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {
    'str': 8,
    'dex': 14,
    'con': 12,
    'int': 18,
    'wis': 13,
    'cha': 10,
  },
);

Future<void> _pump(
  WidgetTester tester, {
  required CharacterDetail detail,
  VoidCallback? onTapPortrait,
  VoidCallback? onTapAdjustHp,
  VoidCallback? onTapClasses,
  bool hpActionsDisabled = false,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: CharacterRadialVitalsHub(
            detail: detail,
            onTapPortrait: onTapPortrait ?? () {},
            onTapAdjustHp: onTapAdjustHp ?? () {},
            onTapClasses: onTapClasses ?? () {},
            hpActionsDisabled: hpActionsDisabled,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('mono-classe, PV haut (ratio > 50 %)', () {
    testWidgets('affiche la pastille PV, le niveau, les 6 caractéristiques, '
        'sans puce PV temp. ni indicateur 0 PV', (tester) async {
      await _pump(tester, detail: _baseDetail);

      expect(find.text('24 / 30 PV'), findsOneWidget);
      expect(find.text('NIV.'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      for (final abbreviation in ['FOR', 'DEX', 'CON', 'INT', 'SAG', 'CHA']) {
        expect(find.text(abbreviation), findsOneWidget);
      }
      // int: 18 -> +4 ; str: 8 -> −1.
      expect(find.text('18'), findsOneWidget);
      expect(find.text('+4'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('−1'), findsOneWidget);
      expect(find.byType(ZeroHpIndicator), findsNothing);
      expect(find.textContaining('PV temp.'), findsNothing);

      final style = tester.widget<Text>(find.text('24 / 30 PV')).style;
      expect(style?.color, isNot(AppColors.accentBrick));
    });

    testWidgets('tap sur un cercle de caractéristique ouvre le mini lancer '
        'de dé avec le nom complet et le modificateur brut', (tester) async {
      await _pump(tester, detail: _baseDetail);

      await tester.tap(find.text('INT'));
      await tester.pumpAndSettle();

      expect(find.text('INTELLIGENCE'), findsOneWidget);
      expect(find.textContaining('+4 ='), findsOneWidget);
    });

    testWidgets('tap sur la pastille PV appelle onTapAdjustHp', (tester) async {
      var taps = 0;
      await _pump(tester, detail: _baseDetail, onTapAdjustHp: () => taps++);

      await tester.tap(find.byKey(const Key('characterHpPill')));

      expect(taps, 1);
    });

    testWidgets(
      'hpActionsDisabled : la pastille PV n\'appelle plus onTapAdjustHp',
      (tester) async {
        var taps = 0;
        await _pump(
          tester,
          detail: _baseDetail,
          onTapAdjustHp: () => taps++,
          hpActionsDisabled: true,
        );

        await tester.tap(find.byKey(const Key('characterHpPill')));

        expect(taps, 0);
      },
    );

    testWidgets('tap sur la bulle de niveau appelle onTapClasses', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, detail: _baseDetail, onTapClasses: () => taps++);

      // Tape sur la zone de tap dédiée (`_LevelBubbleTapTarget`, voir le
      // groupe 320dp plus bas) — c'est elle qui porte désormais le geste,
      // superposée au-dessus du visuel `characterLevelBubble` (correctif
      // direction-artistique ticket #340, repli 320dp).
      await tester.tap(find.byKey(const Key('characterLevelBubbleTapTarget')));

      expect(taps, 1);
    });

    testWidgets('tap sur le portrait appelle onTapPortrait', (tester) async {
      var taps = 0;
      await _pump(tester, detail: _baseDetail, onTapPortrait: () => taps++);

      await tester.tap(find.byKey(const Key('characterPortraitTap')));

      expect(taps, 1);
    });
  });

  group('valeurs pixel-exactes (ticket Project #7 #348)', () {
    testWidgets(
      'cercle de caractéristique : 66×66 (point 1), ombre nette sans flou '
      '(point 6)',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        final abilityContainer = tester
            .widgetList<Container>(find.byType(Container))
            .firstWhere(
              (c) =>
                  c.decoration is BoxDecoration &&
                  (c.decoration! as BoxDecoration).shape == BoxShape.circle &&
                  c.constraints ==
                      const BoxConstraints.tightFor(width: 66, height: 66),
            );
        final decoration = abilityContainer.decoration! as BoxDecoration;
        expect(decoration.boxShadow, AppShadows.abilityCircle);
        expect(decoration.boxShadow!.single.blurRadius, 0);
        expect(decoration.boxShadow!.single.offset, const Offset(0, 2));
      },
    );

    testWidgets('score de caractéristique en fontSize 21 (point 1)', (
      tester,
    ) async {
      await _pump(tester, detail: _baseDetail);

      final style = tester.widget<Text>(find.text('18')).style;
      expect(style?.fontSize, 21);
    });

    testWidgets('pastille PV : ombre nette sans flou (point 6)', (
      tester,
    ) async {
      await _pump(tester, detail: _baseDetail);

      final decoration =
          tester
                  .widget<Container>(find.byKey(const Key('characterHpPill')))
                  .decoration!
              as BoxDecoration;
      expect(decoration.boxShadow, AppShadows.levelAndHpPill);
      expect(decoration.boxShadow!.single.blurRadius, 0);
    });

    testWidgets('bulle de niveau : ombre nette sans flou (point 6)', (
      tester,
    ) async {
      await _pump(tester, detail: _baseDetail);

      final decoration =
          tester
                  .widget<Container>(
                    find.byKey(const Key('characterLevelBubble')),
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.boxShadow, AppShadows.levelAndHpPill);
      expect(decoration.boxShadow!.single.blurRadius, 0);
    });
  });

  group('bulle de niveau (ticket Project #7 #352, point 1)', () {
    testWidgets(
      '"NIV." en fontSize 7 inconditionnel (annule le plancher 11px du '
      '12/12/2026 pour ce libellé précis)',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        final style = tester.widget<Text>(find.text('NIV.')).style;
        expect(style?.fontSize, 7);
        expect(style?.fontWeight, FontWeight.w700);
      },
    );

    testWidgets(
      'chiffre de niveau à 1 chiffre : fontSize 17, couleur textPrimary',
      (tester) async {
        // `_baseDetail` : niveau total 5 (1 chiffre).
        await _pump(tester, detail: _baseDetail);

        final style = tester.widget<Text>(find.text('5')).style;
        expect(style?.fontSize, 17);
        expect(style?.fontWeight, FontWeight.w800);
        expect(style?.color, AppColors.textPrimary);
      },
    );

    testWidgets('chiffre de niveau à 2 chiffres : fontSize 15 (contre 17 à 1 '
        'chiffre)', (tester) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 8,
              className: 'Magicienne',
              level: 12,
              isPrimary: true,
              savingThrowProficiencies: ['int', 'wis'],
            ),
          ],
        ),
      );

      // Scopé à la bulle de niveau : "12" est aussi le score de CON de
      // `_baseDetail`, affiché par ailleurs dans le composite.
      final style = tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('characterLevelBubble')),
              matching: find.text('12'),
            ),
          )
          .style;
      expect(style?.fontSize, 15);
      expect(style?.fontWeight, FontWeight.w800);
      expect(style?.color, AppColors.textPrimary);
    });

    testWidgets(
      'bordure du cercle : woodDark, épaisseur 2.5 (contre woodLight/1.5 '
      'avant ce correctif)',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        final decoration =
            tester
                    .widget<Container>(
                      find.byKey(const Key('characterLevelBubble')),
                    )
                    .decoration!
                as BoxDecoration;
        expect(
          decoration.border,
          Border.all(color: AppColors.woodDark, width: 2.5),
        );
      },
    );
  });

  group('PV bas/critique (ratio < 25 %), PV temp.', () {
    testWidgets(
      'affiche le badge "+N" FUSIONNÉ dans la pastille PV (ticket Project '
      '#7 #348, point 3 : une seule pastille, pas deux chips séparées)',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          detail: _baseDetail.copyWith(currentHp: 6, temporaryHp: 4),
        );

        expect(find.text('6 / 30 PV'), findsOneWidget);
        // Visuellement "+4" seul dans la pastille PV (pas "+4 PV temp.",
        // contre la pastille séparée du ticket #346 point 4) — la phrase
        // complète reste disponible en sémantique. Scopé à la pastille PV
        // (`characterHpPill`) : "+4" est aussi le modificateur affiché sous
        // le cercle INT (int 18 -> +4) ailleurs dans ce composite.
        expect(
          find.descendant(
            of: find.byKey(const Key('characterHpPill')),
            matching: find.text('+4'),
          ),
          findsOneWidget,
        );
        expect(find.text('+4 PV temp.'), findsNothing);
        expect(
          find.bySemanticsLabel(RegExp(r'\+4 PV temp\.$')),
          findsOneWidget,
          reason: 'la phrase complète reste accessible aux lecteurs d\'écran',
        );
        handle.dispose();
      },
    );

    testWidgets('à 0 PV : affiche ZeroHpIndicator sous la pastille', (
      tester,
    ) async {
      await _pump(tester, detail: _baseDetail.copyWith(currentHp: 0));

      expect(find.text('0 / 30 PV'), findsOneWidget);
      expect(find.byType(ZeroHpIndicator), findsOneWidget);
    });

    testWidgets('colore le chiffre de PV actuel en accentBrick (pas seulement '
        "l'icône cœur, correctif direction-artistique)", (tester) async {
      // 6/30 ≈ 20 % < 25 % -> seuil critique.
      await _pump(tester, detail: _baseDetail.copyWith(currentHp: 6));

      final style = tester.widget<Text>(find.text('6 / 30 PV')).style;

      expect(style?.color, AppColors.accentBrick);
    });
  });

  group('multiclasse (5+ classes)', () {
    testWidgets('niveau affiché = somme des niveaux de toutes les classes', (
      tester,
    ) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 3,
              isPrimary: true,
              savingThrowProficiencies: ['str', 'con'],
            ),
            CharacterDetailClassRow(
              classId: 2,
              hitDie: 8,
              className: 'Paladin',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 3,
              hitDie: 6,
              className: 'Magicien',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 4,
              hitDie: 8,
              className: 'Clerc',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 5,
              hitDie: 8,
              className: 'Roublard',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
          ],
        ),
      );

      // 3 + 2 + 2 + 1 + 1 = 9.
      expect(find.text('9'), findsOneWidget);
    });
  });

  group('centrage horizontal dans un `ListView` à largeur tight (ticket '
      'Project #7 #354, point 1)', () {
    // Reproduit le gabarit réel de `CharacterDetailScreen` (ListView,
    // `padding: AppSpacing.lg` de chaque côté — 22dp, voir `AppSpacing.lg`)
    // à plusieurs largeurs d'écran. Mesure la position X RÉELLE du centre du
    // portrait (concentrique avec l'anneau de PV et donc avec tout le
    // canevas, voir `_RingAndPortrait`) et la compare au centre de la
    // largeur réellement occupée par `CharacterRadialVitalsHub` dans le
    // `ListView` (son `Rect` entier, pas celui de son `FittedBox` interne).
    Future<Rect> pumpAndGetHubRect(
      WidgetTester tester, {
      required double screenWidth,
    }) async {
      tester.view.physicalSize = Size(screenWidth, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                CharacterRadialVitalsHub(
                  detail: _baseDetail,
                  onTapPortrait: () {},
                  onTapAdjustHp: () {},
                  onTapClasses: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      return tester.getRect(find.byType(CharacterRadialVitalsHub));
    }

    // 390dp/411dp (demandés explicitement par le ticket, gabarits d'écrans
    // réels type iPhone/Android courants) : largeur disponible (346dp/367dp,
    // une fois `AppSpacing.lg` déduit des deux côtés) supérieure à la
    // largeur naturelle du canevas (`_kHubCanvasWidth`, 344dp) — c'est
    // exactement le cas où le bug se manifestait (le `FittedBox` interne ne
    // s'étire jamais au-delà de 344dp, voir le commentaire du correctif),
    // contrairement au repli 320dp testé plus bas où le canevas est de toute
    // façon réduit (`scaleDown`) à la largeur disponible exacte.
    for (final screenWidth in [390.0, 411.0]) {
      testWidgets('à ${screenWidth}dp : le centre du portrait (donc de tout le '
          'canevas) correspond au centre de la largeur disponible', (
        tester,
      ) async {
        final hubRect = await pumpAndGetHubRect(
          tester,
          screenWidth: screenWidth,
        );
        final portraitRect = tester.getRect(
          find.byKey(const Key('characterPortraitTap')),
        );

        expect(portraitRect.center.dx, closeTo(hubRect.center.dx, 0.5));
      });
    }

    testWidgets(
      'à 320dp (repli d\'écran minimal) : déjà centré avant ce correctif '
      '(le canevas occupe alors toute la largeur disponible via '
      '`scaleDown`, aucun espace horizontal ne reste à répartir) — non-'
      'régression',
      (tester) async {
        final hubRect = await pumpAndGetHubRect(tester, screenWidth: 320);
        final portraitRect = tester.getRect(
          find.byKey(const Key('characterPortraitTap')),
        );

        expect(portraitRect.center.dx, closeTo(hubRect.center.dx, 0.5));
      },
    );
  });

  group('écran 320dp (contrainte d\'écran minimal, correctif '
      'direction-artistique ticket #340)', () {
    // Reproduit le gabarit réel de `CharacterDetailScreen` : un `ListView`
    // avec `padding: AppSpacing.lg` de chaque côté, largeur d'écran 320dp ->
    // 276dp disponibles pour le canevas (344dp, voir `_kHubCanvasWidth` —
    // passé transitoirement à 350dp pendant l'agrandissement des cercles de
    // caractéristique au ticket Project #7 #346 point 2, revenu à 344dp au
    // ticket #348 point 1), le `FittedBox(scaleDown)` doit réduire
    // l'ensemble anneau+6 cercles sans qu'aucun ne soit rogné par le `Stack`.
    Future<void> pumpAt320(
      WidgetTester tester, {
      CharacterDetail? detail,
      VoidCallback? onTapClasses,
    }) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                CharacterRadialVitalsHub(
                  detail: detail ?? _baseDetail,
                  onTapPortrait: () {},
                  onTapAdjustHp: () {},
                  onTapClasses: onTapClasses ?? () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('aucun débordement, le canevas est réduit proportionnellement '
        'plutôt que rogné', (tester) async {
      await pumpAt320(tester);

      expect(tester.takeException(), isNull);
      // Les 6 caractéristiques et la bulle de niveau restent visibles
      // (aucune n'est rognée hors du `Stack`).
      for (final abbreviation in ['FOR', 'DEX', 'CON', 'INT', 'SAG', 'CHA']) {
        expect(find.text(abbreviation), findsOneWidget);
      }
      expect(find.byKey(const Key('characterLevelBubble')), findsOneWidget);
    });

    testWidgets('échelle attendue ≈ 276/344 (largeur disponible / largeur du '
        'canevas)', (tester) async {
      await pumpAt320(tester);

      // Mesurée via un cercle de caractéristique (66dp à l'échelle 1, valeur
      // pixel-exacte depuis le ticket #348 point 1 — était passée
      // transitoirement à 72dp au ticket #346 point 2, le canevas englobant
      // avait grandi en conséquence de 344dp à 350dp, voir
      // `_kHubCanvasWidth`, revenu à 344dp) : `getSize` renvoie la taille
      // non mise à l'échelle (propre au `RenderBox`), `getRect` (via
      // `localToGlobal`) traverse la transformation du `RenderFittedBox`
      // ancêtre et donne la taille réellement affichée/tapable à l'écran.
      final abilityInkWell = find.ancestor(
        of: find.text('FOR'),
        matching: find.byType(InkWell),
      );
      final scale = tester.getRect(abilityInkWell).width / 66;

      expect(scale, closeTo(276 / 344, 0.01));
    });

    testWidgets(
      'zone de tap : les cercles de caractéristique, le portrait et la zone '
      'de tap de la bulle de niveau restent ≥44dp, même si son VISUEL '
      'descend sous ce plancher une fois réduit à l\'échelle (correctif '
      'direction-artistique, ticket #340 : la zone de tap de la bulle ne '
      'suit pas le `FittedBox`, voir `_LevelBubbleTapTarget`)',
      (tester) async {
        await pumpAt320(tester);

        final abilityInkWell = find.ancestor(
          of: find.text('FOR'),
          matching: find.byType(InkWell),
        );
        final abilitySize = tester.getRect(abilityInkWell);
        expect(abilitySize.width, greaterThanOrEqualTo(44));
        expect(abilitySize.height, greaterThanOrEqualTo(44));

        final portraitSize = tester.getRect(
          find.byKey(const Key('characterPortraitTap')),
        );
        expect(portraitSize.width, greaterThanOrEqualTo(44));
        expect(portraitSize.height, greaterThanOrEqualTo(44));

        // Le VISUEL de la bulle (44dp à l'échelle 1) reste proportionné au
        // canevas réduit, conforme à la maquette : il descend donc sous le
        // plancher de 44dp une fois réduit à ~0,80 (276/344) — environ 35dp.
        final levelBubbleVisualSize = tester.getRect(
          find.byKey(const Key('characterLevelBubble')),
        );
        expect(levelBubbleVisualSize.width, lessThan(44));
        expect(levelBubbleVisualSize.height, lessThan(44));

        // Sa zone de TAP, superposée en dehors du `FittedBox`, reste elle
        // fixe à 44×44dp indépendamment de cette échelle.
        final levelBubbleTapSize = tester.getRect(
          find.byKey(const Key('characterLevelBubbleTapTarget')),
        );
        expect(levelBubbleTapSize.width, 44);
        expect(levelBubbleTapSize.height, 44);
      },
    );

    testWidgets(
      'tap sur la bulle de niveau appelle onTapClasses même à 320dp (zone de '
      'tap fixe de 44dp, correctif direction-artistique ticket #340)',
      (tester) async {
        var taps = 0;
        await pumpAt320(tester, onTapClasses: () => taps++);

        await tester.tap(
          find.byKey(const Key('characterLevelBubbleTapTarget')),
        );

        expect(taps, 1);
      },
    );
  });

  group('pastille de bonus/malus en pilule superposée (ticket Project #7 #350, '
      'point 1)', () {
    testWidgets(
      'pilule (radius 9, hauteur 18) fond/bordure exacts de la maquette, '
      'superposée au bas du cercle (bottom:-8, pas un élément de flux '
      'séparé)',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        final pills = tester.widgetList<Container>(
          find.byKey(const Key('characterAbilityModifierPill')),
        );
        // Une par caractéristique.
        expect(pills, hasLength(6));

        for (final pill in pills) {
          // `height: 18` direct (Container compose ses `constraints` à
          // partir de `height` dans son constructeur).
          expect(pill.constraints?.minHeight, 18);
          expect(pill.constraints?.maxHeight, 18);
          final decoration = pill.decoration! as BoxDecoration;
          expect(decoration.borderRadius, BorderRadius.circular(9));
          expect(decoration.color, AppColors.parchmentCardAlt);
          final border = decoration.border! as Border;
          expect(border.top.color, AppColors.gaugeTrackBorder);
          expect(border.top.width, 1.5);
        }

        // dex 14 -> +2 (positif) : `abilityModifierPillText`.
        final style = tester.widget<Text>(find.text('+2')).style;
        expect(style?.fontSize, 10.5);
        expect(style?.fontWeight, FontWeight.w800);
        expect(style?.color, AppColors.abilityModifierPillText);
      },
    );

    testWidgets(
      'la pilule se contracte sur texte+padding, nettement plus étroite '
      'que le cercle (ratio ≈0,61, pas ≈1 — ticket Project #7 #356, '
      "point 1 : `Container` SANS `width:` mais avec `alignment:` "
      "s'étirait pour remplir toute la largeur finie (66dp) héritée du "
      '`Positioned(left:0,right:0)` englobant)',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        const circleWidth = 66.0;
        // Mesurée sur 3 modificateurs distincts (+4, +2, −1) : même
        // largeur (40.5dp, ratio 0,61) car le texte à 2 caractères
        // domine le padding fixe (8dp de chaque côté). Avant ce
        // correctif (cycle rouge confirmé), chacune mesurait 66.0dp
        // (ratio 1 — la pilule occupait toute la largeur du cercle).
        for (final text in ['+4', '+2', '−1']) {
          final pillRect = tester.getRect(
            find
                .ancestor(
                  of: find.text(text),
                  matching: find.byKey(
                    const Key('characterAbilityModifierPill'),
                  ),
                )
                .first,
          );
          expect(pillRect.width, lessThan(circleWidth * 0.7));
          expect(pillRect.width, closeTo(40.5, 0.5));
        }
      },
    );

    testWidgets('modificateur négatif : texte en accentBrick (inchangé, pas '
        "remis en cause par le fichier source qui ne montre qu'un exemple "
        'positif)', (tester) async {
      await _pump(tester, detail: _baseDetail);

      // str: 8 -> -1.
      final style = tester.widget<Text>(find.text('−1')).style;
      expect(style?.color, AppColors.accentBrick);
      expect(style?.fontSize, 10.5);
    });

    testWidgets(
      'la pilule chevauche le bas du cercle de 10px et dépasse de 8px '
      'sous lui (superposée, pas empilée avec 2px d\'écart)',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        final circleRect = tester.getRect(
          find
              .ancestor(of: find.text('INT'), matching: find.byType(InkWell))
              .first,
        );
        final pillRect = tester.getRect(
          find
              .ancestor(
                of: find.text('+4'), // int 18 -> +4.
                matching: find.byKey(const Key('characterAbilityModifierPill')),
              )
              .first,
        );

        // Bord haut de la pilule à l'intérieur du cercle (chevauchement).
        expect(pillRect.top, lessThan(circleRect.bottom));
        // Bord bas de la pilule 8px sous le bord bas du cercle.
        expect(pillRect.bottom - circleRect.bottom, closeTo(8, 0.5));
      },
    );
  });

  group('pastille PV flottante repositionnée DANS le canevas mis à l\'échelle '
      '(ticket Project #7 #350, point 3)', () {
    testWidgets(
      'bord haut de la pastille PV à 16px du bord bas de l\'anneau PV, '
      'centrée horizontalement sur l\'anneau',
      (tester) async {
        await _pump(tester, detail: _baseDetail);

        final portraitRect = tester.getRect(
          find.byKey(const Key('characterPortraitTap')),
        );
        final pillRect = tester.getRect(
          find.byKey(const Key('characterHpPill')),
        );

        // Centre de l'anneau PV == centre du portrait (concentriques).
        // Bord bas de l'anneau (rayon 87, voir `_kHpRingRadius`) = centre +
        // 87 ; bord haut de la pastille PV = bord bas de l'anneau - 16
        // (valeur exacte de la maquette). Formulé ici directement via le
        // rayon du CANEVAS de l'anneau (100 = `_kRingCanvasSize / 2`, pas
        // le rayon de l'anneau lui-même) puisque c'est la formule exacte
        // du code de production (`_kRingCanvasTopPadding + _kRingCanvasSize
        // - 16`, relatif au centre).
        final ringCenterY = portraitRect.center.dy;
        expect(pillRect.top, closeTo(ringCenterY + 100 - 16, 0.5));
        expect(pillRect.center.dx, closeTo(portraitRect.center.dx, 0.5));
      },
    );

    testWidgets('reste correctement positionnée même à 320dp (suit la mise à '
        "l'échelle du `FittedBox`, contre l'ancien `Transform.translate` "
        'fixe hors du `FittedBox`)', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                CharacterRadialVitalsHub(
                  detail: _baseDetail,
                  onTapPortrait: () {},
                  onTapAdjustHp: () {},
                  onTapClasses: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final portraitRect = tester.getRect(
        find.byKey(const Key('characterPortraitTap')),
      );
      final pillRect = tester.getRect(find.byKey(const Key('characterHpPill')));
      final scale = portraitRect.width / 154;

      expect(
        pillRect.top,
        closeTo(portraitRect.center.dy + (100 - 16) * scale, 0.5),
      );
      expect(pillRect.center.dx, closeTo(portraitRect.center.dx, 0.5));
    });
  });

  group('anneau PV proportionnel (ticket Project #7 #350, point 2) — vérifié '
      'par échantillonnage de pixels réels sur l\'image rendue, pas '
      'seulement une lecture du code', () {
    // Capture [detail] dans une image RGBA et renvoie une fonction qui
    // teste si le pixel à l'angle [theta] (radians, horaire depuis midi)
    // sur le rayon de l'anneau PV (87, voir `_kHpRingRadius`) est "vert"
    // (dégradé `hpHealthyStart`/`hpHealthyEnd`, choisi pour les 2 ratios
    // testés ci-dessous afin d'isoler la GÉOMÉTRIE de l'arc du seuil de
    // couleur, inchangé par ce ticket).
    Future<bool Function(double theta)> sampleRing(
      WidgetTester tester,
      CharacterDetail detail,
    ) async {
      final key = GlobalKey();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: ColoredBox(
                  color: Colors.white,
                  child: CharacterRadialVitalsHub(
                    detail: detail,
                    onTapPortrait: () {},
                    onTapAdjustHp: () {},
                    onTapClasses: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final boundaryTopLeft = tester.getTopLeft(find.byKey(key));
      final portraitRect = tester.getRect(
        find.byKey(const Key('characterPortraitTap')),
      );
      final center = portraitRect.center - boundaryTopLeft;
      const ringRadius = 87.0; // `_kHpRingRadius`, scale 1 (400dp dispo).

      late ByteData bytes;
      late int width;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        width = image.width;
        bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      });

      bool isGreenFilled(double theta) {
        final dx = center.dx + ringRadius * math.sin(theta);
        final dy = center.dy - ringRadius * math.cos(theta);
        final x = dx.round();
        final y = dy.round();
        final offset = (y * width + x) * 4;
        final r = bytes.getUint8(offset);
        final g = bytes.getUint8(offset + 1);
        final b = bytes.getUint8(offset + 2);
        return (g - r) > 10 && (g - b) > 10;
      }

      return isGreenFilled;
    }

    testWidgets(
      'à 60 % (ratio > 50 % : seuil "healthy", vert) : rempli près du '
      'début, VIDE à 70 % (pas encore atteint)',
      (tester) async {
        final isFilled = await sampleRing(
          tester,
          _baseDetail.copyWith(currentHp: 60, maxHp: 100),
        );

        expect(isFilled(0.05 * 2 * math.pi), isTrue, reason: 'début rempli');
        expect(
          isFilled(0.7 * 2 * math.pi),
          isFalse,
          reason: '70 % pas encore atteint à ratio 60 %',
        );
      },
    );

    testWidgets('à 90 % (même seuil "healthy", même couleur) : rempli à 70 %, '
        'contrairement au ratio 60 % — la longueur de l\'arc a bien changé '
        'avec le ratio, pas seulement sa couleur', (tester) async {
      final isFilled = await sampleRing(
        tester,
        _baseDetail.copyWith(currentHp: 90, maxHp: 100),
      );

      expect(isFilled(0.05 * 2 * math.pi), isTrue, reason: 'début rempli');
      expect(
        isFilled(0.7 * 2 * math.pi),
        isTrue,
        reason: '70 % déjà atteint à ratio 90 %',
      );
    });
  });
}
