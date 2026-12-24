import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/armor_slot_rules.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_damage_badge_formatter.dart';
import '../../domain/weapon_slot.dart';
import '../../domain/weight_formatter.dart';
import 'item_info_panel.dart';

/// Carte "ÉQUIPEMENT PORTÉ" de l'onglet "Équip." (ticket Project #7 #370,
/// spec DA #366 point 1 "ÉQUIPEMENT PORTÉ... poids par objet") — liste TOUS
/// les objets actuellement équipés ([CharacterInventoryItem.equipped]),
/// quelle que soit leur nature (arme, armure, bouclier, accessoire, ou tout
/// autre objet marqué équipé) : plus large que les 6 cercles de la poupée
/// radiale (qui, eux, ne montrent QUE le set d'armes principal, l'armure,
/// le bouclier et jusqu'à 3 accessoires) — cette carte est la liste
/// exhaustive correspondante, même ordre que [CharacterDetail.inventory]
/// (même convention que l'onglet "Sac", voir `character_inventory_tab_body
/// .dart` : objets équipés en tête, ordre relatif conservé).
///
/// [onTapViewBag] navigue vers l'onglet "Inventaire" (lien "Voir le sac ›",
/// même convention que `CharacterEquippedWeaponsCard.onTapViewBag`) — une
/// pure navigation de consultation, jamais `null` (contrairement aux
/// callbacks d'écriture d'autres cartes de cet onglet) : toujours
/// disponible, y compris en vue partagée/MJ en lecture seule.
class CharacterWornEquipmentCard extends StatelessWidget {
  const CharacterWornEquipmentCard({
    required this.detail,
    required this.onTapViewBag,
    super.key,
  });

  final CharacterDetail detail;
  final VoidCallback onTapViewBag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final equipped = detail.inventory.where((item) => item.equipped).toList();
    final proficiencyBonus = ProficiencyBonusRules.forTotalLevel(
      detail.totalLevel,
    );
    // Calculé une seule fois pour toute la carte (même principe que
    // `CharacterEquipmentRadialHub`), pas une fois par ligne.
    final attackProfile = WeaponAttackProfile.fromDetail(detail);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.characterWornEquipmentCardTitle,
                  style: AppTypography.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTapViewBag,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  // Zone de tap élargie à 44×44 minimum (ticket #366 point
                  // 7) — même recette que `CharacterNameTagChip`/
                  // `_SwapAction` : le visuel du lien reste compact (gabarit
                  // existant de `CharacterEquippedWeaponsCard._ViewBagLink`,
                  // volontairement inchangé ici), seule la zone tapable est
                  // élargie.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          l10n.characterEquippedWeaponsCardViewBagLink,
                          style: AppTypography.body(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (equipped.isEmpty)
            Text(
              l10n.characterWornEquipmentCardEmptyMessage,
              style: AppTypography.body(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            )
          else
            for (var i = 0; i < equipped.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i < equipped.length - 1 ? AppSpacing.xs : 0,
                ),
                child: _WornEquipmentRow(
                  item: equipped[i],
                  detail: detail,
                  proficiencyBonus: proficiencyBonus,
                  attackProfile: attackProfile,
                ),
              ),
        ],
      ),
    );
  }
}

class _WornEquipmentRow extends StatelessWidget {
  const _WornEquipmentRow({
    required this.item,
    required this.detail,
    required this.proficiencyBonus,
    required this.attackProfile,
  });

  final CharacterInventoryItem item;
  final CharacterDetail detail;
  final int proficiencyBonus;

