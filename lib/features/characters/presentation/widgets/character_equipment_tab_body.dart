import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/weapon_slot.dart';
import 'character_classes_sheet.dart';
import 'character_equipment_radial_hub.dart';
import 'character_equipment_summary_row.dart';
import 'character_inactive_weapon_set_row.dart';
import 'character_inventory_tab_body.dart';
import 'character_worn_equipment_card.dart';

/// Contenu de l'onglet "Équip." — poupée d'équipement radiale (ticket
/// Project #7 #370, epic #365, spec DA #366) : remplace l'état provisoire
/// minimal du ticket #368 ("écran provisoire minimal", 5 onglets
/// pleinement fonctionnels) par le contenu réel.
///
/// Composition (de haut en bas, voir la spec #366) :
/// 1. [CharacterEquipmentSummaryRow] : tuile de résumé CA/Discrétion
///    agrégée/Charge/Harmonisés.
/// 2. [CharacterEquipmentRadialHub] : même bloc central que
///    `CharacterRadialVitalsHub` de l'onglet "Personnage" (portrait/anneau
///    PV/bulle de niveau/pastille PV) + 6 cercles d'équipement (Arme
///    principale/Armure/Bouclier à gauche, 3 accessoires génériques à
///    droite).
/// 3. [CharacterInactiveWeaponSetRow] : set d'armes INACTIF + action
///    "Échanger" (réutilise [onSetActiveWeaponSlot], même callback que le
///    lien "Prendre en main" de l'onglet "Personnage", ticket #369).
/// 4. [CharacterWornEquipmentCard] : liste "ÉQUIPEMENT PORTÉ" (poids par
///    objet) + lien "Voir le sac ›" ([onTapViewBag]).
///
/// Callbacks d'ÉCRITURE nullables ([onTapLevelUp],
/// [onSetActiveWeaponSlot]) : `null` en vue partagée/MJ en lecture seule
/// (`SharedCharacterViewScreen`), même convention que
/// `CharacterPersonnageTabBody`. [onTapPortrait]/[onTapAdjustHp] restent
/// des [VoidCallback] non-nullables (no-op côté vue partagée) — même
/// convention que [CharacterRadialVitalsHub]/`CharacterPersonnageTabBody`.
/// [onTapViewBag] n'est, lui, jamais nullable : une pure navigation de
/// consultation, toujours disponible.
class CharacterEquipmentTabBody extends StatelessWidget {
  const CharacterEquipmentTabBody({
    required this.detail,
    required this.onTapPortrait,
    required this.onTapAdjustHp,
    required this.hpActionsDisabled,
    required this.onTapViewBag,
    this.onTapLevelUp,
    this.onSetActiveWeaponSlot,
    this.onOpenInvalidAttunementItem,
    super.key,
  });

  /// Tap sur le bandeau « harmonisation invalide » quand un seul objet est
  /// concerné (ticket Nexus #379, spec C6) : ouvre sa feuille d'action
  /// (onglet Sac). `null` : bandeau non interactif.
  final ValueChanged<CharacterInventoryItem>? onOpenInvalidAttunementItem;

  final CharacterDetail detail;
  final VoidCallback onTapPortrait;
  final VoidCallback onTapAdjustHp;
  final bool hpActionsDisabled;
  final VoidCallback onTapViewBag;

  /// Voir `CharacterPersonnageTabBody.onTapLevelUp` — propagé à
  /// `showCharacterClassesSheet` (tap sur la bulle de niveau du bloc
  /// central).
  final VoidCallback? onTapLevelUp;

  /// Voir `CharacterEquippedWeaponsCard.onSetActiveSlot`/
  /// `CharacterPersonnageTabBody.onSetActiveWeaponSlot` — même callback
  /// partagé (ticket #369), jamais un 2e chemin d'écriture pour
  /// `characters.active_weapon_slot`.
  final ValueChanged<WeaponSlot>? onSetActiveWeaponSlot;

  void _openClassesSheet(BuildContext context) {
    showCharacterClassesSheet(
      context,
      detail: detail,
      onTapLevelUp: onTapLevelUp,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        CharacterEquipmentSummaryRow(detail: detail),
        if (detail.invalidAttunedItems case final invalid
            when invalid.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          InvalidAttunementBanner(
            invalidItems: invalid,
            onOpenItem: onOpenInvalidAttunementItem,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        CharacterEquipmentRadialHub(
          detail: detail,
          onTapPortrait: onTapPortrait,
          onTapAdjustHp: onTapAdjustHp,
          onTapClasses: () => _openClassesSheet(context),
          hpActionsDisabled: hpActionsDisabled,
        ),
        const SizedBox(height: AppSpacing.blockGap),
        CharacterInactiveWeaponSetRow(
          detail: detail,
          onSwap: onSetActiveWeaponSlot,
        ),
        const SizedBox(height: AppSpacing.blockGap),
        CharacterWornEquipmentCard(detail: detail, onTapViewBag: onTapViewBag),
      ],
    );
  }
}
