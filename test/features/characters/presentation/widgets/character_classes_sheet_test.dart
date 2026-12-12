// Tests de widget de la feuille "Classes & niveaux" (ticket Project #7
// #340) : liste des classes (icône, nom, badge "PRINCIPALE", sous-classe/dé
// de vie, niveau), seul bouton "MONTER DE NIVEAU" (pas de bouton
// "+ Ajouter une classe" — décision de Matthias du 12/12/2026).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_classes_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _monoClassDetail = CharacterDetail(
  id: '1',
  name: 'Halltesse',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 6,
      className: 'Magicien',
      level: 5,
      isPrimary: true,
      subclassName: 'École d\'évocation',
      savingThrowProficiencies: ['int', 'wis'],
    ),
  ],
  currentHp: 24,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {},
);

Future<void> _pumpAndOpen(
  WidgetTester tester, {
  required CharacterDetail detail,
  VoidCallback? onTapLevelUp,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showCharacterClassesSheet(
                context,
                detail: detail,
                onTapLevelUp: onTapLevelUp ?? () {},
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'mono-classe avec sous-classe : nom, sous-classe, dé de vie, niveau',
    (tester) async {
      await _pumpAndOpen(tester, detail: _monoClassDetail);

      expect(find.text('Classes & niveaux'), findsOneWidget);
      expect(find.text('Magicien'), findsOneWidget);
      // Sous-classe + dé de vie sur une même sous-ligne, voir `_ClassRow`.
      expect(find.text('École d\'évocation · Dé de vie : d6'), findsOneWidget);
      expect(find.text('Niveau 5'), findsOneWidget);
      expect(find.text('PRINCIPALE'), findsOneWidget);
    },
  );

  testWidgets('sans sous-classe choisie : affiche seulement le dé de vie', (
    tester,
  ) async {
    await _pumpAndOpen(
      tester,
      detail: _monoClassDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 8,
            className: 'Guerrier',
            level: 2,
            isPrimary: true,
            savingThrowProficiencies: ['str', 'con'],
          ),
        ],
      ),
    );

    expect(find.text('Dé de vie : d8'), findsOneWidget);
  });

  testWidgets('aucun bouton "+ Ajouter une classe" — seul "MONTER DE NIVEAU"', (
    tester,
  ) async {
    await _pumpAndOpen(tester, detail: _monoClassDetail);

    expect(find.text('MONTER DE NIVEAU'), findsOneWidget);
    expect(find.textContaining('Ajouter'), findsNothing);
  });

  testWidgets(
    'tap "MONTER DE NIVEAU" ferme la feuille puis appelle onTapLevelUp',
    (tester) async {
      var calls = 0;
      await _pumpAndOpen(
        tester,
        detail: _monoClassDetail,
        onTapLevelUp: () => calls++,
      );

      await tester.tap(find.text('MONTER DE NIVEAU'));
      await tester.pumpAndSettle();

      expect(calls, 1);
      expect(find.text('Classes & niveaux'), findsNothing);
    },
  );

  testWidgets('multiclasse : une ligne par classe, badge sur la primaire '
      'uniquement', (tester) async {
    await _pumpAndOpen(
      tester,
      detail: _monoClassDetail.copyWith(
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
            hitDie: 6,
            className: 'Magicien',
            level: 2,
            isPrimary: false,
            savingThrowProficiencies: [],
          ),
        ],
      ),
    );

    expect(find.text('Guerrier'), findsOneWidget);
    expect(find.text('Magicien'), findsOneWidget);
    expect(find.text('Niveau 3'), findsOneWidget);
    expect(find.text('Niveau 2'), findsOneWidget);
    expect(find.text('PRINCIPALE'), findsOneWidget);
  });
}
