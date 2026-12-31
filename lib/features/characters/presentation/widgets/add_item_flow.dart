import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/french_text_normalizer.dart';
import '../../../../core/widgets/accent_icon_badge.dart';
import '../../../../core/widgets/currency_picker_chips.dart';
import '../../../../core/widgets/error_retry_state.dart';
import '../../../../core/widgets/keyboard_safe_sheet_height.dart';
import '../../../../core/widgets/numeric_amount_stepper.dart';
import '../../../../core/widgets/sheet_action_divider.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../core/widgets/sheet_menu_row.dart';
import '../../../../core/widgets/sheet_segmented_control.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../core/widgets/stepper_counter.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../character_creation/domain/gold_amount_formatter.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/character_failure.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/currency_kind.dart';
import '../../domain/custom_item_enrichment.dart';
import '../../domain/inventory_catalog_item.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/weight_formatter.dart';
import '../providers/character_providers.dart';
import '../character_failure_l10n.dart';
import 'custom_item_form_sheet.dart';

/// Choix de la sheet d'entrée d'ajout d'objet (« + » de l'en-tête du Sac,
/// tuile « Objet » du butin de groupe, « Ajouter un objet » de la sheet
/// "Ajouter une récompense") — voir
/// [showAddItemEntrySheet]/[pickInventoryAddition].
///
/// [reward] (« Récompense ») n'est proposé que par le « + » du Sac, voir
/// [showAddItemEntrySheet].
enum AddItemEntryChoice { catalog, custom, reward }

/// Résultat de [pickInventoryAddition] — soit un objet du catalogue
/// ([item] non nul), soit un objet personnalisé ([customName] non nul),
/// jamais les deux (voir [isCustom]).
///
/// [customDescription]/[customDamageDice]/[customDamageType]/
/// [customProperties] : saisis uniquement pour un objet personnalisé (voir
/// `_CustomItemPickerContent`), toujours `null`/vide pour un objet du
/// catalogue (sa description/ses propriétés d'arme sont déjà en base,
/// résolues à la lecture — voir `CharacterInventoryRowMapper`, jamais à
/// répéter ici). [customDamageDice]/[customDamageType] sont tous les deux
/// non nuls pour un objet personnalisé "Arme", tous les deux nuls pour un
/// "Objet simple" (jamais l'un sans l'autre, imposé par le bouton "Ajouter"
/// de la sheet).
class PickedInventoryAddition {
  const PickedInventoryAddition._({
    this.item,
    this.customName,
    required this.quantity,
    this.customDescription,
    this.customDamageDice,
    this.customDamageType,
    this.customProperties = const [],
    this.customEnrichment,
  });

  factory PickedInventoryAddition.catalog(
    InventoryCatalogItem item,
    int quantity,
  ) => PickedInventoryAddition._(item: item, quantity: quantity);

  factory PickedInventoryAddition.custom(
    String customName,
    int quantity, {
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
    CustomItemEnrichment? enrichment,
  }) => PickedInventoryAddition._(
    customName: customName,
    quantity: quantity,
    customDescription: description,
    customDamageDice: damageDice,
    customDamageType: damageType,
    customProperties: properties,
    customEnrichment: enrichment,
  );

  final InventoryCatalogItem? item;
  final String? customName;
  final int quantity;
  final String? customDescription;
  final String? customDamageDice;
  final String? customDamageType;
  final List<String> customProperties;

  /// Colonnes `custom_*` enrichies (P7 : type, bonus magique, poids,
  /// harmonisation...) saisies par le formulaire en deux temps ; `null` pour
  /// un objet du catalogue ou pour la forme simple (`enriched: false`).
  final CustomItemEnrichment? customEnrichment;

  bool get isCustom => item == null;

  /// Nom affiché (catalogue déjà résolu, ou saisie personnalisée) — pratique
  /// pour l'appelant (snackbar, liste "en cours" de la sheet récompense),
  /// évite de porter le `switch isCustom` à chaque site d'usage.
  String get displayName => item?.name ?? customName!;
}

/// Ouvre la sheet "+ Ajouter un objet" à 2 lignes ("Depuis le catalogue"/
/// "Objet personnalisé") — calque `showPortraitUploadSheet` (2 lignes au
/// lieu de 3/4, mêmes composants).
///
/// [offerReward] : troisième ligne « Récompense », pour le « + » de l'en-tête
/// du Sac (décision de Matthias du 30/12/2026, ticket Project #7 #416). Absente
/// ailleurs (butin de groupe, objets d'une récompense).
Future<AddItemEntryChoice?> showAddItemEntrySheet(
  BuildContext context, {
  bool offerReward = false,
}) {
  return showSheetWindow<AddItemEntryChoice>(
    context,
    builder: (sheetContext) =>
        _AddItemEntrySheetContent(offerReward: offerReward),
  );
}

