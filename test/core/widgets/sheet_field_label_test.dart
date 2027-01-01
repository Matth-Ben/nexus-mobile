import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_field_label.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );

  testWidgets('affiché en majuscules, lu en casse normale', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const SheetFieldLabel("Type d'objet"));

    final text = tester.widget<Text>(find.text("TYPE D'OBJET"));
    expect(text.style, AppTypography.cardTitle);
    expect(find.bySemanticsLabel("Type d'objet"), findsOneWidget);
    expect(find.bySemanticsLabel("TYPE D'OBJET"), findsNothing);
    semantics.dispose();
  });

  testWidgets('4 au-dessous (V3SheetHistoire:101), 0 à la demande', (
    tester,
  ) async {
    double gap() =>
        tester.getRect(find.byType(SheetFieldLabel)).bottom -
        tester.getRect(find.byType(Text)).bottom;

    await pump(tester, const SheetFieldLabel('Nom'));
    expect(gap(), 4);
    await pump(tester, const SheetFieldLabel('Nom', gap: 0));
    expect(gap(), 0);
  });
}
