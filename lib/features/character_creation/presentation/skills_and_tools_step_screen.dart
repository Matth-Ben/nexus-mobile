import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/checkable_option_tile.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../domain/background_option.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_option.dart';
import '../domain/creation_step_help.dart';
import '../domain/expertise_creation_planner.dart';
import '../domain/language_selection_resolver.dart';
import '../domain/race_option.dart';
import '../domain/skill_ability_mapping.dart';
import '../domain/skill_proficiency_resolver.dart';
import '../domain/skills_and_tools_step_selection.dart';
import '../domain/spellcasting_rules.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_edit_session_provider.dart';
import 'providers/character_creation_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Étape 6/10 de l'assistant de création de personnage : compétences et
/// outils (`docs/cahier-des-charges/04-fonctionnalites-app-mobile.md`
/// section 3 point 5, maquette `06_étape_5_compétences_et_outils.png`).
///
/// L'étape la plus hétérogène de l'assistant jusqu'ici : jusqu'à 4 sections,
/// chacune affichée seulement si applicable selon la classe/l'historique
/// déjà choisis (étapes 2 et 3) — voir `domain
/// /skills_and_tools_step_selection.dart` pour le détail des règles de
/// visibilité/activation, volontairement extraites de ce fichier pour
/// rester testables sans widget.
///
/// En-tête bois plein dupliqué depuis `ability_score_step_screen.dart`
/// (`_Header` ci-dessous) — même principe que les étapes précédentes, pour
/// ne pas coupler les étapes entre elles.
class SkillsAndToolsStepScreen extends ConsumerStatefulWidget {
  const SkillsAndToolsStepScreen({super.key});

  @override
  ConsumerState<SkillsAndToolsStepScreen> createState() =>
      _SkillsAndToolsStepScreenState();
}

