import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/accent_icon_badge.dart';
import '../../../core/widgets/feat_tag_badge.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/segmented_toggle.dart';
import '../../../core/widgets/selectable_option_tile.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../../../core/widgets/stepper_counter.dart';
import '../../characters/domain/level_up_feat_option.dart';
import '../../characters/presentation/widgets/feat_info_panel.dart';
import '../domain/ability_score_definitions.dart';
import '../domain/asi_card_selection.dart';
import '../domain/asi_card_selection_rules.dart';
import '../domain/character_creation_failure.dart';
import '../domain/creation_step_help.dart';
import '../domain/direct_creation_asi_step_planner.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Écran "Dons & augmentations" — ticket Project #7 PR 3/6,
/// `docs/spec-creation-niveau-n.md` section 4.
///
/// **Second écran de l'étape 6 "Caractéristiques"** (même mécanisme que
/// `AddClassStepScreen`/`MulticlassChoiceLoopScreen` pour l'étape 4
/// "Niveau") : [_currentStep] reste 6, [_totalSteps] reste 11.
///
/// **Placement et titre validés par `direction-artistique`** (voir le
/// rapport de la tâche qui a introduit cet écran, puis le correctif de
/// titre) : la spec visuelle liste la section 4 "Dons / ASI" juste après la
/// section 3 "Sous-classe" (donc avant "Historique"/"Caractéristiques"),
/// mais SANS trancher explicitement sa position exacte dans le parcours
/// complet. Cet écran a besoin des scores de caractéristiques FINAUX (bonus
/// racial inclus) pour afficher le score "actuel" de chaque caractéristique
/// et plafonner chaque allocation à [AsiCardSelectionRules.abilityScoreCap]
/// — valeur qui n'est connue qu'une fois `AbilityScoreStepScreen` (étape 6)
/// validé. Il ne pouvait donc PAS se greffer juste après la boucle
/// "Sous-classe"/"Choix nommé" (PR 2/6, avant "Historique") comme le
/// suggérerait une lecture littérale de l'ordre des sections du document —
/// ce choix est donc posé ici en second écran de l'étape "Caractéristiques"
/// plutôt qu'en second écran de l'étape "Niveau". `direction-artistique` a
/// validé ce placement, ainsi que le titre affiché sous la forme
/// `'$_currentStep. Dons & augmentations'`, cohérent avec le format des
/// autres continuations forcées du module (`SubclassStepScreen`,
/// `MulticlassChoiceLoopScreen`).
///
/// Affiché uniquement quand [AsiStepData.cards] n'est pas vide — voir
/// `presentation/ability_score_step_screen.dart::_submit`, qui ne pousse cet
/// écran que dans ce cas (`DirectCreationAsiCalculator
/// .totalAsiCountForLevels`, RAW doc section 4). Si malgré tout atteint avec
/// une liste vide (ex. retour arrière puis changement de niveau),
/// redirection silencieuse avant la première peinture — même convention que
/// `MulticlassChoiceLoopScreen`.
///
/// **Toutes les cartes sont affichées SIMULTANÉMENT** dans une seule liste
/// défilante (contrairement aux boucles PR 2/6, qui poussent une itération à
/// la fois — spec visuelle section 4 : "pas de pagination") : chaque
/// sélection est écrite IMMÉDIATEMENT dans le brouillon
/// (`CharacterCreationDraftController.setAsiCardSelection`), "Suivant" actif
/// dès que CHAQUE carte a un choix complet (`AsiCardSelectionRules
/// .isComplete`), sans validation croisée entre cartes.
class AsiStepScreen extends ConsumerWidget {
  const AsiStepScreen({super.key});

  static const int _totalSteps = 11;
  static const int _currentStep = 6;

  /// Toujours poussée depuis `/characters/new/step-4` (étape 6
  /// "Caractéristiques") via `context.push` : `pop()` suffit, même
  /// rationale que `BackgroundStepScreen._goBack`.
  void _goBack(BuildContext context) => context.pop();

  void _showHelp(BuildContext context) =>
      showStepHelpSheet(context, CreationStepHelp.abilityScore);

  void _submit(BuildContext context) => context.push('/characters/new/step-5');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(asiStepDataProvider);

