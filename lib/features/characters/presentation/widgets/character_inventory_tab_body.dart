import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/dashed_add_tile.dart';
import '../../../../core/widgets/pill_filter_chips.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/armor_proficiency_rules.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/custom_item_enrichment.dart';
import '../../domain/currency_kind.dart';
import '../../domain/custom_item_edit_rules.dart';
import '../../domain/inventory_catalog_item.dart';
import '../../domain/inventory_category_filter.dart';
import '../../domain/inventory_stat_boxes_resolver.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_attack_profile.dart';
import 'add_item_flow.dart';
import 'character_inventory_capacity_gauge.dart';
import 'character_inventory_item_card.dart';
import 'character_inventory_stat_boxes_row.dart';
import 'currency_adjustment_sheet.dart';
import 'custom_item_form_sheet.dart';
import 'item_action_sheet.dart';
import 'item_info_panel.dart';
import 'item_price_override_sheet.dart';

/// Contenu de l'onglet "Inventaire" de la fiche personnage — voir
/// `docs/cahier-des-charges/09-maquettes-captures.md`, section "Onglet
/// Inventaire".
///
/// Toutes les actions d'écriture (Utiliser/Équiper/Retirer un objet,
/// ajuster une monnaie, ajouter un objet du catalogue/personnalisé)
/// délèguent leur logique d'écriture (optimiste + réseau + message) à
/// l'appelant (`character_detail_screen.dart`), même principe que
/// `CharacterSpellsTabBody`/`onCastSpell` — cet écran se contente
/// d'orchestrer l'ouverture des sheets et de relayer leur résultat.
///
/// Les objets équipés (`CharacterInventoryItem.equipped`) sont affichés dans
/// une section « ÉQUIPÉ », avant la section « DANS LE SAC » des objets non
/// équipés (ticket Project #7 #377, Fiche V3) : chaque section a son en-tête
/// et le nombre d'objets visibles après filtre, et disparaît entièrement
/// (en-tête compris) si le filtre n'y laisse aucun objet. Au sein de chaque
/// section, l'ordre reste celui renvoyé par la requête
/// (`SupabaseCharacterRepository._buildCharacterDetailPayload`/
/// `_mapCharacterDetailPayload`) : `character_inventory` n'a pas de colonne de
/// tri naturelle côté schéma (vérifié contre les migrations réelles), et la
/// maquette ne montre elle-même aucun regroupement visuel par catégorie —
/// seul le statut équipé/non équipé est distingué.
///
/// `StatefulWidget` (filtre par catégorie "Tout"/"Armes"/"Armures"/
/// "Consommables"/"Trésor"/"Divers", voir
/// `domain/inventory_category_filter.dart`, présenté en puces pilules
/// [PillFilterChips] sous la jauge de charge depuis le ticket #377, à la
/// place de l'ancienne feuille modale) : même rationale que
/// `CharacterSpellsTabBody` (confort d'affichage purement local, rien à
/// persister). Les puces restent actives même quand
/// [CharacterInventoryTabBody.actionsDisabled] est vrai (décision du chef de
/// projet, #377) : filtrer n'écrit rien.
///
/// [CharacterInventoryCapacityGauge] (charge portée vs. capacité de
/// transport dérivée de la Force) est affichée juste sous les stat boxes de
/// monnaie, toujours présente (même inventaire vide) — voir sa
/// documentation de classe.
class CharacterInventoryTabBody extends StatefulWidget {
  const CharacterInventoryTabBody({
    required this.detail,
    required this.onUseItem,
    required this.onToggleItemEquipped,
    required this.onRemoveItem,
    required this.onAdjustCurrency,
    required this.onAddInventoryItem,
    required this.onAddCustomInventoryItem,
    required this.onEquipWeaponToSlot,
    this.onAddReward,
    this.onConvertCurrency,
    this.onUpdateCustomInventoryItem,
    this.onEditItemPrice,
    this.onAttuneItemDuringRest,
    this.onEndItemAttunement,
    this.openItemActionsRequest,
    this.onItemActionsRequestHandled,
    this.actionsDisabled = false,
    this.filterAnchorKey,
    this.showArmorProficiencyWarning = false,
    super.key,
  });

  final CharacterDetail detail;

  final UseInventoryItemCallback onUseItem;
  final ToggleInventoryItemEquippedCallback onToggleItemEquipped;
  final RemoveInventoryItemCallback onRemoveItem;

