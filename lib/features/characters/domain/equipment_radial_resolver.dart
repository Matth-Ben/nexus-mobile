import 'armor_slot_rules.dart';
import 'character_detail.dart';
import 'character_inventory_item.dart';
import 'weapon_slot.dart';

/// Les 6 emplacements de la poupée d'équipement radiale de l'onglet
/// "Équip." (`CharacterEquipmentRadialHub`, ticket Project #7 #370) — même
/// ordre que les 6 cercles de caractéristiques de l'onglet "Personnage"
/// (`character_radial_vitals_hub.dart::_kAbilityOffsets`, réutilisés à
/// l'identique) : colonne gauche (haut/milieu/bas) = emplacements FIXES
/// Arme principale/Armure/Bouclier, colonne droite (haut/milieu/bas) =
/// emplacements GÉNÉRIQUES accessoire 1/2/3 (n'importe quel objet
/// `CharacterInventoryItem.isWearableAccessory`, décision de Matthias du
/// 21/12/2026, épic #365 point 8 : pas de réservation par type).
enum EquipmentRadialSlotKind {
  /// Colonne gauche, en haut — set `WeaponSlot.principal` uniquement (le set
  /// secondaire, lui, n'apparaît jamais dans la poupée : voir la rangée
  /// "Échanger" dédiée, `CharacterInactiveWeaponSetRow`).
  principalWeapon,

  /// Colonne gauche, au milieu — `ArmorSlot.armor` (voir
  /// `ArmorSlotRules.slotOf`, couvre le catalogue ET les objets
  /// personnalisés/magiques, pas seulement `items.category == 'armure'`).
  armor,

  /// Colonne gauche, en bas — `ArmorSlot.shield`.
  shield,

  /// Colonne droite — un des 3 emplacements génériques, voir
  /// [EquipmentRadialCircle.overflowCount] pour le 3e quand plus de 3
  /// accessoires sont portés simultanément.
  accessory,
}

/// Un des 6 cercles résolus par [EquipmentRadialResolver.resolve] —
/// `item == null` signifie un emplacement VIDE (voir la spec visuelle
/// direction-artistique, ticket #366 point 1 : bordure pointillée, icône
/// "+", pastille "Libre").
class EquipmentRadialCircle {
  const EquipmentRadialCircle({
    required this.kind,
    this.item,
    this.overflowCount = 0,
  });

  final EquipmentRadialSlotKind kind;

  /// Objet actuellement équipé pour ce cercle, `null` si l'emplacement est
  /// vide. Pour [EquipmentRadialSlotKind.principalWeapon]/[armor]/[shield],
  /// au plus UN objet peut occuper l'emplacement simultanément dans son
  /// propre système (décision n° 37 du 20/11/2026 pour armure/bouclier côté
  /// base ; un seul set "principal" par construction côté armes) — pour
  /// [EquipmentRadialSlotKind.accessory], [overflowCount] couvre le
  /// dépassement au-delà des 3 cercles visuels.
  final CharacterInventoryItem? item;

  /// Nombre d'accessoires portés AU-DELÀ des 3 cercles visuels — toujours
  /// `0` pour un cercle qui n'est pas le dernier ([EquipmentRadialSlotKind
  /// .accessory], 3e et dernier élément de la liste renvoyée par
  /// [EquipmentRadialResolver.resolve]) : ticket #366 point 1, "badge +N
  /// sur le 3e cercle, jamais un 4e cercle".
  final int overflowCount;
}

/// Résolution pure (aucune dépendance Flutter) des 6 cercles de la poupée
/// radiale depuis un [CharacterDetail] — isolée de la couche de présentation
/// pour rester testable unitairement (logique métier, voir les conventions
/// de tests de ce dépôt), même gabarit que `ArmorSlotRules`/
/// `WeaponAttackCalculator`.
abstract final class EquipmentRadialResolver {
  /// Toujours exactement 6 éléments, dans l'ordre
  /// [EquipmentRadialSlotKind.principalWeapon], [armor], [shield], puis 3×
  /// [EquipmentRadialSlotKind.accessory] — même ordre que
  /// `character_radial_vitals_hub.dart::_kAbilityOffsets` (colonne gauche
  /// haut/milieu/bas, puis colonne droite haut/milieu/bas).
  static List<EquipmentRadialCircle> resolve(CharacterDetail detail) {
    final inventory = detail.inventory;

    // Set principal uniquement (voir la doc de classe de
    // [EquipmentRadialSlotKind.principalWeapon]) — même filtre que
    // `character_personnage_tab_body.dart` pour la sous-section "SET
    // PRINCIPAL" de `CharacterEquippedWeaponsCard` : un `weaponSlot` à
    // `null` est traité comme principal (ligne jamais rétro-remplie,
    // devrait rester théorique).
    CharacterInventoryItem? principalWeapon;
    for (final item in inventory) {
      if (item.equipped &&
          item.isWeapon &&
          item.weaponSlot != WeaponSlot.secondary) {
        principalWeapon = item;
        break;
      }
    }

    // Armure/bouclier équipés — `ArmorSlotRules.slotOf` couvre le catalogue
    // ET les objets personnalisés/magiques (armor_properties.slot), pas
    // seulement `items.category`. Décision n° 37 (20/11/2026) empêche d'en
    // équiper 2 à la création de ce chantier, mais une fiche ancienne
    // pourrait en avoir 2 : premier trouvé dans l'ordre de [inventory],
    // même convention que [principalWeapon].
    CharacterInventoryItem? armor;
    CharacterInventoryItem? shield;
    for (final item in inventory) {
      if (!item.equipped) continue;
      switch (ArmorSlotRules.slotOf(item)) {
        case ArmorSlot.armor:
          armor ??= item;
        case ArmorSlot.shield:
          shield ??= item;
        case null:
          break;
      }
    }

    // Accessoires portés, dans l'ordre de [inventory] — même ordre que la
    // liste "ÉQUIPEMENT PORTÉ"/l'onglet "Sac" (ticket #366 point 1 : aucun
    // des deux n'applique de tri supplémentaire au-delà de l'ordre renvoyé
    // par le serveur, voir `character_inventory_tab_body.dart`).
    final wornAccessories = [
      for (final item in inventory)
        if (item.equipped && item.isWearableAccessory) item,
    ];
    final shownAccessories = wornAccessories.take(3).toList();
    final overflow = wornAccessories.length > 3
        ? wornAccessories.length - 3
        : 0;

    return [
      EquipmentRadialCircle(
        kind: EquipmentRadialSlotKind.principalWeapon,
        item: principalWeapon,
      ),
      EquipmentRadialCircle(kind: EquipmentRadialSlotKind.armor, item: armor),
      EquipmentRadialCircle(kind: EquipmentRadialSlotKind.shield, item: shield),
      for (var i = 0; i < 3; i++)
        EquipmentRadialCircle(
          kind: EquipmentRadialSlotKind.accessory,
          item: i < shownAccessories.length ? shownAccessories[i] : null,
          // Seul le DERNIER cercle (i == 2) porte le dépassement — ticket
          // #366 point 1 : "+N sur le 3e cercle", jamais sur le 1er/2e.
          overflowCount: i == 2 ? overflow : 0,
        ),
    ];
  }
}
