import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/bottom_bar_inset_reporter.dart';
import '../../../core/widgets/bottom_tab_bar.dart';
import '../../../core/widgets/display_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/sheet_glyph.dart';
import '../../../core/widgets/wood_back_header.dart';
import '../../../core/widgets/wood_header_icon_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../characters/domain/character_detail.dart';
import '../../characters/domain/character_failure.dart';
import '../../characters/presentation/widgets/character_detail_tab_bar.dart';
import '../../characters/presentation/widgets/character_equipment_tab_body.dart';
import '../../characters/presentation/widgets/character_header_title_content.dart';
import '../../characters/presentation/widgets/character_inventory_header_actions.dart';
import '../../characters/presentation/widgets/character_inventory_tab_body.dart';
import '../../characters/presentation/widgets/character_personnage_tab_body.dart';
import '../../characters/presentation/widgets/character_skills_tab_body.dart';
import '../../characters/presentation/widgets/character_spells_tab_body.dart';
import '../../characters/presentation/widgets/character_story_screen.dart';
import '../../characters/presentation/widgets/free_dice_roll_button.dart';
import 'providers/character_sharing_providers.dart';
import '../../characters/presentation/character_failure_l10n.dart';

/// Écran "Vue en lecture seule" d'un personnage partagé, route `/p/:token`
/// (point d'entrée du deep link `nexus-jdr.app/p/{token}`) — voir
/// `docs/cahier-des-charges/12-partage-et-groupes.md` section 1 et la
/// maquette "Partage — Vue en lecture seule"
/// (`docs/cahier-des-charges/09-maquettes-captures.md`).
///
/// Accessible sans authentification (voir `core/router/app_router.dart
/// ::computeAuthRedirect`, qui exempte explicitement `/p/*` de la
/// redirection `/login`) : [token] seul suffit à consulter la fiche via
/// `public.get_shared_character` (dépôt web), qui ne renvoie jamais
/// l'identité du propriétaire (voir la doc de classe de
/// `shared_character_mapper.dart::mapSharedCharacterJson`) — le titre du
/// bandeau de tête reste donc générique ("PERSONNAGE PARTAGÉ"), sans
/// "Partagé par {nom}" contrairement à la maquette, écart assumé documenté
/// ici plutôt qu'élargir la fonction RPC pour exposer une identité que sa
/// conception exclut délibérément.
///
/// Réutilise les mêmes onglets/composants que la fiche personnage
/// authentifiée (`character_detail_screen.dart`) via `actionsDisabled: true`
/// + callbacks no-op pour Compétences/Sorts/Inventaire, et depuis le ticket
/// Project #7 #361 la MÊME composition radiale que l'onglet "Personnage"
/// (`CharacterPersonnageTabBody`, voir sa documentation de classe) — voir la
/// doc de classe de `shared_character_mapper.dart` pour le rationale complet
/// de cette réutilisation.
class SharedCharacterViewScreen extends ConsumerStatefulWidget {
  const SharedCharacterViewScreen({required String this.token, super.key})
    : groupId = null,
      characterId = null;

  /// Fiche d'un autre membre du groupe [groupId], ouverte depuis l'onglet
  /// « Membres » (demande utilisateur, 2026-09-27) — même vue en lecture
  /// seule, alimentée par `groupMemberCharacterProvider` au lieu d'un token.
  const SharedCharacterViewScreen.groupMember({
    required String this.groupId,
    required String this.characterId,
    super.key,
  }) : token = null;

  final String? token;
  final String? groupId;
  final String? characterId;

  bool get isGroupMember => token == null;

  @override
  ConsumerState<SharedCharacterViewScreen> createState() =>
      _SharedCharacterViewScreenState();
}

