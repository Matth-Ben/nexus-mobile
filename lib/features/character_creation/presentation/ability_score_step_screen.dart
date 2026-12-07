import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/accent_icon_badge.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/segmented_toggle.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../../../core/widgets/stepper_counter.dart';
import '../domain/ability_score_definitions.dart';
import '../domain/ability_score_method.dart';
import '../domain/ability_score_modifier_calculator.dart';
import '../domain/ability_score_rules.dart';
import '../domain/character_creation_failure.dart';
import '../domain/creation_step_help.dart';
import '../domain/direct_creation_asi_calculator.dart';
import '../domain/race_catalog.dart';
import '../domain/race_summary_formatter.dart';
import '../domain/racial_bonus_choice.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'providers/character_edit_session_provider.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/racial_bonus_choice_card.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Étape 5/10 de l'assistant de création de personnage : scores de
/// caractéristiques (`docs/cahier-des-charges/04-fonctionnalites-app-mobile.md`
/// section 3 point 4, maquette `05_étape_4_caractéristiques.png`).
///
/// Contrairement aux étapes 1 à 3 (choix simples dans une liste), cette
/// étape porte de la vraie logique de règles D&D 5e — voir
/// `domain/ability_score_rules.dart` pour le détail des 3 méthodes
/// (Tableau standard/Achat par points/Dés) et
/// `domain/ability_score_modifier_calculator.dart` pour le calcul du
/// modificateur affiché (bonus racial/sous-racial inclus).
///
/// Un jeu de 6 scores est toujours valide quelle que soit la méthode : seule
/// la répartition des bonus raciaux au choix bloque "Suivant" tant qu'elle
/// est incomplète (`domain/racial_bonus_choice.dart`) — en édition 2014 :
/// Demi-elfe/Forgelier (`choice_others`) ou une race à bonus flexibles
/// (`choice_flexible`) ; en édition 2024 : TOUTE race, systématiquement un
/// choix libre +2/+1 ou +1/+1/+1 (voir [_AbilityScoreStepScreenState
/// ._racialChoiceSpec]) puisque RAW 2024 l'espèce ne donne plus de bonus de
/// caractéristique (celui-ci vient de l'historique, non modélisé à cette
/// étape) — chantier "différenciation 2014/2024 pour les races"
/// (24/10/2026).
///
/// En-tête bois plein dupliqué depuis `background_step_screen.dart`
/// (`_Header` ci-dessous) — même principe que les étapes précédentes, pour
/// ne pas coupler les étapes entre elles.
class AbilityScoreStepScreen extends ConsumerStatefulWidget {
  const AbilityScoreStepScreen({super.key});

  @override
  ConsumerState<AbilityScoreStepScreen> createState() =>
      _AbilityScoreStepScreenState();
}