  /// Voir `CharacterWornEquipmentCard.build`.
  final WeaponAttackProfile attackProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categoryKey = item.category ?? item.customCategoryKey ?? 'autre';
    final subtitle = _subtitleFor(l10n);
    final trailing = _trailingFor(l10n);

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => showItemInfoPanel(
        context,
        item: item,
        onUseItem: (_) {},
        onToggleEquipped: (_) {},
        readOnly: true,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: InventoryCategoryRules.colorFor(categoryKey),
              // 6 — valeur pixel-exacte de la maquette source
              // (`V3Equip.dc.html:130` : `border-radius:6px`).
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              InventoryCategoryRules.iconFor(categoryKey),
              size: 17,
              color: AppColors.textOnWood,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          trailing,
        ],
      ),
    );
  }

  /// Sous-titre (2e ligne) — dépend de la nature de [item] :
  /// - arme : "{set} · {dé+mod} {type} · {attaque signée}" (reprend la
  ///   même donnée que `CharacterEquippedWeaponsCard._Weapon`, format
  ///   compact sur une ligne).
  /// - armure : libellé générique de catégorie (`InventoryCategoryRules
  ///   .labelFor`, "Armure" — pas de distinction légère/intermédiaire/
  ///   lourde pour un objet du catalogue, aucune colonne équivalente
  ///   n'existe côté schéma, contrairement à un objet personnalisé via
  ///   `customArmorCategory`, non lu ici pour rester cohérent entre les
  ///   deux provenances) + "CA {base} + Dex".
  /// - bouclier : descripteur fixe "Main secondaire" (toujours vrai pour un
  ///   bouclier, RAW) + "+{base} CA".
  /// - tout le reste (accessoire...) : [CharacterInventoryItem.description]
  ///   si connue, `null` sinon (ligne alors omise, même convention que le
  ///   reste de ce dépôt : jamais un texte vide trompeur).
  String? _subtitleFor(AppLocalizations l10n) {
    if (item.isWeapon) {
      final setLabel =
          (item.weaponSlot ?? WeaponSlot.principal) == WeaponSlot.secondary
          ? l10n.characterWornEquipmentCardWeaponSetSecondaryLabel
          : l10n.characterWornEquipmentCardWeaponSetPrincipalLabel;
      final damageType = item.weaponProperties?.damageType;
      final diceAndModifier = WeaponDamageBadgeFormatter.format(
        item: item,
        abilityScores: detail.abilityScores,
        weaponProficiencyNames: detail.weaponProficiencyNames,
        proficiencyBonus: proficiencyBonus,
        profile: attackProfile,
      );
      final damage = diceAndModifier == null
          ? null
          : (damageType != null
                ? '$diceAndModifier $damageType'
                : diceAndModifier);
      final parts = [setLabel, ?damage];
      return parts.join(' · ');
    }
    switch (ArmorSlotRules.slotOf(item)) {
      case ArmorSlot.armor:
        final acBase = item.armorProperties?.acBase;
        return acBase == null
            ? InventoryCategoryRules.labelFor('armure')
            : l10n.characterWornEquipmentCardArmorSubtitle(
                InventoryCategoryRules.labelFor('armure'),
                acBase,
              );
      case ArmorSlot.shield:
        final acBase = item.armorProperties?.acBase;
        return acBase == null
            ? l10n.characterWornEquipmentCardShieldDescriptor
            : l10n.characterWornEquipmentCardShieldSubtitle(acBase);
      case null:
        return item.description;
    }
  }

  /// Fin de ligne — poids ([CharacterInventoryItem.totalWeight], si connu)
  /// sauf pour un objet actuellement harmonisé, où la pastille "HARMONISÉ"
  /// (même libellé que [CharacterEquipmentCircle], réutilisé) prend sa
  /// place (spec visuelle, maquette source : `V3Equip.dc.html:159/167`) —
  /// aucun des deux ne s'affiche si ni l'un ni l'autre n'est disponible
  /// (poids inconnu, non harmonisé).
  Widget _trailingFor(AppLocalizations l10n) {
    // Ticket Nexus #379 (spec C2) : harmonisation invalide.
    if (item.isAttuned && item.attunementInvalid) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.alertBannerBackground,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.accentBrick, width: 1),
        ),
        child: Text(
          l10n.attunementInvalidPill,
          style: AppTypography.body(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.accentBrick,
          ),
        ),
      );
    }
    if (item.isAttuned) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.conditionAccentBackground,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.accentViolet, width: 1),
        ),
        child: Text(
          l10n.characterEquipmentRadialCircleAttunedLabel,
          style: AppTypography.body(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: AppColors.accentVioletDark,
          ),
        ),
      );
    }
    if (item.totalWeight == null) return const SizedBox.shrink();
    return Text(
      l10n.characterWornEquipmentCardWeightValue(
        WeightFormatter.format(item.totalWeight!),
      ),
      style: AppTypography.body(fontSize: 10.5, color: AppColors.textMuted),
    );
  }
}
