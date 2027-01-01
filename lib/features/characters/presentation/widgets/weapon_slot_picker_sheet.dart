import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_menu_row.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/weapon_slot.dart';

/// Feuille « Choisir un set » — liste fixe des deux [WeaponSlot] (jamais de
/// recherche, contrairement à `pact_weapon_picker_sheet.dart`, prévu pour
/// une longue liste). Un tap ferme la feuille et retourne le set choisi ;
/// fermer sans choisir renvoie `null`.
///
/// Aucune écriture ici : l'appelant calcule le déséquipement automatique
/// éventuel puis fait l'écriture (voir
/// `character_detail_screen.dart::_equipWeaponToSlot`,
/// `domain/weapon_slot_rules.dart::WeaponSlotRules.itemsToAutoUnequip`).
Future<WeaponSlot?> showWeaponSlotPickerSheet(
  BuildContext context, {
  required List<CharacterInventoryItem> equippedWeapons,
  required String currentItemId,
}) {
  return showSheetWindow<WeaponSlot>(
    context,
    builder: (sheetContext) => _WeaponSlotPickerContent(
      equippedWeapons: equippedWeapons,
      currentItemId: currentItemId,
    ),
  );
}

class _WeaponSlotPickerContent extends StatelessWidget {
  const _WeaponSlotPickerContent({
    required this.equippedWeapons,
    required this.currentItemId,
  });

  final List<CharacterInventoryItem> equippedWeapons;
  final String currentItemId;

  String _occupantsLabel(WeaponSlot slot, AppLocalizations l10n) {
    final names = [
      for (final weapon in equippedWeapons)
        if (weapon.weaponSlot == slot && weapon.id != currentItemId)
          weapon.name,
    ];
    return names.isEmpty
        ? l10n.weaponSlotPickerSheetEmptyLabel
        : names.join(', ');
  }

  IconData _iconFor(WeaponSlot slot) => switch (slot) {
    WeaponSlot.principal => Icons.looks_one_outlined,
    WeaponSlot.secondary => Icons.looks_two_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetWindow(
      title: l10n.weaponSlotPickerSheetTitle,
      content: SheetMenu(
        children: [
          for (final slot in WeaponSlot.values)
            SheetMenuRow(
              icon: _iconFor(slot),
              label: slot.label,
              trailingText: _occupantsLabel(slot, l10n),
              onTap: () => Navigator.of(context).pop(slot),
            ),
        ],
      ),
    );
  }
}
