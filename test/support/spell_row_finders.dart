import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';

/// Ligne du sort [name] dans l'onglet « Sorts ».
Finder spellRow(String name) => find.byWidgetPredicate(
  (widget) => widget is SheetListRow && widget.title == name,
);

Finder inSpellRow(String name, Finder matching) =>
    find.descendant(of: spellRow(name), matching: matching);

/// Glyphe du rond de statut du sort [name] : [SheetGlyph.bookmark] (préparé),
/// [SheetGlyph.bookmarkOutline] (non préparé) ou [SheetGlyph.lock] (toujours
/// prêt).
SheetGlyph? spellMarkerGlyph(WidgetTester tester, String name) => tester
    .widget<SheetRowMarker>(inSpellRow(name, find.byType(SheetRowMarker)))
    .glyph;

/// Bouton du rond d'un sort préparable.
Finder spellToggle(int id) =>
    find.byKey(ValueKey('spellPreparationToggle-$id'));

/// Le rond de [name] répond-il au toucher ? `null` : ce n'est pas un bouton.
bool? spellToggleEnabled(WidgetTester tester, String name) =>
    tester.widget<SheetListRow>(spellRow(name)).leadingAction?.enabled;

/// Sous-titre de la ligne du sort [name].
String spellSubtitle(WidgetTester tester, String name) =>
    tester.widget<SheetListRow>(spellRow(name)).subtitle ?? '';

/// Noms des sorts affichés, de haut en bas.
List<String> spellNamesInOrder(WidgetTester tester) {
  final rows = find.byWidgetPredicate((widget) => widget is SheetListRow);
  final tops = [
    for (final element in rows.evaluate())
      (
        (element.widget as SheetListRow).title,
        tester.getTopLeft(find.byElementPredicate((e) => e == element)).dy,
      ),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (name, _) in tops) name];
}
