import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/inventory_category_rules.dart';

/// Feuille "CHOISIR UN OBJET" de l'action "Utiliser" de "Bricolage magique"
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
  return showModalBottomSheet<CharacterInventoryItem>(
    context: context,
    backgroundColor: AppColors.parchmentBg,
    isScrollControlled: true,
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
    return SafeArea(
      child: ConstrainedBox(
        // Même garde-fou que `weapon_slot_picker_sheet.dart` pour le texte
        // agrandi (`10-design-system.md` section 7).
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeaderBar(title: l10n.magicalTinkeringItemPickerSheetTitle),
              if (eligibleItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    l10n.magicalTinkeringItemPickerSheetEmptyMessage,
                    style: AppTypography.body(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final item in eligibleItems) ...[
                          SheetActionRow(
                            icon: item.category != null
                                ? InventoryCategoryRules.iconFor(item.category!)
                                : Icons.inventory_2_outlined,
                            label: item.name,
                            onTap: () => Navigator.of(context).pop(item),
                          ),
                          if (item != eligibleItems.last)
                            const SheetActionDivider(),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
