import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_menu_row.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/inventory_category_rules.dart';

/// Feuille "Choisir un objet" de l'action "Utiliser" de "Bricolage magique"
/// (ticket Project #7 #374) — liste des objets d'inventaire déjà filtrés aux
/// seuls objets éligibles ([eligibleItems], voir
/// `domain/magical_tinkering_eligible_items.dart::MagicalTinkeringEligibleItems
/// .filter`, appelé par l'appelant AVANT d'ouvrir cette feuille). Un tap
/// ferme la feuille et retourne l'objet choisi ; fermer sans choisir
/// (ou liste vide) renvoie `null`.
///
/// Même gabarit que `weapon_slot_picker_sheet.dart` (le seul autre picker
/// "liste simple" de ce dépôt) : aucune recherche (liste courte en pratique,
/// un inventaire de personnage), contrairement à `pact_weapon_picker_sheet.dart`.
/// Aucune écriture ici : l'appelant calcule le plafond/l'effet le plus
/// ancien à éteindre puis fait l'écriture (voir
/// `character_detail_screen.dart::_openMagicalTinkeringPicker`).
Future<CharacterInventoryItem?> showMagicalTinkeringItemPickerSheet(
  BuildContext context, {
  required List<CharacterInventoryItem> eligibleItems,
}) {
  return showSheetWindow<CharacterInventoryItem>(
    context,
    builder: (sheetContext) =>
        _MagicalTinkeringItemPickerContent(eligibleItems: eligibleItems),
  );
}

class _MagicalTinkeringItemPickerContent extends StatelessWidget {
  const _MagicalTinkeringItemPickerContent({required this.eligibleItems});

  final List<CharacterInventoryItem> eligibleItems;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetWindow(
      title: l10n.magicalTinkeringItemPickerSheetTitle,
      content: eligibleItems.isEmpty
          ? Text(
              l10n.magicalTinkeringItemPickerSheetEmptyMessage,
              style: AppTypography.body(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            )
          : SheetMenu(
              children: [
                for (final item in eligibleItems)
                  SheetMenuRow(
                    icon: item.category != null
                        ? InventoryCategoryRules.iconFor(item.category!)
                        : Icons.inventory_2_outlined,
                    label: item.name,
                    onTap: () => Navigator.of(context).pop(item),
                  ),
              ],
            ),
    );
  }
}
