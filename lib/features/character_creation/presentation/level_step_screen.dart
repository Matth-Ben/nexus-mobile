import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../../../core/widgets/stepper_counter.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_catalog.dart';
import '../domain/creation_step_help.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/class_level_row.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Étape "Niveau" de l'assistant de création (4/11) — ticket Project #7
/// "Créer des personnages de niveau supérieur à 1", insérée juste après
/// "3. Classe"/"Sous-classe"/"Choix nommé", avant "5. Historique" — voir
/// `docs/spec-creation-niveau-n.md` section 1 et
/// `docs/regles-creation-niveau-n.md`.
///
/// Garde-fou central levé (PR 4/6) : tout le reste de l'assistant (boucles
/// "Sous-classe"/"Choix nommé"/"Sorts" généralisées, écran "Dons &
/// augmentations", récapitulatif étendu, `CharacterCreationRepository
/// .createCharacter`) sait désormais construire un personnage de niveau
/// N > 1, mono ou multiclasse — "Suivant" n'est plus bloqué sur
/// `totalLevel == 1`, seulement sur la répartition ENTIÈREMENT allouée
/// (`allocated == totalLevel`, déjà garanti par construction, voir la spec
/// section 7).
///
/// Pour N == 1 (mono-classe, cas majoritaire), cet écran se résume à la
/// seule tuile "Niveau total" : aucune section "Répartition par classe",
/// aucune mention de multiclassage — voir la spec, section 1 et 8.
class LevelStepScreen extends ConsumerStatefulWidget {
  const LevelStepScreen({super.key});

  @override
  ConsumerState<LevelStepScreen> createState() => _LevelStepScreenState();
}

class _LevelStepScreenState extends ConsumerState<LevelStepScreen> {
  static const int _totalSteps = 11;
  static const int _currentStep = 4;

  void _goBack() => context.pop();

