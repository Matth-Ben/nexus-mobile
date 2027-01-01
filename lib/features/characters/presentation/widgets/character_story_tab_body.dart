import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/system_bars.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_story_field.dart';
import '../../domain/character_story_fields_resolver.dart';
import 'character_appearance_card.dart';
import 'character_gallery_card.dart';
import 'character_journal_card.dart';

/// Contenu de l'onglet "Histoire" de la fiche personnage — voir
/// `docs/cahier-des-charges/09-maquettes-captures.md`, section "Onglet
/// Histoire".
///
/// Contrairement aux onglets "Compétences"/"Inventaire", cet onglet n'a
/// aucune logique métier (pas de bonus/quantité/poids à calculer) : il
/// n'affiche que les 9 champs de texte libre déjà stockés tels quels sur
/// `characters.*_text` (voir `CharacterStoryFieldsResolver`), en lecture
/// seule. Éditable via la sheet `character_story_edit_sheet.dart`, ouverte
/// depuis l'icône crayon du bandeau bois de `character_detail_screen.dart`
/// ou depuis [onEdit] ci-dessous (bouton de [_EmptyStoryState]) — ce widget
/// lui-même reste un simple affichage, jamais de saisie inline : les 9
/// champs ne sont plus limités à l'étape 8/9 de l'assistant de création
/// depuis ce chantier (`character_creation/presentation/appearance_and_backstory_step_screen.dart`
/// reste le seul autre point de saisie, à la création).
///
/// Une carte par champ renseigné (titre en majuscules au-dessus, texte dans
/// une carte parchemin encadrée bois clair), un champ vide/non renseigné
/// masque entièrement sa carte plutôt que d'en afficher une vide — même
/// principe que les cartes optionnelles de l'onglet "Compétences" (outils/
/// langues masquées si vides, voir `character_skills_tab_body.dart`). Voir
/// [_EmptyStoryState] pour le cas où les 9 champs sont vides.
///
/// [CharacterGalleryCard]/[CharacterJournalCard] (galerie de photos,
/// journal de campagne — voir `docs/cahier-des-charges/`
/// 11-fonctionnalites-a-ajouter.md, section "Onglet Histoire") sont
/// affichées en pied de liste dès que l'une des deux a quelque chose à
/// montrer (voir `CharacterGalleryCard.hasVisibleContent`) — y compris
/// quand [_EmptyStoryState] occupe la place des 9 champs de texte,
/// contrairement à ceux-ci ce sont des cartes actionnables (leur propre
/// tuile "+"/"Ajouter") qui restent visibles vides tant qu'on peut y
/// ajouter du contenu ; seule la vue de partage en lecture seule
/// ([actionsDisabled]) les masque entièrement quand elles sont vides
/// (rien à ajouter, rien à montrer).
///
/// [CharacterAppearanceCard] (7 champs structurés Sexe/Âge/Taille/Poids/
/// Yeux/Peau/Cheveux, alimentés uniquement par l'import XML aidedd.org —
/// voir sa documentation de classe) est affichée en tête de liste, juste
/// avant la carte de champ "APPARENCE PHYSIQUE" (texte libre) quand l'une
/// des deux a du contenu — même principe que
/// [CharacterGalleryCard]/[CharacterJournalCard] : affichée indépendamment
/// de [_EmptyStoryState] (les 7 champs structurés peuvent être renseignés
/// alors que les 9 champs de texte libre sont tous vides). Contrairement
/// aux cartes de champ de cet onglet, elle n'est jamais tappable : ses
/// données viennent uniquement de l'import, pas de la sheet d'édition
/// [onEdit].
class CharacterStoryTabBody extends StatelessWidget {
  const CharacterStoryTabBody({
    required this.detail,
    required this.onEdit,
    this.actionsDisabled = false,
    super.key,
  });

  final CharacterDetail detail;

  /// Ouvre la sheet d'édition — voir la documentation de classe. Seul
  /// [_EmptyStoryState] l'utilise directement ici (l'icône crayon du
  /// bandeau bois est câblée séparément, au niveau de
  /// `character_detail_screen.dart`, comme "Ajouter une récompense" sur
  /// l'onglet "Inventaire").
  final VoidCallback onEdit;

  /// `true` sur la vue de partage en lecture seule
  /// (`character_sharing/presentation/shared_character_view_screen.dart`,
  /// où [onEdit] est déjà un no-op) : désactive les actions d'ajout/édition/
  /// suppression de [CharacterGalleryCard]/[CharacterJournalCard] — un
  /// lecteur anonyme peut voir la galerie/le journal, jamais les modifier
  /// (voir `CharacterInventoryTabBody.actionsDisabled` pour le même
  /// principe sur un autre onglet).
  final bool actionsDisabled;

