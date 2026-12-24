import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../core/widgets/undo_snack_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../character_creation/presentation/widgets/character_edit_flow.dart';
import '../../domain/character_failure.dart';
import '../../data/character_repository.dart';
import '../../domain/character_summary.dart';
import '../../domain/write_outcome.dart';
import '../providers/character_detail_provider.dart';
import '../providers/character_providers.dart';
import 'character_death_confirmation_dialog.dart';
import 'character_delete_confirmation.dart';
import '../character_failure_l10n.dart';

/// Ouvre la sheet "Actions de personnage" (clic long sur une carte de
/// `character_list_screen.dart`, hors mode sélection) — même gabarit A que
/// `item_action_sheet.dart`/les sheets "Actions de sort"/"Actions
/// d'aptitude" : titre (nom du personnage), sous-titre (résumé "Race ·
/// Classe · Niv. X", copie exacte de `CharacterCard._summaryLine`), puis les
/// [SheetActionRow] "Modifier"/"Partager"/"Archiver"/"Marquer comme
/// mort"/"Supprimer".
///
/// Écart assumé par rapport à la signature suggérée par la spec de la tâche
/// (6 `VoidCallback` nommés, un par action) : "Modifier" doit appeler
/// `startCharacterEdit(context, ref, ...)`, et "Archiver"/"Marquer comme
/// mort"/"Supprimer" doivent appeler directement
/// `characterRepositoryProvider` avec la même gestion d'erreur (hors-ligne/
/// `CharacterFailure`/échec générique, `SnackBar`) que
/// `character_detail_screen.dart`. Aucune de ces deux choses n'est possible
/// derrière un simple `VoidCallback` (pas de `ref`, pas d'`async`/gestion
/// d'erreur) — cette fonction prend donc directement [WidgetRef] et porte
/// elle-même toute la logique des 5 actions, plutôt que de la déléguer à 6
/// callbacks que l'appelant aurait dû réimplémenter avec la même
/// duplication que ce fichier cherche justement à éviter.
Future<void> showCharacterCardActionSheet(
  BuildContext context,
  WidgetRef ref, {
  required CharacterSummary character,
}) async {
  final action = await showModalBottomSheet<_CardSheetAction>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    isScrollControlled: true,
    builder: (sheetContext) => _CardActionSheetContent(character: character),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case _CardSheetAction.edit:
      await startCharacterEdit(context, ref, characterId: character.id);
    case _CardSheetAction.share:
      context.push('/characters/${character.id}/share');
    case _CardSheetAction.toggleArchived:
      await _toggleArchived(context, ref, character);
    case _CardSheetAction.toggleDead:
      await _toggleDead(context, ref, character);
    case _CardSheetAction.delete:
      await _delete(context, ref, character);
  }
}

