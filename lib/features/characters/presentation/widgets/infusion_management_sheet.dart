import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_failure.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/known_infusion.dart';
import '../../domain/non_magical_inventory_items.dart';
import '../character_failure_l10n.dart';
import '../providers/character_detail_provider.dart';
import '../providers/character_providers.dart';
import 'infusion_item_picker_sheet.dart';

/// Ouvre la sheet "Gérer mes infusions" (Artificier, bouton "Gérer" de la
/// ligne "Infusion d'objets" — carte "Aptitudes de classe", ticket Project
/// #7 #375, lève D93) : liste des infusions connues, assignation à un objet
/// d'inventaire précis via [showInfusionItemPickerSheet] (empilée
/// par-dessus), plafond RAW d'objets infusés simultanément affiché en tête.
/// Spec direction-artistique du 22/12/2026.
///
/// [character] fournit l'état INITIAL (déjà chargé par l'écran appelant,
/// voir `character_detail_screen.dart`) ; la sheet regarde ensuite
/// directement `characterDetailProvider(character.id)` pour se mettre à
/// jour après chaque écriture réussie SANS se fermer (critère d'acceptation
/// du ticket) — même principe que `spell_slot_correction_sheet.dart`.
///
/// Aucune fenêtre de réassignation bloquante côté client (décision de
/// Matthias, 22/12/2026) : la fenêtre "fin de repos long uniquement" (RAW)
/// est seulement rappelée en tête de la sheet (texte informatif), jamais
/// vérifiée — toutes les lignes restent toujours tappables, seul le plafond
/// RAW réel (`infused_items_limit_reached`) bloque réellement une action, et
/// uniquement côté serveur.
Future<void> showInfusionManagementSheet(
  BuildContext context, {
  required CharacterDetail character,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.parchmentBg,
    isScrollControlled: true,
    builder: (sheetContext) => _InfusionManagementSheetContent(
      characterId: character.id,
      initialCharacter: character,
    ),
  );
}

class _InfusionManagementSheetContent extends ConsumerStatefulWidget {
  const _InfusionManagementSheetContent({
    required this.characterId,
    required this.initialCharacter,
  });

  final String characterId;
  final CharacterDetail initialCharacter;

  @override
  ConsumerState<_InfusionManagementSheetContent> createState() =>
      _InfusionManagementSheetContentState();
}