class _SharedCharacterViewScreenState
    extends ConsumerState<SharedCharacterViewScreen> {
  CharacterDetailTab _tab = CharacterDetailTab.character;

  /// Relie la loupe de l'en-tête à l'onglet Sac.
  final CharacterInventoryTabController _inventoryController =
      CharacterInventoryTabController();

  /// De même pour l'onglet Sorts.
  final CharacterSpellsTabController _spellsController =
      CharacterSpellsTabController();

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sharedAsync = widget.isGroupMember
        ? ref.watch(
            groupMemberCharacterProvider(
              groupId: widget.groupId!,
              characterId: widget.characterId!,
            ),
          )
        : ref.watch(sharedCharacterProvider(token: widget.token!));
    final l10n = AppLocalizations.of(context)!;
    final currentDetail = sharedAsync.value;

    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      body: Column(
        children: [
          WoodBackHeader(
            title: currentDetail != null
                ? _tab.headerTitle(l10n)
                : widget.isGroupMember
                ? 'MEMBRE DU GROUPE'
                : 'PERSONNAGE PARTAGÉ',
            onBack: _goBack,
            // Nom du personnage + sous-titre Race/Classe/Niveau dans le
            // bandeau bois (ticket Project #7 #361, même composant que la
            // fiche authentifiée) — sans ça, le nom du personnage partagé
            // disparaîtrait purement et simplement de cet écran (régression
            // visible) : depuis le 14/12/2026, le nom/sous-titre ne vivent
            // plus dans le corps défilant, seulement dans ce bandeau.
            titleContent: switch (_tab) {
              _ when currentDetail == null => null,
              CharacterDetailTab.character => CharacterHeaderTitleContent(
                detail: currentDetail,
              ),
              CharacterDetailTab.inventory =>
                const CharacterInventoryHeaderTitle(),
              _ => null,
            },
            flushTrailing:
                _tab == CharacterDetailTab.inventory ||
                _tab == CharacterDetailTab.spells,
            // Lecture seule : la loupe du Sac et des Sorts, aucun « + ». Rien
            // quand l'écran d'erreur remplace une fiche encore en mémoire.
            trailing: switch (_tab) {
              _ when currentDetail == null || sharedAsync.hasError => null,
              CharacterDetailTab.inventory
                  when currentDetail.inventory.isNotEmpty =>
                CharacterInventoryHeaderActions(
                  controller: _inventoryController,
                  showSearch: true,
                  showAdd: false,
                ),
              CharacterDetailTab.spells when currentDetail.spells.isNotEmpty =>
                WoodHeaderIconButton(
                  glyph: SheetGlyph.search,
                  tooltip: l10n.characterDetailSearchTooltip,
                  onPressed: _spellsController.openSearch,
                ),
              _ => null,
            },
          ),
          // Bandeau d'info (ticket Project #7 #361) — fixe (pas dans le
          // corps défilant), au-dessus de la liste de cartes de l'onglet
          // "Personnage" uniquement : même emplacement que les bannières
          // persistantes de la fiche authentifiée
          // (`character_sticky_banners.dart`), nouvelle clé `.arb`
          // (`sharedCharacterViewReadOnlyBannerMessage`). Libellé nuancé
          // (plus "Vue en lecture seule" seul, qui laissait croire que RIEN
          // n'est actif) : le jet de dé (cercles de caractéristiques, jets
          // de sauvegarde) reste fonctionnel sur cette vue.
          if (_tab == CharacterDetailTab.character && currentDetail != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: InfoBanner(
                message: l10n.sharedCharacterViewReadOnlyBannerMessage,
                icon: Icons.lock_outline,
              ),
            ),
          Expanded(
            child: sharedAsync.when(
              data: (detail) => detail == null
                  ? _InvalidLinkState(
                      onRetry: _retry,
                      isGroupMember: widget.isGroupMember,
                    )
                  : _buildTabBody(detail),
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.woodMedium),
              ),
              error: (error, stackTrace) => _ErrorState(
                message: error is CharacterFailure
                    ? error.localized(context)
                    : 'Impossible de charger ce personnage. Réessayez.',
                onRetry: _retry,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: sharedAsync.maybeWhen(
        // Hauteur signalée au signal global de combat, posé au-dessus de la
        // barre d'onglets (même règle que la fiche du joueur).
        data: (detail) => detail == null
            ? null
            : BottomBarInsetReporter(
                child: BottomTabBar<CharacterDetailTab>(
                  options: [
                    for (final tab in CharacterDetailTab.values)
                      BottomTabBarOption(
                        value: tab,
                        icon: tab.icon,
                        label: tab.label(l10n),
                      ),
                  ],
                  value: _tab,
                  onChanged: (tab) => setState(() => _tab = tab),
                ),
              ),
        orElse: () => null,
      ),
      // Bouton dé libre fixe (ticket "Bouton dé libre fixe", 11/12/2026) :
      // même garde que `bottomNavigationBar` ci-dessus (masqué pendant le
      // chargement/une erreur/un lien invalide) — jamais gaté par la
      // lecture seule (voir la doc de classe de `FreeDiceRollButton`).
      // `FloatingActionButtonLocation.endFloat` se cale automatiquement
      // au-dessus de la `BottomTabBar`.
      floatingActionButton: sharedAsync.value == null
          ? null
          : const FreeDiceRollButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  void _retry() {
    if (widget.isGroupMember) {
      ref.invalidate(
        groupMemberCharacterProvider(
          groupId: widget.groupId!,
          characterId: widget.characterId!,
        ),
      );
    } else {
      ref.invalidate(sharedCharacterProvider(token: widget.token!));
    }
  }

  Widget _buildTabBody(CharacterDetail detail) {
    return switch (_tab) {
      // Même composition que l'onglet "Personnage" de la fiche authentifiée
      // (ticket Project #7 #361, `CharacterPersonnageTabBody`) — tous les
      // callbacks d'écriture à `null`/no-op : aucune action d'écriture
      // accessible depuis cette vue (PV, niveau, inspiration, CA, repos,
      // états, arme de pacte, quitter une histoire), seuls les jets de dé
      // (cercles de caractéristiques, jets de sauvegarde, initiative)
      // restent actifs (voir la documentation de classe de
      // `CharacterPersonnageTabBody`).
      CharacterDetailTab.character => CharacterPersonnageTabBody(
        vitalsDetail: detail,
        onTapPortrait: () {},
        onTapAdjustHp: () {},
        hpActionsDisabled: true,
        onTapEquipment: () =>
            setState(() => _tab = CharacterDetailTab.equipment),
        // Bouton "Histoire" (ticket Project #7 #368, chantier "Fiche V3") :
        // TOUJOURS câblé ici aussi (voir la documentation de classe de
        // `CharacterPersonnageTabBody.onTapHistory`) — l'Histoire d'un
        // personnage partagé était déjà consultable en lecture seule avant
        // ce chantier (ancien onglet "Histoire" ci-dessous, voir le
        // `CharacterDetailTab.story` retiré), ce bouton ne fait que déplacer
        // ce même accès. Mode STATIQUE de `showCharacterStoryScreen`
        // ([characterId] omis) : rien à réécrire depuis cette vue en lecture
        // seule.
        onTapHistory: () => showCharacterStoryScreen(context, detail: detail),
        onTapManageSpells: () =>
            setState(() => _tab = CharacterDetailTab.spells),
        readOnly: true,
      ),
      CharacterDetailTab.skills => CharacterSkillsTabBody(
        detail: detail,
        onUseFeature: (_) {},
        onUseFeat: (_) {},
        actionsDisabled: true,
      ),
      CharacterDetailTab.spells => CharacterSpellsTabBody(
        detail: detail,
        onCastSpell: (spell, slot) {},
        onTogglePrepared: (spell) {},
        actionsDisabled: true,
        controller: _spellsController,
      ),
      CharacterDetailTab.inventory => CharacterInventoryTabBody(
        detail: detail,
        onUseItem: (_) {},
        onToggleItemEquipped: (_) {},
        onRemoveItem: (_) {},
        onAdjustCurrency: (currency, newAmount) {},
        onAddInventoryItem: (item, quantity) {},
        onAddCustomInventoryItem: (
          customName,
          quantity, {
          description,
          damageDice,
          damageType,
          properties = const [],
          enrichment,
        }) {},
        onEquipWeaponToSlot: (_, _) {},
        actionsDisabled: true,
        controller: _inventoryController,
      ),
      // Onglet "Équip." (ticket Project #7 #370) : même composition que la
      // fiche authentifiée, tous les callbacks d'écriture à `null`/no-op —
      // même convention que l'onglet "Personnage" ci-dessus (voir sa
      // documentation).
      CharacterDetailTab.equipment => CharacterEquipmentTabBody(
        detail: detail,
        onTapPortrait: () {},
        onTapAdjustHp: () {},
        hpActionsDisabled: true,
        onTapViewBag: () => setState(() => _tab = CharacterDetailTab.inventory),
      ),
    };
  }
}

class _InvalidLinkState extends StatelessWidget {
  const _InvalidLinkState({required this.onRetry, this.isGroupMember = false});

  final VoidCallback onRetry;

  /// Fiche ouverte depuis un groupe : pas de lien en jeu, message adapté.
  final bool isGroupMember;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.link_off, size: 48, color: AppColors.accentBrick),
            const SizedBox(height: AppSpacing.md),
            DisplayText(
              isGroupMember
                  ? "Cette fiche n'est plus accessible"
                  : "Ce lien de partage n'est plus valide",
              textAlign: TextAlign.center,
              style: AppTypography.display(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              isGroupMember
                  ? 'Ce personnage a peut-être quitté le groupe.'
                  : 'Le partage a peut-être été désactivé, ou le lien a été '
                        'mal recopié. Demande un nouveau lien à son '
                        'propriétaire.',
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.accentBrick,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
