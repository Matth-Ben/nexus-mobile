import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/destructive_button.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/not_proficient_badge.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/armor_proficiency_rules.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/custom_item_edit_rules.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_slot.dart';
import '../attunement_labels.dart';
import 'item_info_panel.dart';
import 'weapon_slot_picker_sheet.dart';

/// Callback d'exécution de l'action "Utiliser" un objet consommable —
/// délègue toute la logique d'écriture (optimiste + réseau + message) à
/// l'appelant, voir `character_detail_screen.dart::_useInventoryItem`.
typedef UseInventoryItemCallback = void Function(CharacterInventoryItem item);

/// Callback d'exécution de l'action "Équiper"/"Déséquiper" — délègue toute
/// la logique d'écriture à l'appelant, voir
/// `character_detail_screen.dart::_toggleInventoryItemEquipped`.
typedef ToggleInventoryItemEquippedCallback = void Function(
  CharacterInventoryItem item,
);

/// Callback des actions d'harmonisation d'un objet (ticket Nexus #379) :
/// « S'harmoniser pendant un repos » (ouvre la feuille de repos avec l'objet
/// présélectionné) et « Rompre l'harmonisation » (instantané, annulable) —
/// voir `character_detail_screen.dart::_openRestSheet`/`_endAttunement`.
typedef InventoryItemAttunementCallback = void Function(
  CharacterInventoryItem item,
);

/// Callback d'exécution de l'action "Retirer" (déjà confirmée, voir
/// [removeItemFlow]) — délègue toute la logique d'écriture à l'appelant, voir
/// `character_detail_screen.dart::_removeInventoryItem`.
typedef RemoveInventoryItemCallback = void Function(
  CharacterInventoryItem item,
);

/// Callback d'exécution de l'action "Équiper"/"Changer de set" d'une arme
/// (choix du set fait via [showWeaponSlotPickerSheet]) — délègue toute la
/// logique d'écriture (calcul du déséquipement automatique inclus) à
/// l'appelant, voir `character_detail_screen.dart::_equipWeaponToSlot`.
typedef EquipWeaponToSlotCallback = void Function(
  CharacterInventoryItem item,
  WeaponSlot slot,
);

/// Callback de l'action « Modifier » / « Enrichir » d'un objet personnalisé
/// (P7 PR 4) : ouvre le formulaire pré-rempli puis écrit le résultat, voir
/// `character_inventory_tab_body.dart`.
typedef EditCustomInventoryItemCallback = Future<void> Function(
  CharacterInventoryItem item,
);

/// Callback de l'action « Modifier » (surcharge de prix) d'un objet du
/// catalogue — spec du prix d'un objet modifiable, §2b : ouvre la sheet
/// autonome de prix puis écrit le résultat, voir
/// `character_inventory_tab_body.dart`. L'objet est déjà connu de
/// l'appelant (fermeture sur [item]), contrairement à
/// [EditCustomInventoryItemCallback].
typedef EditInventoryItemPriceCallback = VoidCallback;

/// Catégories pour lesquelles l'action "Équiper"/"Déséquiper" a un sens —
/// voir la spec visuelle de la tâche.
const Set<String> equippableInventoryCategories = {
  'arme',
  'armure',
  'bouclier',
};

/// `true` si "Équiper"/"Déséquiper" a un sens pour [item] (hors arme, qui
/// passe par les sets d'armes) : armure/bouclier, ou objet magique qui
/// agit sur la CA une fois porté (armure ou bouclier magique, anneau/cape
/// de protection, Armure +N... — voir `domain/armor_class_calculator.dart`).
///
/// Un objet personnalisé de type arme ([CharacterInventoryItem.isWeapon], P7)
/// est équipable comme une arme du catalogue : par set, via la sheet
/// d'actions (jamais par le bouton bascule du panneau « Infos », voir
/// `item_info_panel.dart`).
bool isEquippableItem(CharacterInventoryItem item) => item.isCustom
    ? item.isWeapon || item.isCustomArmorOrShield
    : item.category != 'arme' &&
          (equippableInventoryCategories.contains(item.category) ||
              item.armorProperties != null ||
              item.acBonus != null);