  /// « S'harmoniser pendant un repos » (feuille d'objet / panneau « Infos »,
  /// ticket Nexus #379) : ouvre la feuille de repos avec l'objet
  /// présélectionné. `null` : action sans effet (vue en lecture seule).
  final InventoryItemAttunementCallback? onAttuneItemDuringRest;

  /// « Rompre l'harmonisation » (instantané, annulable), voir
  /// [onAttuneItemDuringRest].
  final InventoryItemAttunementCallback? onEndItemAttunement;

  /// `character_inventory.id` d'un objet dont la feuille d'action doit
  /// s'ouvrir dès l'affichage de l'onglet (bandeau « harmonisation
  /// invalide » de l'onglet Équipement, ticket Nexus #379, spec C6) ;
  /// [onItemActionsRequestHandled] est appelé une fois la demande prise en
  /// compte.
  final String? openItemActionsRequest;
  final VoidCallback? onItemActionsRequestHandled;

  /// Reçoit la monnaie ajustée et le nouveau montant *absolu* déjà calculé
  /// par la sheet (`currency_adjustment_sheet.dart`).
  final void Function(CurrencyKind currency, int newAmount) onAdjustCurrency;

  /// Reçoit l'objet du catalogue choisi et la quantité déjà saisie (sheet
  /// "Depuis le catalogue", `add_item_flow.dart`).
  final void Function(InventoryCatalogItem item, int quantity)
  onAddInventoryItem;

  /// Reçoit le nom saisi, la quantité, et les champs optionnels de la sheet
  /// "Objet personnalisé" (description, et si "Arme" : dé/type de dégâts +
  /// propriétés) — voir `add_item_flow.dart::CustomItemPickResult`.
  final void Function(
    String customName,
    int quantity, {
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties,
    CustomItemEnrichment? enrichment,
  })
  onAddCustomInventoryItem;

  /// Reçoit l'objet personnalisé modifié et la saisie validée du formulaire
  /// pré-rempli (actions « Modifier » / « Enrichir », P7 PR 4) — voir
  /// `character_detail_screen.dart::_updateCustomInventoryItem`. `null` :
  /// aucune action de modification (vue en lecture seule).
  final void Function(CharacterInventoryItem item, CustomItemFormResult result)?
  onUpdateCustomInventoryItem;

  /// Action « Modifier » (surcharge de prix) d'un objet du **catalogue**
  /// (spec du prix d'un objet modifiable, §2b/§2d) — reçoit le nouveau
  /// montant/devise absolus déjà choisis par la sheet (`null` ensemble :
  /// retrait de la surcharge). `null` masque entièrement cette action (vue
  /// en lecture seule).
  final void Function(
    CharacterInventoryItem item,
    num? amount,
    CurrencyKind? currency,
  )?
  onEditItemPrice;

  /// Action "Équiper"/"Changer de set" d'une arme (sheet "Actions d'objet",
  /// choix du set via `weapon_slot_picker_sheet.dart`) — voir
  /// `character_detail_screen.dart::_equipWeaponToSlot`.
  final EquipWeaponToSlotCallback onEquipWeaponToSlot;

  /// Ouvre `showAddRewardSheet` (recettage direction-artistique du 13/09) —
  /// relogé depuis l'icône `Icons.card_giftcard` du bandeau bois (retirée,
  /// voir `character_detail_screen.dart`) en pied de liste, à côté du
  /// bouton "+ Objet" (voir [_AddRowButtons]). `null` masque entièrement le
  /// bouton "Récompense" (ex. vue en lecture seule
  /// `shared_character_view_screen.dart`, où ajouter une récompense n'a pas
  /// de sens).
  final VoidCallback? onAddReward;

  /// Reçoit les nouveaux soldes *absolus* des deux monnaies touchées par une
  /// conversion (`currency_conversion_sheet.dart`), à écrire en une seule
  /// requête. `null` masque le bouton "Changer" de la sheet de monnaie.
  final ValueChanged<Map<CurrencyKind, int>>? onConvertCurrency;