class _AbilityScoreStepScreenState
    extends ConsumerState<AbilityScoreStepScreen> {
  static const int _totalSteps = 11;

  late AbilityScoreMethod _method;
  late Map<String, int> _scores;
  int? _raceId;
  int? _subraceId;

  /// Édition du brouillon (`CharacterCreationDraft.edition`), lue une seule
  /// fois comme [_raceId]/[_subraceId] : immuable pendant cette étape (fixée
  /// à `EditionStepScreen`, TOUTE PREMIÈRE étape de l'assistant, bien avant
  /// celle-ci). Pilote [_racialChoiceSpec] : en 2014, le bonus racial
  /// fixe (`RaceOption.abilityBonuses`/`SubraceOption.abilityBonuses`) est
  /// appliqué automatiquement (comportement déjà en place pour les races à
  /// bonus purement fixe) ; en 2024, l'espèce ne donne RAW plus aucun bonus
  /// de caractéristique (celui-ci vient de l'historique, non modélisé à cette
  /// étape) — modélisé ici par un choix libre systématique (+2/+1 ou
  /// +1/+1/+1), qui ignore tout bonus racial fixe éventuellement présent en
  /// base (chantier "différenciation 2014/2024 pour les races", 24/10/2026).
  late String _edition;

  /// Bonus raciaux au choix répartis sur cette étape (voir
  /// `domain/racial_bonus_choice.dart`), vide si la race n'en a pas.
  late Map<String, int> _racialChoices;

  /// Mode modification (décision utilisateur du 2026-09-25) : les 6 scores
  /// FINAUX se saisissent librement (1 à 30), sans méthode de génération ni
  /// bonus racial ajouté — ils incluent déjà race et améliorations.
  CharacterEditSession? _editSession;

  static const int _minFinalScore = 1;
  static const int _maxFinalScore = 30;

  @override
  void initState() {
    super.initState();
    _editSession = ref.read(characterEditSessionControllerProvider);
    // Réhydrate la sélection depuis le brouillon déjà en mémoire (retour en
    // arrière depuis une étape suivante) — même rationale que
    // `RaceStepScreen`/`ClassStepScreen`/`BackgroundStepScreen`. Si le
    // brouillon n'a encore ni méthode ni scores (première visite), repart
    // sur la méthode "Tableau standard" avec son assignation par défaut.
    final draft = ref.read(characterCreationDraftControllerProvider);
    _raceId = draft.raceId;
    _subraceId = draft.subraceId;
    _edition = draft.edition;
    _racialChoices = draft.racialBonusChoices;
    final draftMethod = draft.abilityScoreMethod;
    final draftScores = draft.abilityScores;
    if (_editSession != null && draftScores != null) {
      _method = AbilityScoreMethod.standardArray;
      _scores = Map.of(draftScores);
    } else if (draftMethod != null && draftScores != null) {
      _method = draftMethod;
      _scores = draftScores;
    } else {
      _method = AbilityScoreMethod.standardArray;
      _scores = AbilityScoreRules.defaultScoresFor(_method);
    }
  }

  /// Change de méthode et repart sur une base cohérente avec elle plutôt
  /// que de conserver les scores de l'ancienne méthode (ex. un score de 18
  /// obtenu aux dés n'est pas atteignable au Tableau standard, qui plafonne
  /// à 15) — voir `AbilityScoreRules.defaultScoresFor`.
  void _selectMethod(AbilityScoreMethod method) {
    if (method == _method) return;
    setState(() {
      _method = method;
      _scores = AbilityScoreRules.defaultScoresFor(method);
    });
  }

  /// Relance les 6 dés (méthode "Dés" uniquement), et réinitialise
  /// l'assignation aux caractéristiques.
  void _rerollDice() {
    setState(() {
      _scores = AbilityScoreRules.rollDiceScores();
    });
  }

  bool _canIncrement(String key) {
    if (_editSession != null) return _scores[key]! < _maxFinalScore;
    return switch (_method) {
      AbilityScoreMethod.standardArray ||
      AbilityScoreMethod.diceRoll => AbilityScoreRules.canSwapUp(_scores, key),
      AbilityScoreMethod.pointBuy => AbilityScoreRules.canIncrementPointBuy(
        _scores,
        key,
      ),
    };
  }

  bool _canDecrement(String key) {
    if (_editSession != null) return _scores[key]! > _minFinalScore;
    return switch (_method) {
      AbilityScoreMethod.standardArray || AbilityScoreMethod.diceRoll =>
        AbilityScoreRules.canSwapDown(_scores, key),
      AbilityScoreMethod.pointBuy => AbilityScoreRules.canDecrementPointBuy(
        _scores,
        key,
      ),
    };
  }

  void _increment(String key) {
    if (_editSession != null) {
      setState(() => _scores = {..._scores, key: _scores[key]! + 1});
      return;
    }
    setState(() {
      _scores = switch (_method) {
        AbilityScoreMethod.standardArray ||
        AbilityScoreMethod.diceRoll => AbilityScoreRules.swapUp(_scores, key),
        AbilityScoreMethod.pointBuy => AbilityScoreRules.incrementPointBuy(
          _scores,
          key,
        ),
      };
    });
  }

  void _decrement(String key) {
    if (_editSession != null) {
      setState(() => _scores = {..._scores, key: _scores[key]! - 1});
      return;
    }
    setState(() {
      _scores = switch (_method) {
        AbilityScoreMethod.standardArray ||
        AbilityScoreMethod.diceRoll => AbilityScoreRules.swapDown(_scores, key),
        AbilityScoreMethod.pointBuy => AbilityScoreRules.decrementPointBuy(
          _scores,
          key,
        ),
      };
    });
  }

  /// Toujours poussée depuis `/characters/new/step-3` (étape 3 "Historique")
  /// via `context.push` : `pop()` suffit, même rationale que
  /// `BackgroundStepScreen._goBack`.
  void _goBack() => context.pop();

  /// Met à jour le brouillon en mémoire et passe à l'étape suivante — aucun
  /// appel réseau ici, même rationale que les étapes précédentes. Toujours
  /// actif : pas de validation bloquante sur cette étape (voir la
  /// documentation de la classe).
  ///
  /// Ticket Project #7 PR 3/6 : en création (jamais en modification, même
  /// garde que `/characters/new/level`), passe par le nouvel écran "Dons &
  /// augmentations" (`/characters/new/asi`, second écran de CETTE étape —
  /// ne fait pas avancer `_currentStep`, voir la doc de classe d'
  /// `AsiStepScreen`) dès que le build a au moins un seuil ASI atteint
  /// (`DirectCreationAsiCalculator.totalAsiCountForLevels`, RAW doc section
  /// 4) ; direction `/characters/new/step-5` inchangée sinon, y compris
  /// pour tout personnage mono-classe de niveau 1 (section 8 de la spec
  /// visuelle). Calculé depuis les seuls niveaux déjà connus du brouillon
  /// (pas le catalogue de classes) pour que cette décision reste sans appel
  /// réseau.
  void _submit() {
    final controller = ref.read(
      characterCreationDraftControllerProvider.notifier,
    );
    if (_editSession != null) {
      controller.setFinalAbilityScores(_scores);
      context.push('/characters/new/step-5');
      return;
    }

    controller.setAbilityScores(
      method: _method,
      scores: _scores,
      racialBonusChoices: _racialChoices,
    );

    final draft = ref.read(characterCreationDraftControllerProvider);
    final classLevels = [
      draft.primaryClassLevel,
      for (final entry in draft.additionalClasses) entry.level,
    ];
    final hasAsi =
        DirectCreationAsiCalculator.totalAsiCountForLevels(classLevels) > 0;
    context.push(hasAsi ? '/characters/new/asi' : '/characters/new/step-5');
  }

  /// Bonus raciaux à répartir pour la race/sous-race du brouillon, `null` si
  /// aucun (ou en mode modification, où les scores sont déjà finaux).
  ///
  /// En édition 2024, toujours un choix libre (+2/+1 ou +1/+1/+1,
  /// [FlexibleRacialBonusSpec]) quelle que soit la race : RAW 2024, l'espèce
  /// ne donne plus de bonus de caractéristique (celui-ci vient de
  /// l'historique, non modélisé à cette étape) — tout bonus racial fixe
  /// éventuellement présent en base (`RaceOption.abilityBonuses`) est alors
  /// ignoré, voir [_edition]. En édition 2014, comportement inchangé :
  /// [RacialBonusChoiceSpec.from] ne renvoie un choix que pour les races qui
  /// en ont RAW un (`choice_others`/`choice_flexible`), un bonus purement
  /// fixe (la grande majorité) est appliqué automatiquement sans passer par
  /// ici (voir [AbilityScoreModifierCalculator.racialBonusFor], utilisé
  /// directement dans `_buildContent`).
  RacialBonusChoiceSpec? _racialChoiceSpec(RaceCatalog catalog) {
    if (_editSession != null) return null;
    if (_edition == '2024') {
      return const FlexibleRacialBonusSpec();
    }
    if (_raceId == null) return null;
    Map<String, dynamic>? raceBonuses;
    for (final race in catalog.races) {
      if (race.id == _raceId) raceBonuses = race.abilityBonuses;
    }
    Map<String, dynamic>? subraceBonuses;
    for (final subrace in catalog.subraces) {
      if (subrace.id == _subraceId) subraceBonuses = subrace.abilityBonuses;
    }
    return RacialBonusChoiceSpec.from(
      raceBonuses: raceBonuses,
      subraceBonuses: subraceBonuses,
    );
  }

  /// Bonus racial fixe à ajouter au modificateur affiché (voir
  /// `_buildContent`) — `0` en édition 2024 (voir [_racialChoiceSpec]), sinon
  /// [AbilityScoreModifierCalculator.racialBonusFor] comme avant ce
  /// chantier.
  int _fixedRacialBonusFor(String abilityKey, RaceCatalog catalog) {
    if (_edition == '2024') return 0;
    return AbilityScoreModifierCalculator.racialBonusFor(
      abilityKey: abilityKey,
      catalog: catalog,
      raceId: _raceId,
      subraceId: _subraceId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(raceCatalogProvider);

    return Scaffold(
      body: catalogAsync.when(
        data: _buildContent,
        loading: () => Column(
          children: [
            _MinimalHeader(
              onBack: _goBack,
              onHelp: () =>
                  showStepHelpSheet(context, CreationStepHelp.abilityScore),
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
                  showStepHelpSheet(context, CreationStepHelp.abilityScore),
            ),
            Expanded(
              child: CreationStatusBody(
                body: _ErrorState(
                  message: error is CharacterCreationFailure
                      ? error.localized(context)
                      : 'Impossible de charger les bonus raciaux. Réessayez.',
                  onRetry: () => ref.invalidate(raceCatalogProvider),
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

  /// Bonus raciaux (race + sous-race) de [raceId]/[subraceId], formatés.
  static String _racialBonusesLabel(
    RaceCatalog catalog,
    int? raceId,
    int? subraceId,
  ) {
    final parts = [
      for (final race in catalog.races)
        if (race.id == raceId)
          RaceSummaryFormatter.formatAbilityBonuses(race.abilityBonuses),
      for (final subrace in catalog.subraces)
        if (subrace.id == subraceId)
          RaceSummaryFormatter.formatAbilityBonuses(subrace.abilityBonuses),
    ].where((part) => part.isNotEmpty);
    return parts.isEmpty ? 'aucun' : parts.join(', ');
  }

  Widget _buildEditIntro(RaceCatalog catalog) {
    final original = _editSession!.originalDraft;
    final raceChanged =
        original.raceId != _raceId || original.subraceId != _subraceId;
    final before = _racialBonusesLabel(
      catalog,
      original.raceId,
      original.subraceId,
    );
    final after = _racialBonusesLabel(catalog, _raceId, _subraceId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoBanner(
          message:
              'Scores finaux : bonus de race et améliorations déjà inclus. '
              'Ajuste-les librement (1 à 30).',
          icon: Icons.edit_outlined,
        ),
        if (raceChanged) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Race modifiée — reporte toi-même la différence de bonus :\n'
            'avant : $before\n'
            'maintenant : $after',
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildContent(RaceCatalog catalog) {
    final racialChoiceSpec = _racialChoiceSpec(catalog);
    final racialChoicesComplete =
        racialChoiceSpec?.isComplete(_racialChoices) ?? true;
    return Column(
      children: [
        _Header(
          onBack: _goBack,
          currentStep: 6,
          totalSteps: _totalSteps,
          onHelp: () =>
              showStepHelpSheet(context, CreationStepHelp.abilityScore),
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
                  child: _editSession != null
                      ? _buildEditIntro(catalog)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SegmentedToggle<AbilityScoreMethod>(
                              options: const [
                                SegmentedToggleOption(
                                  value: AbilityScoreMethod.standardArray,
                                  label: 'Tableau',
                                ),
                                SegmentedToggleOption(
                                  value: AbilityScoreMethod.pointBuy,
                                  label: 'Points',
                                ),
                                SegmentedToggleOption(
                                  value: AbilityScoreMethod.diceRoll,
                                  label: 'Dés',
                                ),
                              ],
                              value: _method,
                              onChanged: _selectMethod,
                            ),
                            if (_method == AbilityScoreMethod.pointBuy) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Points restants : '
                                '${AbilityScoreRules.pointBuyRemaining(_scores)}'
                                '/${AbilityScoreRules.pointBuyBudget}',
                                style: AppTypography.body(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            if (_method == AbilityScoreMethod.diceRoll) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  onPressed: _rerollDice,
                                  child: Text(
                                    'Relancer les dés',
                                    style: AppTypography.body(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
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
                for (var i = 0; i < abilityScoreDefinitions.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  _AbilityRow(
                    definition: abilityScoreDefinitions[i],
                    score: _scores[abilityScoreDefinitions[i].key]!,
                    modifier: _editSession != null
                        ? AbilityScoreRules.abilityModifier(
                            _scores[abilityScoreDefinitions[i].key]!,
                          )
                        : AbilityScoreModifierCalculator.modifierFor(
                            baseScore: _scores[abilityScoreDefinitions[i].key]!,
                            racialBonus:
                                _fixedRacialBonusFor(
                                  abilityScoreDefinitions[i].key,
                                  catalog,
                                ) +
                                (_racialChoices[abilityScoreDefinitions[i]
                                        .key] ??
                                    0),
                          ),
                    canIncrement: _canIncrement(abilityScoreDefinitions[i].key),
                    canDecrement: _canDecrement(abilityScoreDefinitions[i].key),
                    onIncrement: () =>
                        _increment(abilityScoreDefinitions[i].key),
                    onDecrement: () =>
                        _decrement(abilityScoreDefinitions[i].key),
                  ),
                ],
                if (racialChoiceSpec != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  RacialBonusChoiceCard(
                    spec: racialChoiceSpec,
                    choices: _racialChoices,
                    onChanged: (choices) =>
                        setState(() => _racialChoices = choices),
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
                            label: 'Suivant',
                            // Bloqué tant que les bonus raciaux au choix
                            // ne sont pas entièrement répartis.
                            onPressed: racialChoicesComplete ? _submit : null,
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

/// Une ligne de caractéristique : badge coloré, nom + modificateur, compteur
/// +/- (maquette `05_étape_4_caractéristiques.png`).
class _AbilityRow extends StatelessWidget {
  const _AbilityRow({
    required this.definition,
    required this.score,
    required this.modifier,
    required this.canIncrement,
    required this.canDecrement,
    required this.onIncrement,
    required this.onDecrement,
  });

  final AbilityScoreDefinition definition;
  final int score;
  final int modifier;
  final bool canIncrement;
  final bool canDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final modifierText = modifier >= 0 ? '+$modifier' : '$modifier';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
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
                  'Modificateur $modifierText',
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
            value: score,
            onIncrement: canIncrement ? onIncrement : null,
            onDecrement: canDecrement ? onDecrement : null,
          ),
        ],
      ),
    );
  }
}

/// Bandeau bois plein en tête d'écran, avec le titre d'étape et la barre de
/// progression — copié depuis `equipment_step_screen.dart`/
/// `summary_step_screen.dart` (voir la documentation de classe de
/// [AbilityScoreStepScreen]).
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
                          '6. Caractéristiques',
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
