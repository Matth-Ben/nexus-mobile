import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/labeled_switch_row.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/inventory_category_rules.dart';

/// Choix fait dans [showInfusionItemPickerSheet] : l'objet, et si le joueur
/// s'y harmonise tout de suite (infusion qui requiert l'harmonisation, ticket
/// Nexus #379 — RAW TCE : harmonisation immédiate à la pose).
class InfusionItemPickResult {
  const InfusionItemPickResult({
    required this.item,
    this.attuneNow = false,
    this.replicaRequiresAttunement,
  });

  final CharacterInventoryItem item;
  final bool attuneNow;

  /// Réponse à « Cette réplique requiert l'harmonisation » (réplique d'objet
  /// magique seulement), `null` sinon.
  final bool? replicaRequiresAttunement;
}

/// Bascule « S'harmoniser maintenant » du choix d'objet d'une infusion qui
/// requiert l'harmonisation (ticket Nexus #379, spec E).
class InfusionAttuneNowOption {
  const InfusionAttuneNowOption({this.blockedExplanation});

  /// Raison pour laquelle l'harmonisation immédiate est impossible (plafond
  /// atteint) : bascule désactivée et cette phrase annoncée ; `null` :
  /// bascule active, activée par défaut.
  final String? blockedExplanation;
}

/// Feuille "CHOISIR UN OBJET" de la sheet "Gérer mes infusions" (Artificier,
/// ticket Project #7 #375 — lève D93) : liste des objets d'inventaire déjà
/// filtrés aux seuls objets NON magiques ([eligibleItems], voir
/// `domain/non_magical_inventory_items.dart::NonMagicalInventoryItems
/// .filter`, appelé par l'appelant AVANT d'ouvrir cette feuille) — **aucun
/// filtre "équipé"** (RAW confirmée par `regles-dnd` : un objet infusé n'a
/// aucune obligation d'être équipé). Un tap ferme la feuille et retourne
/// l'objet choisi ; fermer sans choisir (ou liste vide) renvoie `null`.
///
/// [attuneNow] (infusion qui requiert l'harmonisation seulement) : bascule
/// « S'harmoniser maintenant » entre l'en-tête et la liste.
///
/// Calquée presque à l'identique sur
/// `magical_tinkering_item_picker_sheet.dart` (même gabarit "CHOISIR UN
/// OBJET", `SheetHeaderBar` + `Flexible > SingleChildScrollView`) — clé
/// dédiée plutôt que réutilisée, cette feuille est empilée PAR-DESSUS
/// `infusion_management_sheet.dart` (deux sheets modales superposées),
/// jamais seule.
///
/// Aucune écriture ici : l'appelant (`infusion_management_sheet.dart`) fait
/// l'écriture (`CharacterRepository.setCharacterInfusedItem`) une fois
/// l'objet choisi.
///
/// [replicaInitialValue] (« Réplique d'objet magique » seulement, ticket
/// Nexus #379) : bascule « Cette réplique requiert l'harmonisation », valeur
/// déjà posée ; cochée, « S'harmoniser maintenant » est proposée ([attuneNow]
/// doit alors être fourni pour en donner le blocage éventuel).
Future<InfusionItemPickResult?> showInfusionItemPickerSheet(
  BuildContext context, {
  required List<CharacterInventoryItem> eligibleItems,
  InfusionAttuneNowOption? attuneNow,
  bool? replicaInitialValue,
}) {
  return showModalBottomSheet<InfusionItemPickResult>(
    context: context,
    backgroundColor: AppColors.parchmentBg,
    isScrollControlled: true,
    builder: (sheetContext) => _InfusionItemPickerContent(
      eligibleItems: eligibleItems,
      attuneNow: attuneNow,
      replicaInitialValue: replicaInitialValue,
    ),
  );
}

class _InfusionItemPickerContent extends StatefulWidget {
  const _InfusionItemPickerContent({
    required this.eligibleItems,
    required this.attuneNow,
    required this.replicaInitialValue,
  });

  final List<CharacterInventoryItem> eligibleItems;
  final InfusionAttuneNowOption? attuneNow;
  final bool? replicaInitialValue;

  @override
  State<_InfusionItemPickerContent> createState() =>
      _InfusionItemPickerContentState();
}

class _InfusionItemPickerContentState
    extends State<_InfusionItemPickerContent> {
  /// Activée par défaut si possible (spec E).
  late bool _attuneNow =
      widget.attuneNow != null && widget.attuneNow!.blockedExplanation == null;

  /// Bascule de la réplique (`null` : pas une réplique).
  late bool? _replica = widget.replicaInitialValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final eligibleItems = widget.eligibleItems;
    final isReplica = _replica != null;
    // Réplique : « S'harmoniser maintenant » seulement si elle requiert
    // l'harmonisation.
    final attuneNow = isReplica && _replica != true ? null : widget.attuneNow;
    final blocked = attuneNow?.blockedExplanation;
    return SafeArea(
      child: ConstrainedBox(
        // Même garde-fou que `magical_tinkering_item_picker_sheet.dart` pour
        // le texte agrandi (`10-design-system.md` section 7).
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeaderBar(title: l10n.infusionItemPickerSheetTitle),
              if (isReplica)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: LabeledSwitchRow(
                    key: const Key('infusionReplicaRequiresAttunementSwitch'),
                    label: l10n.infusionReplicaRequiresAttunementLabel,
                    value: _replica!,
                    onChanged: (value) => setState(() => _replica = value),
                  ),
                ),
              if (attuneNow != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabeledSwitchRow(
                        key: const Key('infusionAttuneNowSwitch'),
                        label: l10n.infusionAttuneNowLabel,
                        value: _attuneNow && blocked == null,
                        onChanged: blocked != null
                            ? null
                            : (value) => setState(() => _attuneNow = value),
                      ),
                      Text(
                        l10n.infusionAttuneNowHelp,
                        style: AppTypography.body(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      if (blocked != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            blocked,
                            style: AppTypography.body(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SheetActionDivider(),
              ],
              if (eligibleItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    l10n.infusionItemPickerSheetEmptyMessage,
                    style: AppTypography.body(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final item in eligibleItems) ...[
                          SheetActionRow(
                            icon: item.category != null
                                ? InventoryCategoryRules.iconFor(item.category!)
                                : Icons.inventory_2_outlined,
                            label: item.name,
                            onTap: () => Navigator.of(context).pop(
                              InfusionItemPickResult(
                                item: item,
                                attuneNow:
                                    attuneNow != null &&
                                    blocked == null &&
                                    _attuneNow,
                                replicaRequiresAttunement: _replica,
                              ),
                            ),
                          ),
                          if (item != eligibleItems.last)
                            const SheetActionDivider(),
                        ],
                      ],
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