  /// `true` pendant qu'une écriture de cet onglet est en vol (voir
  /// `character_detail_screen.dart::_isWritingInventory`), ou en permanence
  /// pour une vue en lecture seule (fiche d'un autre membre du groupe/lien de
  /// partage public, voir `shared_character_view_screen.dart`) : désactive le
  /// tap sur chaque stat box de monnaie et la tuile "Ajouter un objet" —
  /// aucun repos (court ou long) ne touche l'inventaire ou la monnaie
  /// (vérifié contre `CharacterRepository.applyRest`), donc ce verrou est le
  /// seul nécessaire ici, contrairement aux onglets "Sorts"/"Compétences" qui
  /// doivent aussi se verrouiller pendant un repos. Le tap sur une carte
  /// d'objet, lui, reste toujours actif : il ouvre le panneau "Infos" en
  /// lecture seule plutôt que rien (voir [_CharacterInventoryTabBodyState
  /// ._openItemInfo]), même principe que `CharacterSpellsSection
  /// .actionsDisabled`.
  final bool actionsDisabled;

  /// Clé posée sur la rangée de puces de filtre par catégorie (voir
  /// [PillFilterChips]) pour que l'icône filtre du bandeau bois
  /// (`character_detail_screen.dart`) puisse y faire défiler la vue
  /// (`Scrollable.ensureVisible`) — `null` laisse ce comportement de côté
  /// (ex. `shared_character_view_screen.dart`, qui n'a pas cette icône).
  final GlobalKey? filterAnchorKey;

  /// `true` (fiche du propriétaire seulement, jamais la vue partagée/MJ)
  /// pour afficher l'avertissement informatif « armure ou bouclier non
  /// maîtrisé » (pastille + bannière, P10/F16) — calcul 100 % local, voir
  /// `domain/armor_proficiency_rules.dart`. Aucun effet sur la CA ni les
  /// jets.
  final bool showArmorProficiencyWarning;

  @override
  State<CharacterInventoryTabBody> createState() =>
      _CharacterInventoryTabBodyState();
}

class _CharacterInventoryTabBodyState extends State<CharacterInventoryTabBody> {
  InventoryCategoryFilter _filter = InventoryCategoryFilter.all;

  @override
  void initState() {
    super.initState();
    _scheduleItemActionsRequest();
  }

