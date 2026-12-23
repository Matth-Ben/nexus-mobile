import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_damage_badge_formatter.dart';
import '../../domain/weapon_slot.dart';

/// Rangée compacte du set d'armes INACTIF, onglet "Équip." (ticket Project
/// #7 #370, spec DA #366 point 5 : "unifier Prendre en main/Échanger") —
/// l'emplacement "Arme principale" de la poupée radiale
/// (`CharacterEquipmentRadialHub`) montre toujours le set
/// [WeaponSlot.principal] (fixe, voir `EquipmentRadialSlotKind
/// .principalWeapon`), quel que soit le set ACTIF : cette rangée, elle,
/// montre l'AUTRE set (celui qui n'est pas `CharacterDetail
/// .activeWeaponSlot`) avec l'action "Échanger" pour le rendre actif.
///
/// [onSwap] RÉUTILISE le callback déjà câblé au ticket #369 (même
/// `ValueChanged<WeaponSlot>` que `CharacterEquippedWeaponsCard
/// .onSetActiveSlot`, -> `CharacterRepository.setActiveWeaponSlot`) — pas
/// un 2e chemin d'écriture pour `characters.active_weapon_slot`. Cet appel
/// n'écrit QUE ce champ scalaire (voir sa doc de classe), donc atomique par
/// construction (une seule écriture, mise en file hors ligne comme
/// `setInspiration`/`setArmorClassBonus`) : aucun risque d'incohérence
/// transitoire à gérer ici (signalé, pas deviné — voir le rapport de ce
/// ticket).
///
/// `null` masque l'action "Échanger" (vue partagée/MJ en lecture seule,
/// même convention que `CharacterEquippedWeaponsCard.onSetActiveSlot`) —
/// la rangée reste affichée (pure information sur le set inactif).
class CharacterInactiveWeaponSetRow extends StatelessWidget {
  const CharacterInactiveWeaponSetRow({
    required this.detail,
    this.onSwap,
    super.key,
  });

  final CharacterDetail detail;
  final ValueChanged<WeaponSlot>? onSwap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Une seule fois par construction de la rangée (comme
    // `CharacterEquipmentRadialHub`).
    final attackProfile = WeaponAttackProfile.fromDetail(detail);
    final inactiveSlot = detail.activeWeaponSlot == WeaponSlot.principal
        ? WeaponSlot.secondary
        : WeaponSlot.principal;
    final weapons = [
      for (final item in detail.inventory)
        if (item.equipped &&
            item.isWeapon &&
            (item.weaponSlot ?? WeaponSlot.principal) == inactiveSlot)
          item,
    ];
    final label = inactiveSlot == WeaponSlot.principal
        ? l10n.characterInactiveWeaponSetRowPrincipalLabel
        : l10n.characterInactiveWeaponSetRowSecondaryLabel;
    final proficiencyBonus = ProficiencyBonusRules.forTotalLevel(
      detail.totalLevel,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 6, 4),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.parchmentCardAlt,
              border: Border.all(color: AppColors.woodLight, width: 1.5),
            ),
            child: const Icon(
              Icons.swap_horiz,
              size: 17,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.body(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ).copyWith(letterSpacing: 0.3),
                ),
                Text(
                  _valueFor(
                    l10n,
                    weapons,
                    abilityScores: detail.abilityScores,
                    weaponProficiencyNames: detail.weaponProficiencyNames,
                    proficiencyBonus: proficiencyBonus,
                    profile: attackProfile,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (onSwap != null) ...[
            const SizedBox(width: AppSpacing.sm),
            _SwapAction(label: label, onTap: () => onSwap!(inactiveSlot)),
          ],
        ],
      ),
    );
  }

  static String _valueFor(
    AppLocalizations l10n,
    List<CharacterInventoryItem> weapons, {
    required Map<String, int> abilityScores,
    required List<String> weaponProficiencyNames,
    required int proficiencyBonus,
    required WeaponAttackProfile profile,
  }) {
    if (weapons.isEmpty) {
      return l10n.characterInactiveWeaponSetRowEmptyValue;
    }
    if (weapons.length > 1) {
      return l10n.characterInactiveWeaponSetRowMultipleValue(weapons.length);
    }
    final weapon = weapons.single;
    final damage = WeaponDamageBadgeFormatter.format(
      item: weapon,
      abilityScores: abilityScores,
      weaponProficiencyNames: weaponProficiencyNames,
      proficiencyBonus: proficiencyBonus,
      profile: profile,
    );
    return damage == null ? weapon.name : '${weapon.name} · $damage';
  }
}

/// Action "Échanger" — pilule compacte (26px, maquette source), zone de tap
/// invisible élargie à 44×44 minimum (`ConstrainedBox`, ticket #366 point 7
/// : même recette que `CharacterNameTagChip`) puisque son gabarit visuel
/// reste volontairement sous ce plancher.
class _SwapAction extends StatelessWidget {
  const _SwapAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.characterInactiveWeaponSetRowSwapSemantics(label),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Container(
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: AppColors.parchmentCardAlt,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.woodLight, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.swap_horiz,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      l10n.characterInactiveWeaponSetRowSwapAction,
                      style: AppTypography.body(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
