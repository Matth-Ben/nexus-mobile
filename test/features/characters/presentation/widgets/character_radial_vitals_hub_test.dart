// Tests de widget du composite radial de l'onglet "Personnage"
// (`CharacterRadialVitalsHub`, ticket Project #7 #340) : portrait, anneau
// PV, bulle de niveau, pastille PV flottante, 6 cercles de caractéristiques.
// Couvre les 4 états réels demandés par le ticket (mono-classe PV haut, PV
// bas/critique avec un état actif — la zone d'état elle-même est testée
// séparément, voir `condition_chips_test.dart` — multiclasse, voir
// `character_class_pills_row_test.dart`/`character_classes_sheet_test.dart`
// pour le reste du composite) à l'échelle de CE widget : la couverture
// multi-états bout en bout vit dans `character_detail_screen_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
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

  group('PV bas/critique (ratio < 25 %), PV temp.', () {
    testWidgets('affiche la puce "+N PV temp."', (tester) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(currentHp: 6, temporaryHp: 4),
      );

      expect(find.text('6 / 30 PV'), findsOneWidget);
      expect(find.text('+4 PV temp.'), findsOneWidget);
    });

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

  group('écran 320dp (contrainte d\'écran minimal, correctif '
      'direction-artistique ticket #340)', () {
    // Reproduit le gabarit réel de `CharacterDetailScreen` : un `ListView`
    // avec `padding: AppSpacing.lg` de chaque côté, largeur d'écran 320dp ->
    // 276dp disponibles pour le canevas (350dp, voir `_kHubCanvasWidth` —
    // 344dp avant l'agrandissement des cercles de caractéristique au ticket
    // Project #7 #346 point 2), le `FittedBox(scaleDown)` doit réduire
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

    testWidgets('échelle attendue ≈ 276/350 (largeur disponible / largeur du '
        'canevas)', (tester) async {
      await pumpAt320(tester);

      // Mesurée via un cercle de caractéristique (72dp à l'échelle 1,
      // 66dp avant le correctif direction-artistique du ticket #346,
      // point 2 — le canevas englobant a grandi en conséquence, de 344dp à
      // 350dp, voir `_kHubCanvasWidth`) : `getSize` renvoie la taille non
      // mise à l'échelle (propre au `RenderBox`), `getRect` (via
      // `localToGlobal`) traverse la transformation du `RenderFittedBox`
      // ancêtre et donne la taille réellement affichée/tapable à l'écran.
      final abilityInkWell = find.ancestor(
        of: find.text('FOR'),
        matching: find.byType(InkWell),
      );
      final scale = tester.getRect(abilityInkWell).width / 72;

      expect(scale, closeTo(276 / 350, 0.01));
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
        // plancher de 44dp une fois réduit à ~0,79 (276/350) — environ 35dp.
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
}