void _showSnackBar(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Bascule `characters.is_archived` — même contrat que
/// `character_detail_screen.dart::_toggleArchived`.
///
/// Après un archivage réussi (jamais pour « Désarchiver », ni en cas d'échec),
/// affiche un SnackBar « {nom} archivé » avec « Annuler » (P18). L'écriture
/// serveur reste immédiate ; annuler = `setArchived(isArchived: false)` puis
/// invalidation de la liste. Le SnackBar survit à la navigation : le
/// repository, le `ProviderContainer`, le messager et les libellés sont
/// capturés AVANT l'`await`, jamais le [WidgetRef] de la liste.
Future<void> _toggleArchived(
  BuildContext context,
  WidgetRef ref,
  CharacterSummary character,
) async {
  final l10n = AppLocalizations.of(context)!;
  final repository = ref.read(characterRepositoryProvider);
  final container = ProviderScope.containerOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final archiving = !character.isArchived;
  try {
    final outcome = await repository.setArchived(
      characterId: character.id,
      isArchived: archiving,
    );
    if (!context.mounted) return;
    if (outcome == WriteOutcome.rejectedOffline) {
      _showSnackBar(context, l10n.characterOfflineNotPersistedMessage);
      return;
    }
    ref.invalidate(charactersProvider);
    if (archiving) {
      showUndoSnackBar(
        context,
        message: l10n.characterListArchivedSnackBarMessage(character.name),
        undoLabel: l10n.spellSlotUsedSnackBarUndoLabel,
        announcement: l10n.characterListArchivedSnackBarAnnouncement(
          character.name,
        ),
        onUndo: () => unawaited(
          _undoArchive(
            repository: repository,
            container: container,
            messenger: messenger,
            l10n: l10n,
            characterId: character.id,
          ),
        ),
      );
    }
  } on CharacterFailure catch (failure) {
    _showSnackBar(context, failure.localizedWith(l10n));
  } catch (_) {
    _showSnackBar(
      context,
      l10n.characterCardActionSheetUpdateStatusGenericError,
    );
  }
}

/// « Annuler » après un archivage (P18) : `setArchived(isArchived: false)`
/// puis invalidation de la liste. Réussite silencieuse ; hors ligne, le
/// personnage reste archivé (`setArchived` ne met jamais en file) et le
/// message habituel est affiché ; erreur : message générique existant.
Future<void> _undoArchive({
  required CharacterRepository repository,
  required ProviderContainer container,
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required String characterId,
}) async {
  void say(String message) =>
      messenger.showSnackBar(SnackBar(content: Text(message)));
  try {
    final outcome = await repository.setArchived(
      characterId: characterId,
      isArchived: false,
    );
    if (outcome == WriteOutcome.rejectedOffline) {
      say(l10n.characterOfflineNotPersistedMessage);
      return;
    }
    container.invalidate(charactersProvider);
  } on CharacterFailure catch (failure) {
    say(failure.localizedWith(l10n));
  } catch (_) {
    say(l10n.characterCardActionSheetUpdateStatusGenericError);
  }
}

/// Bascule `characters.is_dead` — même contrat que
/// `character_detail_screen.dart::_toggleDead`.
///
/// Ticket Nexus #379 : marquer comme mort un personnage harmonisé
/// ([CharacterSummary.attunedItemCount], lu par la liste) demande d'abord
/// confirmation — noms des objets repris de la fiche si elle est déjà
/// chargée, sinon corps sans les noms (aucune requête supplémentaire). La
/// rupture elle-même est faite par `CharacterRepository.setDead`, quel que
/// soit l'écran.
Future<void> _toggleDead(
  BuildContext context,
  WidgetRef ref,
  CharacterSummary character,
) async {
  final l10n = AppLocalizations.of(context)!;
  if (!character.isDead && character.attunedItemCount > 0) {
    // `exists` d'abord : lire une fiche jamais ouverte lancerait son
    // chargement complet pour de simples noms.
    final provider = characterDetailProvider(character.id);
    final loaded = ref.exists(provider) ? ref.read(provider).value : null;
    final confirmed = await showCharacterDeathConfirmationDialog(
      context,
      characterName: character.name,
      attunedCount: character.attunedItemCount,
      attunedItemNames: [
        for (final item in loaded?.inventory ?? const [])
          if (item.isAttuned) item.name,
      ],
    );
    if (confirmed != true || !context.mounted) return;
  }
  try {
    final outcome = await ref
        .read(characterRepositoryProvider)
        .setDead(characterId: character.id, isDead: !character.isDead);
    if (!context.mounted) return;
    if (outcome == WriteOutcome.rejectedOffline) {
      _showSnackBar(context, l10n.characterOfflineNotPersistedMessage);
      return;
    }
    ref.invalidate(charactersProvider);
  } on CharacterFailure catch (failure) {
    _showSnackBar(context, failure.localizedWith(l10n));
  } catch (_) {
    _showSnackBar(
      context,
      l10n.characterCardActionSheetUpdateStatusGenericError,
    );
  }
}

/// Supprime définitivement le personnage — même contrat que
/// `character_detail_screen.dart::_deleteCharacter`, à la différence que
/// cet écran n'a jamais besoin de revenir en arrière (la liste affiche déjà
/// l'écran courant, il suffit de l'actualiser).
Future<void> _delete(
  BuildContext context,
  WidgetRef ref,
  CharacterSummary character,
) async {
  final confirmed = await showDeleteCharacterConfirmationDialog(
    context,
    characterName: character.name,
  );
  if (confirmed != true || !context.mounted) return;
  final l10n = AppLocalizations.of(context)!;

  try {
    final outcome = await ref
        .read(characterRepositoryProvider)
        .deleteCharacter(characterId: character.id);
    if (!context.mounted) return;
    if (outcome == WriteOutcome.rejectedOffline) {
      _showSnackBar(context, l10n.characterOfflineNotPersistedMessage);
      return;
    }
    ref.invalidate(charactersProvider);
  } on CharacterFailure catch (failure) {
    _showSnackBar(context, failure.localizedWith(l10n));
  } catch (_) {
    _showSnackBar(context, l10n.characterCardActionSheetDeleteGenericError);
  }
}

enum _CardSheetAction { edit, share, toggleArchived, toggleDead, delete }

class _CardActionSheetContent extends StatelessWidget {
  const _CardActionSheetContent({required this.character});

  final CharacterSummary character;

  /// Copie exacte de `CharacterCard._summaryLine` ("Race · Classe · Niv. X",
  /// segments non résolus omis) — dupliquée ici plutôt qu'extraite en
  /// fonction partagée : `_summaryLine` est une méthode privée de
  /// `CharacterCard`, sa logique est triviale (une jointure de 3 segments
  /// optionnels) et n'a pas d'autre appelant à ce jour.
  String _summaryLine(AppLocalizations l10n, CharacterSummary character) {
    final segments = [
      if (character.raceName != null) character.raceName!,
      if (character.className != null) character.className!,
      l10n.characterLevelAbbreviation(character.level),
    ];
    return segments.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
            Text(
              character.name,
              style: AppTypography.body(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _summaryLine(l10n, character),
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE0D2AB)),
            SheetActionRow(
              icon: Icons.edit_outlined,
              label: l10n.characterCardActionSheetEdit,
              onTap: () => Navigator.of(context).pop(_CardSheetAction.edit),
            ),
            SheetActionRow(
              icon: Icons.link,
              label: l10n.characterCardActionSheetShare,
              onTap: () => Navigator.of(context).pop(_CardSheetAction.share),
            ),
            SheetActionRow(
              icon: character.isArchived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
              label: character.isArchived
                  ? l10n.characterCardActionSheetUnarchive
                  : l10n.characterCardActionSheetArchive,
              onTap: () =>
                  Navigator.of(context).pop(_CardSheetAction.toggleArchived),
            ),
            SheetActionRow(
              icon: character.isDead ? Icons.mood : Icons.mood_bad,
              label: character.isDead
                  ? l10n.characterCardActionSheetRevive
                  : l10n.characterCardActionSheetMarkDead,
              onTap: () =>
                  Navigator.of(context).pop(_CardSheetAction.toggleDead),
            ),
            const SheetActionDivider(),
            SheetActionRow(
              icon: Icons.delete_outline,
              label: l10n.characterCardActionSheetDelete,
              color: AppColors.accentBrick,
              onTap: () => Navigator.of(context).pop(_CardSheetAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}
