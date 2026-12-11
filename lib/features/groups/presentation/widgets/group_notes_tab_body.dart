import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dashed_add_tile.dart';
import '../../../../core/widgets/destructive_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../characters/domain/journal_entry_date_formatter.dart';
import '../../domain/group_failure.dart';
import '../../domain/group_note_entry.dart';
import '../providers/group_providers.dart';
import 'group_note_entry_edit_screen.dart';
import '../group_failure_l10n.dart';

/// Contenu de l'onglet "Notes" de l'écran "Groupe" (demande utilisateur du
/// 16/09/2026, hors cahier des charges — carnet personnel pendant la partie,
/// jamais partagé avec les coéquipiers, voir `group_note_entry.dart`).
///
/// Fractionné en plusieurs entrées datées (une par étape/chapitre) à partir
/// du 07/11/2026 — remplace l'ancien `TextField` plein écran unique (texte
/// intégral collecté, transmis à l'écran "Groupe" pour écriture) par le
/// patron "tab = `ListView` pleine page" de `GroupTreasureTabBody` (pas de
/// carte imbriquée type `CharacterJournalCard`), et porte elle-même les
/// actions d'ajout/modification/suppression — même principe "`ConsumerWidget`
/// auto-suffisant" que `CharacterJournalCard`
/// (`features/characters/presentation/widgets/character_journal_card.dart`),
/// plutôt que l'orchestration habituelle de `group_screen.dart` (voir sa doc
/// de classe) : ce fractionnement calque délibérément l'architecture déjà
/// établie pour le journal de personnage plutôt que celle du reste de
/// l'écran "Groupe", décision de la spec direction-artistique de la tâche.
///
/// Glisser-déposer + redesign plein écran (ticket Project #7, 11/12/2026) :
/// `ConsumerStatefulWidget` depuis ce chantier (plus `ConsumerWidget`) pour
/// porter l'état local réordonné de façon optimiste
/// ([_GroupNotesTabBodyState._entries]) pendant l'appel réseau
/// `reorderGroupNoteEntry`, avec retour en arrière si celui-ci échoue — même
/// principe de surcouche locale "capturer avant, écrire, revert si échec" que
/// `CharacterDetailScreen._localHpState`/`_setSlotUsed`. L'édition
/// (ajout/modification) ouvre désormais `group_note_entry_edit_screen.dart`
/// (écran plein page) plutôt que l'ancienne sheet à 70% ; la sheet
/// "Modifier"/"Supprimer" ci-dessous reste inchangée.
class GroupNotesTabBody extends ConsumerStatefulWidget {
  const GroupNotesTabBody({
    required this.groupId,
    required this.entries,
    super.key,
  });

  final String groupId;
  final List<GroupNoteEntry> entries;

  @override
  ConsumerState<GroupNotesTabBody> createState() => _GroupNotesTabBodyState();
}

class _GroupNotesTabBodyState extends ConsumerState<GroupNotesTabBody> {
  late List<GroupNoteEntry> _entries = widget.entries;

  /// Nombre d'appels `reorderGroupNoteEntry` en vol — tant qu'il est > 0,
  /// [didUpdateWidget] ne resynchronise pas [_entries] depuis
  /// `widget.entries` : la fiche fournie par `groupNoteEntriesProvider`
  /// reste l'ancien ordre serveur jusqu'à l'invalidation déclenchée par
  /// [_handleReorder] une fois l'appel résolu, sans ce garde-fou l'ordre
  /// optimiste affiché serait écrasé par cet ordre périmé à chaque rebuild
  /// entre-temps (ex. un realtime non lié aux notes).
  int _reorderWritesInFlight = 0;