/// Orchestre le choix "Depuis le catalogue"/"Objet personnalisé" puis la
/// sélection elle-même (recherche+catalogue, ou nom+quantité) — utilisé à la
/// fois par l'onglet "Inventaire" (Flux 3, ajout direct en base par
/// l'appelant) et par la sheet "Ajouter une récompense" (Flux 7, "mode
/// collecte locale" : l'appelant ajoute le résultat à sa propre liste locale
/// plutôt que d'écrire en base immédiatement). Ce helper s'arrête à "quel
/// objet, quelle quantité" — jamais l'écriture réseau, laissée à l'appelant
/// dans les deux cas, même principe que le reste des sheets de ce dépôt
/// ("la sheet retourne l'action/le choix, l'appelant orchestre la suite").
///
/// [enriched] (`true` par défaut) : « Objet personnalisé » ouvre le
/// formulaire en deux temps (type d'objet puis champs adaptés, P7). `false`
/// garde l'ancienne feuille « Objet simple / Arme » ; depuis la décision 91,
/// la récompense et le butin de groupe utilisent eux aussi le formulaire en
/// deux temps.
/// [attunedCount] : nombre d'objets harmonisés du personnage, pour
/// « Harmoniser maintenant » du formulaire enrichi ; [attunementCap] /
/// [attunedItems] : plafond réel et objets déjà harmonisés (ticket Nexus
/// #379).
/// [edition] : édition de règles du personnage (`CharacterDetail.edition`) —
/// filtre les armes/armures/boucliers du catalogue (voir
/// `providers/character_providers.dart::inventoryCatalog`). Défaut `'2014'`
/// pour les appelants qui n'ont pas encore de personnage précis sous la main
/// (ex. butin de groupe, voir `groups/presentation/group_screen.dart`) —
/// sans effet aujourd'hui (aucune arme/armure 2024 en base).
/// [onReward] : propose en plus « Récompense », appelé à la place du choix d'un
/// objet (résultat `null`), voir [showAddItemEntrySheet].
Future<PickedInventoryAddition?> pickInventoryAddition(
  BuildContext context, {
  bool enriched = true,
  int? attunedCount,
  int attunementCap = AttunementRules.baseCap,
  List<CharacterInventoryItem> attunedItems = const [],
  String edition = '2014',
  VoidCallback? onReward,
}) async {
  final choice = await showAddItemEntrySheet(
    context,
    offerReward: onReward != null,
  );
  if (choice == null || !context.mounted) return null;

  switch (choice) {
    case AddItemEntryChoice.reward:
      onReward?.call();
      return null;
    case AddItemEntryChoice.catalog:
      final picked = await _showCatalogSheet(
        context,
        multiSelect: false,
        edition: edition,
      );
      if (picked is CatalogPickResult) {
        return PickedInventoryAddition.catalog(picked.item, picked.quantity);
      }
      // F20 : catalogue indisponible hors ligne, le joueur a choisi
      // l'objet personnalisé depuis la feuille du catalogue.
      if (picked != AddItemEntryChoice.custom || !context.mounted) return null;
      return _pickCustomAddition(
        context,
        enriched: enriched,
        attunedCount: attunedCount,
        attunementCap: attunementCap,
        attunedItems: attunedItems,
      );
    case AddItemEntryChoice.custom:
      return _pickCustomAddition(
        context,
        enriched: enriched,
        attunedCount: attunedCount,
        attunementCap: attunementCap,
        attunedItems: attunedItems,
      );
  }
}

Future<PickedInventoryAddition?> _pickCustomAddition(
  BuildContext context, {
  required bool enriched,
  int? attunedCount,
  int attunementCap = AttunementRules.baseCap,
  List<CharacterInventoryItem> attunedItems = const [],
}) async {
  if (enriched) {
    final form = await showCustomItemFormSheet(
      context,
      attunedCount: attunedCount,
      attunementCap: attunementCap,
      attunedItems: attunedItems,
    );
    if (form == null) return null;
    return PickedInventoryAddition.custom(
      form.name,
      form.quantity,
      description: form.description,
      damageDice: form.damageDice,
      damageType: form.damageType,
      properties: form.properties,
      enrichment: form.enrichment,
    );
  }
  final picked = await showCustomItemPickerSheet(context);
  if (picked == null) return null;
  return PickedInventoryAddition.custom(
    picked.name,
    picked.quantity,
    description: picked.description,
    damageDice: picked.damageDice,
    damageType: picked.damageType,
    properties: picked.properties,
  );
}

