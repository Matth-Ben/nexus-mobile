import 'character_inventory_item.dart';
import 'signed_modifier_formatter.dart';
import 'weapon_attack_calculator.dart';
import 'weapon_attack_profile.dart';

/// Texte compact "dé(s) de dégâts + modificateur" d'une arme, SANS le type
/// de dégâts (ex. "1d8+4", jamais "1d8+4 contondant" — valeur pixel-exacte
/// de la maquette source de l'onglet "Équip.", `V3Equip.dc.html:76/120`,
/// aux deux endroits qui l'utilisent) — logique partagée par
/// `CharacterEquipmentCircle` (emplacement "Arme principale") et
/// `CharacterInactiveWeaponSetRow` (set inactif, action "Échanger"), ticket
/// Project #7 #370, plutôt que dupliquée aux deux endroits.
///
/// Même calcul de modificateur de dégâts que
/// `CharacterEquippedWeaponsCard._Weapon` (onglet "Personnage") :
/// [WeaponAttackCalculator.statsFor].
abstract final class WeaponDamageBadgeFormatter {
  /// `null` si [item] n'a pas de dé de dégâts connu (ex. arme personnalisée
  /// "Objet simple" mal typée — ne devrait pas arriver pour une arme),
  /// l'appelant retombe alors sur un autre texte (ex. le nom de l'objet).
  ///
  /// [profile] : voir `WeaponAttackProfile.fromDetail` (Arts martiaux,
  /// infusions — ticket Project #7 #378), à fournir pour que la pastille
  /// affiche le même modificateur que la carte « Armes équipées ».
  static String? format({
    required CharacterInventoryItem item,
    required Map<String, int> abilityScores,
    required List<String> weaponProficiencyNames,
    required int proficiencyBonus,
    WeaponAttackProfile profile = WeaponAttackProfile.none,
  }) {
    final dice = item.weaponProperties?.damageDice;
    if (dice == null) return null;
    final stats = WeaponAttackCalculator.statsFor(
      item: item,
      abilityScores: abilityScores,
      proficiencyTokens: weaponProficiencyNames,
      proficiencyBonus: proficiencyBonus,
      profile: profile,
    );
    final modifier = stats?.damageModifier ?? 0;
    return modifier == 0
        ? dice
        : '$dice${SignedModifierFormatter.format(modifier)}';
  }
}
