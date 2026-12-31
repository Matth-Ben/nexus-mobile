import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/modified_badge.dart';
import '../../../../core/widgets/not_proficient_badge.dart';
import '../../../../core/widgets/sheet_action_divider.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../character_creation/domain/gold_amount_formatter.dart';
import '../../domain/armor_proficiency_rules.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/currency_kind.dart';
import '../../domain/custom_item_enrichment.dart';
import '../../domain/inventory_armor_dex_bonus_formatter.dart';
import '../../domain/inventory_rarity_formatter.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_slot.dart';
import '../../domain/weight_formatter.dart';
import '../attunement_labels.dart';
import '../custom_item_labels.dart';
import 'item_action_sheet.dart';
import 'roll_damage_link.dart';

/// Ouvre le panneau "Infos" d'un objet de l'onglet "Inventaire" — gabarit B
/// ([SheetHeaderBar], contenu scrollable, pied fixe) : détail technique
/// (poids unitaire, coût, dégâts/propriétés/portée pour une arme, CA de
/// base/bonus Dex/force requise/désavantage discrétion pour une armure ou un
/// bouclier, rareté si renseignée) puis description, avec au plus un
/// bouton contextuel en pied ("Utiliser" ou "Équiper"/"Déséquiper", voir
/// [_ItemInfoPanelContent.build]) qui délègue directement à
/// [onUseItem]/[onToggleEquipped] (mêmes états/logique que la sheet
/// d'actions, pour éviter l'aller-retour) — [readOnly] retire aussi ce
/// bouton (ainsi que le lien d'harmonisation `_ToggleAttunedLink`), voir sa
/// documentation. Une arme (`category == 'arme'`) n'affiche jamais ce bouton
/// même hors [readOnly] : choisir un set ne peut pas se représenter par un
/// simple bouton bascule, ce pied ne représentant jamais plus d'un bouton
/// (invariant volontaire) — le joueur passe par la sheet d'actions
/// (`item_action_sheet.dart`) pour équiper une arme. Une arme équipée
/// affiche en revanche une ligne d'info en lecture seule "Set" (voir
/// [_ItemInfoRow]) quand son set est connu.
///
/// [attunement]/[onAttuneDuringRest]/[onEndAttunement] : mêmes états que la
/// feuille d'action (`item_action_sheet.dart`, ticket Nexus #379, spec B6),
/// sous forme du lien `_AttunementLink` affiché pour un objet harmonisable :
/// « S'harmoniser pendant un repos » (ouvre la feuille de repos), « Rompre
/// l'harmonisation », ou lien désactivé avec son explication — jamais de
/// bascule directe vers « harmonisé ». Le tap ferme le panneau, même principe
/// que `spell_info_panel.dart::onTogglePrepared`. [attunement] `null` (vue en
/// lecture seule) : aucun lien.
///
/// [readOnly] (`false` par défaut) retire en plus tout élément d'action de ce
/// panneau — ni `_ToggleAttunedLink`, ni le bouton contextuel de pied — pour
/// un affichage purement informatif (ex. `character_equipped_weapons_card
/// .dart`, tap sur une arme équipée depuis l'onglet "Personnage" : aucune
/// action d'écriture n'y est jamais proposée, seul l'onglet "Inventaire" en
/// permet).
///
/// [weaponAttackBonus]/[weaponDamageModifier] : bonus d'attaque et
/// modificateur de dégâts déjà calculés par l'appelant (voir
/// `domain/weapon_attack_calculator.dart::WeaponAttackCalculator`), affichés
/// pour une arme (`item.weaponProperties != null`) — `null` n'affiche pas la
/// ligne "Attaque" et n'ajoute aucun modificateur à la ligne "Dégâts".
///
/// [infusionName] : infusion d'Artificier posée sur l'objet, affichée par une
/// ligne "Infusion" ; `null` (défaut) : pas de ligne.
Future<void> showItemInfoPanel(
  BuildContext context, {
  required CharacterInventoryItem item,
  required UseInventoryItemCallback onUseItem,
  required ToggleInventoryItemEquippedCallback onToggleEquipped,
  AttunementItemStatus? attunement,
  InventoryItemAttunementCallback? onAttuneDuringRest,
  InventoryItemAttunementCallback? onEndAttunement,
  bool readOnly = false,
  int? weaponAttackBonus,
  int? weaponDamageModifier,
  WeaponAttackStats? weaponStats,
  bool notProficient = false,
  String? infusionName,
  VoidCallback? onEditPrice,
}) async {
  final action = await showModalBottomSheet<_ItemInfoPanelAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _ItemInfoPanelContent(
      item: item,
      attunement: attunement,
      readOnly: readOnly,
      weaponAttackBonus: weaponAttackBonus,
      weaponDamageModifier: weaponDamageModifier,
      weaponStats: weaponStats,
      notProficient: notProficient,
      infusionName: infusionName,
      onAttuneDuringRest: onAttuneDuringRest == null
          ? null
          : () {
              Navigator.of(sheetContext).pop();
              onAttuneDuringRest(item);
            },
      onEndAttunement: onEndAttunement == null
          ? null
          : () {
              onEndAttunement(item);
              Navigator.of(sheetContext).pop();
            },
      canEditPrice: !readOnly && onEditPrice != null,
    ),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case _ItemInfoPanelAction.use:
      onUseItem(item);
    case _ItemInfoPanelAction.toggleEquipped:
      onToggleEquipped(item);
    case _ItemInfoPanelAction.editPrice:
      onEditPrice?.call();
  }
}