/// Variante « plusieurs objets » de [pickInventoryAddition] (demande
/// utilisateur, 2026-09-27 : sélectionner plusieurs objets du catalogue
/// avant de les ajouter au butin du groupe, plutôt qu'un par un). « Depuis
/// le catalogue » ouvre le catalogue en sélection multiple ; « Objet
/// personnalisé » reste unitaire (une saisie de nom). Liste vide si annulé.
///
/// [enriched]/[attunedCount] : voir [pickInventoryAddition] (le butin de
/// groupe passe `attunedCount: null` : aucun personnage à harmoniser).
/// [edition] : voir [pickInventoryAddition].
Future<List<PickedInventoryAddition>> pickInventoryAdditions(
  BuildContext context, {
  bool enriched = true,
  int? attunedCount,
  String edition = '2014',
}) async {
  final choice = await showAddItemEntrySheet(context);
  if (choice == null || !context.mounted) return const [];

  switch (choice) {
    // Jamais proposé ici (`offerReward` absent).
    case AddItemEntryChoice.reward:
      return const [];
    case AddItemEntryChoice.catalog:
      final picked = await _showCatalogSheet(
        context,
        multiSelect: true,
        edition: edition,
      );
      if (picked is List<CatalogPickResult>) {
        return [
          for (final result in picked)
            PickedInventoryAddition.catalog(result.item, result.quantity),
        ];
      }
      if (picked != AddItemEntryChoice.custom || !context.mounted) {
        return const [];
      }
      final custom = await _pickCustomAddition(
        context,
        enriched: enriched,
        attunedCount: attunedCount,
      );
      return custom == null ? const [] : [custom];
    case AddItemEntryChoice.custom:
      final custom = await _pickCustomAddition(
        context,
        enriched: enriched,
        attunedCount: attunedCount,
      );
      return custom == null ? const [] : [custom];
  }
}

class _AddItemEntrySheetContent extends StatelessWidget {
  const _AddItemEntrySheetContent({required this.offerReward});

  final bool offerReward;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetWindow(
      title: l10n.addItemFlowCatalogTitleSingle,
      content: SheetMenu(
        children: [
          SheetMenuRow(
            glyph: SheetGlyph.search,
            label: l10n.addItemFlowCatalogEntryLabel,
            onTap: () => Navigator.of(context).pop(AddItemEntryChoice.catalog),
          ),
          SheetMenuRow(
            icon: Icons.edit_note,
            label: l10n.addItemFlowCustomEntryLabel,
            onTap: () => Navigator.of(context).pop(AddItemEntryChoice.custom),
          ),
          if (offerReward)
            SheetMenuRow(
              icon: Icons.card_giftcard,
              label: l10n.addItemFlowRewardEntryLabel,
              onTap: () => Navigator.of(context).pop(AddItemEntryChoice.reward),
            ),
        ],
      ),
    );
  }
}

/// Résultat de [showItemCatalogPickerSheet] — objet choisi + quantité déjà
/// saisie via la sheet légère "Ajouter {nom}" (voir
/// `_ItemQuantitySheetContent`).
class CatalogPickResult {
  const CatalogPickResult(this.item, this.quantity);
  final InventoryCatalogItem item;
  final int quantity;
}

/// Sheet plein panneau "Depuis le catalogue" : recherche + liste groupée par
/// catégorie (calque `equipment_step_screen.dart::_shopSection`), tap sur
/// une ligne -> sheet légère de quantité -> ferme les 2 sheets, retourne le
/// résultat final.
/// [edition] : voir [pickInventoryAddition].
Future<CatalogPickResult?> showItemCatalogPickerSheet(
  BuildContext context, {
  String edition = '2014',
}) async {
  final result = await _showCatalogSheet(
    context,
    multiSelect: false,
    edition: edition,
  );
  return result is CatalogPickResult ? result : null;
}

/// Ouvre la sheet du catalogue. Résultat : un [CatalogPickResult] (simple), une
/// `List<CatalogPickResult>` (multiple), [AddItemEntryChoice.custom] (F20 :
/// catalogue indisponible hors ligne, le joueur demande l'objet personnalisé)
/// ou `null` (fermée).
Future<Object?> _showCatalogSheet(
  BuildContext context, {
  required bool multiSelect,
  required String edition,
}) {
  return showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) =>
        _ItemCatalogPickerContent(multiSelect: multiSelect, edition: edition),
  );
}

/// Catalogue en sélection multiple : toucher une ligne la coche (quantité
/// 1, ajustable sur la ligne), « Ajouter (N) » renvoie toute la sélection.
/// Liste vide si la sheet est fermée sans valider.
/// [edition] : voir [pickInventoryAddition].
Future<List<CatalogPickResult>> showItemCatalogMultiPickerSheet(
  BuildContext context, {
  String edition = '2014',
}) async {
  final result = await _showCatalogSheet(
    context,
    multiSelect: true,
    edition: edition,
  );
  return result is List<CatalogPickResult> ? result : const [];
}

