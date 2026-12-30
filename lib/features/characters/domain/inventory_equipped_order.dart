import 'armor_slot_rules.dart';
import 'character_inventory_item.dart';
import 'weapon_slot.dart';

/// Ordre des lignes de la carte « ÉQUIPÉ » du Sac (`V3Sac.dc.html:60-107`,
/// ticket Project #7 #416) : armes du set principal, armure, bouclier, armes
/// du set secondaire, puis le reste. L'ordre d'origine est conservé à
/// l'intérieur de chaque groupe.
abstract final class InventoryEquippedOrder {
  static List<CharacterInventoryItem> apply(
    Iterable<CharacterInventoryItem> items,
  ) {
    final groups = List.generate(5, (_) => <CharacterInventoryItem>[]);
    for (final item in items) {
      groups[_rankOf(item)].add(item);
    }
    return [for (final group in groups) ...group];
  }

  static int _rankOf(CharacterInventoryItem item) {
    // Une arme sans set est traitée comme principale, comme dans la carte
    // « ARMES ÉQUIPÉES ».
    if (item.isWeapon) return item.weaponSlot == WeaponSlot.secondary ? 3 : 0;
    // Armure ou bouclier magique : rangé selon l'emplacement qu'il occupe.
    final slot = ArmorSlotRules.slotOf(item)?.value;
    return switch (slot ?? item.customCategoryKey ?? item.category) {
      'armure' => 1,
      'bouclier' => 2,
      _ => 4,
    };
  }
}
