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

      expect(find.text('24 / 30'), findsOneWidget);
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

      final style = tester.widget<Text>(find.text('24 / 30')).style;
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

      await tester.tap(find.byKey(const Key('characterLevelBubble')));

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

      expect(find.text('6 / 30'), findsOneWidget);
      expect(find.text('+4 PV temp.'), findsOneWidget);
    });

    testWidgets('à 0 PV : affiche ZeroHpIndicator sous la pastille', (
      tester,
    ) async {
      await _pump(tester, detail: _baseDetail.copyWith(currentHp: 0));

      expect(find.text('0 / 30'), findsOneWidget);
      expect(find.byType(ZeroHpIndicator), findsOneWidget);
    });

    testWidgets('colore le chiffre de PV actuel en accentBrick (pas seulement '
        "l'icône cœur, correctif direction-artistique)", (tester) async {
      // 6/30 ≈ 20 % < 25 % -> seuil critique.
      await _pump(tester, detail: _baseDetail.copyWith(currentHp: 6));

      final style = tester.widget<Text>(find.text('6 / 30')).style;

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
}