  @override
  void didUpdateWidget(GroupNotesTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_reorderWritesInFlight == 0) {
      _entries = widget.entries;
    }
  }

  Future<void> _handleReorder(int oldIndex, int newIndex) async {
    // `onReorderItem` (remplace `onReorder`, dépréciée depuis Flutter
    // 3.41) : `newIndex` est déjà corrigé d'un cran par le framework quand
    // on descend dans la liste — contrairement à `onReorder`, rien à
    // ajuster ici.
    if (newIndex == oldIndex) return;

    final previous = List<GroupNoteEntry>.from(_entries);
    setState(() {
      final moved = _entries.removeAt(oldIndex);
      _entries.insert(newIndex, moved);
    });
    final movedEntry = _entries[newIndex];
    // 1 = en haut de liste (voir `GroupNoteEntry.sortOrder`) : la position
    // affichée (0-based) vaut directement le rang cible une fois décalée de
    // 1 — le RPC recalcule tous les rangs via `row_number()` côté serveur,
    // tolère donc un ordre non compact.
    final targetSortOrder = newIndex + 1;

    _reorderWritesInFlight++;
    try {
      await ref
          .read(groupRepositoryProvider)
          .reorderGroupNoteEntry(
            entryId: movedEntry.id,
            newSortOrder: targetSortOrder,
          );
      if (!mounted) return;
      ref.invalidate(groupNoteEntriesProvider(widget.groupId));
    } on GroupFailure catch (failure) {
      if (!mounted) return;
      setState(() => _entries = previous);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.localized(context))));
    } catch (_) {
      if (!mounted) return;
      setState(() => _entries = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de réordonner les notes. Réessayez.'),
        ),
      );
    } finally {
      _reorderWritesInFlight = _reorderWritesInFlight > 0
          ? _reorderWritesInFlight - 1
          : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Column(
      children: [
        Expanded(
          child: entries.isEmpty
              ? const SingleChildScrollView(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: _EmptyNotesState(),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  buildDefaultDragHandles: false,
                  itemCount: entries.length,
                  onReorderItem: _handleReorder,
                  proxyDecorator: (child, index, animation) => Material(
                    color: Colors.transparent,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.parchmentCard,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: AppColors.woodMedium,
                          width: AppBorders.cardEmphasis,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.woodDark,
                            spreadRadius: AppBorders.cardEmphasisHalo,
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  ),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return Column(
                      key: ValueKey(entry.id),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (index > 0)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.gaugeTrack,
                          ),
                        _GroupNoteEntryRow(
                          entry: entry,
                          index: index,
                          onTap: () => _openActions(context, ref, entry),
                        ),
                      ],
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: DashedAddTile(
            label: 'Ajouter une note',
            onTap: () =>
                showGroupNoteEntryEditScreen(context, groupId: widget.groupId),
          ),
        ),
      ],
    );
  }

  Future<void> _openActions(
    BuildContext context,
    WidgetRef ref,
    GroupNoteEntry entry,
  ) async {
    final action = await showModalBottomSheet<_GroupNoteEntryAction>(
      context: context,
      backgroundColor: AppColors.parchmentCard,
      builder: (sheetContext) => const _GroupNoteEntryActionSheetContent(),
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case _GroupNoteEntryAction.edit:
        await showGroupNoteEntryEditScreen(
          context,
          groupId: widget.groupId,
          entry: entry,
        );
      case _GroupNoteEntryAction.remove:
        await _confirmAndRemove(context, ref, entry);
    }
  }

  Future<void> _confirmAndRemove(
    BuildContext context,
    WidgetRef ref,
    GroupNoteEntry entry,
  ) async {
    final confirmed = await showRemoveGroupNoteEntryConfirmationDialog(context);
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(groupRepositoryProvider).deleteGroupNoteEntry(entry.id);
      ref.invalidate(groupNoteEntriesProvider(widget.groupId));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Note supprimée.')));
    } on GroupFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.localized(context))));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer cette note. Réessayez.'),
        ),
      );
    }
  }
}

class _GroupNoteEntryRow extends StatelessWidget {
  const _GroupNoteEntryRow({
    required this.entry,
    required this.index,
    required this.onTap,
  });

  final GroupNoteEntry entry;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = entry.title;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null && title.isNotEmpty) ...[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      JournalEntryDateFormatter.format(entry.createdAt),
                      style: AppTypography.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Aperçu tronqué à 2 lignes (ticket Project #7,
                    // 11/12/2026) — avant ce chantier, le corps était
                    // affiché intégralement dans la liste ; changement de
                    // comportement voulu, le contenu complet reste
                    // consultable via "Modifier".
                    Text(
                      entry.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: ReorderableDragStartListener(
                  index: index,
                  child: const SizedBox(
                    width: 32,
                    height: 44,
                    child: Icon(
                      Icons.drag_indicator,
                      color: AppColors.textMuted,
                    ),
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

class _EmptyNotesState extends StatelessWidget {
  const _EmptyNotesState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.edit_note_outlined,
              size: 56,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Aucune note pour l\'instant.',
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

enum _GroupNoteEntryAction { edit, remove }

class _GroupNoteEntryActionSheetContent extends StatelessWidget {
  const _GroupNoteEntryActionSheetContent();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetActionRow(
            icon: Icons.edit_outlined,
            label: 'Modifier',
            onTap: () => Navigator.of(context).pop(_GroupNoteEntryAction.edit),
          ),
          const SheetActionDivider(),
          SheetActionRow(
            icon: Icons.delete_outline,
            label: 'Supprimer',
            color: AppColors.accentBrick,
            onTap: () =>
                Navigator.of(context).pop(_GroupNoteEntryAction.remove),
          ),
        ],
      ),
    );
  }
}

/// Dialogue de confirmation "Supprimer cette note ?" — calque exact de
/// `character_journal_card.dart::showRemoveJournalEntryConfirmationDialog`.
Future<bool?> showRemoveGroupNoteEntryConfirmationDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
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
              'Supprimer cette note ?',
              style: AppTypography.body(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Cette action est définitive.',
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
                    label: 'Annuler',
                    surface: SecondaryButtonSurface.parchment,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: DestructiveButton(
                    label: 'Supprimer',
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
