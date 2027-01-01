import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_menu_row.dart';
import '../../../../core/widgets/sheet_window.dart';

/// Entrée d'un menu d'actions du combat (menu d'en-tête ou de ligne) : un
/// [glyph] de planche ou, à défaut, une [icon] Material.
class CombatMenuEntry {
  const CombatMenuEntry({
    required this.label,
    required this.onTap,
    this.glyph,
    this.icon,
    this.destructive = false,
    this.subtitle,
  });

  final String label;
  final VoidCallback onTap;
  final SheetGlyph? glyph;
  final IconData? icon;

  /// À mettre en dernier (voir [SheetMenuRow.destructive]).
  final bool destructive;

  /// Légende discrète sous [label] — ex. l'avertissement « outil de table » de
  /// la mise en attente (V2).
  final String? subtitle;
}

/// Menu d'actions en feuille basse. L'action est lancée **après** la fermeture
/// de la feuille.
Future<void> showCombatActionMenu(
  BuildContext context, {
  required String title,
  required List<CombatMenuEntry> entries,
}) {
  return showSheetWindow<void>(
    context,
    builder: (sheetContext) => SheetWindow(
      title: title,
      content: SheetMenu(
        children: [
          for (final entry in entries)
            SheetMenuRow(
              glyph: entry.glyph,
              icon: entry.icon,
              label: entry.label,
              subtitle: entry.subtitle,
              destructive: entry.destructive,
              onTap: () {
                Navigator.of(sheetContext).pop();
                entry.onTap();
              },
            ),
        ],
      ),
    ),
  );
}