class _ItemCatalogPickerContent extends ConsumerStatefulWidget {
  const _ItemCatalogPickerContent({
    this.multiSelect = false,
    required this.edition,
  });

  /// `true` : sélection multiple (voir [showItemCatalogMultiPickerSheet]).
  final bool multiSelect;

  /// Édition de règles du personnage — voir [pickInventoryAddition].
  final String edition;

  @override
  ConsumerState<_ItemCatalogPickerContent> createState() =>
      _ItemCatalogPickerContentState();
}

class _ItemCatalogPickerContentState
    extends ConsumerState<_ItemCatalogPickerContent> {
  final TextEditingController _searchController = TextEditingController();

  /// Mode multiple : objets cochés -> quantité, dans l'ordre de sélection.
  final Map<int, CatalogPickResult> _selected = {};

  void _toggle(InventoryCatalogItem item) {
    setState(() {
      if (_selected.remove(item.id) == null) {
        _selected[item.id] = CatalogPickResult(item, 1);
      }
    });
  }

  void _setQuantity(InventoryCatalogItem item, int quantity) {
    setState(() => _selected[item.id] = CatalogPickResult(item, quantity));
  }

  int get _selectedCount => _selected.length;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pickItem(InventoryCatalogItem item) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showItemQuantitySheet(
      context,
      title: l10n.addItemFlowQuantitySheetTitle(item.name),
      buttonLabel: l10n.addItemFlowQuantitySheetAddButton,
    );
    if (result == null || !mounted) return;
    Navigator.of(context).pop(CatalogPickResult(item, result.quantity));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalogAsync = ref.watch(
      inventoryCatalogProvider(edition: widget.edition),
    );

    return SafeArea(
      top: false,
      child: KeyboardSafeSheetHeight(
        heightFactor: 0.9,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(
                title: widget.multiSelect
                    ? l10n.addItemFlowCatalogTitleMulti
                    : l10n.addItemFlowCatalogTitleSingle.toUpperCase(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.addItemFlowSearchHint,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: catalogAsync.when(
                  data: _buildList,
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.woodMedium,
                    ),
                  ),
                  error: (error, stackTrace) =>
                      error is CharacterFailure &&
                          error.code == CharacterErrorCode.network
                      // F20 : catalogue jamais chargé et réseau indisponible —
                      // propose l'objet personnalisé (disponible hors ligne).
                      ? _CatalogOfflineState(
                          onRetry: () => ref.invalidate(
                            inventoryCatalogProvider(edition: widget.edition),
                          ),
                          onCustomItem: () =>
                              Navigator.of(context)
                                  .pop(AddItemEntryChoice.custom),
                        )
                      : ErrorRetryState(
                          message: error is CharacterFailure
                              ? error.localized(context)
                              : l10n.addItemFlowCatalogLoadErrorMessage,
                          onRetry: () => ref.invalidate(
                            inventoryCatalogProvider(edition: widget.edition),
                          ),
                        ),
                ),
              ),
              if (widget.multiSelect)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: SheetFooter(
                    right: SheetButton(
                      label: _selectedCount == 0
                          ? l10n.addItemFlowAddButtonLabel
                          : l10n.addItemFlowAddButtonLabelWithCount(
                              _selectedCount,
                            ),
                      role: SheetButtonRole.primary,
                      onPressed: _selectedCount == 0
                          ? null
                          : () =>
                                Navigator.of(context)
                                    .pop(_selected.values.toList()),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<InventoryCatalogItem> items) {
    final l10n = AppLocalizations.of(context)!;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? items
        : items
              .where((item) => item.name.toLowerCase().contains(query))
              .toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          l10n.addItemFlowNoResultsMessage,
          style: AppTypography.body(color: AppColors.textMuted),
        ),
      );
    }

    final widgets = <Widget>[];
    for (final category in InventoryCategoryRules.categoryOrder) {
      final categoryItems =
          filtered.where((item) => item.category == category).toList()
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name));
      if (categoryItems.isEmpty) continue;

      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: AppSpacing.md));
      }
      widgets.add(
        _CatalogSectionHeader(
          title: InventoryCategoryRules.labelFor(category).toUpperCase(),
        ),
      );
      widgets.add(const SizedBox(height: AppSpacing.sm));
      for (var i = 0; i < categoryItems.length; i++) {
        if (i > 0) widgets.add(const SizedBox(height: AppSpacing.xs));
        final item = categoryItems[i];
        final selection = _selected[item.id];
        widgets.add(
          _CatalogItemRow(
            item: item,
            onTap: widget.multiSelect
                ? () => _toggle(item)
                : () => _pickItem(item),
            selected: selection != null,
            trailing: !widget.multiSelect
                ? null
                : selection == null
                ? const Icon(
                    Icons.add_circle_outline,
                    color: AppColors.textMuted,
                  )
                : StepperCounter(
                    value: selection.quantity,
                    onIncrement: () =>
                        _setQuantity(item, selection.quantity + 1),
                    // À 1, « − » retire l'objet de la sélection.
                    onDecrement: () => selection.quantity > 1
                        ? _setQuantity(item, selection.quantity - 1)
                        : _toggle(item),
                  ),
          ),
        );
      }
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        // En choix multiple, l'écart est celui du [SheetFooter].
        widget.multiSelect ? 0 : AppSpacing.lg,
      ),
      children: widgets,
    );
  }
}