/// Ouvre la sheet "Actions d'objet" (tap sur une carte de l'onglet
/// "Inventaire", `character_inventory_item_card.dart`) — même gabarit A que
/// `spell_action_sheet.dart`/`class_feature_action_sheet.dart` : "Infos"
/// (ouvre [showItemInfoPanel]) toujours affichée, "Utiliser"
/// ([CharacterInventoryItem.consumable]) et "Équiper"/"Déséquiper"
/// (catégorie ∈ [equippableInventoryCategories]) affichées selon les
/// conditions de la spec, puis "Retirer" (toujours, séparée par un
/// [SheetActionDivider], couleur `accentBrick`).
///
/// Cas particulier d'une arme (`category == 'arme'`) : "Équiper"/
/// "Déséquiper" ne bascule jamais directement — équiper une arme requiert de
/// choisir un set ("set principal"/"set secondaire", voir
/// [showWeaponSlotPickerSheet]), donc le libellé est "Équiper" (non équipée)
/// ou "Changer de set" (déjà équipée), et une arme déjà équipée affiche en
/// plus une action "Déséquiper" séparée (bascule directe, sans passer par la
/// sheet de choix de set) — voir [onEquipWeaponToSlot]/[onToggleEquipped].
///
/// Un objet personnalisé ([CharacterInventoryItem.isCustom]) n'a jamais
/// "Équiper"/"Déséquiper" (pas de `category` résolue) ; il a "Utiliser"
/// seulement s'il est de type "Consommable" (ticket Project #7 "Icônes par
/// catégorie d'objet + catégories manquantes", 11/12/2026 —
/// [CharacterInventoryItem.consumable] dérivé de `customKind`) ; "Harmoniser"
/// n'apparaît que s'il requiert l'harmonisation (`custom_requires_attunement`,
/// P7) : sinon seulement "Infos" et "Retirer".
///
/// Harmonisation (ticket Nexus #379, spec B), pour un objet qui la requiert
/// ([AttunementItemStatus.attunable], infusion comprise) : ligne de prérequis
/// sous le sous-titre, puis « S'harmoniser pendant un repos » (éligible),
/// la même action désactivée avec sa raison (plafond, doublon, prérequis), ou
/// « Rompre l'harmonisation » (harmonisé, valide ou non) ; bandeau d'alerte
/// pour une harmonisation invalide. On ne s'harmonise jamais directement
/// d'ici (décision 1 : un repos, un objet).
Future<void> showItemActionSheet(
  BuildContext context, {
  required CharacterInventoryItem item,
  required UseInventoryItemCallback onUseItem,
  required ToggleInventoryItemEquippedCallback onToggleEquipped,
  required AttunementItemStatus attunement,
  required InventoryItemAttunementCallback onAttuneDuringRest,
  required InventoryItemAttunementCallback onEndAttunement,
  required RemoveInventoryItemCallback onRemoveItem,
  required List<CharacterInventoryItem> equippedWeapons,
  required EquipWeaponToSlotCallback onEquipWeaponToSlot,
  int? weaponAttackBonus,
  int? weaponDamageModifier,
  WeaponAttackStats? weaponStats,
  bool notProficient = false,
  String? infusionName,
  EditCustomInventoryItemCallback? onEditCustomItem,
  EditInventoryItemPriceCallback? onEditItemPrice,
}) async {
  final action = await showModalBottomSheet<_ItemSheetAction>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    isScrollControlled: true,
    builder: (sheetContext) => _ItemActionSheetContent(
      item: item,
      attunement: attunement,
      notProficient: notProficient,
      editMode: onEditCustomItem == null ? null : customItemEditModeOf(item),
      canEditPrice: !item.isCustom && onEditItemPrice != null,
    ),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case _ItemSheetAction.info:
      await showItemInfoPanel(
        context,
        item: item,
        onUseItem: onUseItem,
        onToggleEquipped: onToggleEquipped,
        attunement: attunement,
        onAttuneDuringRest: onAttuneDuringRest,
        onEndAttunement: onEndAttunement,
        weaponAttackBonus: weaponAttackBonus,
        weaponDamageModifier: weaponDamageModifier,
        weaponStats: weaponStats,
        notProficient: notProficient,
        infusionName: infusionName,
        // Objet du catalogue ou personnalisé : `onEditItemPrice` (fourni par
        // l'orchestrateur, `character_inventory_tab_body.dart::_editItemPrice`)
        // ouvre déjà l'éditeur pertinent selon le type d'objet.
        onEditPrice: onEditItemPrice,
      );
    case _ItemSheetAction.use:
      onUseItem(item);
    case _ItemSheetAction.toggleEquipped:
      onToggleEquipped(item);
    case _ItemSheetAction.attuneDuringRest:
      onAttuneDuringRest(item);
    case _ItemSheetAction.endAttunement:
      onEndAttunement(item);
    case _ItemSheetAction.equipWeapon:
      final slot = await showWeaponSlotPickerSheet(
        context,
        equippedWeapons: equippedWeapons,
        currentItemId: item.id,
      );
      if (slot == null || !context.mounted) return;
      onEquipWeaponToSlot(item, slot);
    case _ItemSheetAction.editCustom:
      await onEditCustomItem?.call(item);
    case _ItemSheetAction.editPrice:
      onEditItemPrice?.call();
    case _ItemSheetAction.remove:
      await removeItemFlow(context, item: item, onRemoveItem: onRemoveItem);
  }
}

