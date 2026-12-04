// Tests de widget isolés de ClassLevelRow --
// lib/features/character_creation/presentation/widgets/class_level_row.dart
// (ticket Project #7, docs/spec-creation-niveau-n.md section 2 et 7).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/presentation/widgets/class_level_row.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('onIncrement null desactive visuellement le bouton +', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Guerrier',
          level: 3,
          isPrimary: true,
          onIncrement: null,
          onDecrement: () {},
          onSelectAsPrimary: () {},
        ),
      ),
    );

    final addButton = tester.widget<Opacity>(
      find.ancestor(
        of: find.byIcon(Icons.add),
        matching: find.byType(Opacity),
      ),
    );
    expect(addButton.opacity, 0.4);
  });

  testWidgets('onDecrement null desactive visuellement le bouton -', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Guerrier',
          level: 1,
          isPrimary: true,
          onIncrement: () {},
          onDecrement: null,
          onSelectAsPrimary: () {},
        ),
      ),
    );

    final removeButton = tester.widget<Opacity>(
      find.ancestor(
        of: find.byIcon(Icons.remove),
        matching: find.byType(Opacity),
      ),
    );
    expect(removeButton.opacity, 0.4);
  });

  testWidgets('onRemove null : aucune icone corbeille affichee', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Guerrier',
          level: 1,
          isPrimary: true,
          onIncrement: () {},
          onDecrement: () {},
          onSelectAsPrimary: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('onRemove non null : icone corbeille affichee et appelable', (
    tester,
  ) async {
    var removed = false;
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Roublard',
          level: 1,
          isPrimary: false,
          onIncrement: () {},
          onDecrement: () {},
          onSelectAsPrimary: () {},
          onRemove: () => removed = true,
        ),
      ),
    );

    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    expect(removed, isTrue);
  });

  testWidgets('isPrimary true : coche visible sur le radio Classe de depart', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Guerrier',
          level: 1,
          isPrimary: true,
          onIncrement: () {},
          onDecrement: () {},
          onSelectAsPrimary: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('isPrimary false : aucune coche sur le radio', (tester) async {
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Roublard',
          level: 1,
          isPrimary: false,
          onIncrement: () {},
          onDecrement: () {},
          onSelectAsPrimary: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('tap sur le radio appelle onSelectAsPrimary', (tester) async {
    var selected = false;
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Roublard',
          level: 1,
          isPrimary: false,
          onIncrement: () {},
          onDecrement: () {},
          onSelectAsPrimary: () => selected = true,
        ),
      ),
    );

    await tester.tap(find.text('Classe de départ'));
    expect(selected, isTrue);
  });

  testWidgets(
    'errorMessage affiche un texte accent.brick sous la ligne',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          ClassLevelRow(
            className: 'Guerrier',
            level: 1,
            isPrimary: true,
            onIncrement: () {},
            onDecrement: () {},
            onSelectAsPrimary: () {},
            errorMessage: 'Prefere 13 en Force ou en Dexterite.',
          ),
        ),
      );

      expect(
        find.text('Prefere 13 en Force ou en Dexterite.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('errorMessage absent par defaut : aucun texte d-erreur', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ClassLevelRow(
          className: 'Guerrier',
          level: 1,
          isPrimary: true,
          onIncrement: () {},
          onDecrement: () {},
          onSelectAsPrimary: () {},
        ),
      ),
    );

    expect(find.textContaining('Prefere'), findsNothing);
  });
}
