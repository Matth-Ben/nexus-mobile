import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/inventory_category_rules.dart';

/// Feuille "CHOISIR UN OBJET" de la sheet "Gérer mes infusions" (Artificier,
/// ticket Project #7 #375 — lève D93) : liste des objets d'inventaire déjà
/// filtrés aux seuls objets NON magiques ([eligibleItems], voir
/// `domain/non_magical_inventory_items.dart::NonMagicalInventoryItems
/// .filter`, appelé par l'appelant AVANT d'ouvrir cette feuille) — **aucun
/// filtre "équipé"** (RAW confirmée par `regles-dnd` : un objet infusé n'a
/// aucune obligation d'être équipé). Un tap ferme la feuille et retourne
/// l'objet choisi ; fermer sans choisir (ou liste vide) renvoie `null`.
///
/// Calquée presque à l'identique sur
/// `magical_tinkering_item_picker_sheet.dart` (même gabarit "CHOISIR UN
/// OBJET", `SheetHeaderBar` + `Flexible > SingleChildScrollView`) — clé
/// dédiée plutôt que réutilisée, cette feuille est empilée PAR-DESSUS
/// `infusion_management_sheet.dart` (deux sheets modales superposées),
/// jamais seule.
///
/// Aucune écriture ici : l'appelant (`infusion_management_sheet.dart`) fait
/// l'écriture (`CharacterRepository.setCharacterInfusedItem`) une fois
/// l'objet choisi.
Future<CharacterInventoryItem?> showInfusionItemPickerSheet(
  BuildContext context, {
  required List<CharacterInventoryItem> eligibleItems,
}) {
  return showModalBottomSheet<CharacterInventoryItem>(
    context: context,
    backgroundColor: AppColors.parchmentBg,
    isScrollControlled: true,
    builder: (sheetContext) =>
        _InfusionItemPickerContent(eligibleItems: eligibleItems),
  );
}

class _InfusionItemPickerContent extends StatelessWidget {
  const _InfusionItemPickerContent({required this.eligibleItems});

  final List<CharacterInventoryItem> eligibleItems;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: ConstrainedBox(
        // Même garde-fou que `magical_tinkering_item_picker_sheet.dart` pour
        // le texte agrandi (`10-design-system.md` section 7).
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeaderBar(title: l10n.infusionItemPickerSheetTitle),
              if (eligibleItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    l10n.infusionItemPickerSheetEmptyMessage,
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
