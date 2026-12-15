// Tests de widget de la ligne de pastilles de classe (ticket Project #7
// #340) : pastille principale dorée (nom complet TOUJOURS), secondaires
// tronquées à 3 lettres majuscules seulement au-delà de 3 classes, toute la
// ligne tappable en un seul geste.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_pills_row.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _guerrier = CharacterDetailClassRow(
  classId: 1,
  hitDie: 10,
  className: 'Guerrier',
  level: 5,
  isPrimary: true,
  savingThrowProficiencies: ['str', 'con'],
);
const _magicien = CharacterDetailClassRow(
  classId: 2,
  hitDie: 6,
  className: 'Magicien',
  level: 3,
  isPrimary: false,
  savingThrowProficiencies: [],
);
const _clerc = CharacterDetailClassRow(
  classId: 3,
  hitDie: 8,
  className: 'Clerc',
  level: 1,
  isPrimary: false,
  savingThrowProficiencies: [],
);

Future<void> _pump(
  WidgetTester tester,
  List<CharacterDetailClassRow> classes, {
  VoidCallback? onTap,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: CharacterClassPillsRow(classes: classes, onTap: onTap ?? () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('3 classes : noms complets, jamais tronqués', (tester) async {
    await _pump(tester, [_guerrier, _magicien, _clerc]);

    expect(find.text('Guerrier 5'), findsOneWidget);
    expect(find.text('Magicien 3'), findsOneWidget);
    expect(find.text('Clerc 1'), findsOneWidget);
  });

  testWidgets(
    '5+ classes : les secondaires sont tronquées à 3 lettres majuscules, '
    'la principale garde son nom complet',
    (tester) async {
      await _pump(tester, [
        _guerrier,
        _magicien,
        _clerc,
        const CharacterDetailClassRow(
          classId: 4,
          hitDie: 8,
          className: 'Roublard',
          level: 1,
          isPrimary: false,
          savingThrowProficiencies: [],
        ),
        const CharacterDetailClassRow(
          classId: 5,
          hitDie: 8,
          className: 'Barde',
          level: 1,
          isPrimary: false,
          savingThrowProficiencies: [],
        ),
      ]);

      expect(find.text('Guerrier 5'), findsOneWidget);
      expect(find.text('MAG 3'), findsOneWidget);
      expect(find.text('CLE 1'), findsOneWidget);
      expect(find.text('ROU 1'), findsOneWidget);
      expect(find.text('BAR 1'), findsOneWidget);
      expect(find.text('Magicien 3'), findsNothing);
    },
  );

  testWidgets('tap n\'importe où sur la ligne déclenche onTap une seule '
      'fois', (tester) async {
    var taps = 0;
    await _pump(tester, [_guerrier, _magicien], onTap: () => taps++);

    await tester.tap(find.text('Guerrier 5'));

    expect(taps, 1);
  });

  testWidgets('zone de tap >= 44dp de hauteur', (tester) async {
    await _pump(tester, [_guerrier, _magicien]);

    final size = tester.getSize(find.byType(CharacterClassPillsRow));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  // Ticket Project #7 #346, point 10 : pastilles agrandies (comparaison
  // directe à la maquette "FicheV2Multi", variante multiclasse 3 classes) —
  // non vérifiable visuellement avec le personnage de test mono-classe de
  // l'émulateur, couvert ici par un test de widget dédié à la place.
  testWidgets('fontSize 14 (contre 12 avant ce correctif), sur les 3 '
      'pastilles d\'une fiche multiclasse', (tester) async {
    await _pump(tester, [_guerrier, _magicien, _clerc]);

    for (final label in ['Guerrier 5', 'Magicien 3', 'Clerc 1']) {
      final style = tester.widget<Text>(find.text(label)).style;
      expect(style?.fontSize, 14, reason: label);
    }
  });
}
