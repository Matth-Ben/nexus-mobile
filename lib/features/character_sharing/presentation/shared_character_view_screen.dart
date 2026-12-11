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
import '../../../core/widgets/portrait_frame.dart';
import '../../../core/widgets/wood_back_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../characters/domain/character_detail.dart';
import '../../characters/domain/character_failure.dart';
import '../../characters/domain/character_identity_formatter.dart';
import '../../characters/domain/proficiency_bonus.dart';
import '../../characters/presentation/widgets/character_ability_score_grid.dart';
import '../../characters/presentation/widgets/character_detail_tab_bar.dart';
import '../../characters/presentation/widgets/character_equipped_weapons_card.dart';
import '../../characters/presentation/widgets/character_inventory_tab_body.dart';
import '../../characters/presentation/widgets/character_pact_weapon_card.dart';
import '../../characters/presentation/widgets/character_skills_tab_body.dart';
import '../../characters/presentation/widgets/character_spells_tab_body.dart';
import '../../characters/presentation/widgets/character_stat_pills_row.dart';
import '../../characters/presentation/widgets/character_story_tab_body.dart';
import '../../characters/presentation/widgets/condition_chips.dart';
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
/// `shared_character_mapper.dart::mapSharedCharacterJson`) — le bandeau de
/// tête reste donc générique ("Vue en lecture seule"), sans "Partagé par
/// {nom}" contrairement à la maquette, écart assumé documenté ici plutôt
/// qu'élargir la fonction RPC pour exposer une identité que sa conception
/// exclut délibérément.
///
/// Réutilise les mêmes onglets/composants que la fiche personnage
/// authentifiée (`character_detail_screen.dart`) via `actionsDisabled: true`
/// + callbacks no-op pour Compétences/Sorts/Inventaire — voir la doc de
/// classe de `shared_character_mapper.dart` pour le rationale complet de
/// cette réutilisation.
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

    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      body: Column(
        children: [
          WoodBackHeader(
            title: sharedAsync.value != null
                ? _tab.headerTitle(l10n)
                : widget.isGroupMember
                ? 'MEMBRE DU GROUPE'
                : 'PERSONNAGE PARTAGÉ',
            onBack: _goBack,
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
      CharacterDetailTab.character => _CharacterTabBody(detail: detail),
      CharacterDetailTab.skills => CharacterSkillsTabBody(
        detail: detail,
        onUseFeature: (_) {},
        actionsDisabled: true,
      ),
      CharacterDetailTab.spells => CharacterSpellsTabBody(
        detail: detail,
        onCastSpell: (spell, slot) {},
        onTogglePrepared: (spell) {},
        actionsDisabled: true,
      ),
      CharacterDetailTab.inventory => CharacterInventoryTabBody(
        detail: detail,
        onUseItem: (_) {},
        onToggleItemEquipped: (_) {},
        onToggleItemAttuned: (_) {},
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
      ),
      // `actionsDisabled: true` couvre les 9 champs de texte (état vide sans
      // bouton "Renseigner mon histoire", inapproprié pour un lecteur
      // anonyme) ET la galerie/le journal de campagne (voir la
      // documentation de classe de `CharacterStoryTabBody.actionsDisabled`)
      // — un seul et même flag pour toute la carte, plus besoin d'un état
      // vide dédié à cet écran.
      CharacterDetailTab.story => CharacterStoryTabBody(
        detail: detail,
        onEdit: () {},
        actionsDisabled: true,
      ),
    };
  }
}

class _CharacterTabBody extends StatelessWidget {
  const _CharacterTabBody({required this.detail});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const InfoBanner(
          message: 'Vue en lecture seule',
          icon: Icons.lock_outline,
        ),
        const SizedBox(height: AppSpacing.md),
        _SharedIdentityCard(detail: detail),
        const SizedBox(height: AppSpacing.md),
        CharacterStatPillsRow(
          speed: detail.speed,
          armorClass: detail.armorClass,
          armorClassBonus: detail.armorClassBonus,
          initiative: detail.initiative,
          inspiration: detail.inspiration,
        ),
        const SizedBox(height: AppSpacing.md),
        _SharedVitalsCard(detail: detail),
        const SizedBox(height: AppSpacing.md),
        CharacterAbilityScoreGrid(abilityScores: detail.abilityScores),
        const SizedBox(height: AppSpacing.md),
        CharacterEquippedWeaponsCard(
          weapons: detail.inventory
              .where((i) => i.isWeapon && i.equipped)
              .toList(),
          abilityScores: detail.abilityScores,
          proficiencyBonus: ProficiencyBonusRules.forTotalLevel(
            detail.totalLevel,
          ),
          weaponProficiencyNames: detail.weaponProficiencyNames,
        ),
        if (detail.hasBladePact) ...[
          const SizedBox(height: AppSpacing.md),
          CharacterPactWeaponCard(
            weapon: detail.pactWeapon,
            hasCursedBlade: detail.hasCursedBladeSubclass,
            onChangeForm: null,
            readOnly: true,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        // Texte explicatif (recettage direction-artistique du 13/09/2026,
        // écran "Partage — Vue en lecture seule") : indique où trouver le
        // reste de la fiche, la carte "Jets de sauvegarde" n'étant plus
        // affichée sur cet écran (retirée ci-dessous, absente de la
        // maquette de cette vue).
        Text(
          'Toutes les sections (Compétences, Sorts, Inventaire, Histoire) '
          'sont consultables ci-dessous, en lecture seule.',
          textAlign: TextAlign.center,
          style: AppTypography.body(color: AppColors.textMuted),
        ),
        // `CharacterSavingThrowsCard` n'est plus insérée ici : absente de la
        // maquette de cette vue (recettage direction-artistique du
        // 13/09/2026, écran "Partage — Vue en lecture seule").
        //
        // `CharacterAppearanceCard` n'est plus insérée ici : réintégrée dans
        // l'onglet "Histoire" (voir `character_story_tab_body.dart`, réutilisé
        // tel quel par cet écran ci-dessous pour `CharacterDetailTab.story`) —
        // la garder aussi ici la ferait apparaître deux fois sur cette fiche
        // en lecture seule (onglets "Personnage" et "Histoire"), même
        // principe que le retrait équivalent sur `character_detail_screen.dart`.
      ],
    );
  }
}