/// État de la sheet du catalogue quand il n'a jamais été chargé et que
/// l'appareil est hors ligne (F20) : message dédié, « Réessayer » et accès à
/// l'objet personnalisé, seul ajout possible sans catalogue.
class _CatalogOfflineState extends StatelessWidget {
  const _CatalogOfflineState({
    required this.onRetry,
    required this.onCustomItem,
  });

  final VoidCallback onRetry;
  final VoidCallback onCustomItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.addItemFlowCatalogOfflineMessage,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            SheetButton(
              label: l10n.addItemFlowCatalogOfflineCustomButton,
              role: SheetButtonRole.primary,
              onPressed: onCustomItem,
            ),
            const SizedBox(height: AppSpacing.sm),
            SheetButton(
              label: l10n.addItemFlowCatalogOfflineRetryButton,
              role: SheetButtonRole.secondary,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogSectionHeader extends StatelessWidget {
  const _CatalogSectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.body(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
      ),
    );
  }
}

/// Une ligne de la liste du catalogue — `AccentIconBadge` recette de
/// `CharacterInventoryItemCard._CategoryBadge` (couleur/icône fixes par
/// catégorie via `InventoryCategoryRules`), **pas** le badge cyclé de
/// `equipment_step_screen.dart`/la création de personnage (spec de la
/// tâche).
class _CatalogItemRow extends StatelessWidget {
  const _CatalogItemRow({
    required this.item,
    required this.onTap,
    this.selected = false,
    this.trailing,
  });

  final InventoryCatalogItem item;
  final VoidCallback onTap;

  /// Mode multiple : ligne cochée (fond mis en avant).
  final bool selected;

  /// Mode multiple : icône « ajouter » ou sélecteur de quantité.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weight = item.weight;
    final formattedCost = GoldAmountFormatter.format(item.costAmount);
    final subtitle = weight != null
        ? l10n.addItemFlowCatalogItemSubtitleWithWeight(
            formattedCost,
            WeightFormatter.format(weight),
          )
        : l10n.addItemFlowCatalogItemSubtitleNoWeight(formattedCost);

    return Material(
      color: selected ? AppColors.parchmentCard : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                AccentIconBadge(
                  icon: InventoryCategoryRules.iconFor(item.category),
                  color: InventoryCategoryRules.colorFor(item.category),
                ),
                const SizedBox(width: AppSpacing.md),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Résultat de [showItemQuantitySheet] : quantité choisie, et le prix si
/// [ItemQuantitySheet.showPrice] (spec du prix d'un objet modifiable, §4) —
/// `priceAmount`/`priceCurrency` restent `null` sinon.
class ItemQuantitySheetResult {
  const ItemQuantitySheetResult({
    required this.quantity,
    this.priceAmount,
    this.priceCurrency,
    this.removedViaLink = false,
  });

  final int quantity;
  final num? priceAmount;
  final CurrencyKind? priceCurrency;

  /// `true` : résultat produit par le lien « Retire la surcharge » plutôt
  /// que par le bouton principal — l'appelant affiche alors
  /// `groupTreasureItemPriceOverrideRemovedSnack` plutôt que
  /// `groupTreasureUpdatedSnack` (spec du prix d'un objet modifiable, §2d).
  final bool removedViaLink;
}

/// Ouvre la sheet légère de quantité ([ItemQuantitySheet]) : titre, valeur
/// de départ [initialValue], bornes [min]/[max] (`null` : sans maximum) et
/// libellé du bouton. Retourne la quantité (et le prix si [showPrice])
/// choisis, `null` si fermée.
///
/// Partagée par l'ajout depuis le catalogue (« Ajouter {nom} »),
/// l'attribution d'un objet du butin de groupe (plafonnée à la quantité
/// disponible) et la quantité d'un objet du catalogue du butin (décision 91).
///
/// [showPrice] (spec du prix d'un objet modifiable, §4) : ajoute une section
/// « Prix » optionnelle sous le stepper de quantité, séparée par un
/// [SheetActionDivider] — seulement pertinente pour « Modifier » un objet du
/// catalogue du butin, jamais pour choisir une quantité à s'attribuer ou à
/// ajouter (ces deux appels laissent [showPrice] à `false`).
Future<ItemQuantitySheetResult?> showItemQuantitySheet(
  BuildContext context, {
  required String title,
  required String buttonLabel,
  int initialValue = 1,
  int min = 1,
  int? max,
  bool showPrice = false,
  double? officialPriceAmount,
  num? initialPriceAmount,
  CurrencyKind? initialPriceCurrency,
}) {
  return showModalBottomSheet<ItemQuantitySheetResult>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    isScrollControlled: true,
    builder: (sheetContext) => ItemQuantitySheet(
      title: title,
      buttonLabel: buttonLabel,
      initialValue: initialValue,
      min: min,
      max: max,
      showPrice: showPrice,
      officialPriceAmount: officialPriceAmount,
      initialPriceAmount: initialPriceAmount,
      initialPriceCurrency: initialPriceCurrency,
    ),
  );
}

/// Sheet légère de quantité (`StepperCounter` entre [min] et [max]), plus une
/// section « Prix » optionnelle ([showPrice]) — voir [showItemQuantitySheet].
class ItemQuantitySheet extends StatefulWidget {
  const ItemQuantitySheet({
    required this.title,
    required this.buttonLabel,
    this.initialValue = 1,
    this.min = 1,
    this.max,
    this.showPrice = false,
    this.officialPriceAmount,
    this.initialPriceAmount,
    this.initialPriceCurrency,
    super.key,
  });