  void _submit() {
    // Ticket Project #7 PR 2/6 : désormais la boucle généralisée
    // "Sous-classe"/"Choix nommé" (`MulticlassChoiceLoopScreen`), qui
    // redirige elle-même silencieusement vers "Historique" si elle n'a rien
    // à proposer (cas mono-classe niveau 1, voir sa doc de classe) — jamais
    // directement "Historique" depuis cet écran.
    context.push('/characters/new/level/class-choices');
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(classCatalogProvider);

    return Scaffold(
      body: catalogAsync.when(
        data: _buildContent,
        loading: () => Column(
          children: [
            _Header(
              onBack: _goBack,
              onHelp: _showHelp,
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
              onHelp: _showHelp,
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

  void _showHelp() => showStepHelpSheet(context, CreationStepHelp.level);

  String _classNameOf(ClassCatalog catalog, int classId) {
    for (final option in catalog.classes) {
      if (option.id == classId) return option.name;
    }
    return 'Classe #$classId';
  }

  Widget _buildContent(ClassCatalog catalog) {
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final notifier = ref.read(
      characterCreationDraftControllerProvider.notifier,
    );
    final totalLevel = draft.totalLevel;
    final showBreakdown = totalLevel > 1;
    final allocated =
        draft.primaryClassLevel +
        draft.additionalClasses.fold<int>(0, (sum, entry) => sum + entry.level);
    final isFullyAllocated = allocated == totalLevel;
    // Ticket Project #7 PR 4/6 : garde-fou central levé — tout le pipeline
    // (volets A/B de la tâche : récapitulatif étendu, `createCharacter`
    // généralisé au multiclassage) sait désormais construire un personnage
    // de niveau N > 1, mono ou multiclasse. "Suivant" ne dépend plus que de
    // l'invariant déjà garanti par construction (section 7 de la spec
    // visuelle) : la répartition doit être ENTIÈREMENT allouée. En
    // mono-classe, `primaryClassLevel` suit toujours `totalLevel` (voir
    // `setTotalLevel`), donc `isFullyAllocated` est alors toujours vrai —
    // comportement strictement inchangé pour N == 1.
    final canProceed = isFullyAllocated;

    return Column(
      children: [
        _Header(
          onBack: _goBack,
          onHelp: _showHelp,
          currentStep: _currentStep,
          totalSteps: _totalSteps,
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: CreationStepBody(
              top: const [],
              listPadding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              items: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'À quel niveau crées-tu ce personnage ?',
                    style: AppTypography.body(fontSize: 14),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _TotalLevelTile(
                  value: totalLevel,
                  onIncrement: totalLevel < 20
                      ? () => notifier.setTotalLevel(totalLevel + 1)
                      : null,
                  // Garde-fou (bug QA, ticket Project #7, PR #322) : ne
                  // jamais permettre de descendre totalLevel sous le nombre
                  // de niveaux déjà alloués dès qu'une classe additionnelle
                  // existe, sinon la somme des classes dépasserait le total
                  // affiché — contredirait l'invariant "jamais de somme > N"
                  // (spec section 7). En mono-classe (aucune classe
                  // additionnelle), primaryClassLevel suit toujours
                  // totalLevel (voir `setTotalLevel`), donc la décrémentation
                  // reste libre jusqu'à 1.
                  onDecrement:
                      totalLevel > 1 &&
                          (draft.additionalClasses.isEmpty ||
                              totalLevel > allocated)
                      ? () => notifier.setTotalLevel(totalLevel - 1)
                      : null,
                ),
                if (showBreakdown) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _SectionHeader(
                    title: 'RÉPARTITION PAR CLASSE',
                    badge: '$allocated / $totalLevel niveaux répartis',
                    badgeEmphasized: isFullyAllocated,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ClassLevelRow(
                    className: draft.classId == null
                        ? 'Classe de départ'
                        : _classNameOf(catalog, draft.classId!),
                    level: draft.primaryClassLevel,
                    isPrimary: true,
                    onIncrement: allocated < totalLevel
                        ? () => notifier.setPrimaryClassLevel(
                            draft.primaryClassLevel + 1,
                          )
                        : null,
                    onDecrement: draft.primaryClassLevel > 1
                        ? () => notifier.setPrimaryClassLevel(
                            draft.primaryClassLevel - 1,
                          )
                        : null,
                    onSelectAsPrimary: () {},
                  ),
                  for (
                    var index = 0;
                    index < draft.additionalClasses.length;
                    index++
                  ) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ClassLevelRow(
                      className: _classNameOf(
                        catalog,
                        draft.additionalClasses[index].classId,
                      ),
                      level: draft.additionalClasses[index].level,
                      isPrimary: false,
                      onIncrement: allocated < totalLevel
                          ? () => notifier.setAdditionalClassLevel(
                              index: index,
                              level: draft.additionalClasses[index].level + 1,
                            )
                          : null,
                      onDecrement: draft.additionalClasses[index].level > 1
                          ? () => notifier.setAdditionalClassLevel(
                              index: index,
                              level: draft.additionalClasses[index].level - 1,
                            )
                          : null,
                      onSelectAsPrimary: () =>
                          notifier.promoteToPrimaryClass(index),
                      onRemove: () => notifier.removeClass(index),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: '+ Ajouter une classe',
                    surface: SecondaryButtonSurface.parchment,
                    // Garde-fou (bug QA, ticket Project #7, PR #322) :
                    // désactivé tant qu'il ne reste aucune place pour le
                    // niveau 1 de la nouvelle classe (allocated == totalLevel)
                    // — ajouter quand même sur-allouerait immédiatement le
                    // build (somme > N), contredisant l'invariant "jamais de
                    // somme > N" (spec section 7). Le joueur doit d'abord
                    // libérer un niveau en diminuant une `ClassLevelRow`
                    // déjà présente.
                    onPressed: allocated < totalLevel
                        ? () => context.push('/characters/new/level/add-class')
                        : null,
                  ),
                ],
                // Ticket Project #7 PR 4/6 : plus de bandeau d'alerte ici
                // ("arrivent bientôt" — le multiclassage/niveau > 1 à la
                // création sont désormais disponibles). Un total encore
                // incomplet (`!canProceed`) reste un état TRANSITOIRE
                // normal pendant la saisie, jamais une erreur à signaler
                // par un bandeau (spec visuelle section 7 : le badge "X / N
                // niveaux répartis", déjà affiché plus haut, suffit).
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
                            label: 'Suivant',
                            onPressed: canProceed ? _submit : null,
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

/// Tuile "Niveau total" — `docs/spec-creation-niveau-n.md` section 1 et 13
/// point 3 (taille de valeur 18px, décision du chef de projet du
/// 04/12/2026). Carte compacte centrée, même gabarit que la "Tuile de
/// statistique" du design système, avec un `StepperCounter` sous la valeur
/// plutôt qu'à côté.
class _TotalLevelTile extends StatelessWidget {
  const _TotalLevelTile({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int value;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        children: [
          Text(
            'Niveau total',
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$value',
            style: AppTypography.body(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          StepperCounter(
            value: value,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            decrementLabel: 'Diminuer le niveau total',
            incrementLabel: 'Augmenter le niveau total',
          ),
        ],
      ),
    );
  }
}

/// Titre de section + badge, gabarit `_SectionHeader`/`_QuotaBadge` dupliqué
/// par écran — convention déjà en place dans ce module (voir
/// `docs/spec-creation-niveau-n.md` section 12).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.badge,
    required this.badgeEmphasized,
  });

  final String title;
  final String badge;

  /// `true` dès que la répartition est complète (`allocated == totalLevel`)
  /// — bordure `gold-end` au lieu de `wood.light` (spec section 2 : jamais
  /// `accent.brick`, réservé aux vraies erreurs bloquantes).
  final bool badgeEmphasized;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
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
            border: Border.all(
              color: badgeEmphasized ? AppColors.goldEnd : AppColors.woodLight,
              width: 1,
            ),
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

/// Bandeau bois plein — copié depuis `class_step_screen.dart`, voir sa doc
/// de classe pour le rationale de ne pas factoriser ce composant.
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.onHelp,
    required this.currentStep,
    required this.totalSteps,
  });

  final VoidCallback onBack;
  final VoidCallback onHelp;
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
                          '4. Niveau',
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