enum _ItemInfoPanelAction { use, toggleEquipped, editPrice }

class _ItemInfoPanelContent extends StatelessWidget {
  const _ItemInfoPanelContent({
    required this.item,
    this.attunement,
    this.onAttuneDuringRest,
    this.onEndAttunement,
    this.readOnly = false,
    this.weaponAttackBonus,
    this.weaponDamageModifier,
    this.weaponStats,
    this.notProficient = false,
    this.infusionName,
    this.canEditPrice = false,
  });

  /// `true` : la ligne "Prix" affiche le lien "Fixer un prix" quand aucun
  /// prix n'est connu (spec du prix d'un objet modifiable, §1.3) — déjà
  /// restreint à `!readOnly` et à la présence d'un `onEditPrice` par
  /// [showItemInfoPanel].
  final bool canEditPrice;

  /// Armure/bouclier non maîtrisé (P10/F16) : pastille en tête du contenu et
  /// bannière informative en pied, au-dessus du bouton « Équiper ».
  final bool notProficient;

  /// Voir [showItemInfoPanel].
  final String? infusionName;

  final CharacterInventoryItem item;
  final AttunementItemStatus? attunement;
  final VoidCallback? onAttuneDuringRest;
  final VoidCallback? onEndAttunement;
  final bool readOnly;
  final int? weaponAttackBonus;
  final int? weaponDamageModifier;