  @override
  Widget build(BuildContext context) {
    final rows = CharacterStoryFieldsResolver.resolveRows(detail);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg).aboveNavigationBar(context),
      children: [
        if (CharacterAppearanceCard.hasContent(detail)) ...[
          CharacterAppearanceCard(detail: detail),
          const SizedBox(height: AppSpacing.md),
        ],
        if (rows.isEmpty)
          _EmptyStoryState(onEdit: onEdit, actionsDisabled: actionsDisabled)
        else
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            _StoryFieldRow(
              fields: rows[i],
              onTap: actionsDisabled ? null : onEdit,
            ),
          ],
        if (CharacterGalleryCard.hasVisibleContent(
          detail,
          actionsDisabled: actionsDisabled,
        )) ...[
          const SizedBox(height: AppSpacing.md),
          CharacterGalleryCard(
            detail: detail,
            actionsDisabled: actionsDisabled,
          ),
        ],
        if (CharacterJournalCard.hasVisibleContent(
          detail,
          actionsDisabled: actionsDisabled,
        )) ...[
          const SizedBox(height: AppSpacing.md),
          CharacterJournalCard(
            detail: detail,
            actionsDisabled: actionsDisabled,
          ),
        ],
      ],
    );
  }
}

/// Une ligne de [CharacterStoryFieldsResolver.resolveRows] : 1 champ (pleine
/// largeur) ou 2 champs côte à côte (Idéaux/Défauts, seule paire de la
/// maquette — voir sa documentation de classe).
///
/// [onTap] (`null` sur la vue de partage en lecture seule, voir
/// [CharacterStoryTabBody.actionsDisabled]) ouvre la même sheet d'édition
/// que menait l'icône crayon du bandeau bois avant son retrait du header
/// (recettage direction-artistique du 13/09) — l'édition reste globale aux 9
/// champs à la fois (`character_story_edit_sheet.dart`, pas de découpage
/// champ par champ côté sheet), donc chaque carte individuelle ouvre la même
/// sheet complète plutôt qu'une édition ciblée sur son seul champ.
class _StoryFieldRow extends StatelessWidget {
  const _StoryFieldRow({required this.fields, required this.onTap});

  final List<CharacterStoryField> fields;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (fields.length == 1) {
      return _StoryFieldCard(field: fields.single, onTap: onTap);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _StoryFieldCard(field: fields[i], onTap: onTap),
          ),
        ],
      ],
    );
  }
}

/// Titre en majuscules (`AppTypography.display`, même token que les titres
/// des autres cartes de la fiche, ex. `character_skills_card.dart::"LES 18
/// COMPÉTENCES"`) au-dessus d'une carte parchemin contenant le texte brut,
/// tappable dans son ensemble — voir [_StoryFieldRow].
class _StoryFieldCard extends StatelessWidget {
  const _StoryFieldCard({required this.field, required this.onTap});

  final CharacterStoryField field;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DisplayText(
          field.label,
          style: AppTypography.display(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.parchmentCard,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.woodLight,
                  width: AppBorders.card,
                ),
              ),
              child: Text(field.text, style: AppTypography.body(fontSize: 14)),
            ),
          ),
        ),
      ],
    );
  }
}

/// État vide (les 9 champs sont vides — personnage créé sans rien renseigner
/// à l'étape 8/9, ou champs vidés depuis) : même agencement (icône + titre +
/// sous-titre centrés) que `character_list_screen.dart::_EmptyState` et
/// `character_detail_screen.dart::_ErrorState`, mais pas factorisé en
/// composant partagé ici — ces deux écrans n'ont pas
/// exactement la même palette (fond "scène"/bois pour `_EmptyState` de la
/// liste, fond parchemin ici, comme `_ErrorState`) ni le même contenu
/// (icône/titre/sous-titre/bouton vs. juste icône/titre), et une
/// factorisation aurait élargi cette tâche à un composant partagé
/// `core/widgets/` non demandé explicitement. Signalé comme dette
/// potentielle plutôt que tranché silencieusement (voir le rapport de la
/// tâche qui a introduit cet onglet).
///
/// Depuis le chantier qui a introduit [onEdit], ce n'est plus un simple
/// panneau d'information : un bouton "Renseigner mon histoire" ouvre la même
/// sheet d'édition que l'icône crayon du bandeau bois (voir la documentation
/// de classe de [CharacterStoryTabBody]) — sauf sur la vue de partage en
/// lecture seule ([actionsDisabled]), qui n'affiche alors plus que l'icône
/// et le titre (sous-titre/bouton retirés, un bouton inerte pour un lecteur
/// anonyme serait trompeur) : c'est cette variante réduite qui remplace
/// l'ancien `_EmptyStorySharedState` propre à
/// `shared_character_view_screen.dart`, désormais fusionné ici plutôt que
/// dupliqué.
class _EmptyStoryState extends StatelessWidget {
  const _EmptyStoryState({required this.onEdit, required this.actionsDisabled});

  final VoidCallback onEdit;
  final bool actionsDisabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            DisplayText(
              l10n.characterStoryTabBodyEmptyStateTitle,
              textAlign: TextAlign.center,
              style: AppTypography.display(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            if (!actionsDisabled) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.characterStoryTabBodyEmptyStateSubtitle,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: AppColors.textMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l10n.characterStoryTabBodyEmptyStateButtonLabel,
                onPressed: onEdit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
