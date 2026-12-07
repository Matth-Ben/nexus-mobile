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
import '../../characters/domain/level_up_invocation_option.dart';
import '../domain/character_creation_failure.dart';
import '../domain/creation_step_help.dart';
import '../domain/invocations_creation_planner.dart';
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

/// Écran dédié "Invocations" (Occultiste) — Groupe B, ticket Project #7 PR
/// 5/6, `docs/spec-choix-classe-avances.md` section 2.
///
/// 2ᵉ écran de continuation de l'étape 8 "Sorts", poussé par
/// `MulticlassSpellsStepView` juste APRÈS la résolution du Pacte
/// (dépendance d'ordre RAW, voir `docs/regles-choix-classe-avances.md`
/// Groupe B) — uniquement si l'Occultiste est dans le build ET que son
/// quota d'invocations à son niveau final est > 0. Jamais de
/// `ClassProgressBadge` (un seul passage possible, voir
/// `InvocationsCreationItem`).
class InvocationsStepScreen extends ConsumerWidget {
  const InvocationsStepScreen({super.key});

  static const int _totalSteps = 11;
  static const int _currentStep = 8;

  void _goBack(BuildContext context) => context.pop();

  void _showHelp(BuildContext context) =>
      showStepHelpSheet(context, CreationStepHelp.spells);

  void _submit(BuildContext context, WidgetRef ref) {
    final editSession = ref.read(characterEditSessionControllerProvider);
    context.push(
      editSession != null ? '/characters/new/step-8' : '/characters/new/step-7',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(invocationsStepDataProvider);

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
                : 'Impossible de charger les invocations disponibles. '
                      'Réessayez.',
            onRetry: () => ref.invalidate(invocationsStepDataProvider),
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

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    InvocationsStepData data,
  ) {
    final item = data.item;
    if (item == null) {
      // Défensif : cet écran ne devrait être poussé que lorsque
      // `InvocationsCreationItem` est non `null` (voir
      // `MulticlassSpellsStepView._submit`) — redirection silencieuse si
      // atteint malgré tout (ex. deep-link direct).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        _submit(context, ref);
      });
      return const SizedBox.shrink();
    }

    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selected = draft.warlockInvocationChoices;
    final quota = item.quota > data.catalog.length
        ? data.catalog.length
        : item.quota;
    final canProceed = selected.length == quota;

    void toggle(String name) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setWarlockInvocationChoices(
            SpellsStepSelection.toggle(
              current: selected,
              value: name,
              quota: quota,
            ),
          );
    }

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
              listPadding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              items: data.catalog.isEmpty
                  ? const [
                      _EmptyState(
                        message:
                            'Aucune invocation disponible pour le '
                            'moment.',
                      ),
                    ]
                  : [
                      _SectionHeader(
                        title: 'INVOCATIONS CONNUES',
                        badge: '${selected.length} / $quota',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < data.catalog.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.xs),
                        _invocationTile(
                          data.catalog[i],
                          index: i,
                          item: item,
                          selected: selected,
                          quota: quota,
                          onToggle: toggle,
                        ),
                      ],
                    ],
              footer: _footer(
                context: context,
                ref: ref,
                onGoBack: () => _goBack(context),
                onSubmit: canProceed ? () => _submit(context, ref) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _invocationTile(
    LevelUpInvocationOption option, {
    required int index,
    required InvocationsCreationItem item,
    required List<String> selected,
    required int quota,
    required void Function(String name) onToggle,
  }) {
    final eligibility = option.eligibilityFor(
      warlockLevel: item.classLevel,
      knownPact: item.knownPact,
      knownCantripSpellIds: item.knownCantripSpellIds,
    );
    final isSelected = selected.contains(option.name);
    final subtitle = eligibility.isEligible
        ? option.prerequisiteText
        : eligibility.reasonLabel;
    return CheckableOptionTile(
      title: option.name,
      subtitle: subtitle,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.remove_red_eye,
        color: AppColors.accentViolet,
      ),
      checked: isSelected,
      enabled:
          eligibility.isEligible &&
          !SpellsStepSelection.isChoiceLocked(
            isSelected: isSelected,
            selectedCount: selected.length,
            quota: quota,
          ),
      onTap: eligibility.isEligible ? () => onToggle(option.name) : null,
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
                          '8. Invocations',
                          style: AppTypography.body(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOnWood,
                          ),
                        ),
                        Text(
                          'Étape ${InvocationsStepScreen._currentStep} / '
                          '${InvocationsStepScreen._totalSteps}',
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textOnWoodMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StepProgressBar(
                      totalSteps: InvocationsStepScreen._totalSteps,
                      currentStep: InvocationsStepScreen._currentStep,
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