class _SharedIdentityCard extends StatelessWidget {
  const _SharedIdentityCard({required this.detail});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    final subtitle = CharacterIdentityFormatter.subtitleLine1(detail);
    final subtitleLine2 = CharacterIdentityFormatter.subtitleLine2(detail);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PortraitFrame(portraitUrl: detail.portraitUrl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.name,
                  style: AppTypography.body(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: AppTypography.body(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (subtitleLine2 != null) ...[
                  const SizedBox(height: AppSpacing.xs / 2),
                  Text(
                    subtitleLine2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bandeaux PV/XP statiques (sans stepper ni action) — version en lecture
/// seule de `character_vitals_card.dart::CharacterVitalsCard`, non réutilisée
/// telle quelle : celle-ci est entièrement couplée à ses actions d'écriture
/// (ajustement PV, repos, montée de niveau, statut mort), voir le rapport de
/// la tâche qui a introduit cet écran. Mêmes seuils de dégradé PV (`> 0.5`
/// sain, `0.25`-`0.5` prudent, `< 0.25` critique) et tokens
/// (`AppColors.hp*`/`gaugeTrack*`) que l'original, recopiés à l'identique.
class _SharedVitalsCard extends StatelessWidget {
  const _SharedVitalsCard({required this.detail});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // `Wrap` : à grande taille de police, la valeur passe sous le titre
          // au lieu de déborder.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              DisplayText(
                'POINTS DE VIE',
                style: AppTypography.display(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${detail.currentHp} / ${detail.maxHp}',
                    style: AppTypography.body(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // "+X PV temp." affiché sur la même ligne que le texte
                  // principal (recettage direction-artistique du 13/09/2026,
                  // écran "Partage — Vue en lecture seule"), pas sur sa propre
                  // ligne sous la jauge comme auparavant — même style de puce
                  // que `_TemporaryHpChip` de `group_members_tab_body.dart`.
                  if (detail.temporaryHp > 0) ...[
                    const SizedBox(width: AppSpacing.xs),
                    _TemporaryHpChip(amount: detail.temporaryHp),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _Gauge(
            height: 12,
            ratio: detail.hpRatio,
            gradient: _hpGradient(detail.hpRatio),
          ),
          // Conditions actives (P6) : lecture seule, toutes les pastilles
          // (pas de « +N »), aucun bouton d'édition, rien si vide.
          if (detail.conditions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            ConditionsZone(conditions: detail.conditions),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              DisplayText(
                'EXPÉRIENCE',
                style: AppTypography.display(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '${detail.xp} / ${detail.nextLevelXpThreshold ?? detail.xp}',
                style: AppTypography.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _Gauge(
            height: 8,
            ratio: detail.xpProgress,
            gradient: AppColors.primaryButtonGradient,
          ),
        ],
      ),
    );
  }

  LinearGradient _hpGradient(double ratio) {
    if (ratio > 0.5) {
      return const LinearGradient(
        colors: [AppColors.hpHealthyStart, AppColors.hpHealthyEnd],
      );
    }
    if (ratio >= 0.25) {
      return const LinearGradient(
        colors: [AppColors.hpCautionStart, AppColors.hpCautionEnd],
      );
    }
    return const LinearGradient(
      colors: [AppColors.hpCriticalStart, AppColors.hpCriticalEnd],
    );
  }
}

/// Puce "+X PV temp.", copiée à l'identique de `_TemporaryHpChip` de
/// `features/groups/presentation/widgets/group_members_tab_body.dart`
/// (widget privé à ce fichier, non réutilisable directement) : fond
/// `parchmentCardAlt`, bordure `accentTeal`.
class _TemporaryHpChip extends StatelessWidget {
  const _TemporaryHpChip({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.accentTeal, width: 1),
      ),
      child: Text(
        '+$amount PV temp.',
        style: AppTypography.body(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.accentTeal,
        ),
      ),
    );
  }
}

class _Gauge extends StatelessWidget {
  const _Gauge({
    required this.height,
    required this.ratio,
    required this.gradient,
  });

  final double height;
  final double ratio;
  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.gaugeTrack,
          border: Border.all(color: AppColors.gaugeTrackBorder),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: ratio,
          child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
        ),
      ),
    );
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
