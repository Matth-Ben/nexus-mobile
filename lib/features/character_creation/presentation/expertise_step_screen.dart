import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/accent_icon_badge.dart';
import '../../../core/widgets/checkable_option_tile.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../domain/character_creation_failure.dart';
import '../domain/creation_step_help.dart';
import '../domain/expertise_creation_planner.dart';
import '../domain/spellcasting_rules.dart';
import '../domain/spells_step_selection.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'providers/character_edit_session_provider.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Écran fusionné "Expertise" (Roublard niveau >= 6 et/ou Barde niveau
/// >= 3/10) — Groupe C, ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 3.
///
/// 2ᵉ écran de continuation de l'étape 7 "Compétences et outils", poussé
/// par `SkillsAndToolsStepScreen._submit` (classes autres que le Roublard)
/// OU par `ClassChoiceStepScreen._submit` (Roublard, APRÈS l'éventuel
/// détour niveau 1 déjà existant) — uniquement si le quota combiné
/// ([ExpertiseCreationPlan.quota]) est > 0. Jamais de `ClassProgressBadge`
/// (un seul écran, un seul quota affiché, même en multiclasse Roublard/
/// Barde — RAW doc Groupe C).
class ExpertiseStepScreen extends ConsumerStatefulWidget {
  const ExpertiseStepScreen({super.key});

  @override
  ConsumerState<ExpertiseStepScreen> createState() =>
      _ExpertiseStepScreenState();
}

class _ExpertiseStepScreenState extends ConsumerState<ExpertiseStepScreen> {
  void _goBack() => context.pop();

  void _showHelp() =>
      showStepHelpSheet(context, CreationStepHelp.skillsAndTools);

  /// Route suivante — même logique que `SkillsAndToolsStepScreen._submit`/
  /// `ClassChoiceStepScreen._submit` (branche `expertise`) : étape 6/9
  /// "Sorts" seulement si la classe de départ est lanceuse ET que l'édition
  /// autorise encore cette étape en mode modification.
  Future<void> _submit() async {
    final draft = ref.read(characterCreationDraftControllerProvider);
    final classCatalog = await ref.read(classCatalogProvider.future);
    String? className;
    for (final option in classCatalog.classes) {
      if (option.id == draft.classId) {
        className = option.name;
        break;
      }
    }
    final editSession = ref.read(characterEditSessionControllerProvider);
    final spellsStepApplies =
        className != null &&
        SpellcastingRules.isSpellcastingClass(className) &&
        (editSession?.canEditSpells ?? true);
    if (!mounted) return;
    final nextStepRoute = spellsStepApplies
        ? '/characters/new/step-6'
        : editSession != null
        ? '/characters/new/step-8'
        : '/characters/new/step-7';
    context.push(nextStepRoute);
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(expertiseLevelNStepDataProvider);

    return Scaffold(
      body: dataAsync.when(
        data: _buildContent,
        loading: () => _statusBody(
          body: Center(
            child: CircularProgressIndicator(color: AppColors.woodMedium),
          ),
        ),
        error: (error, stackTrace) => _statusBody(
          body: _ErrorState(
            message: error is CharacterCreationFailure
                ? error.localized(context)
                : 'Impossible de charger les compétences disponibles. '
                      'Réessayez.',
            onRetry: () => ref.invalidate(expertiseLevelNStepDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _statusBody({required Widget body}) {
    return Column(
      children: [
        _Header(onBack: _goBack, onHelp: _showHelp),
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

  Widget _buildContent(ExpertiseCreationPlan plan) {
    if (plan.quota <= 0) {
      // Défensif : cet écran ne devrait être poussé que lorsque le quota
      // combiné est > 0 (voir `SkillsAndToolsStepScreen`/
      // `ClassChoiceStepScreen`) — redirection silencieuse si atteint
      // malgré tout.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _submit();
      });
      return const SizedBox.shrink();
    }

    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selectedSkills = draft.expertiseLevelNSkillChoices;
    final thievesTools = draft.expertiseLevelNThievesToolsSubstitution;
    final selectedCount = selectedSkills.length + (thievesTools ? 1 : 0);
    final canProceed = selectedCount == plan.quota;
    final skillQuota = thievesTools ? plan.quota - 1 : plan.quota;

    void writeSelection({required List<String> skills, required bool tools}) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setExpertiseLevelNChoices(
            skillNames: skills,
            thievesToolsSubstitution: tools,
          );
    }

    void toggleSkill(String name) {
      writeSelection(
        skills: SpellsStepSelection.toggle(
          current: selectedSkills,
          value: name,
          quota: skillQuota,
        ),
        tools: thievesTools,
      );
    }

    void toggleThievesTools() {
      final nextTools = !thievesTools;
      final nextSkillQuota = nextTools ? plan.quota - 1 : plan.quota;
      final trimmedSkills = selectedSkills.length > nextSkillQuota
          ? selectedSkills.sublist(0, nextSkillQuota)
          : selectedSkills;
      writeSelection(skills: trimmedSkills, tools: nextTools);
    }

    return Column(
      children: [
        _Header(onBack: _goBack, onHelp: _showHelp),
        Expanded(
          child: SafeArea(
            top: false,
            child: CreationStepBody(
              listPadding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              items: [
                _SectionHeader(
                  title: 'COMPÉTENCES EN EXPERTISE',
                  badge: '$selectedCount / ${plan.quota}',
                ),
                const SizedBox(height: AppSpacing.sm),
                if (plan.allowsThievesToolsSubstitution) ...[
                  CheckableOptionTile(
                    title: 'Maîtrise des outils de voleur',
                    checked: thievesTools,
                    leading: const AccentIconBadge(
                      icon: Icons.construction,
                      color: AppColors.accentViolet,
                    ),
                    enabled: true,
                    onTap: toggleThievesTools,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                if (plan.candidateSkillNames.isEmpty)
                  const _EmptyState(
                    message: 'Aucune compétence disponible pour le moment.',
                  )
                else
                  for (var i = 0; i < plan.candidateSkillNames.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _skillTile(
                      plan.candidateSkillNames[i],
                      index: i,
                      selected: selectedSkills,
                      quota: skillQuota,
                      onToggle: toggleSkill,
                    ),
                  ],
              ],
              footer: _footer(
                context: context,
                ref: ref,
                onGoBack: _goBack,
                onSubmit: canProceed ? () => _submit() : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _skillTile(
    String name, {
    required int index,
    required List<String> selected,
    required int quota,
    required void Function(String name) onToggle,
  }) {
    final isSelected = selected.contains(name);
    return CheckableOptionTile(
      title: name,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.star,
        color: AppColors.accentViolet,
      ),
      checked: isSelected,
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => onToggle(name),
    );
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.badge});

  final String title;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        Text(
          title,
          style: AppTypography.body(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: AppColors.parchmentCardAlt,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.woodLight, width: 1),
          ),
          child: Text(
            badge,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inbox_outlined,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.body(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onHelp});

  final VoidCallback onBack;
  final VoidCallback onHelp;

  static const int _currentStep = 7;
  static const int _totalSteps = 11;

  @override
  Widget build(BuildContext context) {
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
                          '$_currentStep. Expertise',
                          style: AppTypography.body(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOnWood,
                          ),
                        ),
                        Text(
                          'Étape $_currentStep / $_totalSteps',
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textOnWoodMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StepProgressBar(
                      totalSteps: _totalSteps,
                      currentStep: _currentStep,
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
