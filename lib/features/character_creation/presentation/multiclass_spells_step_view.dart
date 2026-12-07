import 'dart:math' as math;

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
import '../../../core/widgets/selectable_option_tile.dart';
import '../../../core/widgets/spell_level_tab_selector.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../../characters/domain/invocations_known_progression.dart';
import '../../characters/domain/warlock_pact.dart';
import '../../characters/domain/warlock_pact_rewards.dart';
import '../domain/character_creation_draft.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_spell_selection.dart';
import '../domain/creation_step_help.dart';
import '../domain/multiclass_spellcasting_loop_planner.dart';
import '../domain/spell_catalog.dart';
import '../domain/spell_option.dart';
import '../domain/spells_step_selection.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'providers/character_edit_session_provider.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/class_progress_badge.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/spell_option_info_sheet.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Boucle généralisée "Sorts" — ticket Project #7 PR 2/6,
/// `docs/spec-creation-niveau-n.md` sections 5-6, affichée par
/// `SpellsStepScreen` à la place de son corps historique UNIQUEMENT quand
/// `CharacterCreationDraft.totalLevel > 1` (voir sa doc de classe pour le
/// rationale complet : le corps historique, inchangé, reste seul utilisé
/// pour un personnage mono-classe de niveau 1).
///
/// Une itération par classe lanceuse "non-pacte" du build
/// ([MulticlassSpellcastingLoopPlanner]), PLUS l'Occultiste à part en
/// dernière itération s'il est présent (magie de pacte, RAW doc section
/// 5.1) — voir [ClassProgressBadge] pour le badge de progression affiché
/// dès que plus d'une itération est nécessaire.
///
/// Écriture IMMÉDIATE dans le brouillon à chaque sélection (même convention
/// que `MulticlassChoiceLoopScreen`), "Retour" décrémentant l'index de
/// boucle plutôt que de dépiler la route tant qu'il n'est pas à 0.
///
/// **Point d'ambiguïté signalé** (ni la RAW doc ni la spec visuelle ne le
/// tranchent explicitement, voir le rapport de la tâche qui a introduit ce
/// fichier) : le quota de sorts de niveau >= 1 (RAW doc section 6, un SEUL
/// total par classe) est PARTAGÉ entre tous les onglets de niveau de sort
/// visibles plutôt que réparti un par un — jamais un quota par niveau de
/// sort individuel, qui sur-accorderait des sorts (aucune classe 5e n'a de
/// quota "par niveau de sort", voir la montée de niveau généralisée
/// existante, `features/characters/presentation/level_up_screen.dart
/// ::_SpellSelectionTab.spells`, qui fait déjà ce choix pour la même
/// raison RAW).
class MulticlassSpellsStepView extends ConsumerStatefulWidget {
  const MulticlassSpellsStepView({super.key});

  @override
  ConsumerState<MulticlassSpellsStepView> createState() =>
      _MulticlassSpellsStepViewState();
}

/// Un onglet de l'itération courante : -1 = Pacte, 0 = Mineurs, >= 1 = ce
/// niveau de sort.
typedef _TabValue = int;

const int _pactTab = -1;
const int _cantripTab = 0;