/// Orchestre l'action "Retirer" (bouton de [showItemActionSheet] ou pied du
/// panneau "Infos" n'en a pas — seulement la sheet d'actions, voir la spec) :
/// ouvre le dialogue de confirmation ([showRemoveInventoryItemConfirmationDialog],
/// calque exact de `showRemovePortraitConfirmationDialog`), puis appelle
/// [onRemoveItem] seulement si confirmé.
Future<void> removeItemFlow(
  BuildContext context, {
  required CharacterInventoryItem item,
  required RemoveInventoryItemCallback onRemoveItem,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showRemoveInventoryItemConfirmationDialog(
    context,
    itemName: item.name,
    // B8 (ticket Nexus #379) : retirer un objet rompt son harmonisation.
    body: item.isAttuned
        ? '${l10n.itemActionSheetRemoveConfirmationBody} '
              '${l10n.attunementRemoveEndsNotice}'
        : null,
  );
  if (confirmed != true || !context.mounted) return;
  onRemoveItem(item);
}

enum _ItemSheetAction {
  info,
  use,
  toggleEquipped,
  attuneDuringRest,
  endAttunement,
  equipWeapon,
  editCustom,
  editPrice,
  remove,
}

class _ItemActionSheetContent extends StatelessWidget {
  const _ItemActionSheetContent({
    required this.item,
    required this.attunement,
    this.notProficient = false,
    this.editMode,
    this.canEditPrice = false,
  });

  final CharacterInventoryItem item;
  final AttunementItemStatus attunement;

  /// Action « Modifier » / « Enrichir » à afficher (`null` : aucune — objet du
  /// catalogue, vue en lecture seule).
  final CustomItemEditMode? editMode;

  /// `true` : affiche l'action « Modifier » dédiée au prix (spec du prix
  /// d'un objet modifiable, §2b) — seulement pour un objet du catalogue
  /// (jamais en même temps que [editMode], réservé au formulaire complet
  /// d'un objet personnalisé, qui couvre déjà le prix).
  final bool canEditPrice;

  /// Armure/bouclier non maîtrisé (P10/F16) : pastille dans l'en-tête et
  /// bannière informative au-dessus de « Équiper »/« Déséquiper ».
  final bool notProficient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWeapon = item.isWeapon;
    final equippable = !isWeapon && isEquippableItem(item);
    // P7 + ticket "Icônes par catégorie d'objet + catégories manquantes" :
    // `item.consumable` couvre déjà le catalogue ET l'objet personnalisé de
    // type "Consommable" (voir sa documentation de classe).
    final usable = item.consumable;
    final attunable = attunement.attunable;
    final subtitle = l10n.itemActionSheetSubtitle(
      InventoryCategoryRules.labelFor(item.customCategoryKey ?? item.category),
      item.quantity,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // `Wrap` : la pastille descend sous le nom plutôt que de l'écraser
            // (police très agrandie).
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  item.name,
                  style: AppTypography.body(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (notProficient) const NotProficientBadge(),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              semanticsLabel: notProficient
                  ? '$subtitle, '
                        '${l10n.characterInventoryItemCardNotProficientSemantics}'
                  : null,
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            if (attunable) ...[
              const SizedBox(height: 2),
              _AttunementLine(text: attunementLineText(l10n, attunement)),
            ],
            if (attunement.invalid) ...[
              const SizedBox(height: AppSpacing.sm),
              AlertBanner(
                message: l10n.attunementInvalidBanner(
                  attunementStatusPrerequisiteText(l10n, attunement) ??
                      l10n.attunementPrerequisiteOther,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE0D2AB)),
            SheetActionRow(
              icon: Icons.info_outline,
              label: l10n.itemActionSheetInfoLabel,
              onTap: () => Navigator.of(context).pop(_ItemSheetAction.info),
            ),
            if (usable)
              SheetActionRow(
                icon: Icons.check_circle_outline,
                label: l10n.itemActionSheetUseLabel,
                onTap: () => Navigator.of(context).pop(_ItemSheetAction.use),
              ),
            if (notProficient) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoBanner(
                icon: Icons.warning_amber_rounded,
                message: ArmorProficiencyRules.isShield(item)
                    ? l10n.inventoryNotProficientShieldBanner
                    : l10n.inventoryNotProficientArmorBanner,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            if (isWeapon) ...[
              SheetActionRow(
                icon: Icons.checkroom_outlined,
                label: item.equipped
                    ? l10n.itemActionSheetChangeSetLabel
                    : l10n.itemActionSheetEquipLabel,
                onTap: () =>
                    Navigator.of(context).pop(_ItemSheetAction.equipWeapon),
              ),
              if (item.equipped)
                SheetActionRow(
                  icon: Icons.remove_circle_outline,
                  label: l10n.itemActionSheetUnequipLabel,
                  onTap: () =>
                      Navigator.of(context)
                          .pop(_ItemSheetAction.toggleEquipped),
                ),
            ] else if (equippable)
              SheetActionRow(
                icon: Icons.checkroom_outlined,
                label: item.equipped
                    ? l10n.itemActionSheetUnequipLabel
                    : l10n.itemActionSheetEquipLabel,
                onTap: () =>
                    Navigator.of(context).pop(_ItemSheetAction.toggleEquipped),
              ),
            // Ticket Nexus #379 (R2) : tout objet harmonisé peut être rompu,
            // même s'il n'est plus harmonisable (infusion retirée ailleurs).
            if (item.isAttuned)
              SheetActionRow(
                icon: Icons.link_off,
                label: l10n.attunementEndLabel,
                onTap: () =>
                    Navigator.of(context).pop(_ItemSheetAction.endAttunement),
              )
            else if (attunable) ...[
              SheetActionRow(
                icon: Icons.bedtime_outlined,
                label: l10n.attunementDuringRestLabel,
                enabled: attunement.eligible,
                trailingText: attunementBlockTrailingText(l10n, attunement),
                onTap: () =>
                    Navigator.of(context)
                        .pop(_ItemSheetAction.attuneDuringRest),
              ),
              if (attunementBlockExplanation(l10n, attunement)
                  case final explanation?)
                AttunementBlockExplanation(text: explanation),
            ],
            if (editMode != null)
              SheetActionRow(
                icon: Icons.edit,
                label: editMode == CustomItemEditMode.enrich
                    ? l10n.itemActionSheetEnrichLabel
                    : l10n.itemActionSheetEditLabel,
                onTap: () =>
                    Navigator.of(context).pop(_ItemSheetAction.editCustom),
              )
            else if (canEditPrice)
              SheetActionRow(
                icon: Icons.edit,
                label: l10n.itemActionSheetEditLabel,
                onTap: () =>
                    Navigator.of(context).pop(_ItemSheetAction.editPrice),
              ),
            const SheetActionDivider(),
            SheetActionRow(
              icon: Icons.delete_outline,
              label: l10n.itemActionSheetRemoveLabel,
              color: AppColors.accentBrick,
              onTap: () => Navigator.of(context).pop(_ItemSheetAction.remove),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne B1 (ticket Nexus #379) : prérequis d'harmonisation sous le
/// sous-titre de la feuille d'action.
class _AttunementLine extends StatelessWidget {
  const _AttunementLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.link, size: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            text,
            style: AppTypography.body(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Explication d'une action d'harmonisation désactivée (B3, ticket Nexus
/// #379) : hors de l'`Opacity` de la ligne désactivée, alignée sur son
/// libellé, annoncée par les lecteurs d'écran.
class AttunementBlockExplanation extends StatelessWidget {
  const AttunementBlockExplanation({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg + 20 + AppSpacing.md,
        right: AppSpacing.lg,
        bottom: AppSpacing.xs,
      ),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          style: AppTypography.body(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Dialogue de confirmation "Retirer {nom} ?" — calque exact de
/// `portrait_upload_sheet.dart::showRemovePortraitConfirmationDialog`, avec
/// [itemName] en plus dans le titre et un texte fixe ("Cette action est
/// définitive.") plutôt qu'aucun texte du tout (spec de la tâche). Retourne
/// `true` si le joueur confirme, `false`/`null` sinon.
///
/// [title]/[body] remplacent le titre et le texte de l'inventaire (retrait
/// d'un objet du butin de groupe, décision 91) ; boutons inchangés.
Future<bool?> showRemoveInventoryItemConfirmationDialog(
  BuildContext context, {
  required String itemName,
  String? title,
  String? body,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return Dialog(
        backgroundColor: AppColors.parchmentCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title ?? l10n.itemActionSheetRemoveConfirmationTitle(itemName),
                style: AppTypography.body(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body ?? l10n.itemActionSheetRemoveConfirmationBody,
                style: AppTypography.body(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.itemActionSheetRemoveConfirmationCancelButton,
                      surface: SecondaryButtonSurface.parchment,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DestructiveButton(
                      label:
                          l10n.itemActionSheetRemoveConfirmationConfirmButton,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
