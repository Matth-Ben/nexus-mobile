import 'armor_proficiency_rules.dart';
import 'armor_slot_rules.dart';
import 'character_detail.dart';
import 'condition_type.dart';
import 'weapon_attack_calculator.dart';

/// Rappel de désavantage affiché en simple texte par la feuille de jet
/// d'attaque d'arme (ticket Project #7 #378, décision de Matthias du
/// 23/12/2026) : le mode Normal/Avantage/Désavantage reste **toujours**
/// choisi par le joueur (décision P2 du 11/11/2026) — un rappel ne
/// présélectionne jamais rien.
enum WeaponAttackReminder {
  /// Arme lourde : désavantage pour une créature de taille P.
  heavyWeapon,

  /// Armure portée non maîtrisée.
  nonProficientArmor,

  /// États actifs sur la fiche.
  poisoned,
  prone,
  blinded,
  restrained,
  frightened,

  /// Arme à distance ou lancée : au-delà de la portée normale.
  beyondNormalRange,

  /// Arme à distance : un ennemi à 1,5 m ou moins.
  enemyWithinFiveFeet,
}

/// Ce que la fiche sait de la situation du personnage au moment d'attaquer,
/// en dehors de l'arme elle-même ([WeaponAttackStats]) : bouclier équipé
/// (bascule « À deux mains » désactivée), armure non maîtrisée et états
/// actifs (rappels de désavantage). Purement informatif, jamais écrit.
class WeaponAttackSituation {
  const WeaponAttackSituation({
    this.shieldEquipped = false,
    this.wearsNonProficientArmor = false,
    this.conditions = const <ConditionType>{},
  });

  /// Construit la situation depuis la fiche. [evaluateArmorProficiency] :
  /// `false` hors fiche du propriétaire (vue partagée/MJ), comme
  /// l'avertissement « armure non maîtrisée » de l'onglet Sac
  /// (`CharacterInventoryTabBody.showArmorProficiencyWarning`).
  factory WeaponAttackSituation.fromDetail(
    CharacterDetail detail, {
    bool evaluateArmorProficiency = true,
  }) {
    var shield = false;
    var nonProficientArmor = false;
    ArmorProficiencyProfile? profile;
    for (final item in detail.inventory) {
      if (!item.equipped) continue;
      switch (ArmorSlotRules.slotOf(item)) {
        case ArmorSlot.shield:
          shield = true;
        case ArmorSlot.armor:
          if (evaluateArmorProficiency) {
            profile ??= ArmorProficiencyProfile.fromDetail(detail);
            if (ArmorProficiencyRules.isNotProficient(item, profile)) {
              nonProficientArmor = true;
            }
          }
        case null:
          break;
      }
    }
    return WeaponAttackSituation(
      shieldEquipped: shield,
      wearsNonProficientArmor: nonProficientArmor,
      conditions: detail.conditions.toSet(),
    );
  }

  /// Situation neutre (aucun bouclier, aucune armure non maîtrisée, aucun
  /// état).
  static const WeaponAttackSituation none = WeaponAttackSituation();

  /// Un bouclier est équipé : pas d'attaque à deux mains possible.
  final bool shieldEquipped;

  /// Une armure portée n'est pas maîtrisée (verdict certain seulement).
  final bool wearsNonProficientArmor;

  /// États actifs (`CharacterDetail.conditions`).
  final Set<ConditionType> conditions;

  /// Rappels applicables à l'arme [stats], dans l'ordre d'affichage.
  List<WeaponAttackReminder> remindersFor(WeaponAttackStats stats) => [
    if (stats.isHeavy) WeaponAttackReminder.heavyWeapon,
    if (wearsNonProficientArmor) WeaponAttackReminder.nonProficientArmor,
    if (conditions.contains(ConditionType.poisoned))
      WeaponAttackReminder.poisoned,
    if (conditions.contains(ConditionType.prone)) WeaponAttackReminder.prone,
    if (conditions.contains(ConditionType.blinded))
      WeaponAttackReminder.blinded,
    if (conditions.contains(ConditionType.restrained))
      WeaponAttackReminder.restrained,
    if (conditions.contains(ConditionType.frightened))
      WeaponAttackReminder.frightened,
    if (stats.isRanged || stats.isThrown)
      WeaponAttackReminder.beyondNormalRange,
    if (stats.isRanged) WeaponAttackReminder.enemyWithinFiveFeet,
  ];
}