  @override
  void didUpdateWidget(covariant CharacterInventoryTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openItemActionsRequest != oldWidget.openItemActionsRequest) {
      _scheduleItemActionsRequest();
    }
  }

  /// Voir [CharacterInventoryTabBody.openItemActionsRequest].
  void _scheduleItemActionsRequest() {
    final requestedId = widget.openItemActionsRequest;
    if (requestedId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onItemActionsRequestHandled?.call();
      for (final item in widget.detail.inventory) {
        if (item.id == requestedId) {
          _openItemActions(context, item);
          return;
        }
      }
    });
  }

  /// `true` si [item] est une armure/un bouclier non maîtrisé (jamais pour un
  /// verdict indécidable) — toujours `false` hors fiche du propriétaire.
  bool _isNotProficient(CharacterInventoryItem item) =>
      widget.showArmorProficiencyWarning &&
      ArmorProficiencyRules.isNotProficient(
        item,
        ArmorProficiencyProfile.fromDetail(widget.detail),
      );

  /// Nom de l'infusion actuellement posée sur [item]
  /// (`CharacterDetail.knownInfusions`, ticket Project #7 #375 — lève D93),
  /// `null` si aucune — voir [CharacterInventoryItemCard.infusionName].
  String? _infusionNameFor(CharacterInventoryItem item) {
    for (final infusion in widget.detail.knownInfusions) {
      if (infusion.assignedInventoryItemId == item.id) return infusion.name;
    }
    return null;
  }

  /// Bonus d'attaque/modificateur de dégâts d'une arme (voir
  /// `domain/weapon_attack_calculator.dart::WeaponAttackCalculator`) —
  /// factorisé pour [_openItemActions] et [_openItemInfo], qui en ont tous
  /// deux besoin pour l'afficher dans leur panneau respectif. `(null, null)`
  /// pour tout objet qui n'est pas une arme à dé de dégâts connu.
  WeaponAttackStats? _weaponAttackStats(CharacterInventoryItem item) =>
      WeaponAttackCalculator.statsFor(
        item: item,
        abilityScores: widget.detail.abilityScores,
        proficiencyTokens: widget.detail.weaponProficiencyNames,
        proficiencyBonus: ProficiencyBonusRules.forTotalLevel(
          widget.detail.totalLevel,
        ),
        profile: _attackProfile,
      );

  /// [WeaponAttackProfile.fromDetail] calculé une seule fois par fiche
  /// (recalculé seulement quand [CharacterInventoryTabBody.detail] change),
  /// au lieu d'une fois par arme.
  WeaponAttackProfile get _attackProfile {
    final detail = widget.detail;
    if (!identical(detail, _attackProfileDetail)) {
      _attackProfileDetail = detail;
      _cachedAttackProfile = WeaponAttackProfile.fromDetail(detail);
    }
    return _cachedAttackProfile!;
  }

  CharacterDetail? _attackProfileDetail;
  WeaponAttackProfile? _cachedAttackProfile;

  Future<void> _openItemActions(
    BuildContext context,
    CharacterInventoryItem item,
  ) {
    final stats = _weaponAttackStats(item);

    return showItemActionSheet(
      context,
      item: item,
      onUseItem: widget.onUseItem,
      onToggleEquipped: widget.onToggleItemEquipped,
      attunement: AttunementRules.statusOf(widget.detail, item),
      onAttuneDuringRest: widget.onAttuneItemDuringRest ?? (_) {},
      onEndAttunement: widget.onEndItemAttunement ?? (_) {},
      onRemoveItem: widget.onRemoveItem,
      equippedWeapons: widget.detail.inventory
          .where((item) => item.isWeapon && item.equipped)
          .toList(),
      onEquipWeaponToSlot: widget.onEquipWeaponToSlot,
      weaponAttackBonus: stats?.attackBonus,
      weaponDamageModifier: stats?.damageModifier,
      weaponStats: stats,
      notProficient: _isNotProficient(item),
      onEditCustomItem: widget.onUpdateCustomInventoryItem == null
          ? null
          : (item) => _editCustomItem(context, item),
      onEditItemPrice: widget.onEditItemPrice == null
          ? null
          : () => _editItemPrice(context, item),
    );
  }

  /// Ouvre le formulaire d'objet personnalisé pré-rempli (« Modifier » /
  /// « Enrichir ») puis relaie la saisie validée à l'écran.
  Future<void> _editCustomItem(
    BuildContext context,
    CharacterInventoryItem item,
  ) async {
    final update = widget.onUpdateCustomInventoryItem;
    if (update == null) return;
    final result = await showCustomItemFormSheet(
      context,
      initial: customItemInitialValuesOf(item),
    );
    if (result == null || !mounted) return;
    update(item, result);
  }

  /// Ouvre l'éditeur de prix pertinent (spec du prix d'un objet modifiable,
  /// §1.3/§2) : le formulaire d'objet personnalisé complet (son prix est un
  /// champ de ce formulaire, §2a) pour un objet personnalisé, ou la sheet
  /// autonome de surcharge (§2b) pour un objet du catalogue — appelée aussi
  /// bien depuis la nouvelle action « Modifier » de `item_action_sheet.dart`
  /// (objet du catalogue seulement) que depuis le lien « Fixer un prix » du
  /// panneau « Infos » (les deux types d'objet).
  Future<void> _editItemPrice(
    BuildContext context,
    CharacterInventoryItem item,
  ) async {
    if (item.isCustom) {
      await _editCustomItem(context, item);
      return;
    }
    final onEditItemPrice = widget.onEditItemPrice;
    if (onEditItemPrice == null) return;
    final l10n = AppLocalizations.of(context)!;
    final result = await showItemPriceOverrideSheet(
      context,
      itemName: item.name,
      officialPriceAmount: item.costAmount,
      initialAmount: item.priceOverrideAmount,
      initialCurrency: item.priceOverrideCurrency,
    );
    if (result == null || !context.mounted) return;
    onEditItemPrice(item, result.amount, result.currency);
    if (result.removedViaLink) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemPriceOverrideRemovedSnack)),
      );
    }
  }

  /// Panneau "Infos" en lecture seule, ouvert directement au tap sur une
  /// carte d'objet quand [CharacterInventoryTabBody.actionsDisabled] est vrai
  /// (vue en lecture seule : fiche d'un autre membre du groupe/lien de
  /// partage public) — même appel que
  /// `character_equipped_weapons_card.dart::_Weapon.build`, voir sa doc
  /// `readOnly`.
  Future<void> _openItemInfo(
    BuildContext context,
    CharacterInventoryItem item,
  ) {
    final stats = _weaponAttackStats(item);

    return showItemInfoPanel(
      context,
      item: item,
      onUseItem: (_) {},
      onToggleEquipped: (_) {},
      readOnly: true,
      weaponAttackBonus: stats?.attackBonus,
      weaponDamageModifier: stats?.damageModifier,
      weaponStats: stats,
      notProficient: _isNotProficient(item),
    );
  }

  Future<void> _openCurrencyAdjustment(
    BuildContext context,
    CurrencyKind currency,
  ) {
    return showCurrencyAdjustmentSheet(
      context,
      currency: currency,
      currentAmount: _currentAmountOf(widget.detail, currency),
      onApply: (newAmount) => widget.onAdjustCurrency(currency, newAmount),
      balances: {
        for (final kind in CurrencyKind.values)
          kind: _currentAmountOf(widget.detail, kind),
      },
      onConvert: widget.onConvertCurrency,
    );
  }

  void _setFilter(InventoryCategoryFilter filter) {
    if (filter == _filter) return;
    setState(() => _filter = filter);
  }

  Future<void> _openAddItem(BuildContext context) async {
    final picked = await pickInventoryAddition(
      context,
      attunedCount: widget.detail.attunedItemCount,
      attunementCap: widget.detail.attunementCap,
      attunedItems: [
        for (final item in widget.detail.inventory)
          if (item.isAttuned) item,
      ],
      edition: widget.detail.edition,
    );
    if (picked == null) return;

    if (picked.isCustom) {
      widget.onAddCustomInventoryItem(
        picked.customName!,
        picked.quantity,
        description: picked.customDescription,
        damageDice: picked.customDamageDice,
        damageType: picked.customDamageType,
        properties: picked.customProperties,
        enrichment: picked.customEnrichment,
      );
    } else {
      widget.onAddInventoryItem(picked.item!, picked.quantity);
    }
  }

  static int _currentAmountOf(CharacterDetail detail, CurrencyKind currency) =>
      switch (currency) {
        CurrencyKind.platinum => detail.currencyPp,
        CurrencyKind.gold => detail.currencyGp,
        CurrencyKind.electrum => detail.currencyEp,
        CurrencyKind.silver => detail.currencySp,
        CurrencyKind.copper => detail.currencyCp,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = widget.detail;
    final statBoxes = InventoryStatBoxesResolver.resolve(detail);
    final isEmpty = detail.inventory.isEmpty;
    final filteredItems = InventoryCategoryFilter.apply(
      detail.inventory,
      _filter,
    );
    // Partition équipé / dans le sac, ordre relatif conservé dans chaque
    // section (plutôt qu'un `List.sort`, dont la stabilité n'est pas garantie
    // de façon fiable pour ce cas).
    final equippedItems = filteredItems
        .where((item) => item.equipped)
        .toList(growable: false);
    final bagItems = filteredItems
        .where((item) => !item.equipped)
        .toList(growable: false);
    final noFilterMatch = !isEmpty && filteredItems.isEmpty;

    List<Widget> section({
      required Key key,
      required String title,
      required String semanticsLabel,
      required List<CharacterInventoryItem> items,
    }) => [
      const SizedBox(height: AppSpacing.md),
      _InventorySectionHeader(
        key: key,
        title: title,
        count: items.length,
        semanticsLabel: semanticsLabel,
      ),
      const SizedBox(height: AppSpacing.sm),
      for (final (index, item) in items.indexed) ...[
        if (index > 0) const SizedBox(height: AppSpacing.sm),
        CharacterInventoryItemCard(
          item: item,
          notProficient: _isNotProficient(item),
          infusionName: _infusionNameFor(item),
          // Lecture seule : le tap ouvre toujours le panneau "Infos" en
          // lecture seule plutôt que de bloquer le tap entièrement — voir
          // [_openItemInfo].
          onTap: widget.actionsDisabled
              ? () => _openItemInfo(context, item)
              : () => _openItemActions(context, item),
        ),
      ],
    ];

    final invalidAttunements = detail.invalidAttunedItems;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Ticket Nexus #379 (spec C6) : harmonisations invalides, en tête de
        // l'onglet (au-dessus de la monnaie).
        if (invalidAttunements.isNotEmpty) ...[
          InvalidAttunementBanner(
            invalidItems: invalidAttunements,
            onOpenItem: widget.actionsDisabled
                ? null
                : (item) => _openItemActions(context, item),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        CharacterInventoryStatBoxesRow(
          boxes: statBoxes,
          onTapCurrency: widget.actionsDisabled
              ? null
              : (currency) => _openCurrencyAdjustment(context, currency),
        ),
        const SizedBox(height: AppSpacing.md),
        CharacterInventoryCapacityGauge(detail: detail),
        if (isEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          const _EmptyInventoryState(),
        ] else ...[
          const SizedBox(height: AppSpacing.md),
          KeyedSubtree(
            key: widget.filterAnchorKey,
            // Toujours actives, même en lecture seule (`actionsDisabled`) :
            // le filtre n'écrit rien (décision du chef de projet, #377).
            child: PillFilterChips<InventoryCategoryFilter>(
              options: [
                for (final filter in InventoryCategoryFilter.values)
                  PillFilterChipOption(
                    key: ValueKey('inventoryFilterChip-${filter.name}'),
                    value: filter,
                    label: filter.label,
                  ),
              ],
              value: _filter,
              onChanged: _setFilter,
            ),
          ),
          if (noFilterMatch) ...[
            const SizedBox(height: AppSpacing.md),
            _NoFilterMatchState(
              onShowAll: () => _setFilter(InventoryCategoryFilter.all),
            ),
          ],
          if (equippedItems.isNotEmpty)
            ...section(
              key: const ValueKey('inventorySectionHeader-equipped'),
              title: l10n.characterInventoryTabBodyEquippedSectionTitle,
              semanticsLabel: l10n
                  .characterInventoryTabBodyEquippedSectionSemantics(
                    equippedItems.length,
                  ),
              items: equippedItems,
            ),
          if (bagItems.isNotEmpty)
            ...section(
              key: const ValueKey('inventorySectionHeader-bag'),
              title: l10n.characterInventoryTabBodyBagSectionTitle,
              semanticsLabel: l10n.characterInventoryTabBodyBagSectionSemantics(
                bagItems.length,
              ),
              items: bagItems,
            ),
        ],
        const SizedBox(height: AppSpacing.md),
        InventoryAddRowButtons(
          onAddItem: widget.actionsDisabled
              ? null
              : () => _openAddItem(context),
          onAddReward: widget.actionsDisabled ? null : widget.onAddReward,
        ),
      ],
    );
  }
}