class _SkillsAndToolsStepScreenState
    extends ConsumerState<SkillsAndToolsStepScreen> {
  static const int _totalSteps = 11;

  late List<String> _selectedClassSkills;
  late List<String> _selectedClassTools;
  late List<String> _selectedBackgroundLanguages;
  late List<String> _selectedRaceSkills;
  late List<String> _selectedRaceTools;

  @override
  void initState() {
    super.initState();
    // Réhydrate la sélection depuis le brouillon déjà en mémoire (retour en
    // arrière depuis une étape suivante) — même rationale que les étapes
    // précédentes. Copies défensives (`List.of`) : `setState` reconstruit
    // toujours une nouvelle liste (voir `SkillsAndToolsStepSelection.toggle`),
    // jamais de mutation en place de la liste du brouillon.
    final draft = ref.read(characterCreationDraftControllerProvider);
    _selectedClassSkills = List.of(draft.classSkillChoices);
    _selectedClassTools = List.of(draft.classToolChoices);
    _selectedBackgroundLanguages = List.of(draft.backgroundLanguageChoices);
    _selectedRaceSkills = List.of(draft.raceSkillChoices);
    _selectedRaceTools = List.of(draft.raceToolChoices);
  }

  void _toggleClassSkill(String skill, int quota) {
    setState(() {
      _selectedClassSkills = SkillsAndToolsStepSelection.toggle(
        current: _selectedClassSkills,
        value: skill,
        quota: quota,
      );
    });
  }

  void _toggleClassTool(String tool, int quota) {
    setState(() {
      _selectedClassTools = SkillsAndToolsStepSelection.toggle(
        current: _selectedClassTools,
        value: tool,
        quota: quota,
      );
    });
  }

  void _toggleBackgroundLanguage(String language, int quota) {
    setState(() {
      _selectedBackgroundLanguages = SkillsAndToolsStepSelection.toggle(
        current: _selectedBackgroundLanguages,
        value: language,
        quota: quota,
      );
    });
  }

  void _toggleRaceSkill(String skill, int quota) {
    setState(() {
      _selectedRaceSkills = SkillsAndToolsStepSelection.toggle(
        current: _selectedRaceSkills,
        value: skill,
        quota: quota,
      );
    });
  }

  void _toggleRaceTool(String tool, int quota) {
    setState(() {
      _selectedRaceTools = SkillsAndToolsStepSelection.toggle(
        current: _selectedRaceTools,
        value: tool,
        quota: quota,
      );
    });
  }

  /// Toujours poussée depuis `/characters/new/step-4` (étape 4
  /// "Caractéristiques") via `context.push` : `pop()` suffit, même
  /// rationale que les étapes précédentes.
  void _goBack() => context.pop();

  /// Met à jour le brouillon en mémoire et passe à l'étape suivante — aucun
  /// appel réseau ici, même rationale que les étapes précédentes.
  ///
  /// [classOption] détermine la route suivante : l'étape 6/9 "Sorts" est
  /// sautée directement vers l'étape 7/9 "Équipement" si la classe n'est pas
  /// lanceuse de sorts (`SpellcastingRules.isSpellcastingClass`, voir
  /// `domain/spellcasting_rules.dart`) — cette étape n'aurait alors rien à
  /// afficher (aucune ligne `spell_classes` pour cette classe). Le chemin
  /// retour depuis l'étape 7/9 revient alors automatiquement à cette étape 5
  /// (pas à une étape 6 vide) : la pile de navigation `go_router`
  /// (`context.push` à chaque étape) n'a jamais empilé l'étape 6 pour ce
  /// personnage, donc `pop()` depuis l'étape 7 atterrit directement ici, sans
  /// logique supplémentaire à écrire côté étape 7.
  /// `classes.id` du Roublard — voir `domain/class_choice_rules.dart` pour
  /// le rationale de ce point d'insertion dédié (APRÈS cette étape, pas
  /// juste après la classe).
  static const int _roublardClassId = 9;

  Future<void> _submit(
    ClassOption classOption,
    BackgroundOption backgroundOption,
    RaceOption? raceOption,
  ) async {
    ref
        .read(characterCreationDraftControllerProvider.notifier)
        .setSkillsAndTools(
          classSkillChoices: _selectedClassSkills,
          classToolChoices: _selectedClassTools,
          backgroundLanguageChoices: _selectedBackgroundLanguages,
          raceSkillChoices: _selectedRaceSkills,
          raceToolChoices: _selectedRaceTools,
        );
    // Mode modification : étape Sorts réservée au niveau 1, étape
    // Équipement toujours sautée (l'inventaire se gère depuis l'onglet Sac).
    final editSession = ref.read(characterEditSessionControllerProvider);
    // Roublard : Expertise au niveau 1 (correctif D99,
    // `docs/dette-technique.md`) — APRÈS la résolution des choix de
    // compétences ci-dessus (les compétences candidates à l'Expertise
    // n'existent pas encore avant). `ClassChoiceStepScreen` recalcule
    // lui-même la route suivante (jamais l'étape 6/9 "Sorts" : le Roublard
    // n'est RAW lanceur de sorts à aucun niveau), pas besoin de calculer
    // `spellsStepApplies` ici pour cette classe. Aussi en mode modification
    // tant que la classe reste modifiable (`editSession.canChangeClass`,
    // niveau 1) — correctif D102 : `CharacterEditHydrator`/
    // `CharacterEditPlanner`/`CharacterEditRepository` pré-remplissent et
    // persistent désormais `expertiseSkillChoices`/
    // `expertiseThievesToolsSubstitution` au même titre que la classe
    // elle-même. Le détour niveau 1 résout LUI-MÊME l'Expertise Groupe C
    // (ticket Project #7 PR 5/6, `ClassChoiceStepScreen._submit`) — ne pas
    // la recalculer ici pour ce cas, elle serait de toute façon toujours
    // vide à ce stade (compétences pas encore écrites).
    if (classOption.id == _roublardClassId &&
        (editSession == null || editSession.canChangeClass)) {
      context.push('/characters/new/class-choice');
      return;
    }

    // Ticket Project #7 PR 5/6, Groupe C (Expertise niveau >= 6 du
    // Roublard et/ou niveau >= 3/10 du Barde) : 2ᵉ écran de continuation de
    // cette étape, APRÈS les choix de compétences ci-dessus (même
    // dépendance que l'Expertise niveau 1, le pool de compétences
    // candidates n'existe pas encore avant). Sauté si aucun déclenchement
    // concerné (quota nul).
    final classCatalog = await ref.read(classCatalogProvider.future);
    final allProficientSkillNames = SkillProficiencyResolver.resolveNames(
      classSkillNames: _selectedClassSkills,
      backgroundSkillNames: backgroundOption.skillProficiencies,
      raceSkillNames: [
        ..._selectedRaceSkills,
        ...(raceOption?.skillProficiencies ?? const <String>[]),
      ],
    );
    final draft = ref.read(characterCreationDraftControllerProvider);
    final expertisePlan = ExpertiseCreationPlanner.plan(
      draft: draft,
      classCatalog: classCatalog,
      allProficientSkillNames: allProficientSkillNames,
    );
    if (!mounted) return;
    if (expertisePlan.quota > 0) {
      context.push('/characters/new/step-5/expertise');
      return;
    }

    final spellsStepApplies =
        SpellcastingRules.isSpellcastingClass(classOption.name) &&
        (editSession?.canEditSpells ?? true);
    final nextStepRoute = spellsStepApplies
        ? '/characters/new/step-6'
        : editSession != null
        ? '/characters/new/step-8'
        : '/characters/new/step-7';
    context.push(nextStepRoute);
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(skillsAndToolsStepDataProvider);

    return Scaffold(
      body: dataAsync.when(
        data: _buildContent,
        loading: () => Column(
          children: [
            _MinimalHeader(
              onBack: _goBack,
              onHelp: () =>
                  showStepHelpSheet(context, CreationStepHelp.skillsAndTools),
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
            _MinimalHeader(
              onBack: _goBack,
              onHelp: () =>
                  showStepHelpSheet(context, CreationStepHelp.skillsAndTools),
            ),
            Expanded(
              child: CreationStatusBody(
                body: _ErrorState(
                  message: error is CharacterCreationFailure
                      ? error.localized(context)
                      : 'Impossible de charger les compétences et outils '
                            'disponibles. Réessayez.',
                  // Invalide les 4 providers *feuilles* plutôt que le seul
                  // `skillsAndToolsStepDataProvider` : bug corrigé en écrivant
                  // les tests de cet écran (reproduit isolément avec un
                  // ProviderContainer avant correction) — invalider seulement
                  // le provider combiné ne force PAS un nouvel appel réseau
                  // sur celui des 4 catalogues qui a échoué, puisque ce
                  // catalogue reste caché dans son état d'erreur (retry
                  // automatique désactivé via `_noRetry`, voir
                  // `providers/character_creation_providers.dart`) : le
                  // combiné se contente de relire ce même Future déjà résolu
                  // en erreur, sans jamais rappeler
                  // `fetchClassCatalog`/`fetchBackgroundCatalog`/
                  // `fetchToolCatalog`/`fetchLanguageCatalog`. Invalider les
                  // feuilles fonctionne : Riverpod recalcule alors bien tout
                  // provider qui les regarde (`ref.watch`), y compris ce
                  // provider combiné.
                  onRetry: () {
                    ref.invalidate(classCatalogProvider);
                    ref.invalidate(backgroundCatalogProvider);
                    ref.invalidate(toolCatalogProvider);
                    ref.invalidate(languageCatalogProvider);
                  },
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

  Widget _buildContent(SkillsAndToolsStepData data) {
    final classOption = data.classOption;
    final backgroundOption = data.backgroundOption;
    // Mode modification : les 2 sections "(RACE)" restent masquées, quelle
    // que soit la race du personnage édité — `CharacterEditHydrator`/
    // `CharacterEditPlanner` (hors périmètre de cette tâche, voir leur
    // documentation) ne connaissent pas `draft.raceSkillChoices`/
    // `raceToolChoices` : un choix fait ici en mode modification ne serait
    // jamais ni pré-rempli (la ré-ouverture de l'assistant repartirait
    // toujours d'une sélection vide) ni persisté par "Enregistrer" (silence
    // trompeur pour le joueur). `raceOption` est donc traité comme `null`
    // en mode modification (même effet que `isRace...SectionVisible` sur une
    // race personnalisée) plutôt que de risquer d'exposer une section
    // interactive dont la saisie serait perdue — même rationale que le gap
    // déjà assumé pour le changement de race en mode modification (voir le
    // rapport de la tâche "lignée").
    final isEditMode = ref.read(characterEditSessionControllerProvider) != null;
    final raceOption = isEditMode ? null : data.raceOption;

    final showClassTools =
        SkillsAndToolsStepSelection.isClassToolSectionVisible(classOption);
    final showBackgroundTools =
        SkillsAndToolsStepSelection.isBackgroundToolSectionVisible(
          backgroundOption,
        );
    final showLanguages = SkillsAndToolsStepSelection.isLanguageSectionVisible(
      backgroundOption,
    );
    final showRaceSkills =
        SkillsAndToolsStepSelection.isRaceSkillSectionVisible(raceOption);
    final showRaceTools = SkillsAndToolsStepSelection.isRaceToolSectionVisible(
      raceOption,
    );

    final canProceed = SkillsAndToolsStepSelection.canProceed(
      classOption: classOption,
      backgroundOption: backgroundOption,
      selectedClassSkills: _selectedClassSkills,
      selectedClassTools: _selectedClassTools,
      selectedBackgroundLanguages: _selectedBackgroundLanguages,
      raceOption: raceOption,
      selectedRaceSkills: _selectedRaceSkills,
      selectedRaceTools: _selectedRaceTools,
    );

    return Column(
      children: [
        _Header(
          onBack: _goBack,
          currentStep: 7,
          totalSteps: _totalSteps,
          onHelp: () =>
              showStepHelpSheet(context, CreationStepHelp.skillsAndTools),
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
              items: [
                // Section 1 : "COMPÉTENCES DE CLASSE" — toujours
                // affichée.
                _SectionHeader(
                  title: 'COMPÉTENCES DE CLASSE',
                  badge:
                      '${_selectedClassSkills.length} / '
                      '${classOption.skillChoices.count} choisies',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (
                  var i = 0;
                  i < classOption.skillChoices.choices.length;
                  i++
                ) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.xs),
                  _skillTile(
                    classOption.skillChoices.choices[i],
                    classOption.skillChoices.count,
                  ),
                ],

                // Section 2 : "OUTILS (CLASSE)" — si applicable.
                if (showClassTools) ...[
                  const SizedBox(height: AppSpacing.md),
                  ..._classToolSection(classOption, data),
                ],

                // Section 3 : "OUTILS (HISTORIQUE)" — si applicable,
                // jamais interactive.
                if (showBackgroundTools) ...[
                  const SizedBox(height: AppSpacing.md),
                  const _SectionHeader(title: 'OUTILS (HISTORIQUE)'),
                  const SizedBox(height: AppSpacing.sm),
                  for (
                    var i = 0;
                    i < backgroundOption.toolOrLanguageGrantedTools.length;
                    i++
                  ) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    CheckableOptionTile(
                      title: backgroundOption.toolOrLanguageGrantedTools[i],
                      checked: true,
                      enabled: false,
                    ),
                  ],
                ],

                // Section 4 : "LANGUES (HISTORIQUE)" — si applicable.
                if (showLanguages) ...[
                  const SizedBox(height: AppSpacing.md),
                  ..._languageSection(backgroundOption, data),
                ],

                // Section 5 : "COMPÉTENCES (RACE)" — si applicable
                // (choix interactif et/ou octroi automatique, voir
                // `SkillsAndToolsStepSelection.isRaceSkillSectionVisible`).
                if (showRaceSkills) ...[
                  const SizedBox(height: AppSpacing.md),
                  ..._raceSkillSection(raceOption!),
                ],

                // Section 6 : "OUTILS (RACE)" — si applicable.
                if (showRaceTools) ...[
                  const SizedBox(height: AppSpacing.md),
                  ..._raceToolSection(raceOption!),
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
                            label: 'Suivant',
                            onPressed: canProceed
                                ? () => _submit(
                                    classOption,
                                    backgroundOption,
                                    raceOption,
                                  )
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

  Widget _skillTile(String skill, int quota) {
    final isSelected = _selectedClassSkills.contains(skill);
    return CheckableOptionTile(
      title: skill,
      trailingLabel: SkillAbilityMapping.abbreviationFor(skill),
      checked: isSelected,
      enabled: !SkillsAndToolsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: _selectedClassSkills.length,
        quota: quota,
      ),
      onTap: () => _toggleClassSkill(skill, quota),
    );
  }

  /// Section 2 "OUTILS (CLASSE)" : soit un vrai choix interactif
  /// (`classOption.toolChoice` non `null`, candidats filtrés par catégorie
  /// dans `data.toolCatalog`), soit un octroi automatique non interactif
  /// (`classOption.grantedToolNames`) — voir le commentaire de classe de
  /// `ClassOption` pour le rationale des deux formes partageant la même
  /// section. Les deux sont mutuellement exclusives (voir
  /// `ClassRowMapper.parseToolChoice`/`parseGrantedToolNames`).
  List<Widget> _classToolSection(
    ClassOption classOption,
    SkillsAndToolsStepData data,
  ) {
    final toolChoice = classOption.toolChoice;
    if (toolChoice != null) {
      final candidates = data.toolCatalog.tools
          .where((tool) => toolChoice.categories.contains(tool.category))
          .map((tool) => tool.name)
          .toList();
      return [
        _SectionHeader(
          title: 'OUTILS (CLASSE)',
          badge: '${_selectedClassTools.length} / ${toolChoice.count} choisies',
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < candidates.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          _toolTile(candidates[i], toolChoice.count),
        ],
      ];
    }

    return [
      const _SectionHeader(title: 'OUTILS (CLASSE)'),
      const SizedBox(height: AppSpacing.sm),
      for (var i = 0; i < classOption.grantedToolNames.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xs),
        CheckableOptionTile(
          title: classOption.grantedToolNames[i],
          checked: true,
          enabled: false,
        ),
      ],
    ];
  }

  Widget _toolTile(String tool, int quota) {
    final isSelected = _selectedClassTools.contains(tool);
    return CheckableOptionTile(
      title: tool,
      checked: isSelected,
      enabled: !SkillsAndToolsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: _selectedClassTools.length,
        quota: quota,
      ),
      onTap: () => _toggleClassTool(tool, quota),
    );
  }

  List<Widget> _languageSection(
    BackgroundOption backgroundOption,
    SkillsAndToolsStepData data,
  ) {
    final quota = backgroundOption.languageChoiceCount ?? 0;
    // Commun est toujours connue (règle 5e, jamais un choix) : exclue du
    // quota de langues bonus de l'historique, affichée à part en octroi
    // automatique non interactif (`enabled: false, checked: true`, même
    // convention que "Kit d'herboriste" — voir la doc de classe de
    // `CheckableOptionTile`).
    final candidates = data.languageCatalog.languages
        .map((language) => language.name)
        .where((name) => name != LanguageSelectionResolver.commonLanguageName)
        .toList();
    return [
      _SectionHeader(
        title: 'LANGUES (HISTORIQUE)',
        badge: '${_selectedBackgroundLanguages.length} / $quota choisies',
      ),
      const SizedBox(height: AppSpacing.sm),
      const CheckableOptionTile(
        title: LanguageSelectionResolver.commonLanguageName,
        checked: true,
        enabled: false,
      ),
      const SizedBox(height: AppSpacing.xs),
      for (var i = 0; i < candidates.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xs),
        _languageTile(candidates[i], quota),
      ],
    ];
  }

  Widget _languageTile(String language, int quota) {
    final isSelected = _selectedBackgroundLanguages.contains(language);
    return CheckableOptionTile(
      title: language,
      checked: isSelected,
      enabled: !SkillsAndToolsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: _selectedBackgroundLanguages.length,
        quota: quota,
      ),
      onTap: () => _toggleBackgroundLanguage(language, quota),
    );
  }

  /// Section 5 "COMPÉTENCES (RACE)" : un choix interactif
  /// ([RaceOption.skillChoice], candidats déjà résolus en liste plate de
  /// noms par `data/race_row_mapper.dart`), un octroi automatique
  /// ([RaceOption.skillProficiencies], Satyre uniquement — tuiles non
  /// interactives, même convention que "OUTILS (HISTORIQUE)"), ou les deux
  /// dans le même bloc de section (générique, même si aucune des 10 races
  /// actuelles n'a les deux en même temps — voir la consigne d'origine).
  List<Widget> _raceSkillSection(RaceOption raceOption) {
    final skillChoice = raceOption.skillChoice;
    final automaticSkills = raceOption.skillProficiencies;
    return [
      _SectionHeader(
        title: 'COMPÉTENCES (RACE)',
        badge: skillChoice == null
            ? null
            : '${_selectedRaceSkills.length} / ${skillChoice.count} choisies',
      ),
      const SizedBox(height: AppSpacing.sm),
      if (skillChoice != null)
        for (var i = 0; i < skillChoice.choices.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          _raceSkillTile(skillChoice.choices[i], skillChoice.count),
        ],
      if (skillChoice != null && automaticSkills.isNotEmpty)
        const SizedBox(height: AppSpacing.xs),
      for (var i = 0; i < automaticSkills.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xs),
        CheckableOptionTile(
          title: automaticSkills[i],
          checked: true,
          enabled: false,
        ),
      ],
    ];
  }

  Widget _raceSkillTile(String skill, int quota) {
    final isSelected = _selectedRaceSkills.contains(skill);
    return CheckableOptionTile(
      title: skill,
      trailingLabel: SkillAbilityMapping.abbreviationFor(skill),
      checked: isSelected,
      enabled: !SkillsAndToolsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: _selectedRaceSkills.length,
        quota: quota,
      ),
      onTap: () => _toggleRaceSkill(skill, quota),
    );
  }

  /// Section 6 "OUTILS (RACE)" : toujours un choix interactif
  /// ([RaceOption.toolChoice] non `null`, garanti par
  /// [SkillsAndToolsStepSelection.isRaceToolSectionVisible] avant d'appeler
  /// cette méthode) — aucune race n'octroie d'outil automatiquement à ce
  /// jour, contrairement aux compétences (voir [_raceSkillSection]).
  List<Widget> _raceToolSection(RaceOption raceOption) {
    final toolChoice = raceOption.toolChoice!;
    return [
      _SectionHeader(
        title: 'OUTILS (RACE)',
        badge: '${_selectedRaceTools.length} / ${toolChoice.count} choisies',
      ),
      const SizedBox(height: AppSpacing.sm),
      for (var i = 0; i < toolChoice.choices.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xs),
        _raceToolTile(toolChoice.choices[i], toolChoice.count),
      ],
    ];
  }

  Widget _raceToolTile(String tool, int quota) {
    final isSelected = _selectedRaceTools.contains(tool);
    return CheckableOptionTile(
      title: tool,
      checked: isSelected,
      enabled: !SkillsAndToolsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: _selectedRaceTools.length,
        quota: quota,
      ),
      onTap: () => _toggleRaceTool(tool, quota),
    );
  }
}

/// Titre de section ("COMPÉTENCES DE CLASSE"...) avec un badge de quota
/// optionnel à droite ("2 / 2 choisies", maquette
/// `06_étape_5_compétences_et_outils.png`).
///
/// `font.body` en semi-gras plutôt que `font.display` : ce n'est ni un titre
/// d'écran, ni un titre de carte, ni un libellé de bouton/navigation (les
/// seuls usages prescrits pour `font.display`,
/// `docs/cahier-des-charges/10-design-system.md` section 2) — c'est un
/// sous-titre de section à l'intérieur d'un écran, choix technique du
/// sous-agent `dev-flutter` à valider par l'agent `direction-artistique`.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.badge});

  final String title;

  /// `null` pour les sections sans quota (octroi automatique, ex. "OUTILS
  /// (HISTORIQUE)").
  final String? badge;

  @override
  Widget build(BuildContext context) {
    // `Wrap` : à grande taille de police, le badge passe sous le titre au
    // lieu de déborder (D192).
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
        if (badge != null) _QuotaBadge(text: badge!),
      ],
    );
  }
}

/// Badge "X / Y choisies" à droite d'un [_SectionHeader], fond clair et
/// bordure fine (maquette `06_étape_5_compétences_et_outils.png`).
class _QuotaBadge extends StatelessWidget {
  const _QuotaBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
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
        text,
        style: AppTypography.body(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Bandeau bois plein en tête d'écran, avec le titre d'étape et la barre de
/// progression — copié depuis `equipment_step_screen.dart`/
/// `summary_step_screen.dart` (voir la documentation de classe de
/// [SkillsAndToolsStepScreen]).
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
    required this.onHelp,
  });

  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;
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
                    // `Wrap` : à grande taille de police, « Étape N / M » passe sous le titre
                    // au lieu de déborder.
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          '7. Compétences',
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

/// Bandeau bois minimal (retour + "CRÉATION" uniquement), affiché pendant le
/// chargement/l'erreur — copie exacte du pattern des étapes 6/7/9.
class _MinimalHeader extends StatelessWidget {
  const _MinimalHeader({required this.onBack, required this.onHelp});

  final VoidCallback onBack;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        bottom: false,
        child: Padding(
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