class _InfusionManagementSheetContentState
    extends ConsumerState<_InfusionManagementSheetContent> {
  /// `character_class_options.id` de la ligne en cours d'écriture —
  /// désactive SEULEMENT son tap le temps de l'appel réseau (évite un
  /// double tap sur la même ligne), jamais les autres lignes ni toute la
  /// sheet.
  String? _pendingCharacterClassOptionId;

  /// Ticket Nexus #379 (décision 5) : une infusion qui requiert
  /// l'harmonisation propose « S'harmoniser maintenant » à la pose (RAW TCE),
  /// bloqué au plafond (l'objet qu'elle quitte, s'il était harmonisé grâce à
  /// elle, libère sa place) ; après la pose, l'objet qu'elle quitte perd son
  /// harmonisation, sauf s'il la requiert par lui-même.
  Future<void> _assign(CharacterDetail detail, KnownInfusion infusion) async {
    final l10n = AppLocalizations.of(context)!;
    final eligibleItems = NonMagicalInventoryItems.filter(detail.inventory);
    final released = AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
      inventory: detail.inventory,
      infusion: infusion,
      newInventoryId: null,
    );
    // Réplique d'objet magique (ticket Nexus #379) : l'harmonisation dépend
    // de l'objet répliqué, indiquée par le joueur ; « S'harmoniser
    // maintenant » est alors proposé comme pour une infusion qui la requiert.
    final isReplica = infusion.isReplica && !infusion.requiresAttunement;
    final picked = await showInfusionItemPickerSheet(
      context,
      eligibleItems: eligibleItems,
      attuneNow: infusion.requiresAttunement || isReplica
          ? _attuneNowOption(detail, released, l10n)
          : null,
      replicaInitialValue: isReplica
          ? infusion.replicaRequiresAttunement
          : null,
    );
    if (picked == null || !mounted) return;
    final selected = picked.item;
    final replica = isReplica ? picked.replicaRequiresAttunement : null;
    // B1 : n'envoyer la valeur de la réplique que si elle change (sinon,
    // appel à 3 paramètres, « garder la valeur posée » côté serveur).
    final replicaToSend = replica != infusion.replicaRequiresAttunement
        ? replica
        : null;
    final toUnattune = AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
      inventory: detail.inventory,
      infusion: infusion,
      newInventoryId: selected.id,
      newReplicaRequiresAttunement: replica,
    );

    setState(
      () => _pendingCharacterClassOptionId = infusion.characterClassOptionId,
    );
    try {
      final repository = ref.read(characterRepositoryProvider);
      await repository.setCharacterInfusedItem(
        characterId: widget.characterId,
        characterClassOptionId: infusion.characterClassOptionId,
        inventoryId: selected.id,
        // Jamais pour une autre infusion (appel à 3 paramètres conservé).
        replicaRequiresAttunement: replicaToSend,
      );
      for (final inventoryId in toUnattune) {
        await repository.setInventoryItemAttuned(
          characterId: widget.characterId,
          inventoryId: inventoryId,
          attuned: false,
        );
      }
      if (picked.attuneNow && !selected.isAttuned) {
        await repository.setInventoryItemAttuned(
          characterId: widget.characterId,
          inventoryId: selected.id,
          attuned: true,
        );
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
    } on CharacterFailure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.localizedWith(l10n))));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.characterNetworkErrorMessage)),
      );
    } finally {
      if (mounted) setState(() => _pendingCharacterClassOptionId = null);
    }
  }

  /// Bascule « S'harmoniser maintenant » : bloquée si le plafond est atteint
  /// même après la libération de [released].
  InfusionAttuneNowOption _attuneNowOption(
    CharacterDetail detail,
    Set<String> released,
    AppLocalizations l10n,
  ) {
    final count = detail.inventory
        .where((item) => item.isAttuned && !released.contains(item.id))
        .length;
    final cap = detail.attunementCap;
    return InfusionAttuneNowOption(
      blockedExplanation: count >= cap
          ? l10n.attunementBlockedCapMessage(count, cap)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail =
        ref.watch(characterDetailProvider(widget.characterId)).value ??
        widget.initialCharacter;
    final state = detail.infusedItemsState;
    final knownInfusions = state.knownInfusions;

    return SafeArea(
      child: ConstrainedBox(
        // Même garde-fou que les autres sheets "liste" pour le texte
        // agrandi (`10-design-system.md` section 7).
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeaderBar(title: l10n.infusionManagementSheetTitle),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: l10n.infusionManagementSheetCapSemanticLabel(
                        state.activeCount,
                        state.cap,
                      ),
                      container: true,
                      excludeSemantics: true,
                      child: Text(
                        l10n.infusionManagementSheetCapLabel(
                          state.activeCount,
                          state.cap,
                        ),
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.infusionManagementSheetRawReminder,
                      style: AppTypography.body(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (knownInfusions.isEmpty)
                const SizedBox(height: AppSpacing.lg)
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final infusion in knownInfusions) ...[
                          _InfusionRow(
                            infusion: infusion,
                            inventory: detail.inventory,
                            busy:
                                _pendingCharacterClassOptionId ==
                                infusion.characterClassOptionId,
                            onTap: () => _assign(detail, infusion),
                          ),
                          if (infusion != knownInfusions.last)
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

/// Une ligne d'infusion connue — toute la ligne est l'unique zone de tap
/// (spec direction-artistique, point 3), ouvre le sélecteur d'objet quelle
/// que soit son assignation actuelle (jamais de bouton séparé, jamais de
/// menu "retirer" : réassigner à un autre objet est la seule action
/// proposée par cette sheet, voir la documentation de classe de
/// [showInfusionManagementSheet]).
class _InfusionRow extends StatelessWidget {
  const _InfusionRow({
    required this.infusion,
    required this.inventory,
    required this.busy,
    required this.onTap,
  });

  final KnownInfusion infusion;
  final List<CharacterInventoryItem> inventory;
  final bool busy;
  final VoidCallback onTap;

  CharacterInventoryItem? _assignedItem() {
    final id = infusion.assignedInventoryItemId;
    if (id == null) return null;
    for (final item in inventory) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final assignedItem = _assignedItem();
    return SheetActionRow(
      icon: assignedItem?.category != null
          ? InventoryCategoryRules.iconFor(assignedItem!.category!)
          : Icons.auto_fix_high_outlined,
      label: infusion.name,
      // Ticket Nexus #379 (spec E, optionnel) : objet harmonisé signalé.
      trailingText: assignedItem == null
          ? l10n.infusionManagementSheetUnassignedLabel
          : assignedItem.isAttuned
          ? l10n.infusionManagementSheetAttunedItem(assignedItem.name)
          : assignedItem.name,
      enabled: !busy,
      onTap: onTap,
    );
  }
}
