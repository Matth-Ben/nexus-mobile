import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/dashed_add_tile.dart';
import '../../../../core/widgets/pill_filter_chips.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_search_field.dart';
import '../../../../core/widgets/tap_target_extender.dart';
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
import '../../domain/inventory_equipped_order.dart';
import '../../domain/inventory_item_name_filter.dart';
import '../../domain/inventory_stat_boxes_resolver.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_attack_profile.dart';
import 'add_item_flow.dart';
import 'character_inventory_capacity_gauge.dart';
import 'character_inventory_header_actions.dart';
import 'character_inventory_item_row.dart';
import 'character_inventory_stat_boxes_row.dart';
import 'currency_adjustment_sheet.dart';
import 'custom_item_form_sheet.dart';
import 'item_action_sheet.dart';
import 'item_info_panel.dart';
import 'item_price_override_sheet.dart';

/// Contenu de l'onglet Sac de la fiche personnage (`V3Sac.dc.html`, ticket
/// Project #7 #416).
///
/// De haut en bas, à 10 l'un de l'autre : champ de recherche (ouvert par la
/// loupe de l'en-tête), bandeau d'harmonisation invalide, monnaie, charge,
/// filtres par catégorie, carte « ÉQUIPÉ », carte « DANS LE SAC ». Une seule
/// carte par groupe, une ligne par objet ([CharacterInventoryItemRow]) ; une
/// carte sans objet n'est pas affichée, et son compteur suit le filtre et la
/// recherche, qui se cumulent.
///
/// Toutes les actions d'écriture (Utiliser/Équiper/Retirer un objet,
/// ajuster une monnaie, ajouter un objet du catalogue/personnalisé)
/// délèguent leur logique d'écriture (optimiste + réseau + message) à
/// l'appelant (`character_detail_screen.dart`), même principe que
/// `CharacterSpellsTabBody`/`onCastSpell` — cet écran se contente
/// d'orchestrer l'ouverture des sheets et de relayer leur résultat.
///
/// Objets équipés : ordre de [InventoryEquippedOrder]. Dans le sac, ordre
/// renvoyé par la requête
/// (`SupabaseCharacterRepository._buildCharacterDetailPayload`/
/// `_mapCharacterDetailPayload`) : `character_inventory` n'a pas de colonne de
/// tri naturelle côté schéma.
///
/// Filtre et recherche sont un confort d'affichage local : rien n'est écrit,
/// et ils restent actifs quand [CharacterInventoryTabBody.actionsDisabled] est
/// vrai (décision du chef de projet, #377).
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
    this.controller,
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

  /// Ouvre `showAddRewardSheet`, entrée « Récompense » du « + » de l'en-tête
  /// (décision de Matthias du 30/12/2026). `null` : entrée absente.
  final VoidCallback? onAddReward;

  /// Reçoit les nouveaux soldes *absolus* des deux monnaies touchées par une
  /// conversion (`currency_conversion_sheet.dart`), à écrire en une seule
  /// requête. `null` masque le bouton "Changer" de la sheet de monnaie.
  final ValueChanged<Map<CurrencyKind, int>>? onConvertCurrency;

  /// `true` pendant qu'une écriture de cet onglet est en vol (voir
  /// `character_detail_screen.dart::_isWritingInventory`), ou en permanence
  /// pour une vue en lecture seule (fiche d'un autre membre du groupe/lien de
  /// partage public, voir `shared_character_view_screen.dart`) : désactive le
  /// tap sur chaque tuile de monnaie et l'ajout ([openAddSheet]) — aucun repos
  /// (court ou long) ne touche l'inventaire ou la monnaie (vérifié contre
  /// `CharacterRepository.applyRest`), donc ce verrou est le seul nécessaire
  /// ici, contrairement aux onglets "Sorts"/"Compétences" qui
  /// doivent aussi se verrouiller pendant un repos. Le tap sur une ligne
  /// d'objet, lui, reste toujours actif : il ouvre le panneau "Infos" en
  /// lecture seule plutôt que rien (voir [_CharacterInventoryTabBodyState
  /// ._openItemInfo]), même principe que `CharacterSpellsSection
  /// .actionsDisabled`.
  final bool actionsDisabled;

  /// Loupe et « + » de l'en-tête bois, voir `CharacterInventoryHeaderActions`.
  final CharacterInventoryTabController? controller;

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

