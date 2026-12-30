import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_badge.dart';
import '../../../../core/widgets/sheet_list_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/custom_item_enrichment.dart';
import '../../domain/dice_notation_parser.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_slot.dart';
import '../../domain/weight_formatter.dart';
import '../item_glyphs.dart';
import '../custom_item_labels.dart';

/// Ligne d'un objet dans une carte du Sac (`V3Sac.dc.html:60-160`, ticket
/// Project #7 #416).
///
/// - Carte « ÉQUIPÉ » : « Arme · 1 kg », pastille d'état à droite. Une seule
///   pastille, dans l'ordre INVALIDE, HARMONISÉ, SET 2, ÉQUIPÉ ; une arme du
///   set secondaire harmonisée ou invalide porte « SET 2 » puis l'autre.
/// - Carte « DANS LE SAC » : « Consommable · ×2 », poids de la pile à droite,
///   ou pastille HARMONISÉ / INVALIDE et poids dans le sous-titre.
///
/// Le reste de ce que l'app sait de l'objet, absent de la planche, est dans le
/// sous-titre (dé et type de dégâts, CA, « à harmoniser »), dans un mini-badge
/// violet collé au nom (bonus magique, « Infusion ») ou dans une note brique
/// (non maîtrisé, harmonisation invalide).
///
/// Le Butin de groupe garde `CharacterInventoryItemCard`.
class CharacterInventoryItemRow extends StatelessWidget {
  const CharacterInventoryItemRow({
    required this.item,
    required this.onTap,
    this.weaponStats,
    this.notProficient = false,
    this.infusionName,
    this.showDivider = true,
    super.key,
  });

  final CharacterInventoryItem item;
  final VoidCallback onTap;

  /// Données de combat d'une arme, `null` sinon : choisit son glyphe.
  final WeaponAttackStats? weaponStats;

  /// Armure ou bouclier que le personnage ne maîtrise pas
  /// (`domain/armor_proficiency_rules.dart`, P10/F16).
  final bool notProficient;

  /// Infusion d'Artificier posée sur [item], `null` si aucune.
  final String? infusionName;

  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final attunementInvalid = item.isAttuned && item.attunementInvalid;
    final attunementPending =
        item.effectiveRequiresAttunement && !item.isAttuned;
    final dice = _diceLabel;
    final infusionName = this.infusionName;
    final totalWeight = item.totalWeight;
    final weight = totalWeight == null
        ? null
        : l10n.characterInventoryItemCardWeightValue(
            WeightFormatter.format(totalWeight),
          );
    final badges = _stateBadges(l10n, attunementInvalid: attunementInvalid);
    // Le poids est à droite dans le sac, sauf si une pastille prend la place.
    final weightAtRight = !item.equipped && badges.isEmpty;

    final segments = [
      _categoryLabel(l10n),
      // Le dé d'une arme équipée est déjà sur Perso et dans son détail.
      if (dice != null && !item.equipped) dice,
      ..._customSegments(l10n),
      if (!item.equipped || item.quantity > 1)
        l10n.characterInventoryRowQuantity(item.quantity),
      if (weight != null && !weightAtRight) weight,
    ];