    return Scaffold(
      body: dataAsync.when(
        data: (data) => _buildContent(context, ref, data),
        loading: () => _statusBody(
          context,
          ref,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.woodMedium),
          ),
        ),
        error: (error, stackTrace) => _statusBody(
          context,
          ref,
          body: _ErrorState(
            message: error is CharacterCreationFailure
                ? error.localized(context)
                : 'Impossible de charger les dons disponibles. Réessayez.',
            onRetry: () => ref.invalidate(asiStepDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _statusBody(
    BuildContext context,
    WidgetRef ref, {
    required Widget body,
  }) {
    return Column(
      children: [
        _Header(
          onBack: () => _goBack(context),
          onHelp: () => _showHelp(context),
        ),
        Expanded(
          child: CreationStatusBody(
            body: body,
            footer: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: DraftAutosaveFooter(
                onAbandon: () => abandonCharacterCreation(context, ref),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, AsiStepData data) {
    if (data.cards.isEmpty) {
      // Défensif (voir la doc de classe) : redirection silencieuse AVANT la
      // première peinture visible, même convention que
      // `MulticlassChoiceLoopScreen`.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        context.push('/characters/new/step-5');
      });
      return const SizedBox.shrink();
    }

    final draft = ref.watch(characterCreationDraftControllerProvider);
    final notifier = ref.read(
      characterCreationDraftControllerProvider.notifier,
    );
    final orderedSelections = [
      for (final card in data.cards)
        draft.asiCardSelections[card.cardKey] ?? const AsiCardSelection(),
    ];

    final canProceed = orderedSelections.every(
      (selection) => AsiCardSelectionRules.isComplete(
        selection: selection,
        feats: data.feats,
      ),
    );

    return Column(
      children: [
        _Header(
          onBack: () => _goBack(context),
          onHelp: () => _showHelp(context),
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: CreationStepBody(
              items: [
                for (var i = 0; i < data.cards.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  _AsiCard(
                    index: i + 1,
                    item: data.cards[i],
                    selection: orderedSelections[i],
                    feats: data.feats,
                    scoresBeforeCard: AsiCardSelectionRules.scoresBeforeCard(
                      baseScores: data.baseAbilityScores,
                      orderedSelections: orderedSelections,
                      index: i,
                    ),
                    onChanged: (selection) => notifier.setAsiCardSelection(
                      cardKey: data.cards[i].cardKey,
                      selection: selection,
                    ),
                  ),
                ],
              ],
              footer: _footer(
                context: context,
                ref: ref,
                onGoBack: () => _goBack(context),
                onSubmit: canProceed ? () => _submit(context) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Une carte "Augmentation n°{index} — {className} (niveau {classLevel})"
/// — transposition en parchemin de `_buildAsiOrFeatBody`
/// (`features/characters/presentation/level_up_screen.dart`), spec visuelle
/// section 4 : `SegmentedToggle` 2 segments, puis le corps du mode choisi.
/// Seule adaptation de couleur par rapport à l'écran "scène" d'origine :
/// `color.text.primary` (défaut de `AppTypography.body`) au lieu de
/// `textOnWood`.
class _AsiCard extends StatelessWidget {
  const _AsiCard({
    required this.index,
    required this.item,
    required this.selection,
    required this.feats,
    required this.scoresBeforeCard,
    required this.onChanged,
  });

  final int index;
  final AsiCardItem item;
  final AsiCardSelection selection;
  final List<LevelUpFeatOption> feats;

  /// Scores de caractéristiques AVANT cette carte (cumul des cartes
  /// précédentes déjà appliqué) — voir `AsiCardSelectionRules
  /// .scoresBeforeCard`.
  final Map<String, int> scoresBeforeCard;
  final ValueChanged<AsiCardSelection> onChanged;

  LevelUpFeatOption? _selectedFeat() {
    final featId = selection.featId;
    if (featId == null) return null;
    for (final feat in feats) {
      if (feat.id == featId) return feat;
    }
    return null;
  }

  void _selectMethod(AsiCardMethod method) {
    onChanged(
      AsiCardSelection(
        method: method,
        abilityAllocations: selection.abilityAllocations,
        featId: selection.featId,
        featAbility: selection.featAbility,
      ),
    );
  }

  void _selectFeat(LevelUpFeatOption feat) {
    onChanged(
      AsiCardSelection(
        method: AsiCardMethod.feat,
        abilityAllocations: selection.abilityAllocations,
        featId: feat.id,
        featAbility: AsiCardSelectionRules.resolvedFeatAbility(feat, null),
      ),
    );
  }

  void _selectFeatAbility(LevelUpFeatOption feat, String ability) {
    onChanged(
      AsiCardSelection(
        method: AsiCardMethod.feat,
        abilityAllocations: selection.abilityAllocations,
        featId: feat.id,
        featAbility: ability,
      ),
    );
  }

  void _allocate(String key, int delta) {
    final current = selection.abilityAllocations[key] ?? 0;
    final next = Map<String, int>.from(selection.abilityAllocations);
    if (current + delta <= 0) {
      next.remove(key);
    } else {
      next[key] = current + delta;
    }
    onChanged(
      AsiCardSelection(
        method: AsiCardMethod.allocate,
        abilityAllocations: next,
        featId: selection.featId,
        featAbility: selection.featAbility,
      ),
    );
  }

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
          Text(
            'Augmentation n°$index — ${item.className} '
            '(niveau ${item.classLevel})',
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedToggle<AsiCardMethod>(
            options: const [
              SegmentedToggleOption(
                value: AsiCardMethod.allocate,
                label: 'Répartir +2',
              ),
              SegmentedToggleOption(
                value: AsiCardMethod.feat,
                label: 'Choisir un don',
              ),
            ],
            value: selection.method,
            onChanged: _selectMethod,
          ),
          const SizedBox(height: AppSpacing.md),
          if (selection.method == AsiCardMethod.allocate)
            _allocationBody()
          else
            _featBody(context),
        ],
      ),
    );
  }

  Widget _allocationBody() {
    final spent = AsiCardSelectionRules.allocatedPoints(selection);
    final remaining = AsiCardSelectionRules.allocationBudget - spent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          remaining > 0
              ? 'Points restants : $remaining/'
                    '${AsiCardSelectionRules.allocationBudget}'
              : 'Tous les points sont répartis.',
          style: AppTypography.body(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < abilityScoreDefinitions.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _allocationRow(abilityScoreDefinitions[i], remaining),
        ],
      ],
    );
  }

  Widget _allocationRow(AbilityScoreDefinition definition, int remaining) {
    final key = definition.key;
    final currentScore = scoresBeforeCard[key] ?? 10;
    final alloc = selection.abilityAllocations[key] ?? 0;
    // Plafond RAW (score final <= 20) en plus du budget partagé — section 4
    // de la RAW doc.
    final atCap =
        currentScore + alloc + 1 > AsiCardSelectionRules.abilityScoreCap;
    final newScore = currentScore + alloc;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Row(
        children: [
          AccentIconBadge(icon: definition.icon, color: definition.accentColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  definition.label.toUpperCase(),
                  style: AppTypography.body(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  alloc == 0
                      ? '$currentScore'
                      : '$currentScore → $newScore (+$alloc)',
                  style: AppTypography.body(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StepperCounter(
            value: alloc,
            onIncrement: remaining == 0 || atCap
                ? null
                : () => _allocate(key, 1),
            onDecrement: alloc == 0 ? null : () => _allocate(key, -1),
          ),
        ],
      ),
    );
  }

  Widget _featBody(BuildContext context) {
    final selected = _selectedFeat();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._featAbilityPicker(selected),
        if (feats.isEmpty)
          Text(
            'Aucun don disponible pour le moment.',
            style: AppTypography.body(fontSize: 13, color: AppColors.textMuted),
          )
        else
          for (var i = 0; i < feats.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            SelectableOptionTile(
              title: feats[i].name,
              subtitle: feats[i].prerequisiteText,
              selected: selection.featId == feats[i].id,
              onTap: () => _selectFeat(feats[i]),
              leading: AccentIconBadge(index: i, icon: Icons.military_tech),
              titleBadge: feats[i].tag == null
                  ? null
                  : FeatTagBadge(tag: feats[i].tag!),
              onInfo: () => showFeatInfoPanel(
                context,
                name: feats[i].name,
                description: feats[i].description,
                prerequisiteText: feats[i].prerequisiteText,
              ),
            ),
          ],
      ],
    );
  }

  /// Choix de la caractéristique du +1 d'un demi-don, affiché au-dessus de
  /// la liste quand le don retenu en propose plusieurs (sinon le choix
  /// unique est appliqué d'office — voir
  /// `AsiCardSelectionRules.resolvedFeatAbility`, rien à afficher).
  List<Widget> _featAbilityPicker(LevelUpFeatOption? feat) {
    if (feat == null || feat.increasableAbilities.length < 2) return const [];
    final selected = selection.featAbility;
    return [
      Text(
        'Caractéristique augmentée par ${feat.name} (+1) :',
        style: AppTypography.body(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final definition in abilityScoreDefinitions)
            if (feat.increasableAbilities.contains(definition.key))
              ChoiceChip(
                label: Text(definition.label),
                selected: selected == definition.key,
                onSelected: (_) => _selectFeatAbility(feat, definition.key),
              ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
    ];
  }
}

Widget _footer({
  required BuildContext context,
  required WidgetRef ref,
  required VoidCallback onGoBack,
  required VoidCallback? onSubmit,
}) {
  return Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Retour',
                surface: SecondaryButtonSurface.parchment,
                onPressed: onGoBack,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: PrimaryButton(label: 'Suivant', onPressed: onSubmit),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        DraftAutosaveFooter(
          onAbandon: () => abandonCharacterCreation(context, ref),
        ),
      ],
    ),
  );
}

/// Bandeau bois plein — copié depuis les autres étapes de ce module.
class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onHelp});

  final VoidCallback onBack;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    const currentStep = AsiStepScreen._currentStep;
    const totalSteps = AsiStepScreen._totalSteps;
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.textOnWood,
                      ),
                    ),
                    const CreationModeTitle(),
                    const Spacer(),
                    IconButton(
                      onPressed: onHelp,
                      tooltip: 'Aide',
                      icon: const Icon(
                        Icons.help_outline,
                        color: AppColors.textOnWood,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          '$currentStep. Dons & augmentations',
                          style: AppTypography.body(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOnWood,
                          ),
                        ),
                        Text(
                          'Étape $currentStep / $totalSteps',
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textOnWoodMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StepProgressBar(
                      totalSteps: totalSteps,
                      currentStep: currentStep,
                    ),
                  ],
                ),
              ),
            ],
          ),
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
            SecondaryButton(label: 'Réessayer', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
