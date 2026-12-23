import 'package:flutter/material.dart';

import '../../domain/character_detail.dart';
import '../../domain/equipment_radial_resolver.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/weapon_attack_profile.dart';
import 'character_equipment_circle.dart';
import 'character_radial_vitals_hub.dart';

/// Poupée d'équipement radiale de l'onglet "Équip." (ticket Project #7
/// #370, spec DA #366) — réutilise EXACTEMENT le bloc central et la
/// géométrie des 6 positions de [CharacterRadialVitalsHub] (portrait rond,
/// anneau PV, bulle de niveau, pastille PV flottante — "bloc identique sur
/// Perso et sur Équip.", confirmé par le fichier source de la maquette,
/// `V3Equip.dc.html:48`), via son paramètre
/// [CharacterRadialVitalsHub.outerCircles] (extraction partagée, voir sa
/// doc de classe) plutôt qu'une 2e implémentation de ce bloc : zéro risque
/// de divergence pixel avec l'onglet "Personnage", par construction.
///
/// Les 6 cercles eux-mêmes ([CharacterEquipmentCircle]) sont résolus par
/// [EquipmentRadialResolver.resolve] : colonne gauche (haut/milieu/bas) =
/// Arme principale/Armure/Bouclier (emplacements FIXES), colonne droite
/// (haut/milieu/bas) = 3 emplacements "accessoire" GÉNÉRIQUES (n'importe
/// quel objet `CharacterInventoryItem.isWearableAccessory`, décision de
/// Matthias du 21/12/2026).
class CharacterEquipmentRadialHub extends StatelessWidget {
  const CharacterEquipmentRadialHub({
    required this.detail,
    required this.onTapPortrait,
    required this.onTapAdjustHp,
    required this.onTapClasses,
    this.hpActionsDisabled = false,
    super.key,
  });

  final CharacterDetail detail;

  /// Voir `CharacterRadialVitalsHub.onTapPortrait`.
  final VoidCallback onTapPortrait;

  /// Voir `CharacterRadialVitalsHub.onTapAdjustHp`.
  final VoidCallback onTapAdjustHp;

  /// Voir `CharacterRadialVitalsHub.onTapClasses`.
  final VoidCallback onTapClasses;

  /// Voir `CharacterRadialVitalsHub.hpActionsDisabled`.
  final bool hpActionsDisabled;

  @override
  Widget build(BuildContext context) {
    final proficiencyBonus = ProficiencyBonusRules.forTotalLevel(
      detail.totalLevel,
    );
    final circles = EquipmentRadialResolver.resolve(detail);
    final attackProfile = WeaponAttackProfile.fromDetail(detail);

    return CharacterRadialVitalsHub(
      detail: detail,
      onTapPortrait: onTapPortrait,
      onTapAdjustHp: onTapAdjustHp,
      onTapClasses: onTapClasses,
      hpActionsDisabled: hpActionsDisabled,
      outerCircles: [
        for (final circle in circles)
          CharacterEquipmentCircle(
            circle: circle,
            abilityScores: detail.abilityScores,
            weaponProficiencyNames: detail.weaponProficiencyNames,
            proficiencyBonus: proficiencyBonus,
            attackProfile: attackProfile,
          ),
      ],
    );
  }
}