/// Bandeau « harmonisation invalide » des onglets Sac et Équipement (ticket
/// Nexus #379, spec C6) : un seul objet -> tap ouvre sa feuille d'action
/// ([onOpenItem], « Voir l'objet ») ; plusieurs -> non interactif.
class InvalidAttunementBanner extends StatelessWidget {
  const InvalidAttunementBanner({
    required this.invalidItems,
    required this.onOpenItem,
    super.key,
  });

  final List<CharacterInventoryItem> invalidItems;
  final ValueChanged<CharacterInventoryItem>? onOpenItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final single = invalidItems.length == 1 ? invalidItems.single : null;
    final onOpenItem = this.onOpenItem;
    final interactive = single != null && onOpenItem != null;
    return AlertBanner(
      key: const Key('invalidAttunementBanner'),
      message: l10n.attunementInvalidSummaryBanner(invalidItems.length),
      onTap: interactive ? () => onOpenItem(single) : null,
      actionLabel: interactive ? l10n.attunementInvalidViewItem : null,
    );
  }
}

/// Pied de liste de l'onglet "Inventaire" (recettage direction-artistique du
/// 13/09) : deux boutons de largeur égale, "Objet" (tuile pointillée
/// existante, [DashedAddTile], qui porte déjà sa propre icône "+" — le
/// libellé ne doit donc jamais répéter ce signe, contrairement à un ancien
/// "+ Objet" qui affichait "+" deux fois) et "Récompense"
/// (bouton secondaire avec icône cadeau, relogé depuis l'icône du bandeau
/// bois — voir [CharacterInventoryTabBody.onAddReward]).
///
/// Repris tel quel en pied de l'onglet « Butin » de l'écran Groupe
/// (décision 91) avec [showRewardButton] à `false` : la tuile « Objet » seule,
/// la monnaie s'y modifie comme ici, par les tuiles de monnaie.
class InventoryAddRowButtons extends StatelessWidget {
  const InventoryAddRowButtons({
    required this.onAddItem,
    this.onAddReward,
    this.showRewardButton = true,
    super.key,
  });

