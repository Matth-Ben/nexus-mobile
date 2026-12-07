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
import '../../characters/presentation/widgets/feat_info_panel.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_feature_choice_loop_planner.dart';
import '../domain/class_feature_option.dart';
import '../domain/creation_step_help.dart';
import '../domain/spells_step_selection.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/class_progress_badge.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Boucle généralisée "Groupe A" (Manœuvres/Tirs arcaniques/Runes/
/// Disciplines élémentaires/Métamagie/Infusions) — ticket Project #7 PR
/// 5/6, `docs/spec-choix-classe-avances.md` section 1.
///
/// 3ᵉ écran de l'étape 4 "Niveau", poussé par `MulticlassChoiceLoopScreen`
/// à la place de `/characters/new/step-3` quand au moins une des 6
/// mécaniques est déclenchée par au moins une classe du build — sinon
/// comportement inchangé (voir la doc de classe de
/// `MulticlassChoiceLoopScreen`). Même patron EXACT que celui-ci : une
/// itération par classe concernée, écriture immédiate dans le brouillon,
/// `ClassProgressBadge` si `total > 1`, "Retour" qui décrémente l'index de
/// boucle avant de dépiler la route.
///
/// Catalogue = toutes les options du niveau final de la classe en une
/// fois (`table[N]`, jamais un delta de montée de niveau) — **jamais de
/// mécanique d'échange** (contrairement à la montée de niveau existante
/// pour Métamagie/Infusions), explicitement exclue par la RAW doc.
class ClassFeatureChoiceLoopScreen extends ConsumerStatefulWidget {
  const ClassFeatureChoiceLoopScreen({super.key});

  @override
  ConsumerState<ClassFeatureChoiceLoopScreen> createState() =>
      _ClassFeatureChoiceLoopScreenState();
}