class _MulticlassSpellsStepViewState
    extends ConsumerState<MulticlassSpellsStepView> {
  static const int _totalSteps = 11;
  static const int _currentStep = 8;

  int _itemIndex = 0;
  _TabValue? _activeTab;

  void _goBack() {
    if (_itemIndex > 0) {
      setState(() {
        _itemIndex--;
        _activeTab = null;
      });
      return;
    }
    context.pop();
  }

  /// Ticket Project #7 PR 5/6 : pousse `InvocationsStepScreen`
  /// (`/characters/new/step-6/invocations`) juste APRÈS la résolution du
  /// Pacte quand l'Occultiste du build (s'il y en a un) a un quota
  /// d'invocations strictement positif à son niveau final — dépendance
  /// d'ordre RAW, `docs/regles-choix-classe-avances.md` Groupe B. [warlock]
  /// vient de la MÊME donnée déjà chargée pour cet écran, `null` si aucune
  /// classe du build n'est l'Occultiste.
  void _submit(int itemCount, WarlockSpellcastingLoopItem? warlock) {
    if (_itemIndex + 1 >= itemCount) {
      final invocationQuota = warlock == null
          ? 0
          : (InvocationsKnownProgression.invocationsKnownByLevel[warlock
                    .classLevel] ??
                0);
      if (invocationQuota > 0) {
        context.push('/characters/new/step-6/invocations');
        return;
      }
      context.push(
        ref.read(characterEditSessionControllerProvider) != null
            ? '/characters/new/step-8'
            : '/characters/new/step-7',
      );
      return;
    }
    setState(() {
      _itemIndex++;
      _activeTab = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(multiclassSpellsStepDataProvider);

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
                : 'Impossible de charger les sorts disponibles. Réessayez.',
            onRetry: () => ref.invalidate(multiclassSpellsStepDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _statusBody({required Widget body}) {
    return Column(
      children: [
        _MinimalHeader(onBack: _goBack, onHelp: _showHelp),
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

  void _showHelp() => showStepHelpSheet(context, CreationStepHelp.spells);

  Widget _buildContent(MulticlassSpellsStepData data) {
    final itemCount = data.casters.length + (data.warlock != null ? 1 : 0);

    if (itemCount == 0) {
      // Défensif (voir le rapport de tâche : `SkillsAndToolsStepScreen` ne
      // vérifie aujourd'hui que la classe de DÉPART pour décider de pousser
      // cette étape, pas tout le build — un build multiclasse dont SEULE
      // une classe additionnelle lance des sorts pourrait donc atteindre
      // cet écran sans itération à proposer). Jamais bloquant : "Suivant"
      // actif, même convention que `_ExpertiseBody` ("aucune option
      // disponible").
      return Column(
        children: [
          _MinimalHeader(onBack: _goBack, onHelp: _showHelp),
          Expanded(
            child: SafeArea(
              top: false,
              child: CreationStepBody(
                items: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      "Aucune classe de ce personnage n'a de sort à "
                      'choisir à ce niveau. Tu peux continuer.',
                      style: AppTypography.body(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
                footer: _footer(
                  onGoBack: _goBack,
                  onSubmit: () => _submit(0, null),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final index = _itemIndex >= itemCount ? itemCount - 1 : _itemIndex;
    final isWarlockItem = index >= data.casters.length;
    final progressBadge = itemCount > 1
        ? ClassProgressBadge(
            index: index + 1,
            total: itemCount,
            className: isWarlockItem
                ? 'Occultiste'
                : data.casters[index].item.className,
            classLevel: isWarlockItem
                ? data.warlock!.item.classLevel
                : data.casters[index].item.classLevel,
          )
        : null;

    return isWarlockItem
        ? _WarlockItemView(
            key: ValueKey('warlock-${data.warlock!.item.classId}'),
            entry: data.warlock!,
            progressBadge: progressBadge,
            currentStep: _currentStep,
            totalSteps: _totalSteps,
            activeTab: _activeTab,
            onTabChanged: (tab) => setState(() => _activeTab = tab),
            onGoBack: _goBack,
            onSubmit: () => _submit(itemCount, data.warlock?.item),
            onHelp: _showHelp,
          )
        : _CasterItemView(
            key: ValueKey('caster-${data.casters[index].item.classId}'),
            entry: data.casters[index],
            progressBadge: progressBadge,
            currentStep: _currentStep,
            totalSteps: _totalSteps,
            activeTab: _activeTab,
            onTabChanged: (tab) => setState(() => _activeTab = tab),
            onGoBack: _goBack,
            onSubmit: () => _submit(itemCount, data.warlock?.item),
            onHelp: _showHelp,
          );
  }
}

/// Titre de section ("SORTS MINEURS CONNUS"/"SORTS DE NIVEAU 2 PRÉPARABLES"
/// — RAW doc section 6, spec visuelle section 5-6).
String _sectionTitle({required bool isPrepared, required String levelLabel}) {
  return 'SORTS $levelLabel ${isPrepared ? 'PRÉPARABLES' : 'CONNUS'}';
}

/// Itération pour une classe lanceuse "non-pacte" (lanceur complet/demi-
/// lanceur, y compris le Magicien traité comme "connu" — voir
/// [SpellcastingLoopItem.isPreparedCaster]).
class _CasterItemView extends ConsumerWidget {
  const _CasterItemView({
    required this.entry,
    required this.progressBadge,
    required this.currentStep,
    required this.totalSteps,
    required this.activeTab,
    required this.onTabChanged,
    required this.onGoBack,
    required this.onSubmit,
    required this.onHelp,
    super.key,
  });

  final ({SpellcastingLoopItem item, SpellCatalog catalog}) entry;
  final Widget? progressBadge;
  final int currentStep;
  final int totalSteps;
  final _TabValue? activeTab;
  final ValueChanged<_TabValue> onTabChanged;
  final VoidCallback onGoBack;
  final VoidCallback onSubmit;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = entry.item;
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selection =
        draft.multiclassSpellSelections[item.classId] ??
        const ClassSpellSelection();

    final showCantripTab = item.cantripQuota > 0;
    final levelTabs = item.spellQuota > 0
        ? [for (var lvl = 1; lvl <= item.maxCastableSpellLevel; lvl++) lvl]
        : const <int>[];
    final tabs = [if (showCantripTab) _cantripTab, ...levelTabs];
    final resolvedTab = (activeTab != null && tabs.contains(activeTab))
        ? activeTab!
        : (tabs.isEmpty ? _cantripTab : tabs.first);

    void write(ClassSpellSelection next) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setMulticlassSpellSelection(
            classId: item.classId,
            cantrips: next.cantrips,
            spells: next.spells,
          );
    }

    final cantrips = entry.catalog.spells
        .where((spell) => spell.level == 0)
        .toList();
    final leveledSpells = entry.catalog.spells
        .where(
          (spell) =>
              spell.level >= 1 && spell.level <= item.maxCastableSpellLevel,
        )
        .toList();

    // Quotas plafonnés au nombre de candidats réellement disponibles — même
    // garde-fou que la montée de niveau généralisée (`level_up_screen.dart
    // ::_buildSpellSelectionStep`) : le contenu peuplé ne couvre aujourd'hui
    // que le socle MVP (niveaux 1-3/4, voir `domain/spell_option.dart`), un
    // quota RAW jamais atteignable bloquerait "Suivant" indéfiniment sinon.
    final cantripQuota = math.min(item.cantripQuota, cantrips.length);
    final spellQuota = math.min(item.spellQuota, leveledSpells.length);

    final canProceed = SpellsStepSelection.canProceed(
      cantripQuota: cantripQuota,
      selectedCantrips: selection.cantrips,
      levelOneSpellQuota: spellQuota,
      selectedLevelOneSpells: selection.spells,
    );

    return Column(
      children: [
        _Header(
          title: '${item.className} (niveau ${item.classLevel})',
          currentStep: currentStep,
          totalSteps: totalSteps,
          onBack: onGoBack,
          onHelp: onHelp,
          progressBadge: progressBadge,
          tabSelector: tabs.length > 1
              ? SpellLevelTabSelector<_TabValue>(
                  options: [
                    for (final tab in tabs)
                      SpellLevelTabOption(
                        value: tab,
                        label: tab == _cantripTab ? 'Mineurs' : 'Niveau $tab',
                      ),
                  ],
                  value: resolvedTab,
                  onChanged: onTabChanged,
                )
              : null,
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
              items: resolvedTab == _cantripTab
                  ? _spellSection(
                      context: context,
                      // Décision du chef de projet (RAW confirmée par
                      // regles-dnd) : les cantrips d'un lanceur "à
                      // préparation" (Clerc/Druide/Paladin/Artificier) sont
                      // connus à demeure, jamais re-choisis chaque jour —
                      // contrairement aux sorts de niveau >= 1 "préparés".
                      // Cet onglet ignore donc TOUJOURS
                      // `item.isPreparedCaster` et affiche "CONNUS",
                      // "PRÉPARABLES" étant réservé aux onglets de niveau
                      // >= 1 d'un lanceur préparé (voir le `_sectionTitle`
                      // ci-dessous).
                      title: _sectionTitle(
                        isPrepared: false,
                        levelLabel: 'MINEURS',
                      ),
                      quota: cantripQuota,
                      selected: selection.cantrips,
                      candidates: cantrips,
                      onToggle: (name, quota) => write(
                        selection.copyWith(
                          cantrips: SpellsStepSelection.toggle(
                            current: selection.cantrips,
                            value: name,
                            quota: quota,
                          ),
                        ),
                      ),
                    )
                  : _spellSection(
                      context: context,
                      title: _sectionTitle(
                        isPrepared: item.isPreparedCaster,
                        levelLabel: 'DE NIVEAU $resolvedTab',
                      ),
                      quota: spellQuota,
                      selected: selection.spells,
                      candidates: leveledSpells
                          .where((spell) => spell.level == resolvedTab)
                          .toList(),
                      onToggle: (name, quota) => write(
                        selection.copyWith(
                          spells: SpellsStepSelection.toggle(
                            current: selection.spells,
                            value: name,
                            quota: quota,
                          ),
                        ),
                      ),
                    ),
              footer: _footer(
                onGoBack: onGoBack,
                onSubmit: canProceed ? onSubmit : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Itération pour l'Occultiste (magie de pacte, toujours à part) — cantrips/
/// sorts "connus" (même mécanisme que [_CasterItemView], jamais
/// "préparables" — l'Occultiste prépare RAW comme un lanceur "connu", voir
/// `core/rules/class_spellcasting_rule.dart`), PLUS un onglet "Pacte" si
/// [SpellcastingLoopItem... WarlockSpellcastingLoopItem.showPactChoice] —
/// réutilise `WarlockPactRewards`/`WarlockPact`, transposition en parchemin
/// du mécanisme déjà construit pour la montée de niveau
/// (`_SpellSelectionTab.pact`, `features/characters
/// /presentation/level_up_screen.dart`).
class _WarlockItemView extends ConsumerWidget {
  const _WarlockItemView({
    required this.entry,
    required this.progressBadge,
    required this.currentStep,
    required this.totalSteps,
    required this.activeTab,
    required this.onTabChanged,
    required this.onGoBack,
    required this.onSubmit,
    required this.onHelp,
    super.key,
  });

  final ({WarlockSpellcastingLoopItem item, SpellCatalog catalog}) entry;
  final Widget? progressBadge;
  final int currentStep;
  final int totalSteps;
  final _TabValue? activeTab;
  final ValueChanged<_TabValue> onTabChanged;
  final VoidCallback onGoBack;
  final VoidCallback onSubmit;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = entry.item;
    final draft = ref.watch(characterCreationDraftControllerProvider);
    final selection =
        draft.multiclassSpellSelections[item.classId] ??
        const ClassSpellSelection();
    final pact = WarlockPact.fromKey(draft.warlockPactKey);

    final showCantripTab = item.cantripQuota > 0;
    final levelTabs = item.spellQuota > 0
        ? [for (var lvl = 1; lvl <= item.maxCastableSpellLevel; lvl++) lvl]
        : const <int>[];
    final tabs = [
      if (showCantripTab) _cantripTab,
      ...levelTabs,
      if (item.showPactChoice) _pactTab,
    ];
    final resolvedTab = (activeTab != null && tabs.contains(activeTab))
        ? activeTab!
        : (tabs.isEmpty ? _pactTab : tabs.first);

    void write(ClassSpellSelection next) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setMulticlassSpellSelection(
            classId: item.classId,
            cantrips: next.cantrips,
            spells: next.spells,
          );
    }

    final cantrips = entry.catalog.spells
        .where((spell) => spell.level == 0)
        .toList();
    final leveledSpells = entry.catalog.spells
        .where(
          (spell) =>
              spell.level >= 1 && spell.level <= item.maxCastableSpellLevel,
        )
        .toList();

    // Même garde-fou que `_CasterItemView` : quotas plafonnés au nombre de
    // candidats réellement disponibles.
    final cantripQuota = math.min(item.cantripQuota, cantrips.length);
    final spellQuota = math.min(item.spellQuota, leveledSpells.length);

    final pactCantripQuota = WarlockPactRewards.cantripQuotaFor(pact);
    final pactCanProceed =
        !item.showPactChoice ||
        (pact != null &&
            (pactCantripQuota == 0 ||
                draft.warlockPactCantrips.length == pactCantripQuota));

    final canProceed =
        SpellsStepSelection.canProceed(
          cantripQuota: cantripQuota,
          selectedCantrips: selection.cantrips,
          levelOneSpellQuota: spellQuota,
          selectedLevelOneSpells: selection.spells,
        ) &&
        pactCanProceed;

    return Column(
      children: [
        _Header(
          title: 'Occultiste (niveau ${item.classLevel})',
          currentStep: currentStep,
          totalSteps: totalSteps,
          onBack: onGoBack,
          onHelp: onHelp,
          progressBadge: progressBadge,
          tabSelector: tabs.length > 1
              ? SpellLevelTabSelector<_TabValue>(
                  options: [
                    for (final tab in tabs)
                      SpellLevelTabOption(
                        value: tab,
                        label: switch (tab) {
                          _cantripTab => 'Mineurs',
                          _pactTab => 'Pacte',
                          _ => 'Niveau $tab',
                        },
                      ),
                  ],
                  value: resolvedTab,
                  onChanged: onTabChanged,
                )
              : null,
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
              items: resolvedTab == _pactTab
                  ? _pactTabItems(context, ref, draft, pact)
                  : resolvedTab == _cantripTab
                  ? _spellSection(
                      context: context,
                      title: 'SORTS MINEURS CONNUS',
                      quota: cantripQuota,
                      selected: selection.cantrips,
                      candidates: cantrips,
                      onToggle: (name, quota) => write(
                        selection.copyWith(
                          cantrips: SpellsStepSelection.toggle(
                            current: selection.cantrips,
                            value: name,
                            quota: quota,
                          ),
                        ),
                      ),
                    )
                  : _spellSection(
                      context: context,
                      title: 'SORTS DE NIVEAU $resolvedTab CONNUS',
                      quota: spellQuota,
                      selected: selection.spells,
                      candidates: leveledSpells
                          .where((spell) => spell.level == resolvedTab)
                          .toList(),
                      onToggle: (name, quota) => write(
                        selection.copyWith(
                          spells: SpellsStepSelection.toggle(
                            current: selection.spells,
                            value: name,
                            quota: quota,
                          ),
                        ),
                      ),
                    ),
              footer: _footer(
                onGoBack: onGoBack,
                onSubmit: canProceed ? onSubmit : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _pactTabItems(
    BuildContext context,
    WidgetRef ref,
    CharacterCreationDraft draft,
    WarlockPact? pact,
  ) {
    void selectPact(WarlockPact value) {
      ref
          .read(characterCreationDraftControllerProvider.notifier)
          .setWarlockPact(value.key);
    }

    final items = <Widget>[
      for (var i = 0; i < WarlockPact.values.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        SelectableOptionTile(
          title: WarlockPact.values[i].label,
          subtitle: WarlockPact.values[i].description,
          selected: pact == WarlockPact.values[i],
          leading: AccentIconBadge(index: i, icon: Icons.menu_book),
          onTap: () => selectPact(WarlockPact.values[i]),
        ),
      ],
    ];

    if (pact == WarlockPact.tome) {
      items.add(const SizedBox(height: AppSpacing.md));
      final candidatesAsync = ref.watch(pactCantripCandidatesProvider);
      items.add(
        candidatesAsync.when(
          data: (candidates) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _spellSection(
              context: context,
              title: 'LIVRE DES OMBRES',
              quota: WarlockPactRewards.tomeCantripCount,
              selected: draft.warlockPactCantrips,
              candidates: candidates,
              onToggle: (name, quota) {
                ref
                    .read(characterCreationDraftControllerProvider.notifier)
                    .setWarlockPactCantrips(
                      SpellsStepSelection.toggle(
                        current: draft.warlockPactCantrips,
                        value: name,
                        quota: quota,
                      ),
                    );
              },
            ),
          ),
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.woodMedium),
            ),
          ),
          error: (error, stackTrace) => Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Impossible de charger les sorts mineurs du Livre des '
              'ombres. Réessaie.',
              style: AppTypography.body(color: AppColors.accentBrick),
            ),
          ),
        ),
      );
    }

    return items;
  }
}

List<Widget> _spellSection({
  required BuildContext context,
  required String title,
  required int quota,
  required List<String> selected,
  required List<SpellOption> candidates,
  required void Function(String name, int quota) onToggle,
}) {
  return [
    _SectionHeader(title: title, badge: '${selected.length} / $quota'),
    const SizedBox(height: AppSpacing.sm),
    for (var i = 0; i < candidates.length; i++) ...[
      if (i > 0) const SizedBox(height: AppSpacing.xs),
      _spellTile(
        context,
        candidates[i],
        index: i,
        selected: selected,
        quota: quota,
        onToggle: onToggle,
      ),
    ],
  ];
}

Widget _spellTile(
  BuildContext context,
  SpellOption spell, {
  required int index,
  required List<String> selected,
  required int quota,
  required void Function(String name, int quota) onToggle,
}) {
  final isSelected = selected.contains(spell.name);
  final tile = CheckableOptionTile(
    title: spell.name,
    subtitle: spell.metaLine,
    leading: AccentIconBadge(index: index, icon: Icons.auto_awesome),
    checked: isSelected,
    enabled: !SpellsStepSelection.isChoiceLocked(
      isSelected: isSelected,
      selectedCount: selected.length,
      quota: quota,
    ),
    onTap: () => onToggle(spell.name, quota),
  );
  return Row(
    children: [
      Expanded(child: tile),
      IconButton(
        tooltip: 'Description de ${spell.name}',
        icon: const Icon(
          Icons.info_outline_rounded,
          color: AppColors.textSecondary,
        ),
        onPressed: () => showSpellOptionInfoSheet(context, spell: spell),
      ),
    ],
  );
}

Widget _footer({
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
        Consumer(
          builder: (context, ref, _) => DraftAutosaveFooter(
            onAbandon: () => abandonCharacterCreation(context, ref),
          ),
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

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onHelp,
    required this.progressBadge,
    required this.tabSelector,
  });

  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final Widget? progressBadge;
  final Widget? tabSelector;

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
                          '8. Sorts — $title',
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
                    if (tabSelector != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      tabSelector!,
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
