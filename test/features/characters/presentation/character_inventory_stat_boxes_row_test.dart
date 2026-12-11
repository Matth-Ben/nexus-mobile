// Tests de widget de `CharacterInventoryStatBoxesRow` — recettage utilisateur
// (2026-09-15) : quand les boxes tiennent toutes à largeur fixe sur l'écran
// courant (cas courant, 3-4 boxes), elles doivent maintenant s'étirer pour
// occuper toute la largeur disponible au lieu de laisser un espace vide à
// droite, sans perdre le défilement horizontal nécessaire quand 6 boxes ne
// tiennent pas sur un écran étroit.
//
// Palier "grille 2 lignes" ajouté le 11/12/2026 (ticket Project #7) : entre
// la variante étirée et le filet de sécurité défilant, jusqu'à 6 boxes qui
// ne tiennent pas sur une ligne mais dont la ligne la plus large de la
// grille (2 lignes équilibrées) tient sur l'écran courant — composant
// partagé entre l'onglet "Sac" d'un personnage (N=6 ici : pp+gp+ep+sp+cp+
// harm. toutes non nulles) et le "Butin" de groupe (N=5, 5 pièces toujours
// affichées, voir `GroupTreasureStatBoxesResolver`).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/inventory_stat_box.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_stat_boxes_row.dart';

const _threeBoxes = [
  InventoryStatBox(value: '42', unit: 'PO', currency: CurrencyKind.gold),
  InventoryStatBox(value: '6', unit: 'PA', currency: CurrencyKind.silver),
  InventoryStatBox(value: '0/3', unit: 'HARM.'),
];

// N=6 (onglet "Sac" d'un personnage) : pp, gp, ep, sp, cp, harm. toutes non
// nulles — l'ordre canonique de `InventoryStatBoxesResolver`.
const _sixBoxes = [
  InventoryStatBox(value: '1', unit: 'PP', currency: CurrencyKind.platinum),
  InventoryStatBox(value: '42', unit: 'PO', currency: CurrencyKind.gold),
  InventoryStatBox(value: '2', unit: 'PE', currency: CurrencyKind.electrum),
  InventoryStatBox(value: '6', unit: 'PA', currency: CurrencyKind.silver),
  InventoryStatBox(value: '14', unit: 'PC', currency: CurrencyKind.copper),
  InventoryStatBox(value: '0/3', unit: 'HARM.'),
];

// N=5 (Butin de groupe, `GroupTreasureStatBoxesResolver`) : les 5 pièces,
// toujours affichées, jamais de box "HARM." pour un butin commun.
const _fiveBoxes = [
  InventoryStatBox(value: '1', unit: 'PP', currency: CurrencyKind.platinum),
  InventoryStatBox(value: '42', unit: 'PO', currency: CurrencyKind.gold),
  InventoryStatBox(value: '2', unit: 'PE', currency: CurrencyKind.electrum),
  InventoryStatBox(value: '6', unit: 'PA', currency: CurrencyKind.silver),
  InventoryStatBox(value: '14', unit: 'PC', currency: CurrencyKind.copper),
];

Future<void> _pump(
  WidgetTester tester,
  List<InventoryStatBox> boxes, {
  double width = 400,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: CharacterInventoryStatBoxesRow(boxes: boxes)),
    ),
  );
}

/// Le conteneur propre d'une box (celui qui porte sa décoration
/// `parchmentCard`, jamais un conteneur ancêtre plus haut dans l'arbre) —
/// repéré par le texte de son unité, unique dans l'arbre pour chaque jeu de
/// boxes de ce fichier (aucune unité dupliquée). Prédicat sur la
/// décoration plutôt que seulement le type `Container`, pour ne pas dépendre
/// de l'ordre (proche -> lointain, ou l'inverse) dans lequel
/// `find.ancestor` énumère ses résultats.
Finder _boxContainer(String unit) => find.ancestor(
  of: find.text(unit),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration! as BoxDecoration).color == AppColors.parchmentCard,
  ),
);

Size _boxSize(WidgetTester tester, String unit) =>
    tester.getSize(_boxContainer(unit));

double _boxLeft(WidgetTester tester, String unit) =>
    tester.getTopLeft(_boxContainer(unit)).dx;

