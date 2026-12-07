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
import '../../characters/domain/level_up_choice_options.dart';
import '../domain/character_creation_draft.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_choice_rules.dart';
import '../domain/class_feature_choice_loop_planner.dart';
import '../domain/creation_step_help.dart';
import '../domain/multiclass_choice_loop_planner.dart';
import '../domain/subclass_choice_catalog.dart';
import '../domain/subclass_feature_choice_selection.dart';
import '../domain/subclass_step_selection.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'providers/subclass_feature_choice_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/class_progress_badge.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'widgets/subclass_choice_block.dart';
import 'widgets/subclass_feature_choice_block.dart';
import 'character_creation_failure_l10n.dart';

/// Boucle généralisée "Sous-classe"/"Choix nommé" — ticket Project #7 PR 2/6,
/// `docs/spec-creation-niveau-n.md` section 3. Insérée APRÈS l'étape
/// "Niveau"/"Ajouter une classe" (`/characters/new/level`), AVANT
/// "Historique" (`/characters/new/step-3`) : à ce stade, le build complet
/// (classe de départ + classes additionnelles + leurs niveaux, voir
/// `CharacterCreationDraft.additionalClasses`) est entièrement connu, ce qui
/// est nécessaire pour vérifier le seuil de sous-classe de CHAQUE classe
/// (`subclasses.available_from_level`, RAW doc section 3) — contrairement au
/// mécanisme historique `SubclassStepScreen`/`ClassChoiceStepScreen`
/// (inchangés, toujours poussés juste après `ClassStepScreen`, AVANT
/// l'étape "Niveau"), qui ne peut résoudre que le cas particulier où le
/// seuil est 1 (toujours atteint, quel que soit le niveau final — Clerc,
/// Ensorceleur, Occultiste) et le choix nommé de niveau 1 de la classe de
/// départ (Guerrier/Rôdeur, également indépendant du niveau final).
///
/// Cet écran couvre donc exactement le COMPLÉMENT de ce qui est déjà résolu
/// par ce mécanisme historique : [MulticlassChoiceLoopPlanner] n'inclut
/// JAMAIS la classe de départ pour un choix nommé (toujours déjà résolu plus
/// tôt), et ne l'inclut pour une sous-classe QUE si son seuil est > 1 (le
/// seuil 1 est, lui, toujours déjà résolu par `SubclassStepScreen`).
///
/// **Pour un personnage mono-classe de niveau 1 (cas majoritaire)** : la
/// liste d'éléments en attente est TOUJOURS vide (la classe de départ n'a
/// ni sous-classe en attente — seuil 1 déjà résolu, seuil > 1 jamais atteint
/// à ce niveau — ni choix nommé en attente — déjà résolu) : cet écran ne
/// s'affiche JAMAIS visuellement, voir [_buildContent] (redirection
/// silencieuse avant la première peinture, même convention que les autres
/// redirections défensives de ce module).
///
/// Boucle interne (comme `AddClassStepScreen` vis-à-vis de `LevelStepScreen`,
/// mais sur plusieurs itérations plutôt qu'un aller-retour unique) : chaque
/// sélection est écrite IMMÉDIATEMENT dans le brouillon (pas d'état local
/// distinct à committer sur "Suivant", contrairement à `SubclassStepScreen`)
/// — "Retour" décrémente l'index de boucle plutôt que de dépiler la route
/// tant qu'il n'est pas à 0, pour permettre de revoir une classe précédente
/// sans perdre les écritures déjà faites sur les classes suivantes.
class MulticlassChoiceLoopScreen extends ConsumerStatefulWidget {
  const MulticlassChoiceLoopScreen({super.key});

  @override
  ConsumerState<MulticlassChoiceLoopScreen> createState() =>
      _MulticlassChoiceLoopScreenState();
}

