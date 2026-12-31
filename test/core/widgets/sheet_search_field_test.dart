// Champ de recherche des pages de la Fiche V3 (ticket Project #7 #417) :
// variante permanente (Apt.) et variante qui se ferme (Sac).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_search_field.dart';

import '../../support/sheet_glyph_finders.dart';
import 'display_scale_helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  late TextEditingController controller;
  late FocusNode focusNode;
  late List<String> changes;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
    changes = [];
  });

  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Future<void> pump(
    WidgetTester tester, {
    VoidCallback? onClose,
    double scale = 1,
  }) => pumpScaled(
    tester,
    SheetSearchField(
      controller: controller,
      focusNode: focusNode,
      hintText: 'Rechercher',
      clearTooltip: 'Effacer',
      closeTooltip: onClose == null ? null : 'Fermer',
      onClose: onClose,
      onChanged: changes.add,
    ),
    scale: scale,
    surface: const Size(358, 800),
  );

  final field = find.byType(SheetSearchField);
  final cross = find.descendant(of: field, matching: find.byType(InkWell));

  testWidgets('permanent : 34 de haut, texte jusqu’à 12 du bord, sans croix '
      'tant qu’il est vide', (tester) async {
    await pump(tester);
    final rect = tester.getRect(field);
    expect(rect.size, const Size(358, 34));
    expect(cross, findsNothing);
    final glyph = tester.getRect(find.byType(SheetGlyphIcon));
    expect(glyph.size, const Size.square(14));
    // Bordure de 2 et 10.
    expect(glyph.left - rect.left, 12);
    expect(rect.right - tester.getRect(find.byType(TextField)).right, 12);
  });

  testWidgets('croix de 12 à 19 du bord droit, comme la loupe à gauche, zone '
      'de 44 au bord du champ', (tester) async {
    await pump(tester, onClose: () {});
    final rect = tester.getRect(field);
    final icon = findSheetGlyph(SheetGlyph.close);
    final widget = tester.widget<SheetGlyphIcon>(icon);
    expect((widget.size, widget.color), (12, AppColors.textMuted));
    final center = tester.getCenter(icon);
    expect(rect.right - center.dx, 19);
    expect(
      tester.getCenter(findSheetGlyph(SheetGlyph.search)).dx - rect.left,
      19,
    );
    expect(center.dy, rect.center.dy);
    final zone = tester.getRect(cross);
    expect(zone.width, 44);
    expect(rect.right - zone.right, 2);
  });

  testWidgets('permanent : la croix efface, garde le focus, puis disparaît', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'arc');
    await tester.pump();
    expect(cross, findsOneWidget);
    expect(find.byTooltip('Effacer'), findsOneWidget);
    expect(tester.getSize(field).height, 34);

    await tester.tap(cross);
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(changes, ['arc', '']);
    expect(focusNode.hasFocus, isTrue);
    expect(cross, findsNothing);
  });

  testWidgets('avec fermeture : la croix efface, puis ferme', (tester) async {
    var closed = 0;
    await pump(tester, onClose: () => closed++);
    expect(find.byTooltip('Fermer'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'arc');
    await tester.pump();
    expect(find.byTooltip('Effacer'), findsOneWidget);

    await tester.tap(cross);
    await tester.pump();
    expect(closed, 0);
    expect(controller.text, isEmpty);
    await tester.tap(cross);
    expect(closed, 1);
  });

  testWidgets('toucher un bord du champ donne le focus', (tester) async {
    await pump(tester);
    expect(focusNode.hasFocus, isFalse);
    await tester.tapAt(tester.getTopLeft(field) + const Offset(20, 4));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('grande police : le champ grandit, rien ne déborde', (
    tester,
  ) async {
    await pump(tester, scale: 3);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(field).height, greaterThan(34));
  });

  test('fermeture sans libellé, ou libellé sans fermeture : refusé', () {
    SheetSearchField build({String? closeTooltip, VoidCallback? onClose}) =>
        SheetSearchField(
          controller: controller,
          focusNode: focusNode,
          hintText: '',
          clearTooltip: '',
          closeTooltip: closeTooltip,
          onClose: onClose,
          onChanged: (_) {},
        );
    expect(() => build(closeTooltip: 'Fermer'), throwsAssertionError);
    expect(() => build(onClose: () {}), throwsAssertionError);
  });
}
