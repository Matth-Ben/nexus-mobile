import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';

void main() {
  testWidgets('sans trailing (comportement existant inchangé) : titre '
      'affiché, retour fonctionnel', (tester) async {
    var backTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WoodBackHeader(title: 'FICHE', onBack: () => backTapped = true),
        ),
      ),
    );

    expect(find.text('FICHE'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    expect(backTapped, isTrue);
  });

  testWidgets('avec trailing : le widget est rendu et reste cliquable', (
    tester,
  ) async {
    var trailingTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WoodBackHeader(
            title: 'INVENTAIRE',
            onBack: () {},
            trailing: IconButton(
              tooltip: 'Ajouter une récompense',
              onPressed: () => trailingTapped = true,
              icon: const Icon(Icons.card_giftcard),
            ),
          ),
        ),
      ),
    );

    expect(find.text('INVENTAIRE'), findsOneWidget);
    expect(find.byTooltip('Ajouter une récompense'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajouter une récompense'));
    expect(trailingTapped, isTrue);
  });

  for (final (flush, right) in [(false, 380.0), (true, 390.0)]) {
    testWidgets('flushTrailing $flush : trailing s\'arrête à $right sur 390', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const end = SizedBox(key: Key('fin'), width: 44, height: 44);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: flush
                ? WoodBackHeader(
                    title: 'SAC',
                    onBack: () {},
                    flushTrailing: true,
                    trailing: end,
                  )
                // Valeur par défaut : rien ne change ailleurs.
                : WoodBackHeader(title: 'FICHE', onBack: () {}, trailing: end),
          ),
        ),
      );
      expect(tester.getRect(find.byKey(const Key('fin'))).right, right);
    });
  }

  testWidgets(
    'avec titleContent : remplace le titre par défaut à la même position, '
    'title reste l\'étiquette d\'accessibilité du bandeau',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WoodBackHeader(
              title: 'FICHE',
              onBack: () {},
              titleContent: const Text('Halltesse Ambrelune'),
            ),
          ),
        ),
      );

      expect(find.text('Halltesse Ambrelune'), findsOneWidget);
      expect(find.text('FICHE'), findsNothing);
      expect(find.bySemanticsLabel('FICHE'), findsOneWidget);
      semanticsHandle.dispose();
    },
  );
}