class _CharacterInventoryTabBodyState extends State<CharacterInventoryTabBody>
    implements CharacterInventoryTabActions {
  InventoryCategoryFilter _filter = InventoryCategoryFilter.all;

  bool _searchOpen = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller?.attach(this);
    _scheduleItemActionsRequest();
  }

  @override
  void didUpdateWidget(covariant CharacterInventoryTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.controller, oldWidget.controller)) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(this);
    }
    // Dernier objet retiré pendant une recherche : le champ disparaît, il ne
    // doit pas revenir avec son texte au prochain ajout.
    if (widget.detail.inventory.isEmpty && _searchOpen) _resetSearch();
    if (widget.openItemActionsRequest != oldWidget.openItemActionsRequest) {
      _scheduleItemActionsRequest();
    }
  }

  @override
  void dispose() {
    widget.controller?.detach(this);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Remonte la page, ouvre le champ de recherche en premier bloc et lui donne
  /// le focus. Déjà ouvert : y ramène.
  @override
  void openSearch() {
    if (widget.detail.inventory.isEmpty) return;
    setState(() => _searchOpen = true);
    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
    // Champ pas encore construit : le focus est pris à sa construction.
    _searchFocusNode.requestFocus();
  }

  void _resetSearch() {
    _searchOpen = false;
    _query = '';
    _searchController.clear();
    _searchFocusNode.unfocus();
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = '');
  }

  /// « + » de l'en-tête : une seule feuille, trois entrées.
  @override
  void openAddSheet() {
    if (widget.actionsDisabled) return;
    _searchFocusNode.unfocus();
    unawaited(_openAddItem(context));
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
          _openItem(item);
          return;
        }
      }
    });
  }

  /// Feuille d'actions de [item], ou panneau « Infos » en lecture seule si
  /// [CharacterInventoryTabBody.actionsDisabled].
  void _openItem(CharacterInventoryItem item) {
    // Sinon le champ de recherche reprend le focus, et le clavier revient, à
    // la fermeture de la feuille. De même pour la monnaie et l'ajout.
    _searchFocusNode.unfocus();
    unawaited(
      widget.actionsDisabled
          ? _openItemInfo(context, item)
          : _openItemActions(context, item),
    );
  }

  /// `true` si [item] est une armure/un bouclier non maîtrisé (jamais pour un
  /// verdict indécidable) — toujours `false` hors fiche du propriétaire.
  bool _isNotProficient(CharacterInventoryItem item) =>
      widget.showArmorProficiencyWarning &&
      ArmorProficiencyRules.isNotProficient(item, _armorProfile);

  /// Nom de l'infusion actuellement posée sur [item]
  /// (`CharacterDetail.knownInfusions`, ticket Project #7 #375 — lève D93),
  /// `null` si aucune — voir [CharacterInventoryItemRow.infusionName].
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

  /// Profils d'attaque et de maîtrise calculés une seule fois par fiche
  /// (recalculés seulement quand [CharacterInventoryTabBody.detail] change), au
  /// lieu d'une fois par objet.
  WeaponAttackProfile get _attackProfile => _profiles.attack;
  ArmorProficiencyProfile get _armorProfile => _profiles.armor;

  ({WeaponAttackProfile attack, ArmorProficiencyProfile armor}) get _profiles {
    final detail = widget.detail;
    final cached = _cachedProfiles;
    if (cached != null && identical(detail, _profilesDetail)) return cached;
    _profilesDetail = detail;
    return _cachedProfiles = (
      attack: WeaponAttackProfile.fromDetail(detail),
      armor: ArmorProficiencyProfile.fromDetail(detail),
    );
  }

  CharacterDetail? _profilesDetail;
  ({WeaponAttackProfile attack, ArmorProficiencyProfile armor})?
  _cachedProfiles;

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
      infusionName: _infusionNameFor(item),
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
  /// ligne d'objet quand [CharacterInventoryTabBody.actionsDisabled] est vrai
  /// (vue en lecture seule : fiche d'un autre membre du groupe/lien de
  /// partage public) — même appel que
  /// `character_equipped_weapons_card.dart::_WeaponRow.build`, voir sa doc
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
      infusionName: _infusionNameFor(item),
    );
  }

  Future<void> _openCurrencyAdjustment(
    BuildContext context,
    CurrencyKind currency,
  ) {
    _searchFocusNode.unfocus();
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
      onReward: widget.onAddReward,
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
    final isEmpty = detail.inventory.isEmpty;
    final visibleItems = InventoryItemNameFilter.apply(
      InventoryCategoryFilter.apply(detail.inventory, _filter),
      _query,
    );
    final equippedItems = InventoryEquippedOrder.apply(
      visibleItems.where((item) => item.equipped),
    );
    final bagItems = [
      for (final item in visibleItems)
        if (!item.equipped) item,
    ];
    final invalidAttunements = detail.invalidAttunedItems;

    final header = [
      if (_searchOpen && !isEmpty)
        SheetSearchField(
          key: const ValueKey('inventorySearchField'),
          controller: _searchController,
          focusNode: _searchFocusNode,
          hintText: l10n.characterInventorySearchHint,
          clearTooltip: l10n.characterInventorySearchClear,
          closeTooltip: l10n.characterInventorySearchClose,
          onChanged: (query) => setState(() => _query = query),
          onClose: () => setState(_resetSearch),
        ),
      if (invalidAttunements.isNotEmpty)
        InvalidAttunementBanner(
          invalidItems: invalidAttunements,
          onOpenItem: widget.actionsDisabled ? null : _openItem,
        ),
      CharacterInventoryStatBoxesRow(
        boxes: InventoryStatBoxesResolver.resolve(detail),
        onTapCurrency: widget.actionsDisabled
            ? null
            : (currency) => _openCurrencyAdjustment(context, currency),
      ),
      CharacterInventoryCapacityGauge(detail: detail),
      if (!isEmpty)
        PillFilterChips<InventoryCategoryFilter>(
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
    ];

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageSide,
        0,
        AppSpacing.pageSide,
        _bottomPadding,
      ),
      children: [
        // Hôte commun, écarts compris : les puces de filtre et la croix de la
        // recherche, plus basses que 44, prennent leur zone de tap au-dessus
        // et au-dessous d'elles.
        TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.pageTop,
              bottom: AppSpacing.blockGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.blockGap,
              children: header,
            ),
          ),
        ),
        if (isEmpty)
          _InventoryMessageCard(
            icon: Icons.backpack,
            title: l10n.characterInventoryTabBodyEmptyTitle,
            message: l10n.characterInventoryTabBodyEmptyMessage,
          )
        else if (visibleItems.isEmpty)
          _noMatchCard(l10n),
        if (equippedItems.isNotEmpty)
          _itemsCard(
            key: const ValueKey('inventorySectionHeader-equipped'),
            title: l10n.characterInventoryTabBodyEquippedSectionTitle,
            items: equippedItems,
          ),
        if (equippedItems.isNotEmpty && bagItems.isNotEmpty)
          const SizedBox(height: AppSpacing.blockGap),
        if (bagItems.isNotEmpty)
          _itemsCard(
            key: const ValueKey('inventorySectionHeader-bag'),
            title: l10n.characterInventoryTabBodyBagSectionTitle,
            items: bagItems,
          ),
      ],
    );
  }

  /// Le bouton de dé flottant (56, à 16 du bas) ne couvre pas la dernière
  /// ligne.
  static const double _bottomPadding = 56 + 2 * 16;

  Widget _itemsCard({
    required Key key,
    required String title,
    required List<CharacterInventoryItem> items,
  }) => SheetCard(
    key: key,
    title: title,
    trailing: SheetCardMeta(
      AppLocalizations.of(context)!
          .characterInventoryTabBodySectionCount(items.length),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, item) in items.indexed)
          CharacterInventoryItemRow(
            key: ValueKey('inventoryItemRow-${item.id}'),
            item: item,
            weaponStats: item.isWeapon ? _weaponAttackStats(item) : null,
            notProficient: _isNotProficient(item),
            infusionName: _infusionNameFor(item),
            showDivider: index < items.length - 1,
            onTap: () => _openItem(item),
          ),
      ],
    ),
  );

  /// Des objets existent, mais aucun ne passe la recherche ou le filtre.
  Widget _noMatchCard(AppLocalizations l10n) =>
      InventoryItemNameFilter.isActive(_query)
      ? _InventoryMessageCard(
          message: l10n.characterInventorySearchNoMatch(_query.trim()),
          linkKey: const Key('inventorySearchClear'),
          linkLabel: l10n.characterInventorySearchClear,
          onTapLink: _clearQuery,
        )
      : _InventoryMessageCard(
          message: l10n.characterInventoryTabBodyNoFilterMatchMessage,
          linkKey: const Key('inventoryFilterShowAll'),
          linkLabel: l10n.characterInventoryTabBodyShowAllButton,
          onTapLink: () => _setFilter(InventoryCategoryFilter.all),
        );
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