class _ClassFeatureChoiceLoopScreenState
    extends ConsumerState<ClassFeatureChoiceLoopScreen> {
  static const int _totalSteps = 11;
  static const int _currentStep = 4;

  int _index = 0;

  /// Liste figée des itérations, calculée UNE SEULE FOIS — même garde-fou
  /// que `MulticlassChoiceLoopScreen._items` (ne jamais recalculer en
  /// `ref.watch`-ant le brouillon, qui ferait rétrécir la liste dès que
  /// l'itération courante écrit sa propre réponse).
  List<ClassFeatureLoopItem>? _items;

  void _goBack() {
    if (_index > 0) {
      setState(() => _index--);
      return;
    }
    context.pop();
  }

  void _showHelp() => showStepHelpSheet(context, CreationStepHelp.classStep);

  void _submit(int itemCount) {
    if (_index + 1 >= itemCount) {
      context.push('/characters/new/step-3');
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(multiclassChoiceLoopDataProvider);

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
                : 'Impossible de charger ces options de classe. Réessayez.',
            onRetry: () => ref.invalidate(multiclassChoiceLoopDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _statusBody({required Widget body}) {
    return Column(
      children: [
        _Header(
          title: 'Options de classe',
          onBack: _goBack,
          onHelp: _showHelp,
          currentStep: _currentStep,
          totalSteps: _totalSteps,
          progressBadge: null,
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

  Widget _buildContent(MulticlassChoiceLoopData data) {
    final items = _items ??= ClassFeatureChoiceLoopPlanner.plan(
      draft: ref.read(characterCreationDraftControllerProvider),
      classCatalog: data.classCatalog,
      anyLevelSubclassCatalog: data.subclassCatalog,
    );

    if (items.isEmpty) {
      // Cas majoritaire (aucune des 6 mécaniques déclenchée par aucune
      // classe du build) : redirection silencieuse AVANT la première
      // peinture visible, même convention que `MulticlassChoiceLoopScreen`.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.push('/characters/new/step-3');
      });
      return const SizedBox.shrink();
    }

    final index = _index >= items.length ? items.length - 1 : _index;
    final item = items[index];
    final progressBadge = items.length > 1
        ? ClassProgressBadge(
            index: index + 1,
            total: items.length,
            className: item.className,
            classLevel: item.classLevel,
          )
        : null;

    return Column(
      children: [
        _Header(
          title: item.definition.title,
          onBack: _goBack,
          onHelp: _showHelp,
          currentStep: _currentStep,
          totalSteps: _totalSteps,
          progressBadge: progressBadge,
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: _ItemBody(
              key: ValueKey('class-feature-${item.classId}'),
              item: item,
              onGoBack: _goBack,
              onSubmit: () => _submit(items.length),
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemBody extends ConsumerWidget {
  const _ItemBody({
    required this.item,
    required this.onGoBack,
    required this.onSubmit,
    super.key,
  });

  final ClassFeatureLoopItem item;
  final VoidCallback onGoBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(
      classFeatureOptionCatalogProvider(
        optionType: item.definition.optionType,
        classId: item.definition.isClassAptitude ? item.classId : null,
        subclassId: item.definition.isClassAptitude ? null : item.subclassId,
        targetLevel: item.classLevel,
      ),
    );

    return catalogAsync.when(
      data: (catalog) => _loadedBody(context, ref, catalog),
      loading: () => CreationStepBody(
        items: const [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.woodMedium),
            ),
          ),
        ],
        footer: _footer(context: context, ref: ref, onGoBack: onGoBack),
      ),
      error: (error, stackTrace) => CreationStepBody(
        items: [
          _ErrorState(
            message: error is CharacterCreationFailure
                ? error.localized(context)
                : 'Impossible de charger ces options de classe. Réessayez.',
            onRetry: () => ref.invalidate(
              classFeatureOptionCatalogProvider(
                optionType: item.definition.optionType,
                classId: item.definition.isClassAptitude ? item.classId : null,
                subclassId: item.definition.isClassAptitude
                    ? null
                    : item.subclassId,
                targetLevel: item.classLevel,
              ),
            ),
          ),
        ],
        footer: _footer(context: context, ref: ref, onGoBack: onGoBack),
      ),
    );
  }

  Widget _loadedBody(
    BuildContext context,
    WidgetRef ref,
    List<ClassFeatureOption> catalog,
  ) {
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selected = draft.classFeatureOptionChoices[item.classId] ?? const [];
    final quota = item.quota > catalog.length ? catalog.length : item.quota;
    final canProceed = selected.length == quota;

    void toggle(String name) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setClassFeatureOptionChoices(
            classId: item.classId,
            values: SpellsStepSelection.toggle(
              current: selected,
              value: name,
              quota: quota,
            ),
          );
    }

    return CreationStepBody(
      listPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      items: catalog.isEmpty
          ? const [
              _EmptyState(message: 'Aucune option disponible pour le moment.'),
            ]
          : [
              _SectionHeader(
                title: item.definition.sectionTitle,
                badge: '${selected.length} / $quota',
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < catalog.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.xs),
                _optionTile(
                  context,
                  catalog[i],
                  index: i,
                  selected: selected,
                  quota: quota,
                  onToggle: toggle,
                ),
              ],
            ],
      footer: _footer(
        context: context,
        ref: ref,
        onGoBack: onGoBack,
        onSubmit: canProceed ? onSubmit : null,
      ),
    );
  }

  Widget _optionTile(
    BuildContext context,
    ClassFeatureOption option, {
    required int index,
    required List<String> selected,
    required int quota,
    required void Function(String name) onToggle,
  }) {
    final isSelected = selected.contains(option.name);
    final subtitle = [
      if (option.description.isNotEmpty) option.description,
      if (option.extraText != null) option.extraText!,
    ].join(' · ');
    return CheckableOptionTile(
      title: option.name,
      subtitle: subtitle.isEmpty ? null : subtitle,
      leading: AccentIconBadge(
        index: index,
        icon: item.definition.icon,
        color: item.definition.color,
      ),
      checked: isSelected,
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => onToggle(option.name),
      onInfo: () => showFeatInfoPanel(
        context,
        name: option.name,
        description: option.description,
        prerequisiteText: option.extraText,
      ),
    );
  }
}

Widget _footer({
  required BuildContext context,
  required WidgetRef ref,
  required VoidCallback onGoBack,
  VoidCallback? onSubmit,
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

/// Bandeau bois plein — copié depuis `MulticlassChoiceLoopScreen._Header`.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.onHelp,
    required this.currentStep,
    required this.totalSteps,
    required this.progressBadge,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final int currentStep;
  final int totalSteps;
  final Widget? progressBadge;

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
                          '$currentStep. $title',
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
                    if (progressBadge != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      progressBadge!,
                    ],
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
