// Tests directs de `SheetSplitRow` (ticket Project #7 #416) : répartition,
// largeur infinie, intrinsèques, mesure à blanc égale à la mise en page. La
// répartition dans un en-tête de carte et dans une ligne de liste est testée
// dans `sheet_card_test.dart` et `sheet_list_row_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_split_row.dart';

import 'display_scale_helpers.dart';

const _title = Text('ARMES ÉQUIPÉES DU PERSONNAGE', key: ValueKey('start'));

Text _badge(String label) => Text(
  label,
  key: const ValueKey('end'),
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: AppTypography.badgeMini,
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double maxWidth = 300,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: UnconstrainedBox(
          alignment: Alignment.topLeft,
          constrainedAxis: Axis.vertical,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Align(
              alignment: Alignment.topLeft,
              heightFactor: 1,
              widthFactor: 1,
              child: child,
            ),
          ),
        ),
      ),
    ),
  ),
);

RenderBox _row(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(SheetSplitRow));

Rect _start(WidgetTester tester) =>
    tester.getRect(find.byKey(const ValueKey('start')));

Rect _end(WidgetTester tester) =>
    tester.getRect(find.byKey(const ValueKey('end')));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('largeur bornée : blocs aux deux bouts, centrés en hauteur', (
    tester,
  ) async {
    await _pump(tester, SheetSplitRow(start: _title, end: _badge('EN MAIN')));
    final row = tester.getRect(find.byType(SheetSplitRow));
    expect(row.width, 300);
    expect(_start(tester).left, row.left);
    expect(_end(tester).right, row.right);
    expect(_end(tester).center.dy, closeTo(_start(tester).center.dy, 0.01));
  });

  testWidgets('packed : fin collée au début, rangée réduite à son contenu', (
    tester,
  ) async {
    await _pump(
      tester,
      SheetSplitRow(packed: true, gap: 5, start: _title, end: _badge('C')),
    );
    expect(_end(tester).left - _start(tester).right, closeTo(5, 0.01));
    expect(
      tester.getRect(find.byType(SheetSplitRow)).right,
      closeTo(_end(tester).right, 0.01),
    );
  });

  testWidgets('largeur infinie : largeurs naturelles et gap', (tester) async {
    await _pump(
      tester,
      SheetSplitRow(start: _title, end: _badge('EN MAIN')),
      maxWidth: double.infinity,
    );
    expect(tester.takeException(), isNull);
    expect(_row(tester).constraints.maxWidth, double.infinity);
    expect(_end(tester).left - _start(tester).right, closeTo(8, 0.01));
    expect(
      _row(tester).size.width,
      closeTo(_start(tester).width + 8 + _end(tester).width, 0.01),
    );
  });

  testWidgets('intrinsèques : somme des blocs et du gap, hauteur de la mise '
      'en page à cette largeur', (tester) async {
    await _pump(tester, SheetSplitRow(start: _title, end: _badge('EN MAIN')));
    final row = _row(tester);
    final start = tester.renderObject<RenderBox>(
      find.byKey(const ValueKey('start')).first,
    );
    final end = tester.renderObject<RenderBox>(
      find.byKey(const ValueKey('end')).first,
    );
    const inf = double.infinity;
    expect(
      row.getMinIntrinsicWidth(inf),
      start.getMinIntrinsicWidth(inf) + 8 + end.getMinIntrinsicWidth(inf),
    );
    expect(
      row.getMaxIntrinsicWidth(inf),
      start.getMaxIntrinsicWidth(inf) + 8 + end.getMaxIntrinsicWidth(inf),
    );
    // Une ligne si tout tient, deux ou plus si le titre doit passer à la
    // ligne.
    final oneLine = row.getMinIntrinsicHeight(inf);
    expect(oneLine, row.getMaxIntrinsicHeight(inf));
    expect(row.getMinIntrinsicHeight(150), greaterThan(oneLine * 1.5));
  });

  // Titre sur une ligne, titre passé à la ligne, fin coupée ; ligne de base
  // des deux blocs à des hauteurs différentes.
  for (final width in [300.0, 170.0, 60.0, double.infinity]) {
    for (final priority in SheetSplitPriority.values) {
      for (final packed in [false, true]) {
        testWidgets('mesure à blanc = mise en page ($width dp, priorité '
            '${priority.name}, packed $packed)', (tester) async {
          await _pump(
            tester,
            Baseline(
              baseline: 40,
              baselineType: TextBaseline.alphabetic,
              child: SheetSplitRow(
                priority: priority,
                packed: packed,
                start: _title,
                end: _badge('EN MAIN'),
              ),
            ),
            maxWidth: width,
          );
          expect(tester.takeException(), isNull);
          final row = _row(tester);
          expect(row.getDryLayout(row.constraints), row.size);
          final dry = row.getDryBaseline(
            row.constraints,
            TextBaseline.alphabetic,
          );
          // `Baseline` place la ligne de base réelle à 40 du haut.
          final top = tester.getRect(find.byType(Baseline)).top;
          expect(
            tester.getRect(find.byType(SheetSplitRow)).top + dry!,
            closeTo(top + 40, 0.01),
          );
        });
      }
    }
  }
}