  final String title;
  final String buttonLabel;
  final int initialValue;
  final int min;

  /// `null` : sans maximum.
  final int? max;

  /// Voir [showItemQuantitySheet].
  final bool showPrice;

  /// Prix officiel (en or) rappelé en légende, voir
  /// `item_price_override_sheet.dart`. `null` : aucune légende.
  final double? officialPriceAmount;
  final num? initialPriceAmount;
  final CurrencyKind? initialPriceCurrency;

  @override
  State<ItemQuantitySheet> createState() => _ItemQuantitySheetState();
}

class _ItemQuantitySheetState extends State<ItemQuantitySheet> {
  late int _quantity = _clamp(widget.initialValue);
  late int _priceAmount = (widget.initialPriceAmount ?? 0).round().clamp(
    0,
    priceOverrideAmountMax,
  );
  late CurrencyKind _priceCurrency =
      widget.initialPriceCurrency ?? CurrencyKind.gold;

  int _clamp(int value) {
    final max = widget.max;
    if (max != null && value > max) return max;
    return value < widget.min ? widget.min : value;
  }

  bool get _canIncrement => widget.max == null || _quantity < widget.max!;

  void _submit() {
    Navigator.of(context).pop(
      ItemQuantitySheetResult(
        quantity: _quantity,
        priceAmount: widget.showPrice && _priceAmount > 0 ? _priceAmount : null,
        priceCurrency: widget.showPrice && _priceAmount > 0
            ? _priceCurrency
            : null,
      ),
    );
  }

