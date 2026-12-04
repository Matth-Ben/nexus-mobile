import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/accent_icon_badge.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/selectable_option_tile.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_catalog.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'character_creation_failure_l10n.dart';

/// Écran "Ajouter une classe" de `LevelStepScreen` (section 2 de
/// `docs/spec-creation-niveau-n.md`) — bouton "+ Ajouter une classe" de la
/// section "Répartition par classe", ticket Project #7 "Créer des
/// personnages de niveau supérieur à 1".
///
/// Réutilise intégralement la liste de `ClassStepScreen`
/// (`SelectableOptionTile` + `AccentIconBadge`, même catalogue), filtrée pour
/// exclure les classes déjà présentes dans le build (classe de départ +
/// [CharacterCreationDraft.additionalClasses]) — voir la spec, section 2.
///
/// Ne fait PAS avancer le compteur d'étape (`currentStep` identique à
/// `LevelStepScreen`) : second écran de la même étape logique "Niveau", même
/// principe que `SubclassStepScreen` vis-à-vis de `ClassStepScreen`. Valide
/// en appelant directement
/// `CharacterCreationDraftController.addClass` puis en revenant en arrière
/// (`context.pop()`), plutôt qu'en retournant un résultat de route : plus
/// simple, et cohérent avec le reste de ce module qui écrit toujours
/// directement dans le brouillon avant de naviguer.
class AddClassStepScreen extends ConsumerStatefulWidget {
  const AddClassStepScreen({super.key});

  @override
  ConsumerState<AddClassStepScreen> createState() => _AddClassStepScreenState();
}

class _AddClassStepScreenState extends ConsumerState<AddClassStepScreen> {
  static const int _totalSteps = 11;
  static const int _currentStep = 4;

  int? _selectedClassId;

  void _goBack() => context.pop();

  void _submit() {
    final classId = _selectedClassId;
    if (classId == null) return;
    ref
        .read(characterCreationDraftControllerProvider.notifier)
        .addClass(classId);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(classCatalogProvider);
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final excludedClassIds = {
      if (draft.classId != null) draft.classId!,
      for (final entry in draft.additionalClasses) entry.classId,
    };

    return Scaffold(
      body: catalogAsync.when(
        data: (catalog) => _buildContent(catalog, excludedClassIds),
        loading: () => Column(
          children: [
            _Header(
              onBack: _goBack,
              currentStep: _currentStep,
              totalSteps: _totalSteps,
            ),
            Expanded(
              child: CreationStatusBody(
                body: Center(
                  child: CircularProgressIndicator(color: AppColors.woodMedium),
                ),
                footer: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: DraftAutosaveFooter(
                    onAbandon: () => abandonCharacterCreation(context, ref),
                  ),
                ),
              ),
            ),
          ],
        ),
        error: (error, stackTrace) => Column(
          children: [
            _Header(
              onBack: _goBack,
              currentStep: _currentStep,
              totalSteps: _totalSteps,
            ),
            Expanded(
              child: CreationStatusBody(
                body: _ErrorState(
                  message: error is CharacterCreationFailure
                      ? error.localized(context)
                      : 'Impossible de charger les classes disponibles. '
                            'Réessayez.',
                  onRetry: () => ref.invalidate(classCatalogProvider),
                ),
                footer: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: DraftAutosaveFooter(
                    onAbandon: () => abandonCharacterCreation(context, ref),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ClassCatalog catalog, Set<int> excludedClassIds) {
    final candidates = catalog.classes
        .where((option) => !excludedClassIds.contains(option.id))
        .toList();

    return Column(
      children: [
        _Header(
          onBack: _goBack,
          currentStep: _currentStep,
          totalSteps: _totalSteps,
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: CreationStepBody(
              top: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Dans quelle autre classe ton personnage a-t-il des '
                      'niveaux ?',
                      style: AppTypography.body(fontSize: 14),
                    ),
                  ),
                ),
              ],
              listPadding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              items: [
                for (var i = 0; i < candidates.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  SelectableOptionTile(
                    title: candidates[i].name,
                    subtitle: candidates[i].summaryLine,
                    selected: _selectedClassId == candidates[i].id,
                    leading: AccentIconBadge(
                      index: i,
                      icon: Icons.auto_awesome,
                    ),
                    onTap: () =>
                        setState(() => _selectedClassId = candidates[i].id),
                  ),
                ],
              ],
              footer: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            label: 'Retour',
                            surface: SecondaryButtonSurface.parchment,
                            onPressed: _goBack,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Ajouter',
                            onPressed: _selectedClassId != null
                                ? _submit
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DraftAutosaveFooter(
                      onAbandon: () => abandonCharacterCreation(context, ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bandeau bois plein — copié depuis `class_step_screen.dart`, voir sa doc
/// de classe pour le rationale de ne pas factoriser ce composant.
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
  });

  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;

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
                          'Ajouter une classe',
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