    return SheetListRow(
      leading: _tile(),
      title: item.name,
      titleBadge: _titleBadge(l10n),
      subtitle: [
        ...segments,
        if (attunementPending) l10n.characterInventoryRowToAttune,
      ].join(' · '),
      note: notProficient || attunementInvalid
          ? [
              if (notProficient)
                l10n.characterInventoryItemCardNotProficientBadge,
              if (attunementInvalid) l10n.attunementInvalidCardLabel,
            ].join(' · ')
          : null,
      trailing: [
        ...badges,
        if (weight != null && weightAtRight)
          Text(
            weight,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.rowTrailingText,
          ),
      ],
      showDivider: showDivider,
      onTap: onTap,
      semanticsLabel: [
        item.name,
        segments.join(', '),
        if (dice != null && item.equipped) dice,
        if (infusionName != null)
          l10n.characterInventoryItemCardInfusedLabel(infusionName),
        if (attunementPending) l10n.inventoryCardAttunementPendingSemantics,
        if (attunementInvalid) l10n.attunementInvalidCardSemantics,
        if (notProficient)
          l10n.characterInventoryItemCardNotProficientSemantics,
      ].join(', '),
    );
  }

  Widget _tile() {
    final kind = InventoryRowKind.of(item);
    final glyph = kind == InventoryRowKind.weapon
        ? weaponGlyphOf(weaponStats)
        : kind.glyph;
    if (item.isCustom) {
      return SheetRowIconTile.dashed(
        glyph: glyph,
        icon: kind.icon,
        color: kind.color,
      );
    }
    return glyph == null
        ? SheetRowIconTile(icon: kind.icon!, color: kind.color)
        : SheetRowIconTile.glyph(glyph: glyph, color: kind.color);
  }

  String _categoryLabel(AppLocalizations l10n) {
    final armorCategory = item.isCustomArmorOrShield
        ? item.customArmorCategory
        : null;
    return l10n.characterInventoryRowCategory(
      armorCategory == null
          ? InventoryRowKind.of(item).labelKey
          : 'armure_$armorCategory',
    );
  }

  String? get _diceLabel {
    final notation = item.weaponProperties?.damageDice;
    if (notation == null) return null;
    final dice = DiceNotationParser.parse(notation);
    return dice == null ? null : '${dice.count}d${dice.sides}';
  }

  /// Type de dégâts ou CA d'un objet personnalisé enrichi (P7).
  List<String> _customSegments(AppLocalizations l10n) {
    final damageType = item.weaponProperties?.damageType;
    if (item.customKind == CustomItemKinds.weapon && damageType != null) {
      return [customDamageTypeLabel(l10n, damageType).toLowerCase()];
    }
    final armor = item.armorProperties;
    if (!item.isCustomArmorOrShield || armor == null) return const [];
    return [
      item.customKind == CustomItemKinds.shield
          ? l10n.characterInventoryRowShieldBonus(armor.acBase)
          : l10n.characterInventoryRowArmorClass(armor.acBase),
    ];
  }

  Widget? _titleBadge(AppLocalizations l10n) {
    final badges = [
      if (item.magicBonus > 0)
        Semantics(
          label: l10n.magicBonusBadgeSemantics(item.magicBonus),
          excludeSemantics: true,
          child: SheetBadge.magic('+${item.magicBonus}'),
        ),
      // Muet : le libellé de la ligne donne le nom de l'infusion.
      if (infusionName != null)
        ExcludeSemantics(
          child: SheetBadge.magic(l10n.characterItemInfusionBadge),
        ),
    ];
    return switch (badges) {
      [] => null,
      [final only] => only,
      _ => Wrap(
        spacing: SheetListRow.titleBadgeGap,
        runSpacing: 2,
        children: badges,
      ),
    };
  }

  List<Widget> _stateBadges(
    AppLocalizations l10n, {
    required bool attunementInvalid,
  }) {
    final secondSet =
        item.equipped &&
        item.isWeapon &&
        item.weaponSlot == WeaponSlot.secondary;
    return [
      if (secondSet) SheetBadge(l10n.characterInventoryRowSecondSetBadge),
      // Muette : le libellé de la ligne dit déjà l'harmonisation invalide. Les
      // autres pastilles sont le seul endroit où leur état est lu.
      if (attunementInvalid)
        ExcludeSemantics(
          child: SheetBadge(
            l10n.attunementInvalidPill,
            variant: SheetBadgeVariant.brick,
          ),
        )
      else if (item.isAttuned)
        SheetBadge(
          l10n.characterEquipmentRadialCircleAttunedLabel,
          variant: SheetBadgeVariant.violet,
        )
      else if (item.equipped && !secondSet)
        SheetBadge(
          l10n.characterInventoryTabBodyEquippedSectionTitle,
          variant: SheetBadgeVariant.gold,
        ),
    ];
  }
}
