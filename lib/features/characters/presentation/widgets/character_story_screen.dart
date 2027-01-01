import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/wood_back_header.dart';
import '../../../../core/widgets/wood_header_surface.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_failure.dart';
import '../character_failure_l10n.dart';
import '../providers/character_detail_provider.dart';
import 'character_sticky_banners.dart';
import 'character_story_edit_sheet.dart';
import 'character_story_tab_body.dart';

/// Écran "Histoire" plein écran — point d'entrée unique du contenu de
/// [CharacterStoryTabBody] depuis le chantier "Fiche V3" (ticket Project #7
/// #368) : remplace l'ancien onglet "Histoire" de `CharacterDetailTab`
/// (voir sa documentation de classe), accessible désormais via le bouton
/// "Histoire" (`HistoryButton`) de `CharacterRestAndConditionsRow`, sur
/// l'onglet "Personnage" — dans la fiche authentifiée
/// (`character_detail_screen.dart`) ET la vue partagée/MJ en lecture seule
/// (`shared_character_view_screen.dart`). Contenu INCHANGÉ ([detail]/
/// [CharacterStoryTabBody] à l'identique), seul le point d'entrée change.
///
/// Mode LIVE ([characterId] non nul, fiche authentifiée) : contrairement à
/// un simple `MaterialPageRoute` figé sur l'instantané [detail] reçu à
/// l'ouverture, cet écran relit lui-même `characterDetailProvider` (même
/// mécanisme que `LevelUpScreen`/`CharacterShareScreen`) — sans ce
/// re-`watch`, un champ fraîchement modifié via
/// [showCharacterStoryEditSheet]/[CharacterJournalCard]/[CharacterGalleryCard]
/// (ouverts depuis CET écran) resterait affiché à son ancienne valeur tant
/// que l'écran n'est pas fermé puis rouvert, régression par rapport au
/// comportement de l'ancien onglet (qui se trouvait déjà dans l'arbre
/// reconstruit par `_CharacterDetailScreenState.build`). Porte aussi
/// [CharacterStickyBanners] (bandeau de synchro hors-ligne/combat en cours) —
/// sans lui, ce bandeau (visible sur les 4 autres onglets de la fiche
/// authentifiée, posé par `character_detail_screen.dart` au-dessus de son
/// contenu défilant) disparaîtrait purement et simplement pendant la
/// consultation de l'Histoire (régression confirmée par
/// `character_detail_journal_offline_test.dart`, qui attend "Hors ligne · 1
/// modification en attente" visible pendant l'ajout d'une note de journal
/// hors ligne depuis cet écran).
///
/// Mode STATIQUE ([characterId] `null`, vue partagée/MJ) : [detail] est un
/// instantané figé en lecture seule, [CharacterStoryTabBody.actionsDisabled]
/// systématiquement à `true` — aucune écriture possible depuis cette vue,
/// donc aucun besoin de rester à jour pendant que l'écran est affiché, ni de
/// [CharacterStickyBanners] (jamais affiché sur la vue partagée/MJ, même
/// hors de cet écran — voir `shared_character_view_screen.dart`, qui n'a pas
/// de notion de synchro hors-ligne pour la fiche d'un AUTRE joueur).
Future<void> showCharacterStoryScreen(
  BuildContext context, {
  required CharacterDetail detail,
  String? characterId,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => characterId == null
          ? _StaticCharacterStoryScreen(detail: detail)
          : _LiveCharacterStoryScreen(characterId: characterId),
    ),
  );
}

class _LiveCharacterStoryScreen extends ConsumerWidget {
  const _LiveCharacterStoryScreen({required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(characterDetailProvider(characterId));
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      body: WoodHeaderColumn(
        children: [
          WoodBackHeader(
            title: l10n.characterDetailTabStoryTitle,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          CharacterStickyBanners(characterId: characterId),
          Expanded(
            child: detailAsync.when(
              data: (detail) => CharacterStoryTabBody(
                detail: detail,
                onEdit: () => showCharacterStoryEditSheet(
                  context,
                  characterId: characterId,
                  detail: detail,
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.woodMedium),
              ),
              error: (error, stackTrace) => Center(
                child: Text(
                  error is CharacterFailure
                      ? error.localized(context)
                      : l10n.characterDetailLoadErrorMessage,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticCharacterStoryScreen extends StatelessWidget {
  const _StaticCharacterStoryScreen({required this.detail});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      body: WoodHeaderColumn(
        children: [
          WoodBackHeader(
            title: l10n.characterDetailTabStoryTitle,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: CharacterStoryTabBody(
              detail: detail,
              onEdit: () {},
              actionsDisabled: true,
            ),
          ),
        ],
      ),
    );
  }
}