/// `true` si [unit] est un descendant du `Row` représenté par [rowElement]
/// — sert à vérifier la répartition des boxes entre les 2 lignes de la
/// grille sans comparer leur position verticale (`dy`) : une box "HARM."
/// dont la valeur (ex. "0/3") passe sur 2 lignes dans la largeur fixe de 76
/// px est plus haute que ses voisines, et `Row` les centre par défaut
/// (`crossAxisAlignment.center`) — leurs `dy` respectifs diffèrent donc même
/// en étant bien sur la même ligne logique.
bool _unitInRow(String unit, Element rowElement) => find
    .descendant(
      of: find.byElementPredicate((element) => identical(element, rowElement)),
      matching: find.text(unit),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  testWidgets(
    'peu de boxes (largeur fixe totale sous la largeur d\'écran) : chaque '
    'box est étirée (Expanded) pour occuper toute la largeur, pas de '
    'SingleChildScrollView ni d\'espace vide à droite',
    (tester) async {
      await _pump(tester, _threeBoxes, width: 400);

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(Expanded), findsNWidgets(_threeBoxes.length));

      final rowWidth = tester.getSize(find.byType(Row).first).width;
      // La `Row` occupe toute la largeur disponible (contrainte imposée par
      // `Expanded` au lieu de se limiter à la largeur intrinsèque des boxes,
      // ce qui laissait un espace vide à droite avant ce correctif).
      expect(rowWidth, greaterThan(300));
    },
  );

  testWidgets(
    'beaucoup de boxes sur un écran très étroit (même la grille ne tient '
    'pas) : retombe sur le défilement horizontal à largeur fixe, aucune '
    'box n\'est rognée',
    (tester) async {
      await _pump(tester, _sixBoxes, width: 200);

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(Expanded), findsNothing);
      for (final box in _sixBoxes) {
        expect(find.text(box.unit), findsOneWidget);
      }
    },
  );

  testWidgets(
    'beaucoup de boxes mais écran large : tiennent sans défilement, étirées',
    (tester) async {
      await _pump(tester, _sixBoxes, width: 1200);

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(Expanded), findsNWidgets(_sixBoxes.length));
    },
  );

  testWidgets('la box "HARM." reste non cliquable dans les deux variantes', (
    tester,
  ) async {
    await _pump(tester, _threeBoxes, width: 400);

    await tester.tap(find.text('HARM.'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  group('palier "grille 2 lignes"', () {
    testWidgets(
      'N=5 (Butin de groupe) : 2 lignes équilibrées 3+2, aucun débordement, '
      'ni étirée ni défilante',
      (tester) async {
        await _pump(tester, _fiveBoxes, width: 300);

        final rowFinder = find.descendant(
          of: find.byType(CharacterInventoryStatBoxesRow),
          matching: find.byType(Row),
        );
        final columnFinder = find.descendant(
          of: find.byType(CharacterInventoryStatBoxesRow),
          matching: find.byType(Column),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(SingleChildScrollView), findsNothing);
        expect(find.byType(Expanded), findsNothing);
        expect(rowFinder, findsNWidgets(2));

        final rows = tester.widgetList<Row>(rowFinder).toList();
        expect(rows[0].mainAxisAlignment, MainAxisAlignment.start);
        expect(rows[1].mainAxisAlignment, MainAxisAlignment.start);

        final column = tester.widget<Column>(columnFinder.first);
        expect(column.crossAxisAlignment, CrossAxisAlignment.start);

        // Ligne 1 = 3 premières boxes (PP, PO, PE), ligne 2 = les 2
        // suivantes (PA, PC), dans l'ordre canonique.
        final rowElements = rowFinder.evaluate().toList();
        final row1 = rowElements[0];
        final row2 = rowElements[1];
        for (final unit in ['PP', 'PO', 'PE']) {
          expect(_unitInRow(unit, row1), isTrue, reason: unit);
        }
        for (final unit in ['PA', 'PC']) {
          expect(_unitInRow(unit, row2), isTrue, reason: unit);
        }
        // Ligne 1 bien au-dessus de la ligne 2 (position du `Row` lui-même,
        // jamais celle d'un texte qui pourrait être recentré verticalement
        // si une box voisine est plus haute — voir la doc de [_unitInRow]).
        expect(
          tester
              .getTopLeft(find.byElementPredicate((e) => identical(e, row1)))
              .dy,
          lessThan(
            tester
                .getTopLeft(find.byElementPredicate((e) => identical(e, row2)))
                .dy,
          ),
        );

        // Tailles de box identiques entre les 2 lignes (largeur fixe 76,
        // jamais étirée indépendamment par ligne).
        final sizes = [
          for (final box in _fiveBoxes) _boxSize(tester, box.unit),
        ];
        for (final size in sizes) {
          expect(size.width, sizes.first.width);
        }

        // Alignement : les deux lignes démarrent au même bord gauche
        // (`Column` crossAxisAlignment.start + `Row` mainAxisAlignment.start).
        expect(_boxLeft(tester, 'PP'), _boxLeft(tester, 'PA'));
      },
    );

    testWidgets(
      'N=6 (Sac d\'un personnage, pp+gp+ep+sp+cp+harm. non nulles) : 2 '
      'lignes équilibrées 3+3, aucun débordement, ni étirée ni défilante',
      (tester) async {
        await _pump(tester, _sixBoxes, width: 300);

        final rowFinder = find.descendant(
          of: find.byType(CharacterInventoryStatBoxesRow),
          matching: find.byType(Row),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(SingleChildScrollView), findsNothing);
        expect(find.byType(Expanded), findsNothing);
        expect(rowFinder, findsNWidgets(2));

        final rowElements = rowFinder.evaluate().toList();
        final row1 = rowElements[0];
        final row2 = rowElements[1];
        for (final unit in ['PP', 'PO', 'PE']) {
          expect(_unitInRow(unit, row1), isTrue, reason: unit);
        }
        for (final unit in ['PA', 'PC', 'HARM.']) {
          expect(_unitInRow(unit, row2), isTrue, reason: unit);
        }
        expect(
          tester
              .getTopLeft(find.byElementPredicate((e) => identical(e, row1)))
              .dy,
          lessThan(
            tester
                .getTopLeft(find.byElementPredicate((e) => identical(e, row2)))
                .dy,
          ),
        );

        final sizes = [for (final box in _sixBoxes) _boxSize(tester, box.unit)];
        for (final size in sizes) {
          expect(size.width, sizes.first.width);
        }

        expect(_boxLeft(tester, 'PP'), _boxLeft(tester, 'PA'));

        // La box "HARM." (dernière, ligne 2) reste non cliquable.
        await tester.tap(find.text('HARM.'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'N=5 sur un écran large : reste la variante étirée (1 ligne), jamais '
      'la grille',
      (tester) async {
        await _pump(tester, _fiveBoxes, width: 1200);

        expect(find.byType(SingleChildScrollView), findsNothing);
        expect(find.byType(Expanded), findsNWidgets(_fiveBoxes.length));
        expect(find.byType(Row), findsNWidgets(1));
      },
    );
  });
}