  /// Détail du calcul d'une arme (bonus magique appliqué, maîtrise non
  /// évaluée, portée non précisée) pour les légendes ; `null` = aucune.
  final WeaponAttackStats? weaponStats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Une arme n'affiche jamais le bouton "Équiper"/"Déséquiper" de ce pied
    // (armure/bouclier gardent le leur inchangé) : équiper une arme requiert
    // de choisir un set ("set principal"/"set secondaire", voir
    // `weapon_slot_picker_sheet.dart`), ce que ce pied (au plus un bouton
    // contextuel, voir la documentation de classe) ne peut pas représenter —
    // le joueur passe par la sheet d'actions d'objet pour équiper une arme.
    final equippable = !readOnly && isEquippableItem(item) && !item.isWeapon;
    // Voir `item_action_sheet.dart::_ItemActionSheetContent.build` — même
    // règle (`item.consumable` couvre déjà le catalogue ET l'objet
    // personnalisé de type "Consommable").
    final usable = !readOnly && item.consumable;
    final attunement = this.attunement;
    // Ticket Nexus #379 (R2) : « Rompre » reste proposé pour tout objet
    // harmonisé, même s'il n'est plus harmonisable.
    final attunable =
        !readOnly &&
        attunement != null &&
        (attunement.attunable || attunement.attuned);

    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(title: item.name.toUpperCase()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    (usable || equippable) && !notProficient
                        ? 0
                        : AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (notProficient) ...[
                        Semantics(
                          label: l10n
                              .characterInventoryItemCardNotProficientSemantics,
                          container: true,
                          excludeSemantics: true,
                          child: const Align(
                            alignment: Alignment.centerLeft,
                            child: NotProficientBadge(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (attunable) ...[
                        _AttunementLink(
                          status: attunement,
                          onTap: attunement.attuned
                              ? onEndAttunement
                              : onAttuneDuringRest,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      ItemInfoBody(
                        item: item,
                        weaponAttackBonus: weaponAttackBonus,
                        weaponDamageModifier: weaponDamageModifier,
                        weaponStats: weaponStats,
                        infusionName: infusionName,
                        onEditPrice: canEditPrice
                            ? () =>
                                  Navigator.of(context)
                                      .pop(_ItemInfoPanelAction.editPrice)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              if (notProficient)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: InfoBanner(
                    icon: Icons.warning_amber_rounded,
                    message: ArmorProficiencyRules.isShield(item)
                        ? l10n.inventoryNotProficientShieldBanner
                        : l10n.inventoryNotProficientArmorBanner,
                  ),
                ),
              if (usable)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: SheetFooter(
                    right: SheetButton(
                      label: l10n.itemInfoPanelUseButton,
                      role: SheetButtonRole.primary,
                      onPressed: () =>
                          Navigator.of(context).pop(_ItemInfoPanelAction.use),
                    ),
                  ),
                )
              else if (equippable)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: SheetFooter(
                    right: SheetButton(
                      label: item.equipped
                          ? l10n.itemInfoPanelUnequipButton
                          : l10n.itemInfoPanelEquipButton,
                      role: SheetButtonRole.primary,
                      onPressed: () =>
                          Navigator.of(context)
                              .pop(_ItemInfoPanelAction.toggleEquipped),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une ligne « libellé / valeur » ajoutée en tête de [ItemInfoBody] par son
/// appelant (ex. « Provenance » et « Quantité » de la fiche d'un objet du
/// butin de groupe).
typedef ItemInfoRowData = ({String label, String value});

/// Corps du panneau « Infos » d'un objet (lignes d'information séparées par
/// [SheetActionDivider], légendes, puis titre `DESCRIPTION` et son texte) —
/// partagé par [showItemInfoPanel] et la fiche d'un objet du butin de groupe
/// (`group_treasure_item_sheet.dart`, décision 91), pour ne rien dupliquer.
///
/// [withoutCharacter] : objet vu hors de tout personnage (butin commun) — ni
/// « Attaque » ni « Set » ni modificateur de dégâts, et l'harmonisation d'un
/// objet qui la requiert s'affiche « Requise » (catalogue compris).
///
/// [leadingRows] : lignes ajoutées en tête, avant celles de l'objet.
///
/// [descriptionOverride] remplace le texte de la description (chargement ou
/// erreur de lecture) ; `null` affiche la description de l'objet.
class ItemInfoBody extends StatelessWidget {
  const ItemInfoBody({
    required this.item,
    this.withoutCharacter = false,
    this.leadingRows = const [],
    this.weaponAttackBonus,
    this.weaponDamageModifier,
    this.weaponStats,
    this.infusionName,
    this.descriptionOverride,
    this.onEditPrice,
    this.priceSetLinkLabel,
    super.key,
  });

  final CharacterInventoryItem item;
  final bool withoutCharacter;
  final List<ItemInfoRowData> leadingRows;
  final int? weaponAttackBonus;
  final int? weaponDamageModifier;

  /// Voir `_ItemInfoPanelContent.weaponStats`.
  final WeaponAttackStats? weaponStats;

  /// Voir [showItemInfoPanel].
  final String? infusionName;
  final Widget? descriptionOverride;

  /// Lien « Fixer un prix » de la ligne "Prix" (spec du prix d'un objet
  /// modifiable, §1.3) — affiché seulement quand aucun prix n'est connu et
  /// que ce callback est non nul ; `null` : aucune écriture possible dans ce
  /// contexte (vue en lecture seule, ou butin hors connexion/en cours
  /// d'écriture), la ligne affiche alors « Non estimé » sans lien.
  final VoidCallback? onEditPrice;

  /// Libellé du lien « Fixer un prix » — `null` : `l10n.itemPriceSetLink`
  /// (module personnages, vouvoiement). Le butin de groupe (tutoiement)
  /// fournit `l10n.groupTreasureItemPriceSetLink`.
  final String? priceSetLinkLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weapon = item.weaponProperties;
    final armor = item.armorProperties;
    final rarity = item.rarity;
    final weaponAttackBonus = withoutCharacter ? null : this.weaponAttackBonus;
    final weaponDamageModifier = withoutCharacter
        ? null
        : this.weaponDamageModifier;
    final weaponStats = withoutCharacter ? null : this.weaponStats;

    final infoRows = <Widget>[
      for (final row in leadingRows)
        _ItemInfoRow(label: row.label, value: row.value),
      // Objet personnalisé enrichi (P7) : type, bonus magique, harmonisation.
      // Un objet non enrichi (`customKind` nul) garde le rendu historique.
      if (item.isCustom && item.customKind != null)
        _ItemInfoRow(
          label: l10n.itemInfoPanelTypeLabel,
          value: customKindLabel(l10n, item.customKind!),
        ),
      if (item.unitWeight case final unitWeight?)
        _ItemInfoRow(
          label: l10n.itemInfoPanelWeightLabel,
          value: l10n.itemInfoPanelWeightValue(
            WeightFormatter.format(unitWeight),
          ),
        ),
      _ItemPriceRow(
        item: item,
        onEditPrice: onEditPrice,
        setPriceLinkLabel: priceSetLinkLabel,
      ),
      if (item.magicBonus > 0)
        _ItemInfoRow(
          label: l10n.itemInfoPanelMagicBonusLabel,
          value: '+${item.magicBonus}',
        ),
      if (infusionName case final infusionName?)
        _ItemInfoRow(
          label: l10n.itemInfoPanelInfusionLabel,
          value: infusionName,
        ),
      if (withoutCharacter && item.requiresAttunement)
        _ItemInfoRow(
          label: l10n.itemInfoPanelAttunementLabel,
          value: l10n.itemInfoPanelAttunementRequiredValue,
        )
      else if (item.isCustom && item.requiresAttunement)
        _ItemInfoRow(
          label: l10n.itemInfoPanelAttunementLabel,
          value: item.isAttuned
              ? l10n.itemInfoPanelAttunementAttunedValue
              : l10n.itemInfoPanelAttunementPendingValue,
        ),
      if (!withoutCharacter &&
          item.isWeapon &&
          item.equipped &&
          item.weaponSlot != null)
        _ItemInfoRow(
          label: l10n.itemInfoPanelSetLabel,
          value: item.weaponSlot!.label,
        ),
      if (weapon != null) ...[
        if (weaponAttackBonus != null)
          _ItemInfoRow(
            label: l10n.itemInfoPanelAttackLabel,
            value: (weaponStats?.magicBonus ?? 0) > 0
                ? l10n.itemInfoPanelAttackValueWithMagic(
                    SignedModifierFormatter.format(weaponAttackBonus),
                    weaponStats!.magicBonus,
                  )
                : SignedModifierFormatter.format(weaponAttackBonus),
          ),
        if (weapon.damageDice != null && weapon.damageType != null)
          _DamageInfoRow(
            label: l10n.itemInfoPanelDamageLabel,
            value:
                '${weapon.damageDice}'
                '${weaponDamageModifier == null || weaponDamageModifier == 0 ? '' : SignedModifierFormatter.format(weaponDamageModifier)} '
                '${weapon.damageType}',
            link: RollDamageLink.maybe(
              label: l10n.itemInfoPanelDamageLabel,
              dice: weapon.damageDice!,
              modifier: weaponDamageModifier ?? 0,
              damageType: weapon.damageType,
            ),
          ),
        if (item.customWeaponCategory case final category?)
          _ItemInfoRow(
            label: l10n.itemInfoPanelWeaponCategoryLabel,
            value: customWeaponCategoryLabel(l10n, category),
          ),
        if (item.customWeaponRange case final range?)
          _ItemInfoRow(
            label: l10n.itemInfoPanelRangeLabel,
            value: customWeaponRangeLabel(l10n, range),
          ),
        if (weapon.properties.isNotEmpty)
          _ItemInfoRow(
            label: l10n.itemInfoPanelPropertiesLabel,
            value: weapon.properties.join(', '),
          ),
        if (weapon.rangeNormal case final rangeNormal?)
          _ItemInfoRow(
            label: l10n.itemInfoPanelRangeLabel,
            value: weapon.rangeMax != null
                ? l10n.itemInfoPanelRangeValueWithMax(
                    WeightFormatter.format(rangeNormal),
                    WeightFormatter.format(weapon.rangeMax!),
                  )
                : l10n.itemInfoPanelRangeValue(
                    WeightFormatter.format(rangeNormal),
                  ),
          ),
      ],
      if (armor != null && item.isCustom) ...[
        // Armure/bouclier personnalisé (P7) : ni Force requise ni désavantage
        // en Discrétion (non renseignés, jamais affichés « Non »).
        if (item.customKind == CustomItemKinds.shield)
          _ItemInfoRow(
            label: l10n.itemInfoPanelShieldBonusLabel,
            value: '+${armor.acBase}',
          )
        else ...[
          if (item.customArmorCategory case final category?)
            _ItemInfoRow(
              label: l10n.itemInfoPanelArmorCategoryLabel,
              value: customArmorCategoryLabel(l10n, category),
            ),
          _ItemInfoRow(
            label: l10n.itemInfoPanelArmorClassLabel,
            value: '${armor.acBase}',
          ),
          _ItemInfoRow(
            label: l10n.itemInfoPanelDexBonusLabel,
            value: customArmorDexBonusLabel(
              l10n,
              item.customArmorCategory ?? '',
            ),
          ),
        ],
      ] else if (armor != null) ...[
        _ItemInfoRow(
          label: l10n.itemInfoPanelArmorClassLabel,
          value: '${armor.acBase}',
        ),
        _ItemInfoRow(
          label: l10n.itemInfoPanelDexBonusLabel,
          value: InventoryArmorDexBonusFormatter.format(armor.acDexBonus),
        ),
        if (armor.strengthRequirement case final strengthRequirement?)
          _ItemInfoRow(
            label: l10n.itemInfoPanelStrengthRequirementLabel,
            value: '$strengthRequirement',
          ),
        _ItemInfoRow(
          label: l10n.itemInfoPanelStealthDisadvantageLabel,
          value: armor.stealthDisadvantage
              ? l10n.itemInfoPanelYesLabel
              : l10n.itemInfoPanelNoLabel,
        ),
      ],
      if (rarity != null)
        // Texte en `textPrimary`, jamais doré — voir la spec de la tâche
        // (contrainte de contraste déjà documentée ailleurs dans ce dépôt,
        // ex. `character_inventory_stat_boxes_row.dart`).
        _ItemInfoRow(
          label: l10n.itemInfoPanelRarityLabel,
          value: InventoryRarityFormatter.format(rarity),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (infoRows.isNotEmpty)
          for (var i = 0; i < infoRows.length; i++) ...[
            infoRows[i],
            if (i < infoRows.length - 1) const SheetActionDivider(),
          ],
        if (item.isMagicBonusSuspended)
          _Legend(l10n.itemInfoPanelMagicBonusInactiveLegend),
        if (weaponStats?.proficiency == WeaponProficiencyStatus.unknown)
          _Legend(l10n.itemInfoPanelProficiencyUnknownLegend),
        if (weaponStats?.rangeUnspecified ?? false)
          _Legend(l10n.itemInfoPanelRangeUnspecifiedLegend),
        if (infoRows.isNotEmpty) const SizedBox(height: AppSpacing.md),
        DisplayText(
          l10n.itemInfoPanelDescriptionSectionLabel,
          style: AppTypography.display(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        descriptionOverride ??
            Text(
              item.description?.isNotEmpty == true
                  ? item.description!
                  : l10n.itemInfoPanelDescriptionUnavailable,
              style: AppTypography.body(fontSize: 14, height: 1.4),
            ),
      ],
    );
  }
}

/// Légende discrète sous les lignes d'information (bonus magique inactif,
/// maîtrise non évaluée, portée non précisée).
class _Legend extends StatelessWidget {
  const _Legend(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        text,
        style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
      ),
    );
  }
}

/// Lien d'harmonisation du panneau « Infos » (ticket Nexus #379, spec B6) —
/// calque de `spell_info_panel.dart::_TogglePreparedLink` (`body` 700/13,
/// zone de tap 44 px min-height) : « Rompre l'harmonisation »
/// (`Icons.link_off`, objet harmonisé, valide ou non), « S'harmoniser pendant
/// un repos » (`Icons.bedtime_outlined`, éligible), ou ce même lien
/// désactivé suivi de son explication (plafond, doublon, prérequis).
class _AttunementLink extends StatelessWidget {
  const _AttunementLink({required this.status, required this.onTap});

  final AttunementItemStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final attuned = status.attuned;
    final disabled = !attuned && !status.eligible;
    final color = disabled ? AppColors.textMuted : AppColors.textSecondary;
    final explanation = attuned
        ? null
        : attunementBlockExplanation(l10n, status);
    return InkWell(
      onTap: disabled ? null : onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  attuned ? Icons.link_off : Icons.bedtime_outlined,
                  size: 14,
                  color: color,
                ),
                const SizedBox(width: 4),
                // `Flexible` : le libellé passe à la ligne à ×2,0/×3,0 sur
                // 320 dp au lieu de déborder.
                Flexible(
                  child: Text(
                    attuned
                        ? l10n.attunementEndLabel
                        : l10n.attunementDuringRestLabel,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            // Explication jamais estompée (spec F : aucune raison de blocage
            // sous opacité réduite), annoncée par les lecteurs d'écran.
            if (explanation != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  explanation,
                  style: AppTypography.body(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ligne "Prix" — spec du prix d'un objet modifiable (§1) : 3 états (prix
/// officiel sans surcharge, prix surchargé/personnalisé avec [ModifiedBadge],
/// ou « Non estimé » avec un lien « Fixer un prix » optionnel) — toujours
/// affichée (jamais masquée, contrairement à l'ancienne ligne "Coût"), même
/// position dans [ItemInfoBody.build] (juste après le poids, avant le bonus
/// magique).
class _ItemPriceRow extends StatelessWidget {
  const _ItemPriceRow({
    required this.item,
    this.onEditPrice,
    this.setPriceLinkLabel,
  });

  final CharacterInventoryItem item;
  final VoidCallback? onEditPrice;
  final String? setPriceLinkLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final amount = item.displayedPriceAmount;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              l10n.itemPriceLabel,
              style: AppTypography.body(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: amount == null
                ? Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      Text(
                        l10n.itemPriceNotEstimatedValue,
                        style: AppTypography.body(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (onEditPrice != null)
                        _SetPriceLink(
                          label: setPriceLinkLabel ?? l10n.itemPriceSetLink,
                          onTap: onEditPrice!,
                        ),
                    ],
                  )
                : Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        l10n.itemPriceValue(
                          GoldAmountFormatter.format(amount),
                          item.displayedPriceCurrency.unitLabel,
                        ),
                        style: AppTypography.body(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (item.priceIsOverridden) const ModifiedBadge(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Lien "Fixer un prix" — même gabarit que [_AttunementLink] (`body` 13
/// w700 `textSecondary`, zone de tap 44 px min-height), icône
/// [Icons.sell_outlined].
class _SetPriceLink extends StatelessWidget {
  const _SetPriceLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.sell_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ligne "Dégâts" + lien "Lancer les dégâts" (ticket "Dé 3D façon Baldur's
/// Gate 3", PR 2/2) — [link] est `null` quand [CharacterInventoryWeaponProperties
/// .damageDice] n'est pas une notation "NdM" reconnaissable
/// ([RollDamageLink.maybe]) ; la ligne d'info reste alors affichée seule,
/// sans ce lien (jamais l'inverse).
class _DamageInfoRow extends StatelessWidget {
  const _DamageInfoRow({required this.label, required this.value, this.link});

  final String label;
  final String value;
  final RollDamageLink? link;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ItemInfoRow(label: label, value: value),
        ?link,
      ],
    );
  }
}

/// Ligne "libellé/valeur" — même gabarit que
/// `spell_info_panel.dart::_SpellInfoRow`, dupliqué ici (usage isolé dans ce
/// panneau, même rationale de duplication que le reste de ce dépôt).
class _ItemInfoRow extends StatelessWidget {
  const _ItemInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppTypography.body(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
