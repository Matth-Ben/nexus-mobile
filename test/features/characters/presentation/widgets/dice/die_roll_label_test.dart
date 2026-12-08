import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_roll_label.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('texte libre affiché ("Retenu"/"Écarté")', (tester) async {
    await pump(tester, const DieRollLabel(text: 'Retenu', emphasized: true));
    expect(find.text('Retenu'), findsOneWidget);
  });

  testWidgets('réutilisable pour "Dizaines"/"Unités" (d100, pas encore '
      'câblé sur un écran)', (tester) async {
    await pump(tester, const DieRollLabel(text: 'Dizaines', emphasized: true));
    expect(find.text('Dizaines'), findsOneWidget);
    await pump(tester, const DieRollLabel(text: 'Unités', emphasized: false));
    expect(find.text('Unités'), findsOneWidget);
  });

  testWidgets('emphasized : textPrimary / textSecondary', (tester) async {
    await pump(tester, const DieRollLabel(text: 'A', emphasized: true));
    expect(
      tester.widget<Text>(find.text('A')).style!.color,
      AppColors.textPrimary,
    );
    await pump(tester, const DieRollLabel(text: 'B', emphasized: false));
    expect(
      tester.widget<Text>(find.text('B')).style!.color,
      AppColors.textSecondary,
    );
  });

  testWidgets('textKey posé sur le Text interne (pas sur le widget)', (
    tester,
  ) async {
    await pump(
      tester,
      const DieRollLabel(
        text: 'Retenu',
        emphasized: true,
        textKey: ValueKey('die-label-kept'),
      ),
    );
    final text = tester.widget<Text>(
      find.byKey(const ValueKey('die-label-kept')),
    );
    expect(text.data, 'Retenu');
  });
}