class _MulticlassChoiceLoopScreenState
    extends ConsumerState<MulticlassChoiceLoopScreen> {
  static const int _totalSteps = 11;
  static const int _currentStep = 4;

  int _index = 0;

  /// Liste figée des éléments en attente, calculée UNE SEULE FOIS dès que
  /// [MulticlassChoiceLoopData] est chargé (`ref.read`, jamais `watch`, du
  /// brouillon — voir [_buildContent]).
  ///
  /// **Bug corrigé avant même un premier commit** (voir le rapport de
  /// tâche) : recalculer cette liste à chaque reconstruction en
  /// `ref.watch`-ant le brouillon la faisait RÉTRÉCIR dès qu'un choix de
  /// l'itération COURANTE était écrit (son propre champ `subclassId`/
  /// `classFeatureChoiceValue` passant de `null` à une valeur le retirait
  /// immédiatement de la liste), décalant les index et faisant sauter — ou
  /// pire, terminer silencieusement — la boucle avant même que le joueur
  /// n'appuie sur "Suivant". La liste doit rester celle déterminée à
  /// l'ENTRÉE dans cet écran, quelles que soient les écritures faites
  /// pendant son parcours.
  List<MulticlassChoiceItem>? _items;

  void _goBack() {
    if (_index > 0) {
      setState(() => _index--);
      return;
    }
    context.pop();
  }

  void _showHelp() => showStepHelpSheet(context, CreationStepHelp.classStep);

  /// Ticket Project #7 PR 5/6 : pousse la boucle généralisée "Groupe A"
  /// (`/characters/new/level/class-features`) à la place de
  /// '/characters/new/step-3' quand au moins une des 6 mécaniques
  /// (Manœuvres/Tirs arcaniques/Runes/Disciplines élémentaires/Métamagie/
  /// Infusions) est déclenchée par au moins une classe du build — sinon
  /// comportement inchangé. [data] vient de la MÊME requête déjà chargée
  /// pour cet écran (`classCatalog`/`subclassCatalog` any-level) : aucun
  /// appel réseau supplémentaire.
  void _submit(int itemCount, MulticlassChoiceLoopData data) {
    if (_index + 1 >= itemCount) {
      final hasClassFeatureChoices = ClassFeatureChoiceLoopPlanner.plan(
        draft: ref.read(characterCreationDraftControllerProvider),
        classCatalog: data.classCatalog,
        anyLevelSubclassCatalog: data.subclassCatalog,
      ).isNotEmpty;
      context.push(
        hasClassFeatureChoices
            ? '/characters/new/level/class-features'
            : '/characters/new/step-3',
      );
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
                : 'Impossible de charger les sous-classes disponibles. '
                      'Réessayez.',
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
          title: 'Sous-classe',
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
    final items = _items ??= MulticlassChoiceLoopPlanner.plan(
      draft: ref.read(characterCreationDraftControllerProvider),
      classCatalog: data.classCatalog,
      anyLevelSubclassCatalog: data.subclassCatalog,
    );

    if (items.isEmpty) {
      // Cas majoritaire (mono-classe niveau 1, voir la doc de classe) :
      // redirection silencieuse AVANT la première peinture visible, même
      // convention que les autres redirections défensives de ce module
      // (ex. `SubclassStepScreen` quand `classId == null`).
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
    final title = item.kind == MulticlassChoiceKind.subclass
        ? 'Sous-classe'
        : ClassChoiceRules.titleFor(item.namedChoiceKind!);

    return Column(
      children: [
        _Header(
          title: title,
          onBack: _goBack,
          onHelp: _showHelp,
          currentStep: _currentStep,
          totalSteps: _totalSteps,
          progressBadge: progressBadge,
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: item.kind == MulticlassChoiceKind.subclass
                ? _SubclassItemBody(
                    key: ValueKey('subclass-${item.classId}'),
                    item: item,
                    onGoBack: _goBack,
                    onSubmit: () => _submit(items.length, data),
                  )
                : _NamedChoiceItemBody(
                    key: ValueKey('named-${item.classId}'),
                    item: item,
                    onGoBack: _goBack,
                    onSubmit: () => _submit(items.length, data),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Corps de l'itération pour [MulticlassChoiceKind.subclass] — réutilise
/// `SubclassChoiceBlock`/`SubclassFeatureChoiceBlock` tels quels (même
/// composants que `SubclassStepScreen`).
class _SubclassItemBody extends ConsumerWidget {
  const _SubclassItemBody({
    required this.item,
    required this.onGoBack,
    required this.onSubmit,
    super.key,
  });

  final MulticlassChoiceItem item;
  final VoidCallback onGoBack;
  final VoidCallback onSubmit;

  void _writeSubclass(WidgetRef ref, int? subclassId) {
    final notifier = ref.read(
      characterCreationDraftControllerProvider.notifier,
    );
    if (item.isPrimary) {
      notifier.setClass(classId: item.classId, subclassId: subclassId);
    } else {
      notifier.setAdditionalClassSubclass(
        index: item.additionalIndex!,
        subclassId: subclassId,
      );
    }
  }

  void _writeSubclassFeatureChoice(WidgetRef ref, String? value) {
    final notifier = ref.read(
      characterCreationDraftControllerProvider.notifier,
    );
    if (item.isPrimary) {
      notifier.setSubclassFeatureChoice(value);
    } else {
      notifier.setAdditionalClassSubclassFeatureChoice(
        index: item.additionalIndex!,
        value: value,
      );
    }
  }

  int? _currentSubclassId(CharacterCreationDraft draft) => item.isPrimary
      ? draft.subclassId
      : draft.additionalClasses[item.additionalIndex!].subclassId;

  String? _currentSubclassFeatureValue(CharacterCreationDraft draft) =>
      item.isPrimary
      ? draft.subclassFeatureChoiceValue
      : draft
            .additionalClasses[item.additionalIndex!]
            .subclassFeatureChoiceValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selectedSubclassId = _currentSubclassId(draft);
    final selectedFeatureValue = _currentSubclassFeatureValue(draft);

    final featureChoiceAsync = selectedSubclassId == null
        ? null
        : ref.watch(subclassFeatureChoiceProvider(selectedSubclassId));

    // Réutilise les mêmes fonctions pures que `SubclassStepScreen`
    // (`SubclassStepSelection`/`SubclassFeatureChoiceSelection`), plutôt que
    // de réimplémenter cette logique — `catalogAsync` est toujours
    // `AsyncValue.data` ici (voir le commentaire plus bas), donc la branche
    // `isLoading`/`hasError` de [SubclassStepSelection.canProceed] n'est
    // jamais empruntée, mais réutiliser la fonction telle quelle évite toute
    // divergence future entre les deux écrans.
    final canProceed =
        SubclassStepSelection.canProceed(
          catalogAsync: AsyncValue.data(
            SubclassChoiceCatalog(
              optionsByClassId: {item.classId: item.subclassOptions},
            ),
          ),
          classId: item.classId,
          selectedSubclassId: selectedSubclassId,
        ) &&
        (featureChoiceAsync == null ||
            SubclassFeatureChoiceSelection.canProceed(
              catalogAsync: featureChoiceAsync,
              selectedOptionName: selectedFeatureValue,
            ));

    return CreationStepBody(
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
              '${item.className} atteint le niveau où sa sous-classe se '
              'choisit (niveau ${item.classLevel}).',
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
        SubclassChoiceBlock(
          classId: item.classId,
          className: item.className,
          // Les options candidates sont déjà résolues par
          // `MulticlassChoiceLoopPlanner.plan` (depuis le catalogue "any
          // level") : enveloppées dans un `SubclassChoiceCatalog` restreint
          // à cette seule classe, juste pour réutiliser `SubclassChoiceBlock`
          // tel quel (son API attend un `AsyncValue<SubclassChoiceCatalog>`,
          // pas une liste nue) — jamais `AsyncValue.loading`/`.error` ici :
          // ce bloc n'effectue aucune requête réseau propre, les données
          // sont déjà chargées par `multiclassChoiceLoopDataProvider`.
          catalogAsync: AsyncValue.data(
            SubclassChoiceCatalog(
              optionsByClassId: {item.classId: item.subclassOptions},
            ),
          ),
          selectedSubclassId: selectedSubclassId,
          onSelect: (id) => _writeSubclass(ref, id),
          // Jamais appelé en pratique (voir le commentaire ci-dessus,
          // `catalogAsync` ne passe jamais par sa branche `error`) — fourni
          // par cohérence avec `SubclassChoiceBlock.onRetry`, requis.
          onRetry: () => ref.invalidate(multiclassChoiceLoopDataProvider),
        ),
        if (selectedSubclassId != null && featureChoiceAsync != null) ...[
          const SizedBox(height: AppSpacing.md),
          SubclassFeatureChoiceBlock(
            subclassId: selectedSubclassId,
            catalogAsync: featureChoiceAsync,
            selectedOptionName: selectedFeatureValue,
            onSelect: (name) => _writeSubclassFeatureChoice(ref, name),
            onRetry: () => ref.invalidate(
              subclassFeatureChoiceProvider(selectedSubclassId),
            ),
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
}

/// Corps de l'itération pour [MulticlassChoiceKind.namedChoice] (Style de
/// combat du Guerrier/Ennemi juré du Rôdeur) — même rendu que
/// `_NamedChoiceBody` de `ClassChoiceStepScreen`.
class _NamedChoiceItemBody extends ConsumerWidget {
  const _NamedChoiceItemBody({
    required this.item,
    required this.onGoBack,
    required this.onSubmit,
    super.key,
  });

  final MulticlassChoiceItem item;
  final VoidCallback onGoBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selectedValue =
        draft.additionalClasses[item.additionalIndex!].classFeatureChoiceValue;
    final kind = item.namedChoiceKind!;
    final options = kind == ClassChoiceKind.fightingStyle
        ? LevelUpChoiceOptions.fightingStyles
        : LevelUpChoiceOptions.favoredEnemies;
    final icon = kind == ClassChoiceKind.fightingStyle
        ? Icons.security
        : Icons.gps_fixed;

    void select(String value) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setAdditionalClassFeatureChoice(
            index: item.additionalIndex!,
            value: value,
          );
    }

    return CreationStepBody(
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
              '${ClassChoiceRules.titleFor(kind)} de ${item.className} '
              '(niveau ${item.classLevel}).',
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
        if (selectedValue == null) ...[
          Text(
            'Choisis une option pour continuer.',
            style: AppTypography.body(
              fontSize: 12,
              color: AppColors.accentBrick,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          SelectableOptionTile(
            title: options[i],
            selected: selectedValue == options[i],
            leading: AccentIconBadge(index: i, icon: icon),
            onTap: () => select(options[i]),
          ),
        ],
      ],
      footer: _footer(
        context: context,
        ref: ref,
        onGoBack: onGoBack,
        onSubmit: selectedValue != null ? onSubmit : null,
      ),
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

/// Bandeau bois plein — copié depuis les autres étapes de ce module, avec un
/// badge de progression optionnel sous la barre de progression (voir
/// [ClassProgressBadge]).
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
