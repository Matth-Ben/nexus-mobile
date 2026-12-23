import 'armor_proficiency_rules.dart';
import 'armor_slot_rules.dart';
import 'character_detail.dart';
import 'character_inventory_item.dart';
import 'condition_type.dart';
import 'weapon_attack_calculator.dart';

/// Rappel de désavantage affiché en simple texte par la feuille de jet
/// d'attaque d'arme (ticket Project #7 #378, décisions de Matthias du
/// 23/12/2026) : le mode Normal/Avantage/Désavantage reste **toujours**
/// choisi par le joueur (décision P2 du 11/11/2026) — un rappel ne
/// présélectionne jamais rien.
enum WeaponAttackReminder {
  /// 2014 : arme lourde maniée par une créature de taille P. Jamais émis
  /// tant que la taille n'est pas connue ([WeaponAttackSituation.isSmall]).
  heavyWeaponSmall,

  /// 2024 : arme lourde de corps à corps et Force inférieure à 13.
  heavyWeaponLowStrength,

  /// 2024 : arme lourde à distance et Dextérité inférieure à 13.
  heavyWeaponLowDexterity,

  /// Armure portée non maîtrisée.
  nonProficientArmor,

  /// 2014 seulement : bouclier équipé non maîtrisé.
  nonProficientShield,

  /// États actifs sur la fiche.
  poisoned,
  prone,
  blinded,
  restrained,
  frightened,

  /// Arme à distance ou lancée : au-delà de la portée normale.
  beyondNormalRange,

  /// Arme à distance ou lancée : un ennemi à 1,5 m ou moins (V2).
  enemyWithinFiveFeet,
}

/// Ce que la fiche sait de la situation du personnage au moment d'attaquer,
/// en dehors de l'arme elle-même ([WeaponAttackStats]) : bouclier équipé
/// (bascule « À deux mains » désactivée), armure/bouclier non maîtrisés,
/// états actifs, édition et Force/Dextérité (rappels de désavantage).
/// Purement informatif, jamais écrit.
class WeaponAttackSituation {
  const WeaponAttackSituation({
    this.shieldEquipped = false,
    this.wearsNonProficientArmor = false,
    this.wearsNonProficientShield = false,
    this.conditions = const <ConditionType>{},
    this.edition = '2014',
    this.strengthScore,
    this.dexterityScore,
    this.isSmall = false,
  });

  /// Construit la situation depuis la fiche. [evaluateArmorProficiency] :
  /// `false` hors fiche du propriétaire (vue partagée/MJ), comme
  /// l'avertissement « armure non maîtrisée » de l'onglet Sac
  /// (`CharacterInventoryTabBody.showArmorProficiencyWarning`).
  ///
  /// La taille de la race n'est pas connue de l'app (aucune donnée côté
  /// fiche) : [isSmall] reste `false`, le rappel 2014 « arme lourde » n'est
  /// donc jamais affiché (décision de Matthias du 23/12/2026 : pas de
  /// rappel sans taille connue).
  factory WeaponAttackSituation.fromDetail(
    CharacterDetail detail, {
    bool evaluateArmorProficiency = true,
  }) {
    var shield = false;
    var nonProficientArmor = false;
    var nonProficientShield = false;
    ArmorProficiencyProfile? profile;
    bool notProficient(CharacterInventoryItem item) {
      if (!evaluateArmorProficiency) return false;
      profile ??= ArmorProficiencyProfile.fromDetail(detail);
      return ArmorProficiencyRules.isNotProficient(item, profile!);
    }

    for (final item in detail.inventory) {
      if (!item.equipped) continue;
      switch (ArmorSlotRules.slotOf(item)) {
        case ArmorSlot.shield:
          shield = true;
          if (notProficient(item)) nonProficientShield = true;
        case ArmorSlot.armor:
          if (notProficient(item)) nonProficientArmor = true;
        case null:
          break;
      }
    }
    return WeaponAttackSituation(
      shieldEquipped: shield,
      wearsNonProficientArmor: nonProficientArmor,
      wearsNonProficientShield: nonProficientShield,
      conditions: detail.conditions.toSet(),
      edition: detail.edition,
      strengthScore: detail.abilityScores['str'],
      dexterityScore: detail.abilityScores['dex'],
    );
  }

  /// Situation neutre (aucun bouclier, aucune armure non maîtrisée, aucun
  /// état, règles 2014).
  static const WeaponAttackSituation none = WeaponAttackSituation();

  /// Seuil de Force/Dextérité de l'arme lourde en 2024.
  static const int heavyWeaponMinimumScore = 13;

  /// Un bouclier est équipé : pas d'attaque à deux mains possible.
  final bool shieldEquipped;

  /// Une armure portée n'est pas maîtrisée (verdict certain seulement).
  final bool wearsNonProficientArmor;

  /// Un bouclier équipé n'est pas maîtrisé (verdict certain seulement) —
  /// rappel en 2014 seulement (décision de Matthias du 23/12/2026).
  final bool wearsNonProficientShield;

  /// États actifs (`CharacterDetail.conditions`).
  final Set<ConditionType> conditions;

  /// `CharacterDetail.edition` ('2014'/'2024').
  final String edition;

  /// Valeurs de Force/Dextérité (`null` si inconnues : aucun rappel 2024).
  final int? strengthScore;
  final int? dexterityScore;

  /// Personnage de taille P (2014, arme lourde). `false` tant que la taille
  /// n'est pas une donnée de l'app.
  final bool isSmall;

  bool get is2024 => edition == '2024';

  bool _below(int? score) => score != null && score < heavyWeaponMinimumScore;

  /// Rappels applicables à l'arme [stats], dans l'ordre d'affichage.
  List<WeaponAttackReminder> remindersFor(WeaponAttackStats stats) {
    final rangedOrThrown = stats.isRanged || stats.isThrown;
    return [
      if (stats.isHeavy && !is2024 && isSmall)
        WeaponAttackReminder.heavyWeaponSmall,
      if (stats.isHeavy && is2024 && !stats.isRanged && _below(strengthScore))
        WeaponAttackReminder.heavyWeaponLowStrength,
      if (stats.isHeavy && is2024 && stats.isRanged && _below(dexterityScore))
        WeaponAttackReminder.heavyWeaponLowDexterity,
      if (wearsNonProficientArmor) WeaponAttackReminder.nonProficientArmor,
      if (wearsNonProficientShield && !is2024)
        WeaponAttackReminder.nonProficientShield,
      if (conditions.contains(ConditionType.poisoned))
        WeaponAttackReminder.poisoned,
      if (conditions.contains(ConditionType.prone)) WeaponAttackReminder.prone,
      if (conditions.contains(ConditionType.blinded))
        WeaponAttackReminder.blinded,
      if (conditions.contains(ConditionType.restrained))
        WeaponAttackReminder.restrained,
      if (conditions.contains(ConditionType.frightened))
        WeaponAttackReminder.frightened,
      if (rangedOrThrown) WeaponAttackReminder.beyondNormalRange,
      if (rangedOrThrown) WeaponAttackReminder.enemyWithinFiveFeet,
    ];
  }
}