/// Pied de liste de l'onglet « Butin » de l'écran Groupe (décision 91), avec
/// [showRewardButton] à `false` : la tuile « Objet » seule, la monnaie s'y
/// modifie par les tuiles de monnaie. L'onglet Sac ne l'utilise plus depuis le
/// ticket Project #7 #416 : son « + » d'en-tête le remplace.
///
/// Deux boutons de largeur égale, "Objet" (tuile pointillée
/// existante, [DashedAddTile], qui porte déjà sa propre icône "+" — le
/// libellé ne doit donc jamais répéter ce signe, contrairement à un ancien
/// "+ Objet" qui affichait "+" deux fois) et "Récompense"
/// (bouton secondaire avec icône cadeau).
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

/// Carte centrée d'un état sans ligne de l'onglet Sac : inventaire vide, ou
/// filtre ou recherche sans résultat, avec un lien pour en sortir. Même carte
/// que les objets, sans titre ni police pixel (T10).
class _InventoryMessageCard extends StatelessWidget {
  const _InventoryMessageCard({
    required this.message,
    this.icon,
    this.title,
    this.linkKey,
    this.linkLabel,
    this.onTapLink,
  });

  final String message;
  final IconData? icon;
  final String? title;
  final Key? linkKey;
  final String? linkLabel;
  final VoidCallback? onTapLink;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final linkLabel = this.linkLabel;
    return SheetCard(
      padding: SheetCardPadding.grid,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 32, color: AppColors.textMuted),
          if (title != null)
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.rowTitle,
            ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.rowSubtitle,
          ),
          if (linkLabel != null)
            // 5 sous le lien : ses 44 de haut tiennent dans la carte.
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: TapTargetExtender(
                child: Semantics(
                  container: true,
                  button: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      key: linkKey,
                      onTap: onTapLink,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Text(
                        linkLabel,
                        textAlign: TextAlign.center,
                        style: AppTypography.cardMeta.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
