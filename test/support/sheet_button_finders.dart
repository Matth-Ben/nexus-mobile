// Recherche des boutons V3 d'une fenêtre (`SheetButton`) par rôle : un test qui
// attend une action principale échoue si elle devient secondaire ou
// destructive.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';

/// [label] : libellé affiché, donc en majuscules ; `null` pour tout libellé.
Finder primarySheetButton([String? label]) =>
    _sheetButton(SheetButtonRole.primary, label);

/// Voir [primarySheetButton].
Finder secondarySheetButton([String? label]) =>
    _sheetButton(SheetButtonRole.secondary, label);

/// Voir [primarySheetButton].
Finder destructiveSheetButton([String? label]) =>
    _sheetButton(SheetButtonRole.destructive, label);

Finder _sheetButton(SheetButtonRole role, String? label) =>
    find.byWidgetPredicate(
      (widget) =>
          widget is SheetButton &&
          widget.role == role &&
          (label == null || widget.label.toUpperCase() == label),
      description:
          'SheetButton ${role.name}${label == null ? '' : ' « $label »'}',
    );