  /// Lien « Retire la surcharge » (§2d) : aucune confirmation, ferme
  /// directement avec la quantité choisie et un prix nul — l'appelant
  /// affiche un snackbar dédié ([ItemQuantitySheetResult.removedViaLink]).
  void _removePriceOverride() {
    Navigator.of(
      context,
    ).pop(ItemQuantitySheetResult(quantity: _quantity, removedViaLink: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final official = widget.officialPriceAmount;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: AppTypography.body(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: StepperCounter(
                  value: _quantity,
                  onIncrement: _canIncrement
                      ? () => setState(() => _quantity++)
                      : null,
                  onDecrement: _quantity > widget.min
                      ? () => setState(() => _quantity--)
                      : null,
                ),
              ),
              if (widget.showPrice) ...[
                const SheetActionDivider(),
                Text(
                  l10n.customItemPriceSectionLabel,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (official != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.itemPriceOverrideOfficialCaption(
                        l10n.itemPriceValue(
                          GoldAmountFormatter.format(official),
                          CurrencyKind.gold.unitLabel,
                        ),
                      ),
                      style: AppTypography.body(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: NumericAmountStepper(
                    value: _priceAmount,
                    max: priceOverrideAmountMax,
                    fieldLabel: l10n.customItemPriceSectionLabel,
                    decrementLabel: l10n.numericAmountDecreaseLabel,
                    incrementLabel: l10n.numericAmountIncreaseLabel,
                    onChanged: (value) => setState(() => _priceAmount = value),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                CurrencyPickerChips(
                  value: _priceCurrency,
                  onChanged: (value) => setState(() => _priceCurrency = value),
                ),
                if (widget.initialPriceAmount != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: _RemovePriceOverrideLink(
                      onTap: _removePriceOverride,
                    ),
                  ),
                ],
              ],
              SheetFooter(
                right: SheetButton(
                  label: widget.buttonLabel,
                  role: SheetButtonRole.primary,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lien « Retire la surcharge » (butin de groupe, tutoiement) — même
/// gabarit que `item_price_override_sheet.dart::_RemoveOverrideLink` (`body`
/// 13 w700 `textSecondary`, zone de tap 44 px min-height), icône
/// [Icons.remove_circle_outline]. Dupliqué ici plutôt que partagé : ce
/// fichier reste indépendant des widgets de `item_price_override_sheet.dart`
/// (réservée au contexte catalogue de l'inventaire solo), même rationale de
/// duplication que le reste de ce dépôt.
class _RemovePriceOverrideLink extends StatelessWidget {
  const _RemovePriceOverrideLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.groupTreasureItemPriceOverrideRemoveLink,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.remove_circle_outline,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.groupTreasureItemPriceOverrideRemoveLink,
                style: AppTypography.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Types de dégâts d'une arme personnalisée — mêmes valeurs (minuscules) que
/// `weapon_properties.damage_type` côté catalogue, voir
/// `CharacterInventoryWeaponProperties.damageType`. Libellés capitalisés à
/// l'affichage (spec visuelle), valeur stockée telle quelle — fonction plutôt
/// que `const Map` (nécessite `AppLocalizations`, qui requiert un
/// `BuildContext`), même recette que `profile_faq_screen.dart`.
Map<String, String> _customDamageTypeLabels(AppLocalizations l10n) => {
  'tranchant': l10n.addItemFlowDamageTypeSlashingLabel,
  'perforant': l10n.addItemFlowDamageTypePiercingLabel,
  'contondant': l10n.addItemFlowDamageTypeBludgeoningLabel,
};

/// Faces de dé proposées pour le dé de dégâts d'une arme personnalisée —
/// spec visuelle de la tâche.
const List<int> _customDiceSidesOptions = [4, 6, 8, 10, 12, 20];

/// Résultat de [showCustomItemPickerSheet] — nom + quantité (inchangés),
/// et les champs optionnels ajoutés par la tâche "objet personnalisé
/// enrichi" : [description] (texte libre), et si [isWeapon] : [damageDice]
/// (déjà construit au format "NdM", ex. "1d8") + [damageType] (toujours
/// renseigné si [isWeapon], voir la validation du bouton "Ajouter" de
/// [_CustomItemPickerContent]) + [properties] (texte libre séparé par
/// virgules, déjà parsé en liste). [damageDice]/[damageType]/[properties]
/// restent `null`/vide pour un "Objet simple" ([isWeapon] faux).
class CustomItemPickResult {
  const CustomItemPickResult(
    this.name,
    this.quantity, {
    this.description,
    this.isWeapon = false,
    this.damageDice,
    this.damageType,
    this.properties = const [],
  });

  final String name;
  final int quantity;
  final String? description;
  final bool isWeapon;
  final String? damageDice;
  final String? damageType;
  final List<String> properties;
}

/// Sheet "Objet personnalisé" — gabarit B (`SheetHeaderBar` + contenu
/// scrollable + pied fixe, calque `character_journal_entry_edit_sheet.dart`)
/// plutôt que l'ancien gabarit "léger" (`showModalBottomSheet` à hauteur
/// intrinsèque) : la description + les champs d'arme ajoutés par cette tâche
/// rendent le contenu trop dense pour tenir sans scroll ni gestion clavier.
///
/// Champs dans l'ordre (spec visuelle de la tâche) : nom (requis) ->
/// description (optionnelle) -> type d'objet (`SheetSegmentedControl`, "Objet
/// simple" par défaut) -> si "Arme" : dé de dégâts (nombre de dés +
/// nombre de faces, construit la notation "NdM") -> type de dégâts (requis
/// si "Arme", aucune valeur par défaut) -> propriétés (texte libre,
/// optionnel) -> quantité (`StepperCounter`, défaut 1, en dernier). Pas de
/// champ portée (hors scope, tranché par le chef de projet). Bouton
/// "Ajouter" désactivé si le nom est vide, ou si "Arme" et qu'aucun type de
/// dégâts n'est choisi.
Future<CustomItemPickResult?> showCustomItemPickerSheet(BuildContext context) {
  return showModalBottomSheet<CustomItemPickResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _CustomItemPickerContent(),
  );
}

class _CustomItemPickerContent extends StatefulWidget {
  const _CustomItemPickerContent();

  @override
  State<_CustomItemPickerContent> createState() =>
      _CustomItemPickerContentState();
}

class _CustomItemPickerContentState extends State<_CustomItemPickerContent> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _propertiesController = TextEditingController();
  bool _isWeapon = false;
  int _diceCount = 1;
  int _diceSides = 6;
  String? _damageType;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_handleChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleChanged);
    _nameController.dispose();
    _descriptionController.dispose();
    _propertiesController.dispose();
    super.dispose();
  }

  void _handleChanged() {
    if (mounted) setState(() {});
  }

  /// "Séparez plusieurs propriétés par une virgule." (caption de la tâche) —
  /// mêmes règles de nettoyage que le reste de ce dépôt pour une saisie
  /// libre séparée par virgules (trim + filtrage des segments vides).
  List<String> _parseProperties(String raw) {
    return raw
        .split(',')
        .map((property) => property.trim())
        .where((property) => property.isNotEmpty)
        .toList();
  }

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty &&
      (!_isWeapon || _damageType != null);

  void _submit() {
    final name = _nameController.text.trim();
    if (!_canSubmit) return;
    final description = _descriptionController.text.trim();
    Navigator.of(context).pop(
      CustomItemPickResult(
        name,
        _quantity,
        description: description.isEmpty ? null : description,
        isWeapon: _isWeapon,
        damageDice: _isWeapon ? '${_diceCount}d$_diceSides' : null,
        damageType: _isWeapon ? _damageType : null,
        properties: _isWeapon
            ? _parseProperties(_propertiesController.text)
            : const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: KeyboardSafeSheetHeight(
        heightFactor: 0.85,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(title: l10n.addItemFlowCustomSheetTitle),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  // Hôte : la zone de tap du sélecteur dépasse un peu sa piste.
                  child: TapTargetHost(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.addItemFlowCustomNameSectionLabel,
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TextFormField(
                          key: const Key('customItemNameField'),
                          controller: _nameController,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: l10n.addItemFlowCustomNameHint,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.addItemFlowCustomDescriptionSectionLabel,
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TextFormField(
                          key: const Key('customItemDescriptionField'),
                          controller: _descriptionController,
                          minLines: 3,
                          maxLines: null,
                          decoration: InputDecoration(
                            hintText: l10n.addItemFlowCustomDescriptionHint,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.addItemFlowCustomTypeSectionLabel,
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SheetSegmentedControl<bool>(
                          options: [
                            SegmentedToggleOption(
                              value: false,
                              label: l10n.addItemFlowCustomTypeSimpleOption,
                            ),
                            SegmentedToggleOption(
                              value: true,
                              label: l10n.addItemFlowCustomTypeWeaponOption,
                            ),
                          ],
                          value: _isWeapon,
                          onChanged: (value) =>
                              setState(() => _isWeapon = value),
                        ),
                        if (_isWeapon) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.addItemFlowCustomDiceSectionLabel,
                            style: AppTypography.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              StepperCounter(
                                value: _diceCount,
                                onIncrement: () => setState(() => _diceCount++),
                                onDecrement: _diceCount > 1
                                    ? () => setState(() => _diceCount--)
                                    : null,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                l10n.addItemFlowCustomDiceNotationSeparator,
                                style: AppTypography.body(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  key: const Key('customItemDiceSidesField'),
                                  initialValue: _diceSides,
                                  items: [
                                    for (final sides in _customDiceSidesOptions)
                                      DropdownMenuItem(
                                        value: sides,
                                        child: Text('$sides'),
                                      ),
                                  ],
                                  onChanged: (value) => setState(
                                    () => _diceSides = value ?? _diceSides,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.addItemFlowCustomDamageTypeSectionLabel,
                            style: AppTypography.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          DropdownButtonFormField<String>(
                            key: const Key('customItemDamageTypeField'),
                            initialValue: _damageType,
                            isExpanded: true,
                            hint: Text(l10n.addItemFlowCustomDamageTypeHint),
                            items: [
                              for (final entry in _customDamageTypeLabels(
                                l10n,
                              ).entries)
                                DropdownMenuItem(
                                  value: entry.key,
                                  child: Text(entry.value),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _damageType = value),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.addItemFlowCustomPropertiesSectionLabel,
                            style: AppTypography.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          TextFormField(
                            key: const Key('customItemPropertiesField'),
                            controller: _propertiesController,
                            decoration: InputDecoration(
                              hintText: l10n.addItemFlowCustomPropertiesHint,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.addItemFlowCustomPropertiesCaption,
                            style: AppTypography.body(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.addItemFlowCustomQuantitySectionLabel,
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        StepperCounter(
                          value: _quantity,
                          onIncrement: () => setState(() => _quantity++),
                          onDecrement: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: SheetFooter(
                  left: SheetButton(
                    label: l10n.addItemFlowCustomCancelButton,
                    role: SheetButtonRole.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  right: SheetButton(
                    label: l10n.addItemFlowCustomAddButton,
                    role: SheetButtonRole.primary,
                    onPressed: _canSubmit ? _submit : null,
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