  final VoidCallback? onAddItem;
  final VoidCallback? onAddReward;

  /// `false` : la tuile « Objet » occupe toute la largeur.
  final bool showRewardButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final addItem = DashedAddTile(
      label: l10n.characterInventoryTabBodyAddItemButtonLabel,
      onTap: onAddItem,
    );
    if (!showRewardButton) return addItem;
    return Row(
      children: [
        Expanded(child: addItem),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _RewardButton(onTap: onAddReward)),
      ],
    );
  }
}

/// Bouton "Récompense" — même gabarit que
/// `core/widgets/secondary_button.dart::SecondaryButton` (surface
/// [SecondaryButtonSurface.parchment]), avec une icône cadeau en plus (non
/// supporté par ce composant partagé) : dupliqué localement plutôt que
/// d'étendre `SecondaryButton` pour un seul usage à ce jour.
class _RewardButton extends StatelessWidget {
  const _RewardButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.parchmentCardAlt,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Center(
                // `Wrap` : si l'icône et le libellé ne tiennent pas côte à côte
                // (demi-largeur sur 320 dp, ou police agrandie), le libellé
                // passe sous l'icône au lieu d'être coupé en plein mot.
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: 2,
                  children: [
                    const Icon(
                      Icons.card_giftcard,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    DisplayText(
                      AppLocalizations.of(context)!
                          .characterInventoryTabBodyRewardButtonLabel,
                      tier: DisplayTier.control,
                      textAlign: TextAlign.center,
                      style: AppTypography.display(
                        fontSize: 11,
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

/// État "aucun objet dans cette catégorie" — distinct de
/// [_EmptyInventoryState] (inventaire réellement vide) : au moins un objet
/// existe, mais aucun ne correspond au filtre actuellement actif (voir
/// `domain/inventory_category_filter.dart`). Même
/// agencement compact que
/// `character_spells_tab_body.dart::_NoMatchState`, avec un lien « Tout
/// afficher » qui remet le filtre sur « Tout » ([onShowAll], ticket #377 —
/// même gabarit que `spell_filter_bar.dart::spellFilterClearAll`).
class _NoFilterMatchState extends StatelessWidget {
  const _NoFilterMatchState({required this.onShowAll});

  final VoidCallback onShowAll;

  /// Zone de tap minimale du design système (section 7, Accessibilité).
  static const double _minTapSize = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.characterInventoryTabBodyNoFilterMatchMessage,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: _minTapSize,
                minWidth: _minTapSize,
              ),
              child: TextButton(
                key: const Key('inventoryFilterShowAll'),
                onPressed: onShowAll,
                child: Text(
                  l10n.characterInventoryTabBodyShowAllButton,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// En-tête d'une section de l'onglet Sac (« ÉQUIPÉ » / « DANS LE SAC »,
/// ticket Project #7 #377) : libellé en majuscules (déjà dans les .arb) suivi
/// du nombre d'objets visibles après filtre dans la section. Ni fond ni
/// séparateur. Lu comme un en-tête par les lecteurs d'écran, avec un libellé
/// complet incluant le nombre ([semanticsLabel], « Équipé, 3 objets »).
class _InventorySectionHeader extends StatelessWidget {
  const _InventorySectionHeader({
    required this.title,
    required this.count,
    required this.semanticsLabel,
    super.key,
  });

  final String title;
  final int count;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        children: [
          Flexible(
            child: Text(
              title,
              style: AppTypography.body(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ).copyWith(letterSpacing: 0.5),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$count',
            style: AppTypography.body(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// État vide (aucun objet dans l'inventaire) — calque
/// `character_spells_tab_body.dart::_EmptySpellsState`. Les stat boxes de
/// monnaie et la tuile "Ajouter un objet" restent affichées autour de cet
/// état (voir [CharacterInventoryTabBody.build]) : contrairement à l'onglet
/// "Sorts" (où l'état vide remplace tout l'écran), la monnaie existe
/// indépendamment du contenu de la liste d'objets.
class _EmptyInventoryState extends StatelessWidget {
  const _EmptyInventoryState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.backpack, size: 48, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.md),
            DisplayText(
              l10n.characterInventoryTabBodyEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTypography.display(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.characterInventoryTabBodyEmptyMessage,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
