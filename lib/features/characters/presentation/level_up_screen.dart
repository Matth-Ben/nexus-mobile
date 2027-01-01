import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/french_text_normalizer.dart';
import '../../../core/widgets/accent_icon_badge.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/checkable_option_tile.dart';
import '../../../core/widgets/feat_tag_badge.dart';
import '../../../core/widgets/gain_row.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/scene_scaffold.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/segmented_toggle.dart';
import '../../../core/widgets/selectable_option_tile.dart';
import '../../../core/widgets/snack_bar_footer.dart';
import '../../../core/widgets/spell_level_tab_selector.dart';
import '../../../core/widgets/stepper_counter.dart';
import '../../character_creation/domain/ability_score_definitions.dart';
import '../domain/feat_tag.dart';
import '../domain/level_up_feat_option.dart';
import '../../character_creation/domain/spell_catalog.dart';
import '../../character_creation/domain/spell_option.dart';
import '../../character_creation/domain/spell_selection_resolver.dart';
import '../../character_creation/domain/spells_step_selection.dart';
import '../../character_creation/presentation/widgets/spell_option_info_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/character_failure.dart';
import '../domain/invocation_selection_rules.dart';
import '../domain/level_up_arcane_shot_option.dart';
import '../domain/level_up_choice_kind.dart';
import '../domain/level_up_choice_options.dart';
import '../domain/level_up_choice_selection.dart';
import '../domain/level_up_continue_option.dart';
import '../domain/level_up_draconic_ancestry_option.dart';
import '../domain/level_up_elemental_discipline_option.dart';
import '../domain/level_up_expertise_option.dart';
import '../domain/level_up_hit_points_calculator.dart';
import '../domain/level_up_infusion_option.dart';
import '../domain/level_up_infusion_swap.dart';
import '../domain/level_up_invocation_option.dart';
import '../domain/level_up_maneuver_option.dart';
import '../domain/level_up_metamagic_option.dart';
import '../domain/level_up_metamagic_swap.dart';
import '../domain/level_up_multiclass_option.dart';
import '../domain/level_up_rune_option.dart';
import '../domain/patron_extended_spells.dart';
import '../domain/signed_modifier_formatter.dart';
import '../domain/spell_slot_change.dart';
import '../domain/warlock_pact.dart';
import '../domain/warlock_pact_rewards.dart';
import 'providers/character_detail_provider.dart';
import 'providers/character_providers.dart';
import 'providers/level_up_provider.dart';
import 'widgets/feat_info_panel.dart';
import 'widgets/level_up_header.dart';
import 'character_failure_l10n.dart';

enum _HpMethod { roll, average }

/// Sous-mode de l'étape "Choix à faire" quand
/// `LevelUpChoiceKind.abilityScoreImprovement` est déclenché (niveaux ASI
/// 4/8/12/16/19) — spec visuelle direction-artistique section 1 :
/// `SegmentedToggle` 2 segments, même registre que [_HpMethod]. Indépendant
/// de `_LevelUpScreenState._abilityAllocations`/`_selectedListOptionId` (le
/// don choisi réutilise ce dernier, voir sa documentation) : basculer d'un
/// mode à l'autre ne doit jamais effacer la sélection de l'autre mode.
enum _AsiMethod { allocate, feat }

/// Onglet actif de la sélection de nouveaux sorts/cantrips connus (étape
/// "Sorts", généralisée à toute montée de niveau qui en apprend — pas
/// seulement le niveau 1 d'une classe multiclassée, voir
/// `domain/spells_known_progression.dart`) — même rôle que `_SpellTab` de
/// `character_creation/presentation/spells_step_screen.dart`, dupliqué ici
/// plutôt que partagé (même rationale que les autres duplicatas de ce
/// dépôt : ne jamais coupler la montée de niveau à l'assistant de création
/// pour un bout de logique/état d'écran spécifique à chacun).
///
/// [pact] : sorts mineurs du Livre des ombres (Pacte du grimoire), à choisir
/// dans le catalogue de TOUTES les classes — voir [WarlockPactRewards].
enum _SpellSelectionTab { cantrip, spells, pact }

enum _LevelUpPhase {
  /// Nouvelle phase (multiclassage), en tête — voir [_buildClassDecision] et
  /// la spec visuelle direction-artistique section 1. Invisible (saut
  /// silencieux vers [announcement]) dès que
  /// `LevelUpStepData.multiclassOptions` est vide, cas de loin le plus
  /// fréquent.
  classDecision,
  announcement,
  hitPoints,
  abilities,
  choice,
  spells,

  /// Occultiste uniquement (`LevelUpStepData.requiresInvocationSelection`),
  /// entre [spells] et [summary] — voir [_buildInvocationsStep].
  invocations,

  /// Moine, Voie des quatre éléments uniquement
  /// (`LevelUpStepData.requiresElementalDisciplineSelection`), entre
  /// [invocations] et [maneuvers] — voir [_buildElementalDisciplinesStep].
  /// Mutuellement exclusive avec [invocations] en pratique (gatée par
  /// `className`, aucune classe ne déclenche les deux à la fois), mais
  /// chaînée après par cohérence plutôt que de supposer cette exclusivité
  /// dans l'ordre des phases.
  elementalDisciplines,

  /// Guerrier, Maître de guerre uniquement
  /// (`LevelUpStepData.requiresManeuverSelection`), entre
  /// [elementalDisciplines] et [arcaneShots] — voir [_buildManeuversStep].
  /// Mutuellement exclusive avec [invocations]/[elementalDisciplines] en
  /// pratique (même rationale que ci-dessus), mais chaînée après elles par
  /// cohérence plutôt que de supposer cette exclusivité dans l'ordre des
  /// phases.
  maneuvers,

  /// Guerrier, Archer arcanique uniquement
  /// (`LevelUpStepData.requiresArcaneShotSelection`), entre [maneuvers] et
  /// [runes] — voir [_buildArcaneShotsStep]. Même remarque d'exclusivité
  /// mutuelle que [maneuvers] : 3 sous-classes de Guerrier différentes
  /// (Maître de guerre/Archer arcanique/Chevalier runique) ne déclenchent
  /// jamais deux de ces 3 étapes à la fois pour un même personnage.
  arcaneShots,

  /// Guerrier, Chevalier runique uniquement
  /// (`LevelUpStepData.requiresRuneSelection`), entre [arcaneShots] et
  /// [infusions] — voir [_buildRunesStep].
  runes,

  /// Artificier uniquement (`LevelUpStepData.requiresInfusionSelection` OU
  /// `LevelUpStepData.canSwapInfusion` — contrairement aux autres phases
  /// dédiées, peut être affichée même sans nouvelle infusion connue ce
  /// niveau, pour l'échange RAW-exact d'une infusion déjà connue, voir
  /// `domain/level_up_infusion_swap.dart` et D93 de
  /// `docs/dette-technique.md`), entre [runes] et [summary] — voir
  /// [_buildInfusionsStep].
  infusions,

  /// Ensorceleur uniquement (`LevelUpStepData.requiresMetamagicSelection` OU
  /// `LevelUpStepData.canSwapMetamagic` — même exception que [infusions] :
  /// peut être affichée même sans nouvelle option connue ce niveau, pour
  /// l'échange RAW-exact d'une option déjà connue), entre [infusions] et
  /// [expertise] — voir [_buildMetamagicStep].
  metamagie,

  /// Barde (niveaux 3/10) ou Roublard (niveaux 6, le niveau 1 du Roublard
  /// passant par la création/l'édition, pas ce provider —
  /// `LevelUpStepData.requiresExpertiseSelection`), entre [metamagie] et
  /// [draconicAncestry] — voir [_buildExpertiseStep].
  expertise,

  /// Ensorceleur, Lignage draconique, niveau 1 de sous-classe uniquement
  /// (`LevelUpStepData.requiresDraconicAncestrySelection`), entre
  /// [expertise] et [summary] — voir [_buildDraconicAncestryStep].
  draconicAncestry,
  summary,
}

/// Budget de points de l'étape "Choix à faire", sous-mode [_AsiMethod.allocate]
/// (règle 5e standard : "+2 sur une caractéristique" OU "+1/+1 sur deux" —
/// voir la documentation de
/// `domain/level_up_choice_kind.dart::LevelUpChoiceKind.abilityScoreImprovement`).
const int _abilityScoreImprovementBudget = 2;

/// Sélection courante de l'étape `classDecision`, portée par
/// [_LevelUpScreenState._classDecisionSelection] — généralisation de l'ancien
/// sentinel "continuer la classe actuelle" (qui supposait implicitement la
/// primaire) : porte désormais le `classId` choisi ainsi que la liste dont il
/// provient ([LevelUpStepData.continueOptions] ou
/// [LevelUpStepData.multiclassOptions]), les deux listes pouvant en théorie
/// contenir des `classId` numériquement égaux à des types Dart différents
/// (voir `presentation/providers/level_up_provider.dart::_sameClassId`) —
/// jamais le cas en pratique (une classe possédée ne peut pas aussi être une
/// classe de multiclassage), mais porter le "type de liste" en plus du
/// `classId` lève toute ambiguïté sans reposer sur cette hypothèse.
///
/// Volontairement une seule classe à constructeurs nommés (pas une hiérarchie
/// scellée) : même précédent que `domain/level_up_choice_selection.dart`.
class _ClassDecisionSelection {
  const _ClassDecisionSelection.continueClass(this.classId)
    : isMulticlass = false;

  const _ClassDecisionSelection.multiclass(this.classId) : isMulticlass = true;

  final Object classId;
  final bool isMulticlass;
}

/// Flux "Montée de niveau"
/// (`docs/cahier-des-charges/04-fonctionnalites-app-mobile.md` section 6,
/// spec visuelle direction-artistique complète). Étapes "Points de vie" et
/// "Aptitudes de classe automatiques" (increment 1), "Choix à faire"
/// (increment 2, uniquement quand le niveau ciblé le déclenche — voir
/// [LevelUpChoiceKind]), "Sorts" (increment 3, uniquement quand le
/// recalcul des emplacements de sorts change quelque chose à ce niveau —
/// voir [LevelUpStepData.spellSlotChanges]), puis récapitulatif. Un niveau
/// qui nécessite un choix non couvert (voir `domain/level_up_block_reason.dart`)
/// bloque le flux avant l'étape "Points de vie", au lieu de l'ignorer
/// silencieusement.
///
/// Un seul écran (pas une route par étape, contrairement à l'assistant de
/// création) : les 7 "vues" du flux (annonce/points de vie/aptitudes/choix/
/// sorts/récapitulatif/blocage) sont de simples changements de contenu à
/// l'intérieur du même widget, piloté par [_LevelUpPhase] — plus simple à
/// orchestrer ici que des routes distinctes. Montée de niveau purement
/// manuelle (ticket Project #7 #341) : valider le récapitulatif revient
/// toujours à la fiche personnage (voir
/// [_LevelUpScreenState._continueFromSummary]), jamais d'enchaînement
/// automatique sur un niveau suivant au sein de ce même écran.
///
/// Aucune écriture en base avant le tap "Continuer" du récapitulatif — voir
/// la documentation de `CharacterRepository.applyLevelUp`.
class LevelUpScreen extends ConsumerStatefulWidget {
  const LevelUpScreen({
    required this.characterId,
    required this.initialTargetLevel,
    super.key,
  });

  final String characterId;

  /// Niveau ciblé par le déclenchement initial (`currentLevel + 1`) — voir
  /// `character_detail_screen.dart` : toujours le lien manuel "Monter de
  /// niveau" du bandeau PV (`CharacterVitalsCard`, ticket #341), seul point
  /// de déclenchement depuis le retrait du suivi XP.
  final int initialTargetLevel;

  @override
  ConsumerState<LevelUpScreen> createState() => _LevelUpScreenState();
}

class _LevelUpScreenState extends ConsumerState<LevelUpScreen> {
  /// Raccourci vers les textes localisés de cet écran — tous les
  /// `_buildXxx` de cette classe sont des méthodes d'instance (pas des
  /// `build(BuildContext context)` de widget), `context` est donc déjà
  /// accessible comme propriété de ce `State` ; ce getter évite de répéter
  /// `AppLocalizations.of(context)!` dans chacune d'elles.
  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  late int _targetLevel;
  _LevelUpPhase _phase = _LevelUpPhase.classDecision;

  /// Nombre de niveaux réellement sauvegardés (écriture en base réussie)
  /// depuis l'ouverture de l'écran — permet à [_buildBlocked] de distinguer
  /// un blocage immédiat (premier niveau de la session) d'un blocage après
  /// un ou plusieurs niveaux du chaînage déjà validés (voir sa
  /// documentation).
  int _levelsAppliedThisSession = 0;

  _HpMethod _hpMethod = _HpMethod.roll;
  int? _rolledValue;
  int? _rolledForLevel;

  // État de l'étape "Choix à faire" (increment 2). Un seul jeu de champs
  // pour les 4 variantes "liste" (sous-classe/style de combat/ennemi juré/don,
  // voir la spec visuelle direction-artistique section 2) : jamais
  // simultanées pour un même niveau (voir
  // `domain/level_up_choice_kind.dart::LevelUpChoiceKind`, un seul
  // `LevelUpChoiceKind` par niveau — le don et l'allocation de
  // caractéristiques partagent `LevelUpChoiceKind.abilityScoreImprovement`
  // mais restent mutuellement exclusifs via [_asiMethod]).
  // [_selectedListOptionId] porte l'`Object` sélectionné (un `subclasses.id`
  // pour la sous-classe, la chaîne elle-même pour style de combat/ennemi
  // juré, un `feats.id` pour un don — voir `domain/level_up_choice_options.dart`).
  Object? _selectedListOptionId;

  /// Sous-mode de l'étape "Choix à faire" quand le kind est
  /// [LevelUpChoiceKind.abilityScoreImprovement] — voir [_AsiMethod].
  /// Présélectionné sur [_AsiMethod.allocate] (spec visuelle
  /// direction-artistique section 1) : indépendant de [_abilityAllocations]/
  /// [_selectedListOptionId], basculer ne doit jamais effacer l'autre mode.
  _AsiMethod _asiMethod = _AsiMethod.allocate;

  /// Caractéristique choisie pour le +1 d'un demi-don à plusieurs choix
  /// (`LevelUpFeatOption.increasableAbilities`), voir [_featAbilityFor].
  String? _featAbility;

  /// Don actuellement sélectionné (sous-mode "don"), `null` sinon.
  LevelUpFeatOption? _selectedFeat(LevelUpStepData data) {
    for (final feat in data.availableFeats) {
      if (feat.id == _selectedListOptionId) return feat;
    }
    return null;
  }

  /// Caractéristique du +1 pour [feat] : la seule possible, ou celle choisie
  /// si elle reste valide pour ce don ; `null` tant qu'aucun choix n'est fait
  /// (ou pour un don sans augmentation).
  String? _featAbilityFor(LevelUpFeatOption? feat) {
    if (feat == null || feat.increasableAbilities.isEmpty) return null;
    if (feat.increasableAbilities.length == 1) {
      return feat.increasableAbilities.single;
    }
    return feat.increasableAbilities.contains(_featAbility)
        ? _featAbility
        : null;
  }

  /// Points alloués par caractéristique (0 à 2, clé
  /// `ability_score_definitions.dart`), variante amélioration de
  /// caractéristique — seules les entrées non nulles compteront pour
  /// `LevelUpChoiceSelection.abilityAllocations` au moment d'appliquer
  /// (voir [_buildChoiceSelection]). `null` tant que l'étape "Choix à faire"
  /// n'a pas encore été construite pour le niveau courant (voir
  /// [_ensureAbilityAllocationsInitialized]).
  Map<String, int>? _abilityAllocations;

  bool _isApplying = false;
  String? _applyError;

  /// État de l'étape `classDecision` (multiclassage/choix de la classe
  /// continuée). `null` tant que l'étape n'a pas encore été construite pour
  /// ce niveau (voir [_ensureClassDecisionSelected], même précédent que
  /// [_abilityAllocations]) ; ensuite toujours non nul, présélectionné sur
  /// la classe primaire dans [LevelUpStepData.continueOptions]. Reset dans
  /// [_resetClassDecisionState].
  _ClassDecisionSelection? _classDecisionSelection;

  /// `classes.id` de la classe choisie pour multiclasser CE niveau, figé au
  /// moment où le joueur quitte l'étape `classDecision` (bouton "Continuer")
  /// — distinct de [_classDecisionSelection] (état de saisie tant que
  /// l'étape est affichée) : c'est cette valeur, pas la sélection en cours,
  /// qui est transmise à `levelUpStepDataProvider` (voir [build]) pour que
  /// toutes les étapes suivantes du niveau restent stables même si l'étape
  /// `classDecision` n'est plus affichée. `null` = ne multiclasse pas ce
  /// niveau (comportement historique, voir aussi
  /// [_committedContinueClassId]).
  Object? _committedMulticlassClassId;

  /// `classes.id` de la classe déjà possédée à CONTINUER ce niveau (primaire
  /// ou secondaire), figé au moment où le joueur quitte l'étape
  /// `classDecision` — même rôle que [_committedMulticlassClassId] côté
  /// "continuer" plutôt que "multiclasser" (les deux ne sont jamais commis
  /// simultanément, voir [_buildClassDecision]). `null` = continuer la classe
  /// primaire (comportement historique) : reste `null` si le joueur n'a
  /// jamais choisi explicitement une classe secondaire, y compris quand
  /// l'étape `classDecision` est invisible (voir [_buildData]).
  Object? _committedContinueClassId;

  /// État de la sélection de nouveaux sorts/cantrips connus (étape "Sorts",
  /// généralisée — voir [_SpellSelectionTab]) — même patron que
  /// `SpellsStepScreen` (étape 6/9 de l'assistant de création).
  List<String> _selectedNewCantrips = [];
  List<String> _selectedNewSpells = [];
  _SpellSelectionTab? _spellSelectionActiveTab;

  /// Sorts mineurs du Livre des ombres choisis (noms), Pacte du grimoire
  /// uniquement — jamais lue directement : voir [_effectivePactCantrips].
  List<String> _selectedPactCantrips = [];

  /// État de la sélection d'invocations occultistes (étape "Invocations") —
  /// clés `invocation.id.toString()` (voir [_buildInvocationIds]), pour
  /// réutiliser directement `SpellsStepSelection.toggle`/`.isChoiceLocked`
  /// (génériques sur `List<String>` + quota, voir la spec visuelle
  /// direction-artistique section 3).
  List<String> _selectedInvocationIds = [];

  /// État de la sélection de disciplines élémentaires (Moine, Voie des
  /// quatre éléments, étape "Disciplines élémentaires") — clés
  /// `discipline.id.toString()`, même rationale que
  /// [_selectedInvocationIds] (réutilise directement
  /// `SpellsStepSelection.toggle`/`.isChoiceLocked`).
  List<String> _selectedElementalDisciplineIds = [];

  /// État de la sélection de manœuvres (Guerrier, Maître de guerre, étape
  /// "Manœuvres") — clés `maneuver.id.toString()`, même rationale que
  /// [_selectedElementalDisciplineIds].
  List<String> _selectedManeuverIds = [];

  /// État de la sélection de tirs arcaniques (Guerrier, Archer arcanique,
  /// étape "Tirs arcaniques") — clés `arcaneShot.id.toString()`, même
  /// rationale que [_selectedManeuverIds].
  List<String> _selectedArcaneShotIds = [];

  /// État de la sélection de runes (Guerrier, Chevalier runique, étape
  /// "Runes") — clés `rune.id.toString()`, même rationale que
  /// [_selectedArcaneShotIds].
  List<String> _selectedRuneIds = [];

  /// État de la sélection de NOUVELLES infusions (Artificier, étape
  /// "Infusions") — clés `infusion.id.toString()`, même rationale que
  /// [_selectedRuneIds]. Distinct de [_infusionSwapRemovedName]/
  /// [_infusionSwapAddedId] ci-dessous (échange, sous-section séparée de la
  /// même étape).
  List<String> _selectedInfusionIds = [];

  /// Nom de l'infusion déjà connue retirée par l'échange optionnel de
  /// l'étape "Infusions" (voir `domain/level_up_infusion_swap.dart` et D93
  /// de `docs/dette-technique.md`) — `null` si le joueur n'échange aucune
  /// infusion ce niveau (cas par défaut). Indépendant de
  /// [_selectedInfusionIds] : l'échange reste possible même à un niveau où
  /// [LevelUpStepData.requiresInfusionSelection] est `false`.
  String? _infusionSwapRemovedName;

  /// `class_options.id.toString()` de l'infusion choisie en remplacement de
  /// [_infusionSwapRemovedName] — `null` tant qu'aucune infusion de
  /// remplacement n'est choisie. Sans effet si [_infusionSwapRemovedName]
  /// est `null` (l'écran ne construit l'échange que si les deux sont
  /// renseignés, voir [_buildInfusionSwap]).
  String? _infusionSwapAddedId;

  /// État de la sélection de NOUVELLES options de Métamagie (Ensorceleur,
  /// étape "Métamagie") — même rationale que [_selectedInfusionIds].
  /// Distinct de [_metamagicSwapRemovedName]/[_metamagicSwapAddedId]
  /// ci-dessous.
  List<String> _selectedMetamagicIds = [];

  /// Nom de l'option de Métamagie déjà connue retirée par l'échange
  /// optionnel de l'étape "Métamagie" (voir
  /// `domain/level_up_metamagic_swap.dart`) — même rationale que
  /// [_infusionSwapRemovedName].
  String? _metamagicSwapRemovedName;

  /// `class_options.id.toString()` de l'option choisie en remplacement de
  /// [_metamagicSwapRemovedName] — même rationale que [_infusionSwapAddedId].
  String? _metamagicSwapAddedId;

  /// État de la sélection de compétences en Expertise (Barde/Roublard,
  /// étape "Expertise") — clés `skill.id.toString()`, même rationale que
  /// [_selectedInfusionIds].
  List<String> _selectedExpertiseSkillIds = [];

  /// `true` si le joueur substitue la maîtrise des outils de voleur à une
  /// des 2 places d'Expertise (Roublard, édition 2014 UNIQUEMENT, voir
  /// `domain/expertise_known_progression.dart::ExpertiseKnownProgression.allowsThievesToolsSubstitution`
  /// et `LevelUpStepData.allowsThievesToolsSubstitution` pour le gating par
  /// édition) — réduit d'autant le quota effectif de compétences
  /// sélectionnables, voir [_effectiveExpertiseSkillQuota].
  bool _expertiseThievesToolsSelected = false;

  /// `class_options.id.toString()` de l'option d'Ascendance draconique
  /// choisie (Ensorceleur, Lignage draconique, niveau 1 de sous-classe
  /// UNIQUEMENT) — sélection unique (quota RAW de 1, jamais de liste comme
  /// les autres mécaniques de ce chantier), `null` tant qu'aucun type de
  /// dégâts n'est choisi.
  String? _selectedDraconicAncestryId;

  @override
  void initState() {
    super.initState();
    _targetLevel = widget.initialTargetLevel;
    _resetClassDecisionState();
  }

  /// Remet à zéro l'état de l'étape `classDecision` — [_classDecisionSelection]
  /// remis à `null` (présélection sur la primaire recalculée au prochain
  /// affichage de l'étape, voir [_ensureClassDecisionSelected]). Appelée dans
  /// [initState] uniquement.
  void _resetClassDecisionState() {
    _classDecisionSelection = null;
    _committedMulticlassClassId = null;
    _committedContinueClassId = null;
  }

  void _toggleNewCantrip(String name, int quota) {
    setState(() {
      _selectedNewCantrips = SpellsStepSelection.toggle(
        current: _selectedNewCantrips,
        value: name,
        quota: quota,
      );
    });
  }

  void _toggleNewSpell(String name, int quota) {
    setState(() {
      _selectedNewSpells = SpellsStepSelection.toggle(
        current: _selectedNewSpells,
        value: name,
        quota: quota,
      );
    });
  }

  void _togglePactCantrip(String name, int quota) {
    setState(() {
      _selectedPactCantrips = SpellsStepSelection.toggle(
        current: _selectedPactCantrips,
        value: name,
        quota: quota,
      );
    });
  }

  /// Pacte choisi dans CETTE montée de niveau (étape "Choix à faire"), `null`
  /// si ce niveau ne propose pas de pacte ou qu'aucun n'est encore choisi —
  /// contrairement à [_knownPactFor], ne retombe jamais sur un pacte déjà en
  /// base : seul un pacte choisi maintenant accorde des sorts maintenant.
  WarlockPact? _pactChosenNow(LevelUpStepData data) {
    if (data.choiceKind != LevelUpChoiceKind.pact) return null;
    final selected = _selectedListOptionId;
    return WarlockPact.fromKey(selected is String ? selected : null);
  }

  /// Nombre de sorts mineurs à choisir pour le Livre des ombres (3 si le
  /// Pacte du grimoire vient d'être choisi, 0 sinon).
  int _pactCantripQuota(LevelUpStepData data) =>
      WarlockPactRewards.cantripQuotaFor(_pactChosenNow(data));

  /// [_selectedPactCantrips] restreinte aux candidats connus et au quota
  /// courant : le joueur a pu revenir changer son pacte (grimoire -> chaîne),
  /// une sélection périmée ne doit jamais être écrite.
  List<String> _effectivePactCantrips(LevelUpStepData data) {
    final quota = _pactCantripQuota(data);
    if (quota == 0) return const [];
    final candidateNames = {
      for (final spell in data.pactCantripCandidates) spell.name,
    };
    return [
      for (final name in _selectedPactCantrips)
        if (candidateNames.contains(name)) name,
    ].take(quota).toList();
  }

  /// `spells.id` des sorts mineurs du Livre des ombres effectivement choisis.
  List<int> _pactCantripIds(LevelUpStepData data) {
    final selected = _effectivePactCantrips(data).toSet();
    return [
      for (final spell in data.pactCantripCandidates)
        if (selected.contains(spell.name)) spell.id,
    ];
  }

  /// Ajouts de sorts de la faveur de pacte (sorts mineurs du grimoire ou
  /// Appel de familier), sans doublon avec les sorts déjà connus ni
  /// avec [alreadyPlanned] (sorts de classe choisis à cette montée de niveau).
  List<int> _pactSpellIds(
    LevelUpStepData data, {
    Set<int> alreadyPlanned = const {},
  }) {
    return WarlockPactRewards.spellIdsToAdd(
      pact: _pactChosenNow(data),
      chosenCantripIds: _pactCantripIds(data),
      familiarSpellId: data.familiarSpellId,
      knownSpellIds: data.knownSpellIds,
      alreadyPlannedSpellIds: alreadyPlanned,
    );
  }

  void _toggleInvocation(LevelUpStepData data, String invocationId, int quota) {
    setState(() {
      _selectedInvocationIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedInvocationIds(data),
        value: invocationId,
        quota: quota,
      );
    });
  }

  /// Sous-classe du Moine qui progresse : celle choisie dans cette même
  /// montée de niveau (étape "Choix à faire", niveau 3) s'il y en a une,
  /// sinon celle déjà en base — même rôle que [_patronSubclassIdFor] pour
  /// le patron de l'Occultiste.
  int? _monkSubclassIdFor(LevelUpStepData data) {
    if (data.choiceKind == LevelUpChoiceKind.subclass) {
      final selected = _selectedListOptionId;
      if (selected is num) return selected.toInt();
    }
    return data.knownSubclassId;
  }

  /// Disciplines élémentaires candidates pour la sous-classe résolue par
  /// [_monkSubclassIdFor] — vide tant qu'aucune sous-classe n'est connue
  /// (ex. niveau 3 avant que le joueur n'ait fait son choix).
  List<LevelUpElementalDisciplineOption> _availableElementalDisciplinesFor(
    LevelUpStepData data,
  ) {
    final subclassId = _monkSubclassIdFor(data);
    if (subclassId == null) return const [];
    return data.elementalDisciplinesBySubclass[subclassId] ?? const [];
  }

  /// Quota EFFECTIF de disciplines élémentaires à ce niveau — `min(delta
  /// RAW, disciplines ÉLIGIBLES pour la sous-classe résolue)`, jamais le
  /// delta RAW brut (même rationale que [_effectiveInvocationQuota] : ne
  /// jamais promettre un quota que l'app ne peut pas tenir).
  int _effectiveElementalDisciplineQuota(LevelUpStepData data) {
    if (!data.requiresElementalDisciplineSelection) return 0;
    return math.min(
      data.elementalDisciplineDelta,
      _availableElementalDisciplinesFor(data).length,
    );
  }

  /// [_selectedElementalDisciplineIds] purgée des disciplines devenues
  /// indisponibles (le joueur a pu revenir changer sa sous-classe au niveau
  /// 3) et bornée au quota effectif — seule source lue pour l'affichage, le
  /// récapitulatif et l'écriture, même rationale que
  /// [_effectiveSelectedInvocationIds].
  List<String> _effectiveSelectedElementalDisciplineIds(LevelUpStepData data) {
    if (!data.requiresElementalDisciplineSelection) return const [];
    final availableIds = {
      for (final option in _availableElementalDisciplinesFor(data))
        option.id.toString(),
    };
    final quota = _effectiveElementalDisciplineQuota(data);
    final pruned = [
      for (final id in _selectedElementalDisciplineIds)
        if (availableIds.contains(id)) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleElementalDiscipline(
    LevelUpStepData data,
    String disciplineId,
    int quota,
  ) {
    setState(() {
      _selectedElementalDisciplineIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedElementalDisciplineIds(data),
        value: disciplineId,
        quota: quota,
      );
    });
  }

  /// Noms des disciplines élémentaires choisies, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre
  /// `elementalDisciplineNames`, écrit par NOM — voir sa documentation, pas
  /// un identifiant à résoudre côté serveur).
  List<String> _buildElementalDisciplineNames(LevelUpStepData data) {
    if (!data.requiresElementalDisciplineSelection) return const [];
    final available = _availableElementalDisciplinesFor(data);
    return [
      for (final id in _effectiveSelectedElementalDisciplineIds(data))
        available.firstWhere((option) => option.id.toString() == id).name,
    ];
  }

  /// Sous-classe du Guerrier qui progresse : celle choisie dans cette même
  /// montée de niveau (étape "Choix à faire", niveau 3) s'il y en a une,
  /// sinon celle déjà en base — même rôle que [_monkSubclassIdFor] pour les
  /// disciplines élémentaires.
  int? _fighterSubclassIdFor(LevelUpStepData data) {
    if (data.choiceKind == LevelUpChoiceKind.subclass) {
      final selected = _selectedListOptionId;
      if (selected is num) return selected.toInt();
    }
    return data.knownSubclassId;
  }

  /// Manœuvres candidates pour la sous-classe résolue par
  /// [_fighterSubclassIdFor] — vide tant qu'aucune sous-classe n'est connue
  /// (ex. niveau 3 avant que le joueur n'ait fait son choix).
  List<LevelUpManeuverOption> _availableManeuversFor(LevelUpStepData data) {
    final subclassId = _fighterSubclassIdFor(data);
    if (subclassId == null) return const [];
    return data.maneuversBySubclass[subclassId] ?? const [];
  }

  /// Quota EFFECTIF de manœuvres à ce niveau — `min(delta RAW, manœuvres
  /// ÉLIGIBLES pour la sous-classe résolue)`, jamais le delta RAW brut (même
  /// rationale que [_effectiveElementalDisciplineQuota]).
  int _effectiveManeuverQuota(LevelUpStepData data) {
    if (!data.requiresManeuverSelection) return 0;
    return math.min(data.maneuverDelta, _availableManeuversFor(data).length);
  }

  /// [_selectedManeuverIds] purgée des manœuvres devenues indisponibles (le
  /// joueur a pu revenir changer sa sous-classe au niveau 3) et bornée au
  /// quota effectif — seule source lue pour l'affichage, le récapitulatif et
  /// l'écriture, même rationale que
  /// [_effectiveSelectedElementalDisciplineIds].
  List<String> _effectiveSelectedManeuverIds(LevelUpStepData data) {
    if (!data.requiresManeuverSelection) return const [];
    final availableIds = {
      for (final option in _availableManeuversFor(data)) option.id.toString(),
    };
    final quota = _effectiveManeuverQuota(data);
    final pruned = [
      for (final id in _selectedManeuverIds)
        if (availableIds.contains(id)) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleManeuver(LevelUpStepData data, String maneuverId, int quota) {
    setState(() {
      _selectedManeuverIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedManeuverIds(data),
        value: maneuverId,
        quota: quota,
      );
    });
  }

  /// Noms des manœuvres choisies, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre `maneuverNames`, écrit
  /// par NOM — voir sa documentation, pas un identifiant à résoudre côté
  /// serveur).
  List<String> _buildManeuverNames(LevelUpStepData data) {
    if (!data.requiresManeuverSelection) return const [];
    final available = _availableManeuversFor(data);
    return [
      for (final id in _effectiveSelectedManeuverIds(data))
        available.firstWhere((option) => option.id.toString() == id).name,
    ];
  }

  /// Tirs arcaniques candidats pour la sous-classe résolue par
  /// [_fighterSubclassIdFor] (même résolveur de sous-classe que
  /// [_availableManeuversFor] : les deux étapes sont gatées sur le même
  /// Guerrier, seule la sous-classe EFFECTIVE change laquelle des deux a un
  /// quota effectif non nul) — vide tant qu'aucune sous-classe n'est connue.
  List<LevelUpArcaneShotOption> _availableArcaneShotsFor(LevelUpStepData data) {
    final subclassId = _fighterSubclassIdFor(data);
    if (subclassId == null) return const [];
    return data.arcaneShotsBySubclass[subclassId] ?? const [];
  }

  /// Quota EFFECTIF de tirs arcaniques à ce niveau — même rationale que
  /// [_effectiveManeuverQuota].
  int _effectiveArcaneShotQuota(LevelUpStepData data) {
    if (!data.requiresArcaneShotSelection) return 0;
    return math.min(
      data.arcaneShotDelta,
      _availableArcaneShotsFor(data).length,
    );
  }

  /// [_selectedArcaneShotIds] purgée/bornée — même rationale que
  /// [_effectiveSelectedManeuverIds].
  List<String> _effectiveSelectedArcaneShotIds(LevelUpStepData data) {
    if (!data.requiresArcaneShotSelection) return const [];
    final availableIds = {
      for (final option in _availableArcaneShotsFor(data)) option.id.toString(),
    };
    final quota = _effectiveArcaneShotQuota(data);
    final pruned = [
      for (final id in _selectedArcaneShotIds)
        if (availableIds.contains(id)) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleArcaneShot(LevelUpStepData data, String arcaneShotId, int quota) {
    setState(() {
      _selectedArcaneShotIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedArcaneShotIds(data),
        value: arcaneShotId,
        quota: quota,
      );
    });
  }

  /// Noms des tirs arcaniques choisis, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre `arcaneShotNames`) — même
  /// rationale que [_buildManeuverNames].
  List<String> _buildArcaneShotNames(LevelUpStepData data) {
    if (!data.requiresArcaneShotSelection) return const [];
    final available = _availableArcaneShotsFor(data);
    return [
      for (final id in _effectiveSelectedArcaneShotIds(data))
        available.firstWhere((option) => option.id.toString() == id).name,
    ];
  }

  /// Runes candidates pour la sous-classe résolue par [_fighterSubclassIdFor]
  /// — vide tant qu'aucune sous-classe n'est connue.
  List<LevelUpRuneOption> _availableRunesFor(LevelUpStepData data) {
    final subclassId = _fighterSubclassIdFor(data);
    if (subclassId == null) return const [];
    return data.runesBySubclass[subclassId] ?? const [];
  }

  /// Quota EFFECTIF de runes à ce niveau — même rationale que
  /// [_effectiveManeuverQuota]. Au niveau 18 ("Maître des runes"), le delta
  /// RAW est égal au nombre de runes encore disponibles (voir
  /// `domain/runes_known_progression.dart`) : le quota effectif force donc
  /// la sélection de TOUTES les runes restantes, sans code dédié
  /// supplémentaire pour ce capstone.
  int _effectiveRuneQuota(LevelUpStepData data) {
    if (!data.requiresRuneSelection) return 0;
    return math.min(data.runeDelta, _availableRunesFor(data).length);
  }

  /// [_selectedRuneIds] purgée/bornée — même rationale que
  /// [_effectiveSelectedManeuverIds].
  List<String> _effectiveSelectedRuneIds(LevelUpStepData data) {
    if (!data.requiresRuneSelection) return const [];
    final availableIds = {
      for (final option in _availableRunesFor(data)) option.id.toString(),
    };
    final quota = _effectiveRuneQuota(data);
    final pruned = [
      for (final id in _selectedRuneIds)
        if (availableIds.contains(id)) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleRune(LevelUpStepData data, String runeId, int quota) {
    setState(() {
      _selectedRuneIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedRuneIds(data),
        value: runeId,
        quota: quota,
      );
    });
  }

  /// Noms des runes choisies, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre `runeNames`) — même
  /// rationale que [_buildManeuverNames].
  List<String> _buildRuneNames(LevelUpStepData data) {
    if (!data.requiresRuneSelection) return const [];
    final available = _availableRunesFor(data);
    return [
      for (final id in _effectiveSelectedRuneIds(data))
        available.firstWhere((option) => option.id.toString() == id).name,
    ];
  }

  /// Quota EFFECTIF de NOUVELLES infusions à ce niveau — même rationale que
  /// [_effectiveManeuverQuota], mais contre `data.availableInfusions`
  /// directement (pas de résolution de sous-classe : aptitude de CLASSE).
  int _effectiveInfusionQuota(LevelUpStepData data) {
    if (!data.requiresInfusionSelection) return 0;
    return math.min(data.infusionDelta, data.availableInfusions.length);
  }

  /// [_selectedInfusionIds] purgée/bornée ET débarrassée de l'infusion
  /// choisie en remplacement par l'échange en cours ([_infusionSwapAddedId])
  /// — une même infusion ne peut pas être à la fois une NOUVELLE infusion
  /// apprise par le quota normal et l'infusion de remplacement de l'échange
  /// (les deux écritures seraient redondantes et ambiguës côté serveur, voir
  /// [_buildInfusionSwap]).
  List<String> _effectiveSelectedInfusionIds(LevelUpStepData data) {
    if (!data.requiresInfusionSelection) return const [];
    final availableIds = {
      for (final option in data.availableInfusions) option.id.toString(),
    };
    final quota = _effectiveInfusionQuota(data);
    final pruned = [
      for (final id in _selectedInfusionIds)
        if (availableIds.contains(id) && id != _infusionSwapAddedId) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleInfusion(LevelUpStepData data, String infusionId, int quota) {
    setState(() {
      _selectedInfusionIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedInfusionIds(data),
        value: infusionId,
        quota: quota,
      );
    });
  }

  /// Noms des NOUVELLES infusions choisies, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre `infusionNames`) — même
  /// rationale que [_buildManeuverNames]. Ne contient JAMAIS l'infusion de
  /// remplacement de l'échange (voir [_buildInfusionSwap], paramètre séparé
  /// `infusionSwap`).
  List<String> _buildInfusionNames(LevelUpStepData data) {
    if (!data.requiresInfusionSelection) return const [];
    final available = data.availableInfusions;
    return [
      for (final id in _effectiveSelectedInfusionIds(data))
        available.firstWhere((option) => option.id.toString() == id).name,
    ];
  }

  /// Infusions candidates pour la sous-section "échange" de l'étape
  /// "Infusions" : [LevelUpStepData.availableInfusions] (non déjà connues),
  /// MOINS celles déjà réservées par [_effectiveSelectedInfusionIds] (une
  /// infusion ne peut pas être choisie deux fois dans la même montée de
  /// niveau, que ce soit comme nouvelle infusion ou comme remplacement).
  List<LevelUpInfusionOption> _availableInfusionsForSwap(LevelUpStepData data) {
    final reserved = _effectiveSelectedInfusionIds(data).toSet();
    return [
      for (final option in data.availableInfusions)
        if (!reserved.contains(option.id.toString())) option,
    ];
  }

  /// Sélectionne/désélectionne [removedName] comme infusion retirée par
  /// l'échange — désélectionner remet aussi [_infusionSwapAddedId] à `null`
  /// (un remplacement sans infusion retirée n'a pas de sens).
  void _toggleInfusionSwapRemoved(String removedName) {
    setState(() {
      if (_infusionSwapRemovedName == removedName) {
        _infusionSwapRemovedName = null;
        _infusionSwapAddedId = null;
      } else {
        _infusionSwapRemovedName = removedName;
        _infusionSwapAddedId = null;
      }
    });
  }

  /// Sélectionne/désélectionne [addedId] comme infusion de remplacement —
  /// sans effet si [_infusionSwapRemovedName] est encore `null` (l'écran
  /// masque cette section tant qu'aucune infusion à retirer n'est choisie,
  /// voir [_buildInfusionsStep]).
  void _toggleInfusionSwapAdded(String addedId) {
    if (_infusionSwapRemovedName == null) return;
    setState(() {
      _infusionSwapAddedId = _infusionSwapAddedId == addedId ? null : addedId;
    });
  }

  /// Construit l'échange d'infusion prêt pour
  /// `CharacterRepository.applyLevelUp` (paramètre `infusionSwap`) — `null`
  /// tant que [_infusionSwapRemovedName] ET [_infusionSwapAddedId] ne sont
  /// pas TOUS LES DEUX renseignés (échange optionnel, jamais partiel).
  LevelUpInfusionSwap? _buildInfusionSwap(LevelUpStepData data) {
    final removedName = _infusionSwapRemovedName;
    final addedId = _infusionSwapAddedId;
    if (removedName == null || addedId == null) return null;
    for (final option in _availableInfusionsForSwap(data)) {
      if (option.id.toString() == addedId) {
        return LevelUpInfusionSwap(
          removedName: removedName,
          addedName: option.name,
        );
      }
    }
    return null;
  }

  /// Quota EFFECTIF de NOUVELLES options de Métamagie à ce niveau — même
  /// rationale que [_effectiveInfusionQuota] (aptitude de CLASSE, pas de
  /// résolution de sous-classe).
  int _effectiveMetamagicQuota(LevelUpStepData data) {
    if (!data.requiresMetamagicSelection) return 0;
    return math.min(data.metamagicDelta, data.availableMetamagicOptions.length);
  }

  /// [_selectedMetamagicIds] purgée/bornée ET débarrassée de l'option
  /// choisie en remplacement par l'échange en cours
  /// ([_metamagicSwapAddedId]) — même rationale que
  /// [_effectiveSelectedInfusionIds].
  List<String> _effectiveSelectedMetamagicIds(LevelUpStepData data) {
    if (!data.requiresMetamagicSelection) return const [];
    final availableIds = {
      for (final option in data.availableMetamagicOptions) option.id.toString(),
    };
    final quota = _effectiveMetamagicQuota(data);
    final pruned = [
      for (final id in _selectedMetamagicIds)
        if (availableIds.contains(id) && id != _metamagicSwapAddedId) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleMetamagic(LevelUpStepData data, String metamagicId, int quota) {
    setState(() {
      _selectedMetamagicIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedMetamagicIds(data),
        value: metamagicId,
        quota: quota,
      );
    });
  }

  /// Noms des NOUVELLES options de Métamagie choisies, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre `metamagicNames`) — même
  /// rationale que [_buildInfusionNames].
  List<String> _buildMetamagicNames(LevelUpStepData data) {
    if (!data.requiresMetamagicSelection) return const [];
    final available = data.availableMetamagicOptions;
    return [
      for (final id in _effectiveSelectedMetamagicIds(data))
        available.firstWhere((option) => option.id.toString() == id).name,
    ];
  }

  /// Options de Métamagie candidates pour la sous-section "échange" de
  /// l'étape "Métamagie" — même rationale que [_availableInfusionsForSwap].
  List<LevelUpMetamagicOption> _availableMetamagicOptionsForSwap(
    LevelUpStepData data,
  ) {
    final reserved = _effectiveSelectedMetamagicIds(data).toSet();
    return [
      for (final option in data.availableMetamagicOptions)
        if (!reserved.contains(option.id.toString())) option,
    ];
  }

  /// Sélectionne/désélectionne [removedName] comme option retirée par
  /// l'échange — même rationale que [_toggleInfusionSwapRemoved].
  void _toggleMetamagicSwapRemoved(String removedName) {
    setState(() {
      if (_metamagicSwapRemovedName == removedName) {
        _metamagicSwapRemovedName = null;
        _metamagicSwapAddedId = null;
      } else {
        _metamagicSwapRemovedName = removedName;
        _metamagicSwapAddedId = null;
      }
    });
  }

  /// Sélectionne/désélectionne [addedId] comme option de remplacement —
  /// même rationale que [_toggleInfusionSwapAdded].
  void _toggleMetamagicSwapAdded(String addedId) {
    if (_metamagicSwapRemovedName == null) return;
    setState(() {
      _metamagicSwapAddedId = _metamagicSwapAddedId == addedId ? null : addedId;
    });
  }

  /// Construit l'échange de Métamagie prêt pour
  /// `CharacterRepository.applyLevelUp` (paramètre `metamagicSwap`) — même
  /// rationale que [_buildInfusionSwap].
  LevelUpMetamagicSwap? _buildMetamagicSwap(LevelUpStepData data) {
    final removedName = _metamagicSwapRemovedName;
    final addedId = _metamagicSwapAddedId;
    if (removedName == null || addedId == null) return null;
    for (final option in _availableMetamagicOptionsForSwap(data)) {
      if (option.id.toString() == addedId) {
        return LevelUpMetamagicSwap(
          removedName: removedName,
          addedName: option.name,
        );
      }
    }
    return null;
  }

  /// Quota EFFECTIF de compétences sélectionnables à l'étape "Expertise" —
  /// `data.expertiseQuota` MOINS 1 si [_expertiseThievesToolsSelected] (la
  /// substitution Roublard, édition 2014 UNIQUEMENT, prend une des 2
  /// places), plafonné au nombre de compétences ÉLIGIBLES
  /// ([LevelUpStepData.availableExpertiseSkills]), même rationale que
  /// [_effectiveInfusionQuota].
  int _effectiveExpertiseSkillQuota(LevelUpStepData data) {
    if (!data.requiresExpertiseSelection) return 0;
    final quotaAfterSubstitution =
        data.expertiseQuota - (_expertiseThievesToolsSelected ? 1 : 0);
    return math.min(
      quotaAfterSubstitution,
      data.availableExpertiseSkills.length,
    );
  }

  /// [_selectedExpertiseSkillIds] purgée/bornée — même rationale que
  /// [_effectiveSelectedInfusionIds].
  List<String> _effectiveSelectedExpertiseSkillIds(LevelUpStepData data) {
    if (!data.requiresExpertiseSelection) return const [];
    final availableIds = {
      for (final option in data.availableExpertiseSkills)
        option.skillId.toString(),
    };
    final quota = _effectiveExpertiseSkillQuota(data);
    final pruned = [
      for (final id in _selectedExpertiseSkillIds)
        if (availableIds.contains(id)) id,
    ];
    return pruned.length > quota ? pruned.sublist(0, quota) : pruned;
  }

  void _toggleExpertiseSkill(LevelUpStepData data, String skillId, int quota) {
    setState(() {
      _selectedExpertiseSkillIds = SpellsStepSelection.toggle(
        current: _effectiveSelectedExpertiseSkillIds(data),
        value: skillId,
        quota: quota,
      );
    });
  }

  /// Bascule [_expertiseThievesToolsSelected] — purge aussitôt
  /// [_selectedExpertiseSkillIds] si le quota effectif vient de baisser (une
  /// compétence déjà cochée peut déborder du nouveau quota), même garde que
  /// [_effectiveSelectedExpertiseSkillIds] appliquerait de toute façon au
  /// prochain affichage, appliquée ici immédiatement pour que le compteur de
  /// l'étape reste cohérent sans attendre un second re-rendu.
  void _toggleExpertiseThievesTools(LevelUpStepData data) {
    setState(() {
      _expertiseThievesToolsSelected = !_expertiseThievesToolsSelected;
      final quota = _effectiveExpertiseSkillQuota(data);
      if (_selectedExpertiseSkillIds.length > quota) {
        _selectedExpertiseSkillIds = _selectedExpertiseSkillIds.sublist(
          0,
          quota,
        );
      }
    });
  }

  /// `skills.id` des compétences passées en Expertise, prêts pour
  /// `CharacterRepository.applyLevelUp` (paramètre `expertiseSkillIds`).
  List<int> _buildExpertiseSkillIds(LevelUpStepData data) {
    if (!data.requiresExpertiseSelection) return const [];
    return [
      for (final id in _effectiveSelectedExpertiseSkillIds(data)) int.parse(id),
    ];
  }

  /// Sous-classe de l'Ensorceleur qui progresse : celle choisie dans cette
  /// même montée de niveau (étape "Choix à faire", niveau 1) s'il y en a
  /// une, sinon celle déjà en base — même rôle que [_monkSubclassIdFor] pour
  /// les disciplines élémentaires.
  int? _sorcererSubclassIdFor(LevelUpStepData data) {
    if (data.choiceKind == LevelUpChoiceKind.subclass) {
      final selected = _selectedListOptionId;
      if (selected is num) return selected.toInt();
    }
    return data.knownSubclassId;
  }

  /// Options d'Ascendance draconique candidates pour la sous-classe résolue
  /// par [_sorcererSubclassIdFor] — vide tant qu'aucune sous-classe n'est
  /// connue, ou tant que le contenu (`class_options`, `option_type =
  /// 'ancetre_draconique'`) n'est pas peuplé.
  List<LevelUpDraconicAncestryOption> _availableDraconicAncestryOptionsFor(
    LevelUpStepData data,
  ) {
    final subclassId = _sorcererSubclassIdFor(data);
    if (subclassId == null) return const [];
    return data.draconicAncestryBySubclass[subclassId] ?? const [];
  }

  /// Sélectionne/désélectionne [optionId] comme type de dégâts choisi —
  /// quota RAW de 1, contrairement aux autres mécaniques de ce chantier :
  /// pas de `SpellsStepSelection.toggle`, juste une bascule simple.
  void _toggleDraconicAncestry(String optionId) {
    setState(() {
      _selectedDraconicAncestryId = _selectedDraconicAncestryId == optionId
          ? null
          : optionId;
    });
  }

  /// Type de dégâts choisi, prêt pour `CharacterRepository.applyLevelUp`
  /// (paramètre `draconicAncestryDamageType`) — `null` tant qu'aucune option
  /// n'est sélectionnée.
  String? _buildDraconicAncestryDamageType(LevelUpStepData data) {
    final selectedId = _selectedDraconicAncestryId;
    if (selectedId == null) return null;
    for (final option in _availableDraconicAncestryOptionsFor(data)) {
      if (option.id.toString() == selectedId) return option.damageType;
    }
    return null;
  }

  /// Pacte connu pour la validation des prérequis d'invocations : celui choisi
  /// dans cette même montée de niveau (étape "Choix à faire", ex. Pacte de la
  /// lame au niveau 3) s'il y en a un, sinon celui déjà en base.
  WarlockPact? _knownPactFor(LevelUpStepData data) {
    if (data.choiceKind == LevelUpChoiceKind.pact) {
      final selected = _selectedListOptionId;
      final chosen = WarlockPact.fromKey(selected is String ? selected : null);
      if (chosen != null) return chosen;
    }
    return data.knownPact;
  }

  /// Sorts mineurs connus pour la validation des prérequis d'invocations :
  /// ceux déjà en base plus ceux choisis à l'étape "Sorts" de cette même
  /// montée de niveau.
  Set<int> _knownCantripIdsFor(LevelUpStepData data) {
    final catalog = _spellCatalogFor(data);
    // Sorts mineurs du Livre des ombres : comptent aussi comme sorts mineurs
    // connus (ex. Décharge occulte), ce sont des sorts mineurs (niveau 0).
    final pactCantripIds = _pactCantripIds(data);
    if (!data.requiresSpellSelection ||
        catalog == null ||
        _selectedNewCantrips.isEmpty) {
      return {...data.knownCantripSpellIds, ...pactCantripIds};
    }
    final rows = SpellSelectionResolver.resolve(
      cantripNames: _selectedNewCantrips,
      levelOneSpellNames: const [],
      catalog: catalog,
      className: data.className,
    );
    return {
      ...data.knownCantripSpellIds,
      for (final row in rows) row.spellId,
      ...pactCantripIds,
    };
  }

  /// Patron (sous-classe) de l'Occultiste qui progresse : celui choisi dans
  /// cette même montée de niveau (étape "Choix à faire", avant l'étape
  /// "Sorts") s'il y en a un, sinon celui déjà en base. `null` sans patron.
  int? _patronSubclassIdFor(LevelUpStepData data) {
    if (data.choiceKind == LevelUpChoiceKind.subclass) {
      final selected = _selectedListOptionId;
      if (selected is num) return selected.toInt();
    }
    return data.knownSubclassId;
  }

  /// Catalogue de la classe fusionné avec la liste étendue du patron (voir
  /// [PatronExtendedSpells.merge]) — `null` hors Occultiste ou sans patron
  /// (comportement inchangé).
  PatronMergeResult? _patronMergeFor(LevelUpStepData data) {
    final base = data.spellSelectionCatalog;
    if (base == null ||
        data.className != PatronExtendedSpells.warlockClassName) {
      return null;
    }
    final subclassId = _patronSubclassIdFor(data);
    final extended = subclassId == null
        ? null
        : data.patronExtendedSpells[subclassId];
    if (extended == null) return null;
    return PatronExtendedSpells.merge(
      base: base,
      extended: extended,
      warlockLevel: _warlockTargetLevel(data),
      maxSpellLevel: data.maxCastableSpellLevel,
    );
  }

  /// Catalogue effectif des sorts de classe proposés à l'étape "Sorts".
  SpellCatalog? _spellCatalogFor(LevelUpStepData data) =>
      _patronMergeFor(data)?.catalog ?? data.spellSelectionCatalog;

  /// Niveau d'Occultiste CIBLE de cette montée de niveau.
  int _warlockTargetLevel(LevelUpStepData data) => data.currentLevel + 1;

  /// Quota d'invocations effectif, recalculé avec le pacte/les sorts mineurs
  /// choisis dans cette même montée de niveau — voir
  /// [InvocationSelectionRules.effectiveQuota].
  int _effectiveInvocationQuota(LevelUpStepData data) {
    if (!data.requiresInvocationSelection) return 0;
    return InvocationSelectionRules.effectiveQuota(
      data.availableInvocations,
      delta: data.invocationDelta,
      warlockLevel: _warlockTargetLevel(data),
      knownPact: _knownPactFor(data),
      knownCantripSpellIds: _knownCantripIdsFor(data),
    );
  }

  /// [_selectedInvocationIds] purgée des invocations devenues inéligibles
  /// (le joueur a pu revenir changer son pacte ou ses sorts mineurs) — seule
  /// source lue pour l'affichage, le récapitulatif et l'écriture : la
  /// sélection ne contient donc jamais d'invocation inéligible.
  List<String> _effectiveSelectedInvocationIds(LevelUpStepData data) {
    if (!data.requiresInvocationSelection) return const [];
    return InvocationSelectionRules.pruneSelection(
      _selectedInvocationIds,
      data.availableInvocations,
      quota: _effectiveInvocationQuota(data),
      warlockLevel: _warlockTargetLevel(data),
      knownPact: _knownPactFor(data),
      knownCantripSpellIds: _knownCantripIdsFor(data),
    );
  }

  /// Identifiants de sorts prêts pour `CharacterRepository.applyLevelUp`
  /// (paramètre `initialSpellIds`, nom conservé malgré la généralisation —
  /// voir sa documentation) — réutilise `SpellSelectionResolver.resolve`
  /// (même mécanisme que l'étape 9/9 "Récapitulatif" de l'assistant de
  /// création), qui ne fait ici que dédupliquer et résoudre les noms choisis
  /// en identifiants via le catalogue déjà chargé : `status` n'est pas
  /// utilisé (le statut `'connu'`/`'préparé'` est recalculé par le
  /// repository depuis `className`, jamais transporté ici). Liste vide si ce
  /// niveau ne déclenche aucune sélection de sorts.
  ///
  /// Y ajoute les sorts de la faveur de pacte ([_pactSpellIds]) : même
  /// statut 'connu' et même `source_class_id` (l'Occultiste, seule classe à
  /// proposer un pacte) que les sorts de classe de la même montée de niveau.
  List<int> _buildNewSpellIds(LevelUpStepData data) {
    final classSpellIds = data.requiresSpellSelection
        ? [
            for (final row in SpellSelectionResolver.resolve(
              cantripNames: _selectedNewCantrips,
              levelOneSpellNames: _selectedNewSpells,
              catalog: _spellCatalogFor(data)!,
              className: data.className,
            ))
              row.spellId,
          ]
        : const <int>[];
    return [
      ...classSpellIds,
      ..._pactSpellIds(data, alreadyPlanned: classSpellIds.toSet()),
    ];
  }

  /// `spells.id` des sorts innés raciaux à écrire pour
  /// `CharacterRepository.applyLevelUp` (paramètre `racialInnateSpellIds`) —
  /// jamais un choix du joueur (contrairement aux autres sorts de cette
  /// étape), simple reconversion de [LevelUpStepData.newRacialInnateSpells]
  /// (déjà filtrés contre les sorts connus par `levelUpStepDataProvider`, voir
  /// sa documentation) en identifiants.
  List<int> _racialInnateSpellIds(LevelUpStepData data) => [
    for (final grant in data.newRacialInnateSpells) grant.spellId,
  ];

  /// Identifiants d'invocations prêts pour `CharacterRepository.applyLevelUp`
  /// (paramètre `invocationIds`) — simple reconversion de
  /// [_selectedInvocationIds] (`String`, voir sa documentation) en `int`.
  List<int> _buildInvocationIds(LevelUpStepData data) {
    if (!data.requiresInvocationSelection) return const [];
    return [
      for (final id in _effectiveSelectedInvocationIds(data)) int.parse(id),
    ];
  }

  /// Initialise [_abilityAllocations] à 0 pour les 6 caractéristiques, une
  /// seule fois par niveau — appelée depuis `build()` (mutation de champ
  /// sans `setState`, même précédent que [_ensureRolled] ci-dessous : sûr
  /// tant qu'aucun rebuild n'est requis pour ce seul effet de bord).
  Map<String, int> _ensureAbilityAllocationsInitialized() {
    return _abilityAllocations ??= {
      for (final definition in abilityScoreDefinitions) definition.key: 0,
    };
  }

  void _goBackToSheet() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/characters/${widget.characterId}');
    }
  }

  /// Tap sur le lien "Voir l'historique des niveaux" de l'étape "Points de
  /// vie" (recettage direction-artistique du 13/09, point 3) — aucun écran
  /// d'historique des niveaux n'existe encore dans ce dépôt (aucune route
  /// dédiée trouvée à ce jour), donc pas de navigation possible pour
  /// l'instant : même texte/patron que
  /// `ProfileScreen`/`ProfileHelpScreen`/`ProfilePrivacyScreen`/
  /// `AppearanceAndBackstoryStepScreen` pour les fonctionnalités pas encore
  /// prêtes. À recâbler vers le vrai écran une fois qu'il existera.
  void _showLevelHistoryComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_l10n.levelUpScreenComingSoonSnackBar)),
    );
  }

  /// Résultat du jet de dé pour [_targetLevel], calculé une seule fois par
  /// niveau ("déjà résolu au montage", spec visuelle) : simple mutation de
  /// champ (pas de `setState`) — sûr à appeler depuis `build()`, contrairement
  /// à un appel à `setState` qui y serait interdit. [_reroll] reste le seul
  /// point d'entrée qui déclenche un vrai rebuild (lien "Relancer le dé").
  int _ensureRolled(int hitDie) {
    if (_rolledForLevel != _targetLevel) {
      _rolledValue = LevelUpHitPointsCalculator.rollHitDie(hitDie);
      _rolledForLevel = _targetLevel;
    }
    return _rolledValue!;
  }

  void _reroll(int hitDie) {
    setState(() {
      _rolledValue = LevelUpHitPointsCalculator.rollHitDie(hitDie);
      _rolledForLevel = _targetLevel;
    });
  }

  int _hpRolledValue(int hitDie) {
    return _hpMethod == _HpMethod.roll
        ? _ensureRolled(hitDie)
        : LevelUpHitPointsCalculator.averageValue(hitDie);
  }

  /// Gain de PV du niveau : dé (ou moyenne) + Constitution, plancher à 1,
  /// puis [bonus] fixe (`LevelUpStepData.hpBonusPerLevel`).
  int _hpGain({
    required int hitDie,
    required int constitutionModifier,
    required int bonus,
  }) {
    return LevelUpHitPointsCalculator.hpGain(
          rolledOrAverageValue: _hpRolledValue(hitDie),
          constitutionModifier: constitutionModifier,
        ) +
        bonus;
  }

  /// Construit le [LevelUpChoiceSelection] à envoyer à `applyLevelUp` depuis
  /// l'état de saisie de l'étape "Choix à faire", `null` si [data] n'en
  /// déclenchait aucun à ce niveau (comportement de l'increment 1,
  /// inchangé). Appelée seulement au moment d'appliquer (récapitulatif),
  /// jamais pendant la saisie — la validité de la sélection est déjà
  /// garantie à ce stade par le bouton "Continuer" désactivé de l'étape
  /// "Choix à faire" (voir [_canContinueChoiceStep]).
  LevelUpChoiceSelection? _buildChoiceSelection(LevelUpStepData data) {
    return switch (data.choiceKind) {
      null => null,
      LevelUpChoiceKind.abilityScoreImprovement =>
        _asiMethod == _AsiMethod.feat
            ? LevelUpChoiceSelection.feat(
                _selectedListOptionId!,
                featAbility: _featAbilityFor(_selectedFeat(data)),
              )
            : LevelUpChoiceSelection.abilityScoreImprovement({
                for (final entry
                    in _ensureAbilityAllocationsInitialized().entries)
                  if (entry.value > 0) entry.key: entry.value,
              }),
      LevelUpChoiceKind.subclass => LevelUpChoiceSelection.subclass(
        _selectedListOptionId!,
      ),
      LevelUpChoiceKind.fightingStyle => LevelUpChoiceSelection.fightingStyle(
        classFeatureId: data.choiceClassFeatureId!,
        chosenValue: _selectedListOptionId! as String,
      ),
      LevelUpChoiceKind.favoredEnemy => LevelUpChoiceSelection.favoredEnemy(
        classFeatureId: data.choiceClassFeatureId!,
        chosenValue: _selectedListOptionId! as String,
      ),
      LevelUpChoiceKind.pact => LevelUpChoiceSelection.pact(
        classFeatureId: data.choiceClassFeatureId!,
        chosenValue: _selectedListOptionId! as String,
      ),
    };
  }

  Future<void> _continueFromSummary(LevelUpStepData data) async {
    if (_isApplying) return;
    // Capturé avant le premier `await` (lint `use_build_context_synchronously`
    // — même convention que les lots précédents) : `context` reste valide
    // ici (appel synchrone), mais ne doit plus être relu après l'`await`
    // ci-dessous.
    final l10n = _l10n;
    setState(() {
      _isApplying = true;
      _applyError = null;
    });

    final repository = ref.read(characterRepositoryProvider);
    final hpRolled = _hpRolledValue(data.hitDie);
    final hpGain = _hpGain(
      hitDie: data.hitDie,
      constitutionModifier: data.constitutionModifier,
      bonus: data.hpBonusPerLevel,
    );
    final hpMethod = _hpMethod == _HpMethod.roll ? 'lance' : 'moyenne';

    try {
      await repository.applyLevelUp(
        characterId: widget.characterId,
        classId: data.classId,
        className: data.className,
        isMulticlassing: data.isMulticlassing,
        hpRolled: hpRolled,
        hpMethod: hpMethod,
        hpGain: hpGain,
        choice: _buildChoiceSelection(data),
        initialSpellIds: _buildNewSpellIds(data),
        invocationIds: _buildInvocationIds(data),
        elementalDisciplineNames: _buildElementalDisciplineNames(data),
        maneuverNames: _buildManeuverNames(data),
        arcaneShotNames: _buildArcaneShotNames(data),
        runeNames: _buildRuneNames(data),
        infusionNames: _buildInfusionNames(data),
        infusionSwap: _buildInfusionSwap(data),
        metamagicNames: _buildMetamagicNames(data),
        metamagicSwap: _buildMetamagicSwap(data),
        expertiseSkillIds: _buildExpertiseSkillIds(data),
        expertiseThievesToolsSubstitution: _expertiseThievesToolsSelected,
        draconicAncestryDamageType: _buildDraconicAncestryDamageType(data),
        racialInnateSpellIds: _racialInnateSpellIds(data),
      );

      ref.invalidate(characterDetailProvider(widget.characterId));
      _levelsAppliedThisSession++;

      if (!mounted) return;

      // Montée de niveau purement manuelle depuis le ticket #341 : plus de
      // chaînage automatique par seuil XP franchi, même après un niveau
      // validé avec succès — le joueur revient toujours à la fiche et doit
      // retaper lui-même sur "Monter de niveau" pour le niveau suivant.
      _goBackToSheet();
    } on CharacterFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isApplying = false;
        _applyError = failure.localized(context);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isApplying = false;
        _applyError = l10n.levelUpScreenGenericApplyError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(
      levelUpStepDataProvider(
        characterId: widget.characterId,
        targetLevel: _targetLevel,
        multiclassClassId: _committedMulticlassClassId,
        continueClassId: _committedContinueClassId,
      ),
    );

    return SceneScaffold(
      body: SafeArea(
        child: dataAsync.when(
          data: _buildData,
          loading: () => Column(
            children: [
              LevelUpHeader(eyebrow: _l10n.levelUpScreenEyebrow),
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.goldEnd),
                ),
              ),
            ],
          ),
          error: (error, stackTrace) => Column(
            children: [
              LevelUpHeader(eyebrow: _l10n.levelUpScreenEyebrow),
              Expanded(
                child: _ErrorState(
                  message: error is CharacterFailure
                      ? error.localized(context)
                      : _l10n.levelUpScreenGenericLoadError,
                  // Invalide `characterDetailProvider` *aussi*, pas
                  // seulement `levelUpStepDataProvider` — même bug déjà
                  // corrigé sur les écrans combinateurs de l'assistant de
                  // création (voir `summary_step_screen.dart`) : invalider
                  // seulement le provider combiné ne force pas un nouvel
                  // appel réseau sur le provider feuille qui a échoué.
                  onRetry: () {
                    ref.invalidate(characterDetailProvider(widget.characterId));
                    ref.invalidate(
                      levelUpStepDataProvider(
                        characterId: widget.characterId,
                        targetLevel: _targetLevel,
                        multiclassClassId: _committedMulticlassClassId,
                        continueClassId: _committedContinueClassId,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `true` si l'étape `classDecision` doit être affichée : au moins une
  /// vraie décision à prendre, soit "continuer QUELLE classe" (personnage
  /// multiclassé, `continueOptions.length > 1`), soit "continuer ou
  /// multiclasser" (`multiclassOptions` non vide, comportement historique).
  /// `false` dans l'immense majorité des cas (personnage mono-classé sans
  /// classe éligible au multiclassage) : `continueOptions` contient alors
  /// toujours exactement une entrée (la primaire), voir
  /// `presentation/providers/level_up_provider.dart::LevelUpStepData.continueOptions`.
  bool _hasClassDecision(LevelUpStepData data) =>
      data.continueOptions.length > 1 || data.multiclassOptions.isNotEmpty;

  Widget _buildData(LevelUpStepData data) {
    // `classDecision` passe avant *tout le reste*, y compris `blockReason` :
    // un niveau où la classe actuelle est bloquée peut redevenir jouable si
    // le joueur choisit de multiclasser (la nouvelle classe démarre à son
    // niveau 1, jamais bloqué pour cette raison), ou en continuant une AUTRE
    // classe déjà possédée non bloquée à ce niveau — spec visuelle
    // direction-artistique section 1. Invisible (mutation sans `setState`,
    // même précédent que [_ensureRolled]) dès que [_hasClassDecision] est
    // faux, cas de loin le plus fréquent.
    if (_phase == _LevelUpPhase.classDecision) {
      if (!_hasClassDecision(data)) {
        _phase = _LevelUpPhase.announcement;
      } else {
        return _buildClassDecision(data);
      }
    }
    // L'annonce passe *avant* la vérification de `blockReason` : le joueur a
    // atteint ce niveau indépendamment de la capacité de l'app à
    // l'accompagner sur l'étape suivante (spec visuelle direction-artistique,
    // "Montée de niveau (style scène)").
    if (_phase == _LevelUpPhase.announcement) {
      return _buildAnnouncement(data);
    }
    if (data.blockReason != null) {
      return _buildBlocked(data);
    }
    return switch (_phase) {
      _LevelUpPhase.classDecision => _buildClassDecision(data),
      _LevelUpPhase.announcement => _buildAnnouncement(data),
      _LevelUpPhase.hitPoints => _buildHpStep(data),
      _LevelUpPhase.abilities => _buildAbilitiesStep(data),
      _LevelUpPhase.choice => _buildChoiceStep(data),
      _LevelUpPhase.spells => _buildSpellsStep(data),
      _LevelUpPhase.invocations => _buildInvocationsStep(data),
      _LevelUpPhase.elementalDisciplines => _buildElementalDisciplinesStep(
        data,
      ),
      _LevelUpPhase.maneuvers => _buildManeuversStep(data),
      _LevelUpPhase.arcaneShots => _buildArcaneShotsStep(data),
      _LevelUpPhase.runes => _buildRunesStep(data),
      _LevelUpPhase.infusions => _buildInfusionsStep(data),
      _LevelUpPhase.metamagie => _buildMetamagicStep(data),
      _LevelUpPhase.expertise => _buildExpertiseStep(data),
      _LevelUpPhase.draconicAncestry => _buildDraconicAncestryStep(data),
      _LevelUpPhase.summary => _buildSummary(data),
    };
  }

  /// Présélectionne [_classDecisionSelection] sur la classe primaire de
  /// [data.continueOptions] au premier affichage de l'étape `classDecision`
  /// pour ce niveau — simple mutation de champ (pas de `setState`), même
  /// précédent que [_ensureRolled]/[_ensureAbilityAllocationsInitialized] :
  /// sûr tant qu'aucun rebuild n'est requis pour ce seul effet de bord.
  /// `orElse` défensif (ne devrait jamais arriver : une des entrées de
  /// `continueOptions` est toujours marquée `isPrimary`, voir
  /// `domain/character_detail.dart::CharacterDetail.primaryClass`).
  _ClassDecisionSelection _ensureClassDecisionSelected(LevelUpStepData data) {
    return _classDecisionSelection ??= _ClassDecisionSelection.continueClass(
      data.continueOptions
          .firstWhere(
            (option) => option.isPrimary,
            orElse: () => data.continueOptions.first,
          )
          .classId,
    );
  }

  /// Étape `classDecision` — affichée uniquement quand [_hasClassDecision]
  /// est vrai (voir [_buildData]). Réutilise [SelectableOptionTile] (choix
  /// exclusif), posé directement sur le fond scène, sans carte parchemin
  /// englobante — spec visuelle direction-artistique section 2. Pas de
  /// `stepLabel` (même statut que l'annonce/le récapitulatif : cette étape
  /// n'est pas numérotée). Une tuile "Continuer en {classe}" par entrée de
  /// [LevelUpStepData.continueOptions] (primaire incluse, plus jamais un cas
  /// spécial câblé en dur), suivie d'une tuile "Se multiclasser en {classe}"
  /// par entrée de [LevelUpStepData.multiclassOptions] (inchangé).
  Widget _buildClassDecision(LevelUpStepData data) {
    _ensureClassDecisionSelected(data);
    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _l10n.levelUpScreenClassDecisionInstruction,
                  style: AppTypography.body(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOnWood,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < data.continueOptions.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  _continueOptionTile(data, data.continueOptions[i]),
                ],
                for (var i = 0; i < data.multiclassOptions.length; i++) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _multiclassOptionTile(data.multiclassOptions[i], index: i),
                ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: _goBackToSheet,
          // Toujours actif : la primaire est présélectionnée par défaut (voir
          // [_ensureClassDecisionSelected]), spec visuelle section 2.
          onContinue: () => setState(() {
            final selection = _classDecisionSelection!;
            if (selection.isMulticlass) {
              _committedMulticlassClassId = selection.classId;
              _committedContinueClassId = null;
            } else {
              _committedMulticlassClassId = null;
              // `null` plutôt que `selection.classId` quand la primaire est
              // choisie (comportement historique, voir la doc de
              // [_committedContinueClassId]) : `data` reflète déjà "continuer
              // la primaire" par défaut tant que rien n'a été commis, donc
              // committer explicitement son `classId` ne changerait aucune
              // donnée mais forcerait `levelUpStepDataProvider` à réévaluer
              // sous une nouvelle clé (argument différent), et donc à
              // reformuler une requête réseau identique pour rien —
              // uniquement les classes SECONDAIRES ont besoin d'un
              // `continueClassId` explicite.
              final isPrimarySelection = data.continueOptions.any(
                (option) =>
                    option.isPrimary && option.classId == selection.classId,
              );
              _committedContinueClassId = isPrimarySelection
                  ? null
                  : selection.classId;
            }
            _phase = _LevelUpPhase.announcement;
          }),
        ),
      ],
    );
  }

  /// Une tuile "Continuer en {classe}" de l'étape `classDecision` — une par
  /// entrée de [LevelUpStepData.continueOptions] (primaire incluse).
  ///
  /// **Amélioration recommandée par la direction artistique (appliquée)** :
  /// si la classe PRIMAIRE est bloquée à ce niveau (`data.blockReason`, non
  /// nul quand le personnage n'est pas en train de multiclasser — voir
  /// `presentation/providers/level_up_provider.dart` : `data` reflète
  /// toujours "continuer la primaire" tant que ce niveau n'a pas encore été
  /// commis, voir [_committedContinueClassId]), le sous-titre DE LA TUILE
  /// PRIMAIRE change pour signaler le blocage à venir *avant* que le joueur
  /// ne valide "Continuer" et ne tombe sur l'écran de blocage — pour que
  /// l'alternative "multiclasser" (ou continuer une autre classe) soit
  /// visible en premier. Le badge passe alors en `Icons.lock_outline`/
  /// `accent.brick` (adaptation : le composant partagé [SelectableOptionTile]
  /// n'a pas de slot d'icône dédié à droite de la ligne, contrairement au
  /// balisage suggéré par la spec visuelle — un changement du badge
  /// [leading] déjà existant reste le compromis le plus proche sans modifier
  /// ce composant partagé, à valider par le chef de projet si un slot dédié
  /// est souhaité). Aucune information de blocage n'est en revanche
  /// disponible pour une tuile "Continuer" secondaire tant qu'elle n'a pas
  /// été commise (le blocage d'une classe secondaire ne peut être vérifié
  /// qu'après avoir explicitement choisi de la continuer, sur l'étape
  /// suivante — voir [_buildBlocked]).
  Widget _continueOptionTile(
    LevelUpStepData data,
    LevelUpContinueOption option,
  ) {
    final isBlocked =
        option.isPrimary && !data.isMulticlassing && data.blockReason != null;
    return SelectableOptionTile(
      title: _l10n.levelUpScreenContinueClassOptionTitle(option.className),
      subtitle: isBlocked
          ? _l10n.levelUpScreenContinueClassBlockedSubtitle
          : _l10n.levelUpScreenContinueClassSubtitle(
              option.currentLevel,
              option.currentLevel + 1,
            ),
      selected:
          !_classDecisionSelection!.isMulticlass &&
          _classDecisionSelection!.classId == option.classId,
      onTap: () => setState(
        () => _classDecisionSelection = _ClassDecisionSelection.continueClass(
          option.classId,
        ),
      ),
      leading: isBlocked
          ? const AccentIconBadge(
              icon: Icons.lock_outline,
              color: AppColors.accentBrick,
            )
          : const AccentIconBadge(icon: Icons.shield, color: AppColors.goldEnd),
    );
  }

  /// Une tuile "Se multiclasser en {classe}" de l'étape `classDecision`.
  Widget _multiclassOptionTile(
    LevelUpMulticlassOption option, {
    required int index,
  }) {
    return SelectableOptionTile(
      title: _l10n.levelUpScreenMulticlassOptionTitle(option.className),
      subtitle: _l10n.levelUpScreenMulticlassOptionSubtitle(
        option.satisfiedAbilityLabels.join(', '),
      ),
      selected:
          _classDecisionSelection!.isMulticlass &&
          _classDecisionSelection!.classId == option.classId,
      onTap: () => setState(
        () => _classDecisionSelection = _ClassDecisionSelection.multiclass(
          option.classId,
        ),
      ),
      leading: AccentIconBadge(index: index, icon: Icons.call_split),
    );
  }

  /// Bandeau de contexte affiché en tête de toutes les étapes concernant la
  /// nouvelle classe, tant que le multiclassage est en cours (Points de
  /// vie/Aptitudes/Choix/Sorts/Récapitulatif) — spec visuelle
  /// direction-artistique section 4a. N'appelle jamais cette méthode sans
  /// avoir vérifié `data.isMulticlassing` au préalable (utilise
  /// `data.multiclassClassName!`, non nul dans ce cas).
  Widget _multiclassInfoBanner(LevelUpStepData data) {
    return InfoBanner(
      icon: Icons.call_split,
      message: _l10n.levelUpScreenMulticlassInfoBanner(
        data.multiclassClassName!,
      ),
    );
  }

  /// Annonce affichée avant les étapes de chaque niveau du chaînage
  /// ("Vous passez au niveau N !", résumé de ce qui est gagné) — spec
  /// visuelle direction-artistique, "Montée de niveau (style scène)" :
  /// header (icône bouclier déjà intégrée à [LevelUpHeader]) suivi
  /// directement de la carte parchemin, sans sous-titre ni icône
  /// supplémentaire entre les deux.
  ///
  /// a) Aptitudes de classe automatiques : détail complet, gains purs déjà
  /// calculés — même [GainRow]/état vide que l'étape "Aptitudes".
  /// b) Étapes à venir (Choix/Sorts) : simple teaser de présence, jamais de
  /// résultat — voir [_UpcomingStepRow].
  /// c) Points de vie : volontairement absent, le gain dépend d'un choix
  /// (jet/moyenne) pas encore fait à ce stade.
  Widget _buildAnnouncement(LevelUpStepData data) {
    // `blockReason` prime sur `choiceKind`/`spellSlotChanges` : ces deux
    // champs sont calculés indépendamment du blocage (voir
    // `level_up_provider.dart`), et peuvent donc être non nuls/non vides
    // pour un niveau qui va justement bloquer juste après cette annonce —
    // auquel cas l'étape correspondante ne sera jamais atteinte cette
    // session (l'écran de blocage qui suit gère déjà la communication de ce
    // cas, voir [_buildBlocked]).
    final hasUpcoming =
        data.blockReason == null &&
        (data.choiceKind != null ||
            _hasSpellsStep(data) ||
            _hasInvocationsStep(data) ||
            _hasElementalDisciplinesStep(data) ||
            _hasManeuversStep(data) ||
            _hasArcaneShotsStep(data) ||
            _hasRunesStep(data) ||
            _hasInfusionsStep(data));

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: _ParchmentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data.automaticFeatures.isEmpty)
                    const _EmptyFeaturesState()
                  else
                    for (var i = 0; i < data.automaticFeatures.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      GainRow(
                        icon: Icons.star,
                        color: AppColors.accentTeal,
                        title: _l10n.levelUpScreenNewFeatureTitle,
                        subtitle: data.automaticFeatures[i].name,
                      ),
                    ],
                  if (hasUpcoming) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _l10n.levelUpScreenUpcomingStepsTitle,
                      style: AppTypography.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (data.choiceKind != null) ...[
                      _UpcomingStepRow(
                        icon: Icons.checklist,
                        color: AppColors.accentBlue,
                        label: _l10n.levelUpScreenUpcomingChoiceStep(
                          _choiceStepLabel(data.choiceKind!),
                        ),
                      ),
                      if (_hasSpellsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_hasSpellsStep(data)) ...[
                      _UpcomingStepRow(
                        icon: Icons.auto_awesome,
                        color: AppColors.accentViolet,
                        label: _l10n.levelUpScreenUpcomingSpellsStep,
                      ),
                      if (_hasInvocationsStep(data) ||
                          _hasElementalDisciplinesStep(data) ||
                          _hasManeuversStep(data) ||
                          _hasArcaneShotsStep(data) ||
                          _hasRunesStep(data) ||
                          _hasInfusionsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    // Décision assumée au-delà de la spec visuelle littérale
                    // (qui ne couvrait que les sections "Choix à faire"/
                    // "Sorts" de cette annonce) : même traitement "teaser"
                    // pour l'étape "Invocations"/"Disciplines élémentaires"/
                    // "Manœuvres"/"Tirs arcaniques"/"Runes"/"Infusions", par
                    // cohérence avec les autres — à valider par le chef de
                    // projet si un désaccord existe sur ce point.
                    if (_hasInvocationsStep(data)) ...[
                      _UpcomingStepRow(
                        icon: Icons.remove_red_eye,
                        color: AppColors.accentViolet,
                        label: _l10n.levelUpScreenUpcomingInvocationsStep,
                      ),
                      if (_hasElementalDisciplinesStep(data) ||
                          _hasManeuversStep(data) ||
                          _hasArcaneShotsStep(data) ||
                          _hasRunesStep(data) ||
                          _hasInfusionsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_hasElementalDisciplinesStep(data)) ...[
                      _UpcomingStepRow(
                        icon: Icons.whatshot,
                        color: AppColors.accentBrick,
                        label:
                            _l10n.levelUpScreenUpcomingElementalDisciplinesStep,
                      ),
                      if (_hasManeuversStep(data) ||
                          _hasArcaneShotsStep(data) ||
                          _hasRunesStep(data) ||
                          _hasInfusionsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_hasManeuversStep(data)) ...[
                      _UpcomingStepRow(
                        icon: Icons.shield_moon,
                        color: AppColors.accentBlue,
                        label: _l10n.levelUpScreenUpcomingManeuversStep,
                      ),
                      if (_hasArcaneShotsStep(data) ||
                          _hasRunesStep(data) ||
                          _hasInfusionsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_hasArcaneShotsStep(data)) ...[
                      _UpcomingStepRow(
                        icon: Icons.gps_fixed,
                        color: AppColors.accentBrick,
                        label: _l10n.levelUpScreenUpcomingArcaneShotsStep,
                      ),
                      if (_hasRunesStep(data) || _hasInfusionsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_hasRunesStep(data)) ...[
                      _UpcomingStepRow(
                        icon: Icons.font_download,
                        color: AppColors.accentTeal,
                        label: _l10n.levelUpScreenUpcomingRunesStep,
                      ),
                      if (_hasInfusionsStep(data))
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_hasInfusionsStep(data))
                      _UpcomingStepRow(
                        icon: Icons.science,
                        color: AppColors.accentViolet,
                        label: _l10n.levelUpScreenUpcomingInfusionsStep,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: PrimaryButton(
            label: _l10n.levelUpScreenContinueButton,
            // `blockReason` n'est volontairement pas testé ici : le
            // prochain `_buildData` s'en charge une fois `_phase` sorti de
            // `announcement` (voir la documentation ci-dessus).
            onPressed: () => setState(() => _phase = _LevelUpPhase.hitPoints),
          ),
        ),
      ],
    );
  }

  /// `true` si l'étape "Sorts" doit être affichée à ce niveau : soit un
  /// changement d'emplacements est calculé (increment 3, inchangé), soit une
  /// sélection de nouveaux sorts/cantrips connus est requise — TOUTE montée
  /// de niveau d'une classe "à sorts connus" qui en apprend (multiclassage
  /// niveau 1 OU classe continuée > niveau 1, voir
  /// [LevelUpStepData.requiresSpellSelection] et
  /// `domain/spells_known_progression.dart`) — les deux ne s'excluent pas
  /// mutuellement dans l'affichage (une nouvelle classe demi-lanceuse comme
  /// le Rôdeur peut n'avoir *aucun* changement d'emplacements à son niveau
  /// interne 1 tout en nécessitant malgré tout une sélection de sorts
  /// connus, voir `character_creation/domain/spellcasting_rules.dart`).
  bool _hasSpellsStep(LevelUpStepData data) =>
      data.spellSlotChanges.isNotEmpty ||
      data.requiresSpellSelection ||
      data.pactSlotChange != null ||
      _pactCantripQuota(data) > 0;

  /// `true` si l'étape "Invocations" doit être affichée à ce niveau —
  /// Occultiste uniquement, voir [LevelUpStepData.requiresInvocationSelection].
  bool _hasInvocationsStep(LevelUpStepData data) =>
      data.requiresInvocationSelection;

  /// `true` si l'étape "Disciplines élémentaires" doit être affichée à ce
  /// niveau — Moine, Voie des quatre éléments uniquement, voir
  /// [LevelUpStepData.requiresElementalDisciplineSelection].
  ///
  /// Dépend du quota EFFECTIF ([_effectiveElementalDisciplineQuota]), jamais
  /// du seul [LevelUpStepData.requiresElementalDisciplineSelection] (bug de
  /// régression corrigé le 19/10/2026) : au niveau 3, ce dernier reste
  /// optimiste tant que la sous-classe n'est pas choisie dans cette même
  /// montée de niveau (voir la doc du provider) — [_monkSubclassIdFor]/
  /// [_availableElementalDisciplinesFor] résolvent la sous-classe
  /// EFFECTIVEMENT choisie (ou déjà connue aux niveaux 6/11/17), ce qui
  /// donne un quota de 0 — donc une étape absente — pour toute sous-classe
  /// autre que Voie des quatre éléments, sans code dédié supplémentaire.
  bool _hasElementalDisciplinesStep(LevelUpStepData data) =>
      _effectiveElementalDisciplineQuota(data) > 0;

  /// `true` si l'étape "Manœuvres" doit être affichée à ce niveau —
  /// Guerrier, Maître de guerre uniquement, voir
  /// [LevelUpStepData.requiresManeuverSelection]. Même rationale que
  /// [_hasElementalDisciplinesStep] (dépend du quota EFFECTIF
  /// [_effectiveManeuverQuota], jamais du seul
  /// [LevelUpStepData.requiresManeuverSelection] — même garde-fou contre la
  /// régression "toute sous-classe de la classe concernée déclenche
  /// l'étape").
  bool _hasManeuversStep(LevelUpStepData data) =>
      _effectiveManeuverQuota(data) > 0;

  /// `true` si l'étape "Tirs arcaniques" doit être affichée à ce niveau —
  /// Guerrier, Archer arcanique uniquement, voir
  /// [LevelUpStepData.requiresArcaneShotSelection]. Même rationale que
  /// [_hasManeuversStep] (dépend du quota EFFECTIF
  /// [_effectiveArcaneShotQuota]).
  bool _hasArcaneShotsStep(LevelUpStepData data) =>
      _effectiveArcaneShotQuota(data) > 0;

  /// `true` si l'étape "Runes" doit être affichée à ce niveau — Guerrier,
  /// Chevalier runique uniquement, voir [LevelUpStepData.requiresRuneSelection].
  /// Même rationale que [_hasManeuversStep].
  bool _hasRunesStep(LevelUpStepData data) => _effectiveRuneQuota(data) > 0;

  /// `true` si l'étape "Infusions" doit être affichée à ce niveau —
  /// Artificier uniquement. **Contrairement aux autres `_hasXxxStep`** :
  /// vrai dès que [LevelUpStepData.canSwapInfusion] l'est, même si le quota
  /// effectif de NOUVELLES infusions est nul — l'échange RAW-exact (voir
  /// `domain/level_up_infusion_swap.dart`, D93 de `docs/dette-technique.md`)
  /// reste proposé à CHAQUE niveau d'Artificier.
  bool _hasInfusionsStep(LevelUpStepData data) =>
      _effectiveInfusionQuota(data) > 0 || data.canSwapInfusion;

  /// `true` si l'étape "Métamagie" doit être affichée à ce niveau —
  /// Ensorceleur uniquement. Même exception que [_hasInfusionsStep] :
  /// vrai dès que [LevelUpStepData.canSwapMetamagic] l'est, même si le
  /// quota effectif de NOUVELLES options est nul.
  bool _hasMetamagicStep(LevelUpStepData data) =>
      _effectiveMetamagicQuota(data) > 0 || data.canSwapMetamagic;

  /// `true` si l'étape "Expertise" doit être affichée à ce niveau — Barde/
  /// Roublard uniquement, voir [LevelUpStepData.requiresExpertiseSelection].
  bool _hasExpertiseStep(LevelUpStepData data) => data.expertiseQuota > 0;

  /// `true` si l'étape "Ascendance draconique" doit être affichée à ce
  /// niveau — Ensorceleur, Lignage draconique, niveau 1 UNIQUEMENT.
  /// **Contrairement aux autres `_hasXxxStep`** : ne suffit pas que
  /// [LevelUpStepData.requiresDraconicAncestrySelection] soit vrai, le
  /// catalogue candidat doit aussi être non vide (contenu pas encore peuplé
  /// au moment de l'écriture de cette méthode, voir
  /// `domain/level_up_draconic_ancestry_option.dart`) : jamais piéger le
  /// joueur dans une étape obligatoire sans aucune option sélectionnable.
  bool _hasDraconicAncestryStep(LevelUpStepData data) =>
      data.requiresDraconicAncestrySelection &&
      _availableDraconicAncestryOptionsFor(data).isNotEmpty;

  /// 3 à 14 selon les étapes déclenchées à ce niveau — spec visuelle
  /// direction-artistique : [LevelUpStepData.choiceKind] non nul ajoute
  /// l'étape "Choix à faire" (increment 2, inchangé), [_hasSpellsStep]
  /// ajoute l'étape "Sorts", [_hasInvocationsStep] ajoute l'étape
  /// "Invocations", [_hasElementalDisciplinesStep] ajoute l'étape
  /// "Disciplines élémentaires", [_hasManeuversStep]/[_hasArcaneShotsStep]/
  /// [_hasRunesStep] ajoutent respectivement les étapes "Manœuvres"/"Tirs
  /// arcaniques"/"Runes", [_hasInfusionsStep] ajoute l'étape "Infusions"
  /// (ces 6 dernières mutuellement exclusives en pratique — chaque
  /// mécanique est gatée par une classe/sous-classe distincte, voir
  /// [_LevelUpPhase.elementalDisciplines]/[_LevelUpPhase.maneuvers]/
  /// [_LevelUpPhase.arcaneShots]/[_LevelUpPhase.runes]/
  /// [_LevelUpPhase.infusions]).
  int _totalSteps(LevelUpStepData data) =>
      3 +
      (data.choiceKind != null ? 1 : 0) +
      (_hasSpellsStep(data) ? 1 : 0) +
      (_hasInvocationsStep(data) ? 1 : 0) +
      (_hasElementalDisciplinesStep(data) ? 1 : 0) +
      (_hasManeuversStep(data) ? 1 : 0) +
      (_hasArcaneShotsStep(data) ? 1 : 0) +
      (_hasRunesStep(data) ? 1 : 0) +
      (_hasInfusionsStep(data) ? 1 : 0) +
      (_hasMetamagicStep(data) ? 1 : 0) +
      (_hasExpertiseStep(data) ? 1 : 0) +
      (_hasDraconicAncestryStep(data) ? 1 : 0);

  /// Première étape déclenchée parmi "Métamagie"/"Expertise"/"Ascendance
  /// draconique", dans cet ordre de chaînage (voir [_LevelUpPhase]) — le
  /// récapitulatif si aucune n'est déclenchée. Factorisée ici (réutilisée
  /// par tous les `_phaseAfterXxx` dont la chaîne se poursuivait
  /// auparavant directement vers [_LevelUpPhase.summary] après "Infusions"
  /// — même rôle que [_firstStepAfterInvocationsFamily] pour la famille
  /// précédente).
  _LevelUpPhase _firstStepAfterInfusionsFamily(LevelUpStepData data) {
    if (_hasMetamagicStep(data)) return _LevelUpPhase.metamagie;
    if (_hasExpertiseStep(data)) return _LevelUpPhase.expertise;
    if (_hasDraconicAncestryStep(data)) return _LevelUpPhase.draconicAncestry;
    return _LevelUpPhase.summary;
  }

  /// Première étape déclenchée parmi "Invocations"/"Disciplines
  /// élémentaires"/"Manœuvres"/"Tirs arcaniques"/"Runes"/"Infusions", dans
  /// cet ordre de chaînage (voir [_LevelUpPhase]) — le récapitulatif si
  /// aucune n'est déclenchée. Factorisée ici (réutilisée par
  /// [_phaseAfterChoiceOrAbilities] et [_phaseAfterSpells], qui partagent
  /// exactement ce même chaînage une fois leur propre étape franchie).
  _LevelUpPhase _firstStepAfterInvocationsFamily(LevelUpStepData data) {
    if (_hasInvocationsStep(data)) return _LevelUpPhase.invocations;
    if (_hasElementalDisciplinesStep(data)) {
      return _LevelUpPhase.elementalDisciplines;
    }
    if (_hasManeuversStep(data)) return _LevelUpPhase.maneuvers;
    if (_hasArcaneShotsStep(data)) return _LevelUpPhase.arcaneShots;
    if (_hasRunesStep(data)) return _LevelUpPhase.runes;
    if (_hasInfusionsStep(data)) return _LevelUpPhase.infusions;
    return _firstStepAfterInfusionsFamily(data);
  }

  /// Étape suivante une fois "Aptitudes"/"Choix à faire" franchies : l'étape
  /// "Sorts" si ce niveau la déclenche ([_hasSpellsStep]), sinon la première
  /// étape déclenchée parmi "Invocations"/"Disciplines élémentaires"/
  /// "Manœuvres"/"Tirs arcaniques"/"Runes"/"Infusions"
  /// ([_firstStepAfterInvocationsFamily]) — même logique de chaînage
  /// conditionnel que [LevelUpChoiceKind] pour l'étape "Choix à faire".
  /// Couvre aussi le cas défensif "condition d'affichage vraie mais 0
  /// changement calculé" (spec visuelle direction-artistique section 4) : ce
  /// cas ne devrait jamais se produire en pratique pour la branche
  /// mono-classe historique (voir
  /// `domain/spell_slot_progression.dart::SpellSlotProgression.changesFor`),
  /// mais une liste vide retombe naturellement ici sur le récapitulatif,
  /// sans code dédié supplémentaire.
  _LevelUpPhase _phaseAfterChoiceOrAbilities(LevelUpStepData data) {
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    return _firstStepAfterInvocationsFamily(data);
  }

  /// Étape suivante une fois "Sorts" franchie — même chaînage que
  /// [_phaseAfterChoiceOrAbilities] une fois "Sorts" lui-même écarté, voir
  /// [_firstStepAfterInvocationsFamily].
  _LevelUpPhase _phaseAfterSpells(LevelUpStepData data) =>
      _firstStepAfterInvocationsFamily(data);

  /// Étape précédente de "Invocations" ("Retour") : l'étape "Sorts" si ce
  /// niveau la déclenche ([_hasSpellsStep]), sinon "Choix à faire" si
  /// déclenchée, sinon "Aptitudes" — même logique de repli que le "Retour"
  /// existant de l'étape "Sorts".
  _LevelUpPhase _phaseBeforeInvocations(LevelUpStepData data) {
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    if (data.choiceKind != null) return _LevelUpPhase.choice;
    return _LevelUpPhase.abilities;
  }

  /// Étape suivante une fois "Invocations" franchie : la première étape
  /// déclenchée parmi "Disciplines élémentaires"/"Manœuvres"/"Tirs
  /// arcaniques"/"Runes"/"Infusions" — aucune ne devrait jamais être
  /// déclenchée en même temps que "Invocations" en pratique (mutuellement
  /// exclusives, chacune gatée par une classe distincte), le récapitulatif
  /// sinon.
  _LevelUpPhase _phaseAfterInvocations(LevelUpStepData data) {
    if (_hasElementalDisciplinesStep(data)) {
      return _LevelUpPhase.elementalDisciplines;
    }
    if (_hasManeuversStep(data)) return _LevelUpPhase.maneuvers;
    if (_hasArcaneShotsStep(data)) return _LevelUpPhase.arcaneShots;
    if (_hasRunesStep(data)) return _LevelUpPhase.runes;
    if (_hasInfusionsStep(data)) return _LevelUpPhase.infusions;
    return _firstStepAfterInfusionsFamily(data);
  }

  /// Étape précédente de "Disciplines élémentaires" ("Retour") : l'étape
  /// "Invocations" si ce niveau la déclenche ([_hasInvocationsStep], ne
  /// devrait jamais arriver en pratique), sinon "Sorts" si déclenchée,
  /// sinon "Choix à faire" si déclenchée, sinon "Aptitudes" — même logique
  /// de repli que [_phaseBeforeInvocations].
  _LevelUpPhase _phaseBeforeElementalDisciplines(LevelUpStepData data) {
    if (_hasInvocationsStep(data)) return _LevelUpPhase.invocations;
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    if (data.choiceKind != null) return _LevelUpPhase.choice;
    return _LevelUpPhase.abilities;
  }

  /// Étape suivante une fois "Disciplines élémentaires" franchie : la
  /// première étape déclenchée parmi "Manœuvres"/"Tirs arcaniques"/
  /// "Runes"/"Infusions" — aucune ne devrait jamais être déclenchée en même
  /// temps en pratique (mutuellement exclusives), le récapitulatif sinon.
  _LevelUpPhase _phaseAfterElementalDisciplines(LevelUpStepData data) {
    if (_hasManeuversStep(data)) return _LevelUpPhase.maneuvers;
    if (_hasArcaneShotsStep(data)) return _LevelUpPhase.arcaneShots;
    if (_hasRunesStep(data)) return _LevelUpPhase.runes;
    if (_hasInfusionsStep(data)) return _LevelUpPhase.infusions;
    return _firstStepAfterInfusionsFamily(data);
  }

  /// Étape précédente de "Manœuvres" ("Retour") : l'étape "Disciplines
  /// élémentaires" si ce niveau la déclenche
  /// ([_hasElementalDisciplinesStep], ne devrait jamais arriver en
  /// pratique), sinon "Invocations" si déclenchée (ne devrait jamais arriver
  /// non plus), sinon "Sorts" si déclenchée, sinon "Choix à faire" si
  /// déclenchée, sinon "Aptitudes" — même logique de repli que
  /// [_phaseBeforeElementalDisciplines].
  _LevelUpPhase _phaseBeforeManeuvers(LevelUpStepData data) {
    if (_hasElementalDisciplinesStep(data)) {
      return _LevelUpPhase.elementalDisciplines;
    }
    if (_hasInvocationsStep(data)) return _LevelUpPhase.invocations;
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    if (data.choiceKind != null) return _LevelUpPhase.choice;
    return _LevelUpPhase.abilities;
  }

  /// Étape suivante une fois "Manœuvres" franchie : la première étape
  /// déclenchée parmi "Tirs arcaniques"/"Runes"/"Infusions" — aucune ne
  /// devrait jamais être déclenchée en même temps en pratique (mutuellement
  /// exclusives : 3 sous-classes de Guerrier différentes), le récapitulatif
  /// sinon.
  _LevelUpPhase _phaseAfterManeuvers(LevelUpStepData data) {
    if (_hasArcaneShotsStep(data)) return _LevelUpPhase.arcaneShots;
    if (_hasRunesStep(data)) return _LevelUpPhase.runes;
    if (_hasInfusionsStep(data)) return _LevelUpPhase.infusions;
    return _firstStepAfterInfusionsFamily(data);
  }

  /// Étape précédente de "Tirs arcaniques" ("Retour") : même logique de
  /// repli que [_phaseBeforeManeuvers], avec "Manœuvres" en plus (ne
  /// devrait jamais arriver en pratique non plus).
  _LevelUpPhase _phaseBeforeArcaneShots(LevelUpStepData data) {
    if (_hasManeuversStep(data)) return _LevelUpPhase.maneuvers;
    if (_hasElementalDisciplinesStep(data)) {
      return _LevelUpPhase.elementalDisciplines;
    }
    if (_hasInvocationsStep(data)) return _LevelUpPhase.invocations;
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    if (data.choiceKind != null) return _LevelUpPhase.choice;
    return _LevelUpPhase.abilities;
  }

  /// Étape suivante une fois "Tirs arcaniques" franchie : la première étape
  /// déclenchée parmi "Runes"/"Infusions" (mutuellement exclusives en
  /// pratique), le récapitulatif sinon.
  _LevelUpPhase _phaseAfterArcaneShots(LevelUpStepData data) {
    if (_hasRunesStep(data)) return _LevelUpPhase.runes;
    if (_hasInfusionsStep(data)) return _LevelUpPhase.infusions;
    return _firstStepAfterInfusionsFamily(data);
  }

  /// Étape précédente de "Runes" ("Retour") : même logique de repli que
  /// [_phaseBeforeArcaneShots], avec "Tirs arcaniques" en plus (ne devrait
  /// jamais arriver en pratique non plus).
  _LevelUpPhase _phaseBeforeRunes(LevelUpStepData data) {
    if (_hasArcaneShotsStep(data)) return _LevelUpPhase.arcaneShots;
    if (_hasManeuversStep(data)) return _LevelUpPhase.maneuvers;
    if (_hasElementalDisciplinesStep(data)) {
      return _LevelUpPhase.elementalDisciplines;
    }
    if (_hasInvocationsStep(data)) return _LevelUpPhase.invocations;
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    if (data.choiceKind != null) return _LevelUpPhase.choice;
    return _LevelUpPhase.abilities;
  }

  /// Étape suivante une fois "Runes" franchie : l'étape "Infusions" si ce
  /// niveau la déclenche ([_hasInfusionsStep], ne devrait jamais arriver en
  /// pratique : Chevalier runique et Artificier sont deux classes
  /// différentes), le récapitulatif sinon.
  _LevelUpPhase _phaseAfterRunes(LevelUpStepData data) =>
      _hasInfusionsStep(data)
      ? _LevelUpPhase.infusions
      : _firstStepAfterInfusionsFamily(data);

  /// Étape précédente de "Infusions" ("Retour") : même logique de repli que
  /// [_phaseBeforeRunes], avec "Runes" en plus (ne devrait jamais arriver en
  /// pratique non plus : Chevalier runique et Artificier sont deux classes
  /// différentes).
  _LevelUpPhase _phaseBeforeInfusions(LevelUpStepData data) {
    if (_hasRunesStep(data)) return _LevelUpPhase.runes;
    if (_hasArcaneShotsStep(data)) return _LevelUpPhase.arcaneShots;
    if (_hasManeuversStep(data)) return _LevelUpPhase.maneuvers;
    if (_hasElementalDisciplinesStep(data)) {
      return _LevelUpPhase.elementalDisciplines;
    }
    if (_hasInvocationsStep(data)) return _LevelUpPhase.invocations;
    if (_hasSpellsStep(data)) return _LevelUpPhase.spells;
    if (data.choiceKind != null) return _LevelUpPhase.choice;
    return _LevelUpPhase.abilities;
  }

  /// Étape suivante une fois "Infusions" franchie : la première étape
  /// déclenchée parmi "Métamagie"/"Expertise"/"Ascendance draconique" — voir
  /// [_firstStepAfterInfusionsFamily].
  _LevelUpPhase _phaseAfterInfusions(LevelUpStepData data) =>
      _firstStepAfterInfusionsFamily(data);

  /// Étape précédente de "Métamagie" ("Retour") : l'étape "Infusions" si ce
  /// niveau la déclenche ([_hasInfusionsStep], ne devrait jamais arriver en
  /// pratique : Artificier et Ensorceleur sont deux classes différentes),
  /// sinon même chaînage que [_phaseBeforeInfusions].
  _LevelUpPhase _phaseBeforeMetamagic(LevelUpStepData data) =>
      _hasInfusionsStep(data)
      ? _LevelUpPhase.infusions
      : _phaseBeforeInfusions(data);

  /// Étape suivante une fois "Métamagie" franchie : la première étape
  /// déclenchée parmi "Expertise"/"Ascendance draconique" — aucune ne
  /// devrait jamais être déclenchée en même temps en pratique (mutuellement
  /// exclusives : Ensorceleur/Barde/Roublard sont 3 classes différentes), le
  /// récapitulatif sinon.
  _LevelUpPhase _phaseAfterMetamagic(LevelUpStepData data) {
    if (_hasExpertiseStep(data)) return _LevelUpPhase.expertise;
    if (_hasDraconicAncestryStep(data)) return _LevelUpPhase.draconicAncestry;
    return _LevelUpPhase.summary;
  }

  /// Étape précédente de "Expertise" ("Retour") : l'étape "Métamagie" si ce
  /// niveau la déclenche ([_hasMetamagicStep], ne devrait jamais arriver en
  /// pratique), sinon même chaînage que [_phaseBeforeMetamagic].
  _LevelUpPhase _phaseBeforeExpertise(LevelUpStepData data) =>
      _hasMetamagicStep(data)
      ? _LevelUpPhase.metamagie
      : _phaseBeforeMetamagic(data);

  /// Étape suivante une fois "Expertise" franchie : l'étape "Ascendance
  /// draconique" si ce niveau la déclenche ([_hasDraconicAncestryStep], ne
  /// devrait jamais arriver en pratique : Barde/Roublard et Ensorceleur sont
  /// des classes différentes), le récapitulatif sinon.
  _LevelUpPhase _phaseAfterExpertise(LevelUpStepData data) =>
      _hasDraconicAncestryStep(data)
      ? _LevelUpPhase.draconicAncestry
      : _LevelUpPhase.summary;

  /// Étape précédente de "Ascendance draconique" ("Retour") : l'étape
  /// "Expertise" si ce niveau la déclenche ([_hasExpertiseStep], ne devrait
  /// jamais arriver en pratique), sinon même chaînage que
  /// [_phaseBeforeExpertise].
  _LevelUpPhase _phaseBeforeDraconicAncestry(LevelUpStepData data) =>
      _hasExpertiseStep(data)
      ? _LevelUpPhase.expertise
      : _phaseBeforeExpertise(data);

  Widget _buildHpStep(LevelUpStepData data) {
    final hpRolled = _hpRolledValue(data.hitDie);
    final gain = _hpGain(
      hitDie: data.hitDie,
      constitutionModifier: data.constitutionModifier,
      bonus: data.hpBonusPerLevel,
    );
    final newMaxHp = data.currentMaxHp + gain;
    final modText = SignedModifierFormatter.format(data.constitutionModifier);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenHpStepLabel(_totalSteps(data)),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.isMulticlassing) ...[
                  _multiclassInfoBanner(data),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _ParchmentCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AccentIconBadge(
                            icon: Icons.favorite,
                            color: AppColors.accentBrick,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _l10n.levelUpScreenMaxHpTitle,
                                  style: AppTypography.body(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                // Delta affiché juste sous le titre en plus du
                                // `GainRow` de bas de carte (recettage
                                // direction-artistique du 13/09, point 1) :
                                // même formatage que `_AllocationRow` de
                                // l'étape "Caractéristiques", valeurs déjà
                                // calculées en tête de [_buildHpStep].
                                Text(
                                  _l10n.levelUpScreenMaxHpDelta(
                                    data.currentMaxHp,
                                    newMaxHp,
                                    gain,
                                  ),
                                  style: AppTypography.body(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  // Le niveau TOTAL du personnage (affiché par
                                  // `LevelUpHeader.levelLabel`) peut différer du
                                  // niveau 1 dans la nouvelle classe — texte
                                  // désambiguïsé explicitement (spec visuelle
                                  // direction-artistique section 4b).
                                  data.isMulticlassing
                                      ? _l10n
                                            .levelUpScreenHitDieMulticlassLabel(
                                              data.className,
                                              data.hitDie,
                                            )
                                      : _l10n.levelUpScreenHitDieClassLabel(
                                          data.hitDie,
                                        ),
                                  style: AppTypography.body(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedToggle<_HpMethod>(
                        options: [
                          SegmentedToggleOption(
                            value: _HpMethod.roll,
                            label: _l10n.levelUpScreenRollHitDieOption(
                              data.hitDie,
                            ),
                          ),
                          SegmentedToggleOption(
                            value: _HpMethod.average,
                            label: _l10n.levelUpScreenAverageHitDieOption(
                              LevelUpHitPointsCalculator.averageValue(
                                data.hitDie,
                              ),
                            ),
                          ),
                        ],
                        value: _hpMethod,
                        onChanged: (method) =>
                            setState(() => _hpMethod = method),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              '$hpRolled',
                              style: AppTypography.body(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _l10n.levelUpScreenConstitutionModifierLabel(
                                modText,
                              ),
                              style: AppTypography.body(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            if (_hpMethod == _HpMethod.roll)
                              InkWell(
                                onTap: () => _reroll(data.hitDie),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 44,
                                  ),
                                  child: Center(
                                    child: Text(
                                      _l10n.levelUpScreenRerollDieLink,
                                      style: AppTypography.body(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else
                              Text(
                                _l10n.levelUpScreenAverageDieFormulaHint,
                                style: AppTypography.body(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Séparateur 1px `#E0D2AB` (spec visuelle) : coïncide avec
                      // `AppColors.gaugeTrack`, réutilisé ici pour un simple
                      // filet de séparation plutôt qu'une jauge.
                      Container(height: 1, color: AppColors.gaugeTrack),
                      const SizedBox(height: AppSpacing.md),
                      GainRow(
                        icon: Icons.favorite,
                        color: AppColors.accentBrick,
                        title: _l10n.levelUpScreenMaxHpTitle,
                        subtitle: _l10n.levelUpScreenMaxHpDelta(
                          data.currentMaxHp,
                          newMaxHp,
                          gain,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SnackBarFooter(
          child: Column(
            children: [
              _StepFooter(
                onBack: _goBackToSheet,
                onContinue: () =>
                    setState(() => _phase = _LevelUpPhase.abilities),
              ),
              // Lien "Voir l'historique des niveaux" sous le bouton "Continuer"
              // (recettage direction-artistique du 13/09, point 3) : pas de vrai
              // écran d'historique dans ce dépôt à ce jour, voir
              // [_showLevelHistoryComingSoon].
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: InkWell(
                  onTap: _showLevelHistoryComingSoon,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Center(
                      child: Text(
                        _l10n.levelUpScreenLevelHistoryLink,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAbilitiesStep(LevelUpStepData data) {
    // Bloc "Maîtrises de multiclassage" (spec visuelle direction-artistique
    // section 3) : uniquement en branche multiclasse ET si cette classe en
    // accorde au moins une (Ensorceleur/Magicien n'en accordent aucune, voir
    // `domain/multiclass_proficiencies.dart`).
    final hasMulticlassProficiencies =
        data.isMulticlassing && data.multiclassProficiencies.isNotEmpty;

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: hasMulticlassProficiencies
              ? _l10n.levelUpScreenAbilitiesStepLabelWithProficiencies(
                  _totalSteps(data),
                )
              : _l10n.levelUpScreenAbilitiesStepLabel(_totalSteps(data)),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.isMulticlassing) ...[
                  _multiclassInfoBanner(data),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _ParchmentCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _l10n.levelUpScreenAutomaticFeaturesLabel,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (data.automaticFeatures.isEmpty)
                        const _EmptyFeaturesState()
                      else
                        for (
                          var i = 0;
                          i < data.automaticFeatures.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.md),
                          GainRow(
                            icon: Icons.star,
                            color: AppColors.accentTeal,
                            title: _l10n.levelUpScreenNewFeatureTitle,
                            subtitle: data.automaticFeatures[i].name,
                          ),
                        ],
                      if (hasMulticlassProficiencies) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(height: 1, color: AppColors.gaugeTrack),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _l10n.levelUpScreenMulticlassProficienciesLabel,
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (
                          var i = 0;
                          i < data.multiclassProficiencies.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.md),
                          GainRow(
                            icon: Icons.construction,
                            color: AppColors.accentTeal,
                            title: _l10n.levelUpScreenNewProficiencyTitle,
                            subtitle: data.multiclassProficiencies[i],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _LevelUpPhase.hitPoints),
          onContinue: () => setState(() {
            _phase = data.choiceKind != null
                ? _LevelUpPhase.choice
                : _phaseAfterChoiceOrAbilities(data);
          }),
        ),
      ],
    );
  }

  /// Étape "Choix à faire" (increment 2), affichée uniquement quand
  /// [LevelUpStepData.choiceKind] est non nul — voir [_totalSteps].
  Widget _buildChoiceStep(LevelUpStepData data) {
    final kind = data.choiceKind!;

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenChoiceStepLabel(
            _totalSteps(data),
            _choiceStepLabel(kind),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              if (data.isMulticlassing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _multiclassInfoBanner(data),
                ),
              Expanded(child: _buildChoiceBody(data, kind)),
            ],
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _LevelUpPhase.abilities),
          onContinue: _canContinueChoiceStep(data, kind)
              ? () =>
                    setState(() => _phase = _phaseAfterChoiceOrAbilities(data))
              : null,
        ),
      ],
    );
  }

  /// Libellé court de [stepLabel] pour l'étape "Choix à faire" — neufs,
  /// volontairement distincts de `ClassFeatureChoiceLabelFormatter` (pensé
  /// pour le contexte de blocage, voir sa documentation).
  String _choiceStepLabel(LevelUpChoiceKind kind) {
    return switch (kind) {
      LevelUpChoiceKind.abilityScoreImprovement =>
        _l10n.levelUpScreenChoiceKindAbilityScoreImprovement,
      LevelUpChoiceKind.subclass => _l10n.levelUpScreenChoiceKindSubclass,
      LevelUpChoiceKind.fightingStyle =>
        _l10n.levelUpScreenChoiceKindFightingStyle,
      LevelUpChoiceKind.favoredEnemy =>
        _l10n.levelUpScreenChoiceKindFavoredEnemy,
      LevelUpChoiceKind.pact => _l10n.levelUpScreenChoiceKindPact,
    };
  }

  bool _canContinueChoiceStep(LevelUpStepData data, LevelUpChoiceKind kind) {
    if (kind == LevelUpChoiceKind.abilityScoreImprovement) {
      if (_asiMethod == _AsiMethod.feat) {
        final feat = _selectedFeat(data);
        // Demi-don : la caractéristique du +1 doit être choisie.
        return feat != null &&
            (feat.increasableAbilities.isEmpty ||
                _featAbilityFor(feat) != null);
      }
      final allocations = _ensureAbilityAllocationsInitialized();
      final spent = allocations.values.fold(0, (sum, value) => sum + value);
      return spent == _abilityScoreImprovementBudget;
    }
    // Variante liste (sous-classe/style de combat/ennemi juré) : `null`
    // par défaut sur une liste vide (état vide, cas défensif) — jamais
    // sélectionnable, "Continuer" reste donc désactivé sans cas particulier
    // à gérer ici.
    return _selectedListOptionId != null;
  }

  Widget _buildChoiceBody(LevelUpStepData data, LevelUpChoiceKind kind) {
    return switch (kind) {
      LevelUpChoiceKind.abilityScoreImprovement => _buildAsiOrFeatBody(data),
      LevelUpChoiceKind.subclass => _buildOptionListBody(
        instruction: _l10n.levelUpScreenChooseSubclassInstruction,
        icon: Icons.auto_awesome,
        options: [
          for (final subclass in data.availableSubclasses)
            (
              id: subclass.id,
              title: subclass.name,
              subtitle: (subclass.description?.isNotEmpty ?? false)
                  ? subclass.description
                  : null,
              onInfoTap: (subclass.description?.isNotEmpty ?? false)
                  ? () => showFeatInfoPanel(
                      context,
                      name: subclass.name,
                      description: subclass.description!,
                    )
                  : null,
              tag: null,
            ),
        ],
      ),
      LevelUpChoiceKind.fightingStyle => _buildOptionListBody(
        instruction: _l10n.levelUpScreenChooseFightingStyleInstruction,
        icon: Icons.security,
        options: [
          for (final style in LevelUpChoiceOptions.fightingStyles)
            (
              id: style,
              title: style,
              subtitle: null,
              onInfoTap: null,
              tag: null,
            ),
        ],
      ),
      LevelUpChoiceKind.favoredEnemy => _buildOptionListBody(
        instruction: _l10n.levelUpScreenChooseFavoredEnemyInstruction,
        icon: Icons.gps_fixed,
        options: [
          for (final enemy in LevelUpChoiceOptions.favoredEnemies)
            (
              id: enemy,
              title: enemy,
              subtitle: null,
              onInfoTap: null,
              tag: null,
            ),
        ],
      ),
      LevelUpChoiceKind.pact => _buildOptionListBody(
        instruction: _l10n.levelUpScreenChoosePactInstruction,
        icon: Icons.menu_book,
        options: [
          for (final pact in WarlockPact.values)
            (
              id: pact.key,
              title: pact.label,
              subtitle: pact.description,
              onInfoTap: () => showFeatInfoPanel(
                context,
                name: pact.label,
                description: pact.description,
              ),
              tag: null,
            ),
        ],
      ),
    };
  }

  /// Sous-état ASI-ou-don de l'étape "Choix à faire" — spec visuelle
  /// direction-artistique section 1 : instruction, `SegmentedToggle` 2
  /// segments (présélection [_AsiMethod.allocate]), puis le corps du mode
  /// choisi. Mode allocation = [_buildAbilityAllocationBody] inchangé. Mode
  /// don = [_buildOptionListBody] (réutilisation intégrale, voir section 2 de
  /// la spec).
  Widget _buildAsiOrFeatBody(LevelUpStepData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _l10n.levelUpScreenChooseProgressionInstruction,
                style: AppTypography.body(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOnWood,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedToggle<_AsiMethod>(
                options: [
                  SegmentedToggleOption(
                    value: _AsiMethod.allocate,
                    label: _l10n.levelUpScreenAllocateAbilityOption,
                  ),
                  SegmentedToggleOption(
                    value: _AsiMethod.feat,
                    label: _l10n.levelUpScreenChooseFeatOption,
                  ),
                ],
                value: _asiMethod,
                onChanged: (method) => setState(() => _asiMethod = method),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_asiMethod == _AsiMethod.feat)
                ..._featAbilityPicker(_selectedFeat(data)),
            ],
          ),
        ),
        Expanded(
          child: _asiMethod == _AsiMethod.allocate
              ? _buildAbilityAllocationBody(data)
              : _buildOptionListBody(
                  instruction: _l10n.levelUpScreenChooseFeatInstruction,
                  icon: Icons.military_tech,
                  options: [
                    for (final feat in data.availableFeats)
                      (
                        id: feat.id,
                        title: feat.name,
                        subtitle: feat.prerequisiteText,
                        tag: feat.tag,
                        onInfoTap: () => showFeatInfoPanel(
                          context,
                          name: feat.name,
                          description: feat.description,
                          prerequisiteText: feat.prerequisiteText,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  /// Choix de la caractéristique du +1 d'un demi-don, affiché sous le
  /// sélecteur de mode quand le don retenu en propose plusieurs (un seul
  /// choix possible : appliqué d'office, rien à afficher).
  List<Widget> _featAbilityPicker(LevelUpFeatOption? feat) {
    if (feat == null || feat.increasableAbilities.length < 2) return const [];
    final selected = _featAbilityFor(feat);
    return [
      Text(
        _l10n.levelUpScreenFeatAbilityIncreaseLabel(feat.name),
        style: AppTypography.body(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textOnWood,
        ),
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
                onSelected: (_) =>
                    setState(() => _featAbility = definition.key),
              ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
    ];
  }

  /// Variante liste (sous-classe/style de combat/ennemi juré/don) — pas de
  /// carte englobante (chaque [SelectableOptionTile] est déjà sa propre
  /// carte), sauf état vide (spec visuelle direction-artistique section 2).
  ///
  /// [onInfoTap] (option) : branché directement sur
  /// [SelectableOptionTile.onInfo] (composant partagé, même bouton ⓘ que
  /// `character_creation/presentation/race_step_screen.dart`) — `null` pour
  /// une option dont aucune description n'est disponible (style de combat,
  /// ennemi juré : listes codées en dur sans texte de description, voir
  /// `domain/level_up_choice_options.dart`), auquel cas
  /// [SelectableOptionTile] n'affiche pas de bouton du tout.
  Widget _buildOptionListBody({
    required String instruction,
    required IconData icon,
    required List<
      ({
        Object id,
        String title,
        String? subtitle,
        VoidCallback? onInfoTap,
        FeatTag? tag,
      })
    >
    options,
  }) {
    if (options.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: _ParchmentCard(child: _EmptyChoiceState()),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            instruction,
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textOnWood,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            SelectableOptionTile(
              title: options[i].title,
              subtitle: options[i].subtitle,
              selected: _selectedListOptionId == options[i].id,
              onTap: () =>
                  setState(() => _selectedListOptionId = options[i].id),
              leading: AccentIconBadge(index: i, icon: icon),
              onInfo: options[i].onInfoTap,
              titleBadge: options[i].tag == null
                  ? null
                  : FeatTagBadge(tag: options[i].tag!),
            ),
          ],
        ],
      ),
    );
  }

  /// Variante allocation ASI — budget partagé de
  /// [_abilityScoreImprovementBudget] points entre les 6 caractéristiques.
  Widget _buildAbilityAllocationBody(LevelUpStepData data) {
    final allocations = _ensureAbilityAllocationsInitialized();
    final spent = allocations.values.fold(0, (sum, value) => sum + value);
    final remaining = _abilityScoreImprovementBudget - spent;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l10n.levelUpScreenAllocateBudgetInstruction(
              _abilityScoreImprovementBudget,
            ),
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textOnWood,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            remaining > 0
                ? _l10n.levelUpScreenPointsRemainingLabel(
                    remaining,
                    _abilityScoreImprovementBudget,
                  )
                : _l10n.levelUpScreenAllPointsAllocatedLabel,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textOnWood,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < abilityScoreDefinitions.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            _buildAllocationRow(
              data: data,
              definition: abilityScoreDefinitions[i],
              allocations: allocations,
              remaining: remaining,
            ),
          ],
        ],
      ),
    );
  }

  /// Une ligne d'allocation ASI — factorisé hors de la boucle de
  /// [_buildAbilityAllocationBody] pour pouvoir déclarer des variables
  /// locales ([currentScore]/[alloc]/[atCap]) avant de construire le widget,
  /// ce qu'une simple expression de collection `for` ne permet pas.
  Widget _buildAllocationRow({
    required LevelUpStepData data,
    required AbilityScoreDefinition definition,
    required Map<String, int> allocations,
    required int remaining,
  }) {
    final key = definition.key;
    final currentScore = data.abilityScores[key] ?? 10;
    final alloc = allocations[key] ?? 0;
    // Plafond RAW 5e (score final ≤ 20), en plus du budget partagé de 2
    // points — voir aussi le filet de sécurité côté écriture
    // (`data/character_repository.dart::_applyAbilityScoreImprovement`),
    // cette garde UI ne doit pas être la seule ligne de défense.
    final atCap = currentScore + alloc + 1 > 20;
    return _AllocationRow(
      definition: definition,
      currentScore: currentScore,
      alloc: alloc,
      onIncrement: remaining == 0 || atCap
          ? null
          : () => setState(() => allocations[key] = alloc + 1),
      onDecrement: alloc == 0
          ? null
          : () => setState(() => allocations[key] = alloc - 1),
    );
  }

  /// Étape "Sorts", affichée uniquement quand [_hasSpellsStep] vaut `true`
  /// (increment 3, et généralisée depuis le chantier "sorts/dons/
  /// invocations" — voir [_totalSteps] et [_phaseAfterChoiceOrAbilities]).
  /// Numérotation "Étape 3" si l'étape "Choix à faire" n'existait pas à ce
  /// niveau, "Étape 4" sinon (spec visuelle direction-artistique section 0)
  /// — toujours juste avant l'étape "Invocations" si elle existe, sinon le
  /// récapitulatif.
  ///
  /// Deux variantes : sélection de nouveaux sorts/cantrips connus (voir
  /// [_buildSpellSelectionStep] — plus seulement le niveau 1 d'une classe
  /// multiclassée, généralisé à toute montée de niveau qui en apprend), ou
  /// simple recalcul automatique d'emplacements (comportement historique de
  /// l'increment 3, ci-dessous).
  Widget _buildSpellsStep(LevelUpStepData data) {
    final stepNumber = data.choiceKind != null ? 4 : 3;

    if (data.requiresSpellSelection || _pactCantripQuota(data) > 0) {
      return _buildSpellSelectionStep(data, stepNumber);
    }

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenSpellSlotsStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.isMulticlassing) ...[
                  _multiclassInfoBanner(data),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _ParchmentCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _l10n.levelUpScreenSpellSlotsRecalculatedLabel,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (
                        var i = 0;
                        i < data.spellSlotChanges.length;
                        i++
                      ) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.md),
                        _spellSlotGainRow(data.spellSlotChanges[i]),
                      ],
                      if (data.pactSlotChange case final pactChange?) ...[
                        if (data.spellSlotChanges.isNotEmpty)
                          const SizedBox(height: AppSpacing.md),
                        _pactSlotGainRow(pactChange),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _StepFooter(
          // Vers l'étape "Choix à faire" si elle existait à ce niveau,
          // "Aptitudes" sinon — même logique de chaînage conditionnel que le
          // "Continuer" de l'étape "Aptitudes" (voir
          // [_phaseAfterChoiceOrAbilities]), en sens inverse.
          onBack: () => setState(() {
            _phase = data.choiceKind != null
                ? _LevelUpPhase.choice
                : _LevelUpPhase.abilities;
          }),
          // Toujours actif : pur recalcul automatique, rien à valider (spec
          // visuelle direction-artistique section 0).
          onContinue: () => setState(() => _phase = _phaseAfterSpells(data)),
        ),
      ],
    );
  }

  /// Étape "Sorts" généralisée : sélection de nouveaux sorts/cantrips connus
  /// — niveau 1 d'une nouvelle classe multiclassée "à sorts connus"
  /// (Barde/Ensorceleur/Occultiste/Rôdeur) OU tout niveau > 1 d'une telle
  /// classe continuée qui en apprend (voir
  /// `domain/spells_known_progression.dart`) — même patron que
  /// `SpellsStepScreen` (étape 6/9 de l'assistant de création), spec
  /// visuelle direction-artistique section 4.
  ///
  /// **Simplification assumée** : cette étape ne couvre QUE l'ajout de
  /// nouveaux sorts/cantrips, jamais l'échange d'un sort déjà connu contre un
  /// autre (RAW 5e : Barde/Ensorceleur/Rôdeur/Occultiste peuvent tous
  /// échanger un sort connu à chaque montée de niveau) — le joueur peut
  /// toujours modifier ses sorts connus manuellement depuis l'onglet Sorts
  /// existant de la fiche (déjà éditable) si besoin.
  Widget _buildSpellSelectionStep(LevelUpStepData data, int stepNumber) {
    // `null` quand seule la faveur de pacte déclenche cette étape (aucun
    // nouveau sort de classe à ce niveau) : les listes de classe sont alors
    // vides et leurs onglets masqués (quota nul).
    final patronMerge = _patronMergeFor(data);
    final catalog = patronMerge?.catalog ?? data.spellSelectionCatalog;
    final patronOnlyIds = patronMerge?.patronOnlySpellIds ?? const <int>{};
    final rawCantripQuota = data.requiresSpellSelection
        ? data.newCantripQuota
        : 0;
    final rawSpellQuota = data.requiresSpellSelection ? data.newSpellQuota : 0;
    final pactQuota = _pactCantripQuota(data);
    final showCantripTab = rawCantripQuota > 0;
    final showSpellsTab = rawSpellQuota > 0;
    final showPactTab = pactQuota > 0;
    final visibleTabs = [
      if (showCantripTab) _SpellSelectionTab.cantrip,
      if (showSpellsTab) _SpellSelectionTab.spells,
      if (showPactTab) _SpellSelectionTab.pact,
    ];

    // Onglet par défaut (même précédent que `SpellsStepScreen._activeTab`) :
    // le premier visible — puis recalé si l'onglet actif a disparu (le joueur
    // est revenu changer son pacte : grimoire -> chaîne/lame).
    final activeTab = visibleTabs.contains(_spellSelectionActiveTab)
        ? _spellSelectionActiveTab!
        : visibleTabs.first;
    _spellSelectionActiveTab = activeTab;
    final showTabSelector = visibleTabs.length > 1;
    final pactSelected = _effectivePactCantrips(data);

    // F12 : un sort déjà connu par sa route ordinaire n'est jamais proposé
    // comme « nouveau » (l'écriture l'ignorerait silencieusement).
    final cantrips = [
      for (final spell in catalog?.spells ?? const <SpellOption>[])
        if (spell.level == 0 && !data.ordinaryKnownSpellIds.contains(spell.id))
          spell,
    ];
    // Liste PLATE couvrant tous les niveaux de sort castables à ce niveau de
    // classe (pas de sous-onglets par niveau de sort, spec visuelle
    // direction-artistique section 4) — triée par niveau de sort puis
    // alphabétiquement.
    final spells =
        [
          for (final spell in catalog?.spells ?? const <SpellOption>[])
            if (spell.level >= 1 &&
                spell.level <= data.maxCastableSpellLevel &&
                !data.ordinaryKnownSpellIds.contains(spell.id))
              spell,
        ]..sort((a, b) {
          final byLevel = a.level.compareTo(b.level);
          return byLevel != 0
              ? byLevel
              : FrenchTextNormalizer.compare(a.name, b.name);
        });
    // Quotas effectifs plafonnés au nombre de candidats réellement
    // nouveaux : si le joueur connaît déjà tout ce qui est proposé, l'étape
    // ne doit pas rester bloquée sur un quota inatteignable.
    final cantripQuota = math.min(rawCantripQuota, cantrips.length);
    final spellQuota = math.min(rawSpellQuota, spells.length);

    // Le joueur a pu revenir changer de patron : un sort d'une liste de patron
    // qui n'est plus proposé est retiré de la sélection (jamais compté à tort
    // dans le quota, ni écrit).
    final candidateNames = {for (final spell in spells) spell.name};
    final droppedPatronNames = {
      for (final list in data.patronExtendedSpells.values)
        for (final entry in list) entry.spell.name,
    }.difference(candidateNames);
    if (_selectedNewSpells.any(droppedPatronNames.contains)) {
      _selectedNewSpells = [
        for (final name in _selectedNewSpells)
          if (!droppedPatronNames.contains(name)) name,
      ];
    }

    final canProceed = SpellsStepSelection.canProceed(
      cantripQuota: cantripQuota,
      selectedCantrips: _selectedNewCantrips,
      levelOneSpellQuota: spellQuota,
      selectedLevelOneSpells: _selectedNewSpells,
    );
    final canContinue = canProceed && pactSelected.length == pactQuota;

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenSpellsStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        if (showTabSelector) ...[
          const SizedBox(height: AppSpacing.sm),
          SpellLevelTabSelector<_SpellSelectionTab>(
            options: [
              if (showCantripTab)
                SpellLevelTabOption(
                  value: _SpellSelectionTab.cantrip,
                  label: _l10n.levelUpScreenCantripTab,
                ),
              if (showSpellsTab)
                SpellLevelTabOption(
                  value: _SpellSelectionTab.spells,
                  label: _l10n.levelUpScreenSpellsTab,
                ),
              if (showPactTab)
                SpellLevelTabOption(
                  value: _SpellSelectionTab.pact,
                  label: _l10n.levelUpScreenPactTab,
                ),
            ],
            value: activeTab,
            onChanged: (tab) => setState(() => _spellSelectionActiveTab = tab),
          ),
        ],
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                // Correctif structurel (bug latent) : conditionné à
                // `data.isMulticlassing` comme partout ailleurs dans cet
                // écran — cet appel était auparavant inconditionnel, ce qui
                // affichait à tort "Nouvelle classe : ... (niveau 1)" pour
                // une montée de niveau normale (classe continuée).
                if (data.isMulticlassing) ...[
                  _multiclassInfoBanner(data),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (activeTab == _SpellSelectionTab.cantrip)
                  _spellSelectionSection(
                    title: _l10n.levelUpScreenKnownCantripsTitle,
                    quota: cantripQuota,
                    selected: _selectedNewCantrips,
                    candidates: cantrips,
                    onToggle: _toggleNewCantrip,
                    showLevelSuffix: false,
                  )
                else if (activeTab == _SpellSelectionTab.pact)
                  // Livre des ombres : sorts mineurs de N'IMPORTE QUELLE
                  // classe (catalogue complet, déjà connus exclus).
                  _spellSelectionSection(
                    title: _l10n.levelUpScreenShadowBookTitle,
                    quota: pactQuota,
                    selected: pactSelected,
                    candidates: data.pactCantripCandidates,
                    onToggle: _togglePactCantrip,
                    showLevelSuffix: false,
                  )
                else
                  _spellSelectionSection(
                    title: _l10n.levelUpScreenKnownSpellsTitle,
                    quota: spellQuota,
                    selected: _selectedNewSpells,
                    candidates: spells,
                    onToggle: _toggleNewSpell,
                    showLevelSuffix: true,
                    patronSpellIds: patronOnlyIds,
                  ),
                const SizedBox(height: AppSpacing.md),
                _ParchmentCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _l10n.levelUpScreenSpellSlotsRecalculatedLabel,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (data.spellSlotChanges.isEmpty &&
                          data.pactSlotChange == null)
                        Text(
                          _l10n.levelUpScreenNoSpellSlotsAtThisLevel,
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        )
                      else ...[
                        for (
                          var i = 0;
                          i < data.spellSlotChanges.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.md),
                          _spellSlotGainRow(data.spellSlotChanges[i]),
                        ],
                        if (data.pactSlotChange case final pactChange?) ...[
                          if (data.spellSlotChanges.isNotEmpty)
                            const SizedBox(height: AppSpacing.md),
                          _pactSlotGainRow(pactChange),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() {
            _phase = data.choiceKind != null
                ? _LevelUpPhase.choice
                : _LevelUpPhase.abilities;
          }),
          // Désactivé tant que les quotas cantrips/sorts ne sont pas
          // atteints — même garde que l'étape 6/9 de l'assistant de création
          // (`SpellsStepSelection.canProceed`), spec visuelle
          // direction-artistique section 4.
          onContinue: canContinue
              ? () => setState(() => _phase = _phaseAfterSpells(data))
              : null,
        ),
      ],
    );
  }

  /// Contenu d'un onglet de [_buildSpellSelectionStep] : titre de section +
  /// badge de quota, puis une [_spellSelectionTile] par sort candidat — même
  /// patron que `SpellsStepScreen._spellSection`.
  Widget _spellSelectionSection({
    required String title,
    required int quota,
    required List<String> selected,
    required List<SpellOption> candidates,
    required void Function(String name, int quota) onToggle,
    required bool showLevelSuffix,
    Set<int> patronSpellIds = const {},
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            _QuotaBadge(
              text: _l10n.levelUpScreenQuotaBadge(selected.length, quota),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < candidates.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          _spellSelectionTile(
            candidates[i],
            index: i,
            selected: selected,
            quota: quota,
            onToggle: onToggle,
            showLevelSuffix: showLevelSuffix,
            isPatronSpell: patronSpellIds.contains(candidates[i].id),
          ),
        ],
      ],
    );
  }

  /// Une tuile de sort candidat — même patron que
  /// `SpellsStepScreen._spellTile`. [showLevelSuffix] ajoute le niveau de
  /// sort au `subtitle` (ex. "Évocation · 1 action (niveau 2)") — pertinent
  /// uniquement pour la section "NOUVEAUX SORTS CONNUS" (liste plate
  /// multi-niveaux, spec visuelle direction-artistique section 4), jamais
  /// pour les cantrips (toujours niveau 0, non affiché).
  Widget _spellSelectionTile(
    SpellOption spell, {
    required int index,
    required List<String> selected,
    required int quota,
    required void Function(String name, int quota) onToggle,
    required bool showLevelSuffix,
    bool isPatronSpell = false,
  }) {
    final isSelected = selected.contains(spell.name);
    // "Patron" : simple indication d'origine (liste étendue du patron), pas
    // un sort accordé — une fois choisi, c'est un sort connu ordinaire.
    final baseSubtitle = showLevelSuffix
        ? _l10n.levelUpScreenSpellMetaLineWithLevel(spell.metaLine, spell.level)
        : spell.metaLine;
    return CheckableOptionTile(
      title: spell.name,
      subtitle: isPatronSpell
          ? _l10n.levelUpScreenPatronSpellSubtitle(baseSubtitle)
          : baseSubtitle,
      leading: AccentIconBadge(index: index, icon: Icons.auto_awesome),
      checked: isSelected,
      onInfo: () => showSpellOptionInfoSheet(context, spell: spell),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => onToggle(spell.name, quota),
    );
  }

  /// Étape "Invocations", affichée uniquement quand [_hasInvocationsStep]
  /// vaut `true` (Occultiste, voir `domain/invocations_known_progression.dart`)
  /// — spec visuelle direction-artistique section 3. Pas de bandeau
  /// multiclassage sur cette étape (un multiclassage en Occultiste démarre
  /// toujours au niveau 1, les invocations RAW commencent au niveau 2 — cette
  /// condition ne peut jamais être vraie ici).
  ///
  /// **Simplification assumée** (même esprit que l'étape "Sorts", voir son
  /// commentaire "pas d'échange de sort déjà connu") : cette étape ne couvre
  /// QUE l'ajout de nouvelles invocations, jamais l'échange d'une invocation
  /// déjà connue contre une autre — RAW 5e, l'Occultiste peut pourtant le
  /// faire à chaque montée de niveau, comme les 4 classes "à sorts connus"
  /// pour leurs sorts. Le joueur peut toujours ajuster ses invocations
  /// connues manuellement si besoin (aucun onglet dédié aujourd'hui, mais
  /// rien n'empêche une correction en base par un futur écran).
  Widget _buildInvocationsStep(LevelUpStepData data) {
    final stepNumber = _invocationsStepNumber(data);
    final quota = _effectiveInvocationQuota(data);
    final selected = _effectiveSelectedInvocationIds(data);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenInvocationsStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _l10n.levelUpScreenKnownInvocationsTitle,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _QuotaBadge(
                      text: _l10n.levelUpScreenQuotaBadge(
                        selected.length,
                        quota,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (data.availableInvocations.isEmpty)
                  _ParchmentCard(
                    child: _EmptyChoiceState(
                      message: _l10n.levelUpScreenNoMoreInvocationsMessage,
                    ),
                  )
                else
                  for (
                    var i = 0;
                    i < data.availableInvocations.length;
                    i++
                  ) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _invocationTile(
                      data,
                      data.availableInvocations[i],
                      index: i,
                      quota: quota,
                      selected: selected,
                    ),
                  ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeInvocations(data)),
          // Actif dès que le quota EFFECTIF est atteint (voir la doc de
          // [LevelUpStepData.invocationQuota]) — toujours vrai quand la liste
          // de candidats est vide (quota effectif 0, déjà atteint), spec
          // visuelle direction-artistique section 3.
          onContinue: selected.length == quota
              ? () => setState(() => _phase = _phaseAfterInvocations(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile d'invocation candidate — réutilise directement
  /// `SpellsStepSelection.toggle`/`.isChoiceLocked` (déjà génériques sur
  /// `List<String>` + quota, voir [_selectedInvocationIds]). Couleur
  /// d'accent fixe [AppColors.accentViolet] (distinct du cycle générique de
  /// [AccentIconBadge], spec visuelle direction-artistique section 3).
  ///
  /// Une invocation dont les prérequis ne sont pas satisfaits (voir
  /// [LevelUpInvocationOption.eligibilityFor]) est désactivée et affiche la
  /// raison en français à la place du texte de prérequis brut.
  Widget _invocationTile(
    LevelUpStepData data,
    LevelUpInvocationOption invocation, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = invocation.id.toString();
    final isSelected = selected.contains(id);
    final eligibility = invocation.eligibilityFor(
      warlockLevel: _warlockTargetLevel(data),
      knownPact: _knownPactFor(data),
      knownCantripSpellIds: _knownCantripIdsFor(data),
    );
    return CheckableOptionTile(
      title: invocation.name,
      subtitle: eligibility.isEligible
          ? invocation.prerequisiteText
          : eligibility.reasonLabel,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.remove_red_eye,
        color: AppColors.accentViolet,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: invocation.name,
        description: invocation.description,
        prerequisiteText: invocation.prerequisiteText,
      ),
      enabled:
          eligibility.isEligible &&
          !SpellsStepSelection.isChoiceLocked(
            isSelected: isSelected,
            selectedCount: selected.length,
            quota: quota,
          ),
      onTap: () => _toggleInvocation(data, id, quota),
    );
  }

  /// 3, 4, 5 ou 6 selon les étapes déclenchées avant "Invocations" à ce
  /// niveau — même principe que le calcul de `stepNumber` de
  /// [_buildSpellsStep].
  int _invocationsStepNumber(LevelUpStepData data) {
    final spellsStepNumber = data.choiceKind != null ? 4 : 3;
    return _hasSpellsStep(data) ? spellsStepNumber + 1 : spellsStepNumber;
  }

  /// Étape "Disciplines élémentaires", affichée uniquement quand
  /// [_hasElementalDisciplinesStep] vaut `true` (Moine, Voie des quatre
  /// éléments) — duplicata volontaire de [_buildInvocationsStep] (même
  /// patron : quota effectif, liste de candidates, pas d'échange d'une
  /// discipline déjà connue contre une autre — même simplification assumée
  /// que les étapes "Sorts"/"Invocations").
  Widget _buildElementalDisciplinesStep(LevelUpStepData data) {
    final stepNumber = _elementalDisciplinesStepNumber(data);
    final quota = _effectiveElementalDisciplineQuota(data);
    final selected = _effectiveSelectedElementalDisciplineIds(data);
    final available = _availableElementalDisciplinesFor(data);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenElementalDisciplinesStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _l10n.levelUpScreenKnownElementalDisciplinesTitle,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _QuotaBadge(
                      text: _l10n.levelUpScreenQuotaBadge(
                        selected.length,
                        quota,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (available.isEmpty)
                  _ParchmentCard(
                    child: _EmptyChoiceState(
                      message:
                          _l10n.levelUpScreenNoMoreElementalDisciplinesMessage,
                    ),
                  )
                else
                  for (var i = 0; i < available.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _elementalDisciplineTile(
                      data,
                      available[i],
                      index: i,
                      quota: quota,
                      selected: selected,
                    ),
                  ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () =>
              setState(() => _phase = _phaseBeforeElementalDisciplines(data)),
          // Actif dès que le quota EFFECTIF est atteint (même rationale que
          // l'étape "Invocations") — toujours vrai quand la liste de
          // candidates est vide (quota effectif 0, déjà atteint).
          onContinue: selected.length == quota
              ? () => setState(
                  () => _phase = _phaseAfterElementalDisciplines(data),
                )
              : null,
        ),
      ],
    );
  }

  /// Une tuile de discipline élémentaire candidate — réutilise directement
  /// `SpellsStepSelection.toggle`/`.isChoiceLocked` (même patron que
  /// [_invocationTile]). Couleur d'accent fixe [AppColors.accentBrick]
  /// (distincte du violet des invocations — les deux étapes sont
  /// mutuellement exclusives en pratique, mais gardent chacune leur
  /// identité visuelle ; `accentBrick` choisi faute de couleur "feu/terre"
  /// dédiée dans `10-design-system.md` à ce jour — à valider par
  /// `direction-artistique` si un désaccord existe). Aucune condition
  /// d'éligibilité supplémentaire (contrairement à [_invocationTile]) :
  /// [available] est déjà filtrée par niveau/déjà connu côté repository.
  Widget _elementalDisciplineTile(
    LevelUpStepData data,
    LevelUpElementalDisciplineOption discipline, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = discipline.id.toString();
    final isSelected = selected.contains(id);
    return CheckableOptionTile(
      title: discipline.name,
      subtitle: discipline.description,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.whatshot,
        color: AppColors.accentBrick,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: discipline.name,
        description: discipline.description,
      ),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => _toggleElementalDiscipline(data, id, quota),
    );
  }

  /// 3 à 7 selon les étapes déclenchées avant "Disciplines élémentaires" à
  /// ce niveau — même principe que [_invocationsStepNumber] (ajoute
  /// l'étape "Invocations" si elle existe aussi, défensif : mutuellement
  /// exclusives en pratique).
  int _elementalDisciplinesStepNumber(LevelUpStepData data) {
    final afterSpellsStepNumber = _invocationsStepNumber(data);
    return _hasInvocationsStep(data)
        ? afterSpellsStepNumber + 1
        : afterSpellsStepNumber;
  }

  /// Étape "Manœuvres", affichée uniquement quand [_hasManeuversStep] vaut
  /// `true` (Guerrier, Maître de guerre) — duplicata volontaire de
  /// [_buildElementalDisciplinesStep] (même patron : quota effectif, liste
  /// de candidates, pas d'échange d'une manœuvre déjà connue contre une
  /// autre — même simplification assumée que les étapes "Sorts"/
  /// "Invocations"/"Disciplines élémentaires").
  Widget _buildManeuversStep(LevelUpStepData data) {
    final stepNumber = _maneuversStepNumber(data);
    final quota = _effectiveManeuverQuota(data);
    final selected = _effectiveSelectedManeuverIds(data);
    final available = _availableManeuversFor(data);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenManeuversStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _l10n.levelUpScreenKnownManeuversTitle,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _QuotaBadge(
                      text: _l10n.levelUpScreenQuotaBadge(
                        selected.length,
                        quota,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (available.isEmpty)
                  _ParchmentCard(
                    child: _EmptyChoiceState(
                      message: _l10n.levelUpScreenNoMoreManeuversMessage,
                    ),
                  )
                else
                  for (var i = 0; i < available.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _maneuverTile(
                      data,
                      available[i],
                      index: i,
                      quota: quota,
                      selected: selected,
                    ),
                  ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeManeuvers(data)),
          // Actif dès que le quota EFFECTIF est atteint (même rationale que
          // l'étape "Disciplines élémentaires") — toujours vrai quand la
          // liste de candidates est vide (quota effectif 0, déjà atteint).
          onContinue: selected.length == quota
              ? () => setState(() => _phase = _phaseAfterManeuvers(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile de manœuvre candidate — réutilise directement
  /// `SpellsStepSelection.toggle`/`.isChoiceLocked` (même patron que
  /// [_elementalDisciplineTile]). Couleur d'accent fixe
  /// [AppColors.accentBlue] (distincte du violet des invocations et du
  /// brique des disciplines élémentaires — les trois étapes sont
  /// mutuellement exclusives en pratique, mais gardent chacune leur
  /// identité visuelle). Aucune condition d'éligibilité supplémentaire
  /// (contrairement à [_invocationTile]) : [available] est déjà filtrée par
  /// niveau/déjà connue côté repository.
  Widget _maneuverTile(
    LevelUpStepData data,
    LevelUpManeuverOption maneuver, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = maneuver.id.toString();
    final isSelected = selected.contains(id);
    return CheckableOptionTile(
      title: maneuver.name,
      subtitle: maneuver.description,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.shield_moon,
        color: AppColors.accentBlue,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: maneuver.name,
        description: maneuver.description,
      ),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => _toggleManeuver(data, id, quota),
    );
  }

  /// 3 à 8 selon les étapes déclenchées avant "Manœuvres" à ce niveau —
  /// même principe que [_elementalDisciplinesStepNumber] (ajoute l'étape
  /// "Disciplines élémentaires" si elle existe aussi, défensif :
  /// mutuellement exclusives en pratique).
  int _maneuversStepNumber(LevelUpStepData data) {
    final afterInvocationsStepNumber = _elementalDisciplinesStepNumber(data);
    return _hasElementalDisciplinesStep(data)
        ? afterInvocationsStepNumber + 1
        : afterInvocationsStepNumber;
  }

  /// Étape "Tirs arcaniques", affichée uniquement quand [_hasArcaneShotsStep]
  /// vaut `true` (Guerrier, Archer arcanique) — duplicata volontaire de
  /// [_buildManeuversStep] (même patron : quota effectif, liste de
  /// candidates, pas d'échange).
  Widget _buildArcaneShotsStep(LevelUpStepData data) {
    final stepNumber = _arcaneShotsStepNumber(data);
    final quota = _effectiveArcaneShotQuota(data);
    final selected = _effectiveSelectedArcaneShotIds(data);
    final available = _availableArcaneShotsFor(data);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenArcaneShotsStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _l10n.levelUpScreenKnownArcaneShotsTitle,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _QuotaBadge(
                      text: _l10n.levelUpScreenQuotaBadge(
                        selected.length,
                        quota,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (available.isEmpty)
                  _ParchmentCard(
                    child: _EmptyChoiceState(
                      message: _l10n.levelUpScreenNoMoreArcaneShotsMessage,
                    ),
                  )
                else
                  for (var i = 0; i < available.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _arcaneShotTile(
                      data,
                      available[i],
                      index: i,
                      quota: quota,
                      selected: selected,
                    ),
                  ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeArcaneShots(data)),
          onContinue: selected.length == quota
              ? () => setState(() => _phase = _phaseAfterArcaneShots(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile de tir arcanique candidat — même patron que [_maneuverTile],
  /// couleur d'accent fixe [AppColors.accentBrick].
  Widget _arcaneShotTile(
    LevelUpStepData data,
    LevelUpArcaneShotOption arcaneShot, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = arcaneShot.id.toString();
    final isSelected = selected.contains(id);
    return CheckableOptionTile(
      title: arcaneShot.name,
      subtitle: arcaneShot.description,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.gps_fixed,
        color: AppColors.accentBrick,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: arcaneShot.name,
        description: arcaneShot.description,
      ),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => _toggleArcaneShot(data, id, quota),
    );
  }

  /// 3 à 11 selon les étapes déclenchées avant "Tirs arcaniques" à ce
  /// niveau — même principe que [_maneuversStepNumber].
  int _arcaneShotsStepNumber(LevelUpStepData data) {
    final afterManeuversStepNumber = _maneuversStepNumber(data);
    return _hasManeuversStep(data)
        ? afterManeuversStepNumber + 1
        : afterManeuversStepNumber;
  }

  /// Étape "Runes", affichée uniquement quand [_hasRunesStep] vaut `true`
  /// (Guerrier, Chevalier runique) — duplicata volontaire de
  /// [_buildArcaneShotsStep].
  Widget _buildRunesStep(LevelUpStepData data) {
    final stepNumber = _runesStepNumber(data);
    final quota = _effectiveRuneQuota(data);
    final selected = _effectiveSelectedRuneIds(data);
    final available = _availableRunesFor(data);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenRunesStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _l10n.levelUpScreenKnownRunesTitle,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _QuotaBadge(
                      text: _l10n.levelUpScreenQuotaBadge(
                        selected.length,
                        quota,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (available.isEmpty)
                  _ParchmentCard(
                    child: _EmptyChoiceState(
                      message: _l10n.levelUpScreenNoMoreRunesMessage,
                    ),
                  )
                else
                  for (var i = 0; i < available.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _runeTile(
                      data,
                      available[i],
                      index: i,
                      quota: quota,
                      selected: selected,
                    ),
                  ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeRunes(data)),
          onContinue: selected.length == quota
              ? () => setState(() => _phase = _phaseAfterRunes(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile de rune candidate — même patron que [_maneuverTile], couleur
  /// d'accent fixe [AppColors.accentTeal].
  Widget _runeTile(
    LevelUpStepData data,
    LevelUpRuneOption rune, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = rune.id.toString();
    final isSelected = selected.contains(id);
    return CheckableOptionTile(
      title: rune.name,
      subtitle: rune.description,
      leading: AccentIconBadge(
        index: index,
        icon: Icons.font_download,
        color: AppColors.accentTeal,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: rune.name,
        description: rune.description,
      ),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => _toggleRune(data, id, quota),
    );
  }

  /// 3 à 11 selon les étapes déclenchées avant "Runes" à ce niveau — même
  /// principe que [_arcaneShotsStepNumber].
  int _runesStepNumber(LevelUpStepData data) {
    final afterArcaneShotsStepNumber = _arcaneShotsStepNumber(data);
    return _hasArcaneShotsStep(data)
        ? afterArcaneShotsStepNumber + 1
        : afterArcaneShotsStepNumber;
  }

  /// Étape "Infusions" (Artificier) — **structurellement distincte** des 5
  /// autres étapes dédiées de ce fichier : porte DEUX sous-sections
  /// indépendantes plutôt qu'une seule liste à quota.
  /// - "Nouvelles infusions" : même patron que [_buildRunesStep] (quota
  ///   effectif, liste de candidates), affichée seulement si
  ///   [LevelUpStepData.requiresInfusionSelection].
  /// - "Remplacer une infusion" : échange RAW-exact optionnel (voir
  ///   `domain/level_up_infusion_swap.dart`, D93 de
  ///   `docs/dette-technique.md`), affichée dès que
  ///   [LevelUpStepData.canSwapInfusion] vaut `true` — INDÉPENDAMMENT de la
  ///   première sous-section (un niveau peut n'avoir que l'une, l'autre, les
  ///   deux, ou ni l'une ni l'autre si aucune des deux conditions n'est
  ///   remplie, auquel cas [_hasInfusionsStep] vaut `false` et cette étape
  ///   n'est jamais atteinte).
  Widget _buildInfusionsStep(LevelUpStepData data) {
    final stepNumber = _infusionsStepNumber(data);
    final quota = _effectiveInfusionQuota(data);
    final selected = _effectiveSelectedInfusionIds(data);
    final available = data.availableInfusions;
    final canContinue =
        selected.length == quota &&
        (_infusionSwapRemovedName == null || _infusionSwapAddedId != null);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenInfusionsStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                if (data.requiresInfusionSelection) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _l10n.levelUpScreenNewInfusionsTitle,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      _QuotaBadge(
                        text: _l10n.levelUpScreenQuotaBadge(
                          selected.length,
                          quota,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (available.isEmpty)
                    _ParchmentCard(
                      child: _EmptyChoiceState(
                        message: _l10n.levelUpScreenNoMoreInfusionsMessage,
                      ),
                    )
                  else
                    for (var i = 0; i < available.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.xs),
                      _infusionTile(
                        data,
                        available[i],
                        index: i,
                        quota: quota,
                        selected: selected,
                      ),
                    ],
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (data.canSwapInfusion) ...[
                  Text(
                    _l10n.levelUpScreenReplaceInfusionOptionalTitle,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < data.knownInfusionNames.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    SelectableOptionTile(
                      title: data.knownInfusionNames[i],
                      selected:
                          _infusionSwapRemovedName ==
                          data.knownInfusionNames[i],
                      onTap: () => _toggleInfusionSwapRemoved(
                        data.knownInfusionNames[i],
                      ),
                    ),
                  ],
                  if (_infusionSwapRemovedName != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _l10n.levelUpScreenReplacedByLabel,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final option in _availableInfusionsForSwap(data))
                      SelectableOptionTile(
                        title: option.name,
                        subtitle: option.prerequisiteText,
                        selected: _infusionSwapAddedId == option.id.toString(),
                        onTap: () =>
                            _toggleInfusionSwapAdded(option.id.toString()),
                        onInfo: () => showFeatInfoPanel(
                          context,
                          name: option.name,
                          description: option.description,
                          prerequisiteText: option.prerequisiteText,
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeInfusions(data)),
          onContinue: canContinue
              ? () => setState(() => _phase = _phaseAfterInfusions(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile de NOUVELLE infusion candidate — même patron que
  /// [_maneuverTile], couleur d'accent fixe [AppColors.accentViolet]
  /// (réutilisée de [_invocationTile] : Occultiste et Artificier ne
  /// déclenchent jamais les deux étapes dans la même session en pratique,
  /// aucune des 4 couleurs d'accent du design system n'étant dédiée à cette
  /// 6e mécanique), sous-titre composé de la description suivie du
  /// prérequis de support d'objet quand renseigné (purement informatif, voir
  /// `domain/level_up_infusion_option.dart`).
  Widget _infusionTile(
    LevelUpStepData data,
    LevelUpInfusionOption infusion, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = infusion.id.toString();
    final isSelected = selected.contains(id);
    final prerequisiteText = infusion.prerequisiteText;
    return CheckableOptionTile(
      title: infusion.name,
      subtitle: prerequisiteText == null
          ? infusion.description
          : '${infusion.description}\n$prerequisiteText',
      leading: AccentIconBadge(
        index: index,
        icon: Icons.science,
        color: AppColors.accentViolet,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: infusion.name,
        description: infusion.description,
        prerequisiteText: prerequisiteText,
      ),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => _toggleInfusion(data, id, quota),
    );
  }

  /// 3 à 11 selon les étapes déclenchées avant "Infusions" à ce niveau —
  /// même principe que [_runesStepNumber].
  int _infusionsStepNumber(LevelUpStepData data) {
    final afterRunesStepNumber = _runesStepNumber(data);
    return _hasRunesStep(data)
        ? afterRunesStepNumber + 1
        : afterRunesStepNumber;
  }

  /// Même principe que [_infusionsStepNumber], avec "Infusions" en plus.
  int _metamagicStepNumber(LevelUpStepData data) {
    final afterInfusionsStepNumber = _infusionsStepNumber(data);
    return _hasInfusionsStep(data)
        ? afterInfusionsStepNumber + 1
        : afterInfusionsStepNumber;
  }

  /// Même principe que [_metamagicStepNumber], avec "Métamagie" en plus.
  int _expertiseStepNumber(LevelUpStepData data) {
    final afterMetamagicStepNumber = _metamagicStepNumber(data);
    return _hasMetamagicStep(data)
        ? afterMetamagicStepNumber + 1
        : afterMetamagicStepNumber;
  }

  /// Même principe que [_expertiseStepNumber], avec "Expertise" en plus.
  int _draconicAncestryStepNumber(LevelUpStepData data) {
    final afterExpertiseStepNumber = _expertiseStepNumber(data);
    return _hasExpertiseStep(data)
        ? afterExpertiseStepNumber + 1
        : afterExpertiseStepNumber;
  }

  /// Étape "Métamagie" (Ensorceleur) — même structure que
  /// [_buildInfusionsStep] (nouvelles options + échange optionnel).
  Widget _buildMetamagicStep(LevelUpStepData data) {
    final stepNumber = _metamagicStepNumber(data);
    final quota = _effectiveMetamagicQuota(data);
    final selected = _effectiveSelectedMetamagicIds(data);
    final available = data.availableMetamagicOptions;
    final canContinue =
        selected.length == quota &&
        (_metamagicSwapRemovedName == null || _metamagicSwapAddedId != null);

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenMetamagicStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                if (data.requiresMetamagicSelection) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _l10n.levelUpScreenNewMetamagicOptionsTitle,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      _QuotaBadge(
                        text: _l10n.levelUpScreenQuotaBadge(
                          selected.length,
                          quota,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (available.isEmpty)
                    _ParchmentCard(
                      child: _EmptyChoiceState(
                        message: _l10n.levelUpScreenNoMoreMetamagicMessage,
                      ),
                    )
                  else
                    for (var i = 0; i < available.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.xs),
                      _metamagicTile(
                        data,
                        available[i],
                        index: i,
                        quota: quota,
                        selected: selected,
                      ),
                    ],
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (data.canSwapMetamagic) ...[
                  Text(
                    _l10n.levelUpScreenReplaceMetamagicOptionalTitle,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < data.knownMetamagicNames.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    SelectableOptionTile(
                      title: data.knownMetamagicNames[i],
                      selected:
                          _metamagicSwapRemovedName ==
                          data.knownMetamagicNames[i],
                      onTap: () => _toggleMetamagicSwapRemoved(
                        data.knownMetamagicNames[i],
                      ),
                    ),
                  ],
                  if (_metamagicSwapRemovedName != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _l10n.levelUpScreenReplacedByLabel,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final option in _availableMetamagicOptionsForSwap(
                      data,
                    ))
                      SelectableOptionTile(
                        title: option.name,
                        subtitle: option.costText,
                        selected: _metamagicSwapAddedId == option.id.toString(),
                        onTap: () =>
                            _toggleMetamagicSwapAdded(option.id.toString()),
                        onInfo: () => showFeatInfoPanel(
                          context,
                          name: option.name,
                          description: option.description,
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeMetamagic(data)),
          onContinue: canContinue
              ? () => setState(() => _phase = _phaseAfterMetamagic(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile de NOUVELLE option de Métamagie candidate — même patron que
  /// [_infusionTile], sous-titre composé de la description suivie du coût
  /// en points de sorcellerie quand renseigné (purement informatif).
  Widget _metamagicTile(
    LevelUpStepData data,
    LevelUpMetamagicOption option, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = option.id.toString();
    final isSelected = selected.contains(id);
    final costText = option.costText;
    return CheckableOptionTile(
      title: option.name,
      subtitle: costText == null
          ? option.description
          : '${option.description}\n$costText',
      leading: AccentIconBadge(
        index: index,
        icon: Icons.auto_fix_high,
        color: AppColors.accentViolet,
      ),
      checked: isSelected,
      onInfo: () => showFeatInfoPanel(
        context,
        name: option.name,
        description: option.description,
      ),
      enabled: !SpellsStepSelection.isChoiceLocked(
        isSelected: isSelected,
        selectedCount: selected.length,
        quota: quota,
      ),
      onTap: () => _toggleMetamagic(data, id, quota),
    );
  }

  /// Étape "Expertise" (Barde/Roublard) — liste de compétences déjà
  /// maîtrisées (voir [LevelUpStepData.availableExpertiseSkills]), plus la
  /// substitution "Outils de voleur" pour le Roublard
  /// ([LevelUpStepData.allowsThievesToolsSubstitution], RAW 2014
  /// UNIQUEMENT — voir sa documentation pour le rationale complet).
  Widget _buildExpertiseStep(LevelUpStepData data) {
    final stepNumber = _expertiseStepNumber(data);
    final quota = _effectiveExpertiseSkillQuota(data);
    final selected = _effectiveSelectedExpertiseSkillIds(data);
    final available = data.availableExpertiseSkills;
    final thievesToolsBit = _expertiseThievesToolsSelected ? 1 : 0;
    final totalSelected = selected.length + thievesToolsBit;
    // Quota total EFFECTIF (places de compétences + substitution outils de
    // voleur), plafonné au catalogue disponible — même motif défensif que
    // [_buildMetamagicStep]/[_buildInvocationsStep] : `quota` (voir
    // [_effectiveExpertiseSkillQuota]) est déjà capé au nombre de
    // compétences éligibles, donc `quota + thievesToolsBit` équivaut à
    // `min(data.expertiseQuota, available.length + thievesToolsBit)`.
    // Comparer `totalSelected` à la valeur RAW `data.expertiseQuota` (comme
    // avant ce correctif) bloquait indéfiniment le bouton CONTINUER dès que
    // moins de compétences étaient disponibles que le quota RAW (ex. Barde
    // niveau 3 avec peu de compétences `competente`, ou Roublard avec un
    // vivier vide où la substitution outils de voleur ne compense qu'une
    // seule des deux places).
    final effectiveTotalQuota = quota + thievesToolsBit;
    final canContinue = totalSelected == effectiveTotalQuota;

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenExpertiseStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _l10n.levelUpScreenExpertiseSkillsTitle,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _QuotaBadge(
                      text: _l10n.levelUpScreenQuotaBadge(
                        totalSelected,
                        effectiveTotalQuota,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (data.allowsThievesToolsSubstitution) ...[
                  CheckableOptionTile(
                    title: _l10n.levelUpScreenThievesToolsLabel,
                    subtitle: _l10n.levelUpScreenThievesToolsSubstitutionHint,
                    leading: const AccentIconBadge(
                      index: 0,
                      icon: Icons.construction,
                      color: AppColors.accentViolet,
                    ),
                    checked: _expertiseThievesToolsSelected,
                    enabled:
                        _expertiseThievesToolsSelected ||
                        totalSelected < data.expertiseQuota,
                    onTap: () => _toggleExpertiseThievesTools(data),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                if (available.isEmpty)
                  _ParchmentCard(
                    child: _EmptyChoiceState(
                      message: _l10n.levelUpScreenNoExpertiseCandidatesMessage,
                    ),
                  )
                else
                  for (var i = 0; i < available.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _expertiseSkillTile(
                      data,
                      available[i],
                      index: i + (data.allowsThievesToolsSubstitution ? 1 : 0),
                      quota: quota,
                      selected: selected,
                    ),
                  ],
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () => setState(() => _phase = _phaseBeforeExpertise(data)),
          onContinue: canContinue
              ? () => setState(() => _phase = _phaseAfterExpertise(data))
              : null,
        ),
      ],
    );
  }

  /// Une tuile de compétence candidate à l'Expertise — même patron que
  /// [_infusionTile], sans sous-titre (aucune description associée à une
  /// compétence, contrairement aux catalogues `class_options`).
  Widget _expertiseSkillTile(
    LevelUpStepData data,
    LevelUpExpertiseOption option, {
    required int index,
    required int quota,
    required List<String> selected,
  }) {
    final id = option.skillId.toString();
    final isSelected = selected.contains(id);
    return CheckableOptionTile(
      title: option.name,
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
      onTap: () => _toggleExpertiseSkill(data, id, quota),
    );
  }

  /// Étape "Ascendance draconique" (Ensorceleur, Lignage draconique, niveau
  /// 1 de sous-classe) — sélection UNIQUE du type de dégâts (quota RAW de
  /// 1), voir [LevelUpStepData.draconicAncestryBySubclass].
  Widget _buildDraconicAncestryStep(LevelUpStepData data) {
    final stepNumber = _draconicAncestryStepNumber(data);
    final available = _availableDraconicAncestryOptionsFor(data);
    final canContinue = _selectedDraconicAncestryId != null;

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
          stepLabel: _l10n.levelUpScreenDraconicAncestryStepLabel(
            stepNumber,
            _totalSteps(data),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _l10n.levelUpScreenDamageTypeTitle,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final option in available)
                  SelectableOptionTile(
                    title: option.name,
                    subtitle: option.description,
                    selected:
                        _selectedDraconicAncestryId == option.id.toString(),
                    onTap: () => _toggleDraconicAncestry(option.id.toString()),
                    onInfo: () => showFeatInfoPanel(
                      context,
                      name: option.name,
                      description: option.description,
                    ),
                  ),
              ],
            ),
          ),
        ),
        _StepFooter(
          onBack: () =>
              setState(() => _phase = _phaseBeforeDraconicAncestry(data)),
          onContinue: canContinue
              ? () => setState(() => _phase = _LevelUpPhase.summary)
              : null,
        ),
      ],
    );
  }

  /// Une ligne de gain de l'étape "Sorts", et du bloc "Sorts" du
  /// récapitulatif ([_spellSlotSummaryGainRows]) — wording des deux
  /// variantes, spec visuelle direction-artistique section 2 :
  /// [SpellSlotChange.isNewlyUnlocked] (déblocage net, ancien total nul) vs
  /// renfort d'un palier déjà actif (libellé approuvé par le chef de
  /// projet).
  GainRow _spellSlotGainRow(SpellSlotChange change) {
    return GainRow(
      icon: Icons.auto_awesome,
      color: AppColors.accentViolet,
      title: change.isNewlyUnlocked
          ? _l10n.levelUpScreenNewSpellSlotsTitle
          : _l10n.levelUpScreenReinforcedSpellSlotsTitle,
      subtitle: change.isNewlyUnlocked
          ? _l10n.levelUpScreenSpellSlotUnlockedSubtitle(change.spellLevel)
          : _l10n.levelUpScreenSpellSlotReinforcedSubtitle(
              change.spellLevel,
              change.oldTotal,
              change.newTotal,
              change.delta,
            ),
    );
  }

  /// Lignes de récapitulatif du bloc "Sorts" (increment 3), 0 à 2 éléments —
  /// voir la spec visuelle direction-artistique section 3. Insérées dans
  /// [_buildSummary] après le bloc "Choix à faire" existant, même ordre
  /// visuel que les étapes (PV -> Aptitudes -> Choix -> Sorts). La ligne de
  /// magie de pacte ([_pactSlotGainRow], s'il y en a une) est toujours
  /// ajoutée APRÈS toutes les [GainRow] d'emplacements classiques, jamais
  /// interclassée par niveau de sort.
  List<GainRow> _spellSlotSummaryGainRows(LevelUpStepData data) => [
    for (final change in data.spellSlotChanges) _spellSlotGainRow(change),
    if (data.pactSlotChange case final pactChange?)
      _pactSlotGainRow(pactChange),
  ];

  /// Une ligne de gain de magie de pacte (Occultiste) — 4 formulations selon
  /// ce qui change (spec visuelle direction-artistique) : déblocage (dip),
  /// charges renforcées à niveau de charge inchangé, niveau de charge amélioré
  /// à charges inchangées, ou les deux à la fois. Icône/couleur dédiées
  /// (`Icons.local_fire_department`/`AppColors.accentTeal`), jamais celles des
  /// emplacements classiques (`Icons.auto_awesome`/`AppColors.accentViolet`).
  GainRow _pactSlotGainRow(PactSlotChange change) {
    final String title;
    final String subtitle;
    if (change.oldCharges == 0) {
      title = _l10n.levelUpScreenPactMagicUnlockedTitle;
      subtitle = _l10n.levelUpScreenPactMagicUnlockedSubtitle(
        change.newSlotLevel,
        change.newCharges,
      );
    } else if (change.oldSlotLevel == change.newSlotLevel &&
        change.oldCharges != change.newCharges) {
      title = _l10n.levelUpScreenPactChargesReinforcedTitle;
      subtitle = _l10n.levelUpScreenPactChargesReinforcedSubtitle(
        change.oldCharges,
        change.newCharges,
        change.newSlotLevel,
      );
    } else if (change.oldCharges == change.newCharges &&
        change.oldSlotLevel != change.newSlotLevel) {
      title = _l10n.levelUpScreenPactChargesImprovedTitle;
      subtitle = _l10n.levelUpScreenPactChargesImprovedSubtitle(
        change.oldSlotLevel,
        change.newSlotLevel,
        change.newCharges,
      );
    } else {
      title = _l10n.levelUpScreenPactChargesReinforcedTitle;
      subtitle = _l10n.levelUpScreenPactChargesBothSubtitle(
        change.oldCharges,
        change.newCharges,
        change.oldSlotLevel,
        change.newSlotLevel,
      );
    }

    return GainRow(
      icon: Icons.local_fire_department,
      color: AppColors.accentTeal,
      title: title,
      subtitle: subtitle,
    );
  }

  /// Ligne de récapitulatif du choix fait à l'étape "Choix à faire", `null`
  /// si ce niveau n'en déclenchait aucun — voir la spec visuelle
  /// direction-artistique section C. Titre dynamique pour
  /// [LevelUpChoiceKind.abilityScoreImprovement] selon le sous-choix réel
  /// (spec visuelle direction-artistique section 5, point 1) : mode
  /// allocation, titre inchangé `'Amélioration de caractéristique'` ; mode
  /// don, titre `'Don'` et subtitle = nom du don choisi. Icône/couleur
  /// inchangées dans les deux cas.
  GainRow? _choiceSummaryGainRow(LevelUpStepData data) {
    final kind = data.choiceKind;
    if (kind == null) return null;

    if (kind == LevelUpChoiceKind.abilityScoreImprovement) {
      if (_asiMethod == _AsiMethod.feat) {
        final feat = data.availableFeats.firstWhere(
          (option) => option.id == _selectedListOptionId,
        );
        final ability = _featAbilityFor(feat);
        final abilityLabel = ability == null
            ? null
            : abilityScoreDefinitions
                  .firstWhere((definition) => definition.key == ability)
                  .label;
        return GainRow(
          icon: Icons.checklist,
          color: AppColors.accentBlue,
          title: _l10n.levelUpScreenFeatSummaryTitle,
          subtitle: abilityLabel == null
              ? feat.name
              : _l10n.levelUpScreenFeatAbilityBonusSubtitle(
                  feat.name,
                  abilityLabel,
                ),
        );
      }
      final subtitle = [
        for (final definition in abilityScoreDefinitions)
          if ((_abilityAllocations?[definition.key] ?? 0) > 0)
            _l10n.levelUpScreenAbilityAllocationSummaryItem(
              definition.label,
              _abilityAllocations![definition.key]!,
            ),
      ].join(', ');
      return GainRow(
        icon: Icons.checklist,
        color: AppColors.accentBlue,
        title: _l10n.levelUpScreenAbilityScoreImprovementTitle,
        subtitle: subtitle,
      );
    }

    final subtitle = switch (kind) {
      LevelUpChoiceKind.subclass =>
        data.availableSubclasses
            .firstWhere((option) => option.id == _selectedListOptionId)
            .name,
      LevelUpChoiceKind.fightingStyle ||
      LevelUpChoiceKind.favoredEnemy => _selectedListOptionId! as String,
      LevelUpChoiceKind.pact => WarlockPact.displayLabelFor(
        _selectedListOptionId! as String,
      ),
      LevelUpChoiceKind.abilityScoreImprovement => throw StateError(
        'unreachable : traité ci-dessus',
      ),
    };

    return GainRow(
      icon: Icons.checklist,
      color: AppColors.accentBlue,
      title: _choiceStepLabel(kind),
      subtitle: subtitle,
    );
  }

  /// Lignes de récapitulatif du bloc "Sorts appris" (cantrips/sorts, une
  /// [GainRow] par liste non vide) — spec visuelle direction-artistique
  /// section 5, point 2 : lacune préexistante corrigée avec ce chantier (ce
  /// bloc était absent du récapitulatif, y compris pour la branche
  /// multiclasse déjà livrée). Insérées dans [_buildSummary] après le bloc
  /// "Choix à faire", avant les [GainRow] de changement d'emplacements.
  List<GainRow> _spellsKnownSummaryGainRows(LevelUpStepData data) {
    return [
      if (_selectedNewCantrips.isNotEmpty)
        GainRow(
          icon: Icons.auto_awesome,
          color: AppColors.accentViolet,
          title: _l10n.levelUpScreenNewCantripsTitle,
          subtitle: _selectedNewCantrips.join(', '),
        ),
      if (_selectedNewSpells.isNotEmpty)
        GainRow(
          icon: Icons.auto_awesome,
          color: AppColors.accentViolet,
          title: _l10n.levelUpScreenNewSpellsLearnedTitle,
          subtitle: _selectedNewSpells.join(', '),
        ),
      if (_effectivePactCantrips(data).isNotEmpty)
        GainRow(
          icon: Icons.menu_book,
          color: AppColors.accentTeal,
          title: _l10n.levelUpScreenShadowBookGainTitle,
          subtitle: _effectivePactCantrips(data).join(', '),
        ),
      if (WarlockPactRewards.willAddFamiliar(
        pact: _pactChosenNow(data),
        familiarSpellId: data.familiarSpellId,
        knownSpellIds: data.knownSpellIds,
      ))
        GainRow(
          icon: Icons.pets,
          color: AppColors.accentTeal,
          title: _l10n.levelUpScreenFamiliarAddedTitle,
          subtitle: _l10n.levelUpScreenChainPactSubtitle,
        ),
      for (final grant in data.newRacialInnateSpells)
        GainRow(
          icon: Icons.auto_awesome,
          color: AppColors.accentTeal,
          title: _l10n.levelUpScreenRacialInnateSpellTitle,
          // « Lancé comme un sort de niveau N » (ticket Nexus #384).
          subtitle: grant.castAtSpellLevel == null
              ? grant.spellName
              : _l10n.levelUpScreenRacialInnateSpellCastAtLevelSubtitle(
                  grant.spellName,
                  grant.castAtSpellLevel!,
                ),
        ),
    ];
  }

  /// Ligne de récapitulatif du bloc "Invocation(s)" (Occultiste), `null` si
  /// aucune invocation n'a été choisie à ce niveau — spec visuelle
  /// direction-artistique section 5, point 3 : titre accordé singulier/
  /// pluriel, subtitle = noms joints par ", ". Insérée dans [_buildSummary]
  /// après les blocs "Sorts", avant le bandeau d'erreur.
  GainRow? _invocationSummaryGainRow(LevelUpStepData data) {
    final selected = _effectiveSelectedInvocationIds(data);
    if (selected.isEmpty) return null;
    final names = [
      for (final id in selected)
        data.availableInvocations
            .firstWhere((option) => option.id.toString() == id)
            .name,
    ];
    return GainRow(
      icon: Icons.remove_red_eye,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenNewInvocationsSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif du bloc "Discipline(s) élémentaire(s)" (Moine,
  /// Voie des quatre éléments), `null` si aucune discipline n'a été choisie
  /// à ce niveau — même patron que [_invocationSummaryGainRow]. Insérée dans
  /// [_buildSummary] juste après ce dernier (mutuellement exclusifs en
  /// pratique).
  GainRow? _elementalDisciplineSummaryGainRow(LevelUpStepData data) {
    final names = _buildElementalDisciplineNames(data);
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.whatshot,
      color: AppColors.accentBrick,
      title: _l10n.levelUpScreenNewElementalDisciplinesSummaryTitle(
        names.length,
      ),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif du bloc "Manœuvre(s)" (Guerrier, Maître de
  /// guerre), `null` si aucune manœuvre n'a été choisie à ce niveau — même
  /// patron que [_elementalDisciplineSummaryGainRow]. Insérée dans
  /// [_buildSummary] juste après ce dernier (mutuellement exclusifs en
  /// pratique).
  GainRow? _maneuverSummaryGainRow(LevelUpStepData data) {
    final names = _buildManeuverNames(data);
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.shield_moon,
      color: AppColors.accentBlue,
      title: _l10n.levelUpScreenNewManeuversSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif du bloc "Tir(s) arcanique(s)" (Guerrier, Archer
  /// arcanique), `null` si aucun tir arcanique n'a été choisi à ce niveau —
  /// même patron que [_maneuverSummaryGainRow].
  GainRow? _arcaneShotSummaryGainRow(LevelUpStepData data) {
    final names = _buildArcaneShotNames(data);
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.gps_fixed,
      color: AppColors.accentBrick,
      title: _l10n.levelUpScreenNewArcaneShotsSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif du bloc "Rune(s)" (Guerrier, Chevalier runique),
  /// `null` si aucune rune n'a été choisie à ce niveau — même patron que
  /// [_arcaneShotSummaryGainRow].
  GainRow? _runeSummaryGainRow(LevelUpStepData data) {
    final names = _buildRuneNames(data);
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.font_download,
      color: AppColors.accentTeal,
      title: _l10n.levelUpScreenNewRunesSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif du bloc "Infusion(s)" (Artificier), `null` si
  /// aucune NOUVELLE infusion n'a été choisie à ce niveau — même patron que
  /// [_runeSummaryGainRow]. L'échange éventuel ([_infusionSwapSummaryGainRow])
  /// est une ligne séparée, jamais fusionnée avec celle-ci : les deux
  /// peuvent coexister (un même niveau peut à la fois apprendre une nouvelle
  /// infusion ET en échanger une autre).
  GainRow? _infusionSummaryGainRow(LevelUpStepData data) {
    final names = _buildInfusionNames(data);
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.science,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenNewInfusionsSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif de l'échange d'infusion (voir
  /// `domain/level_up_infusion_swap.dart`), `null` si aucun échange n'est
  /// construit ce niveau (voir [_buildInfusionSwap]).
  GainRow? _infusionSwapSummaryGainRow(LevelUpStepData data) {
    final swap = _buildInfusionSwap(data);
    if (swap == null) return null;
    return GainRow(
      icon: Icons.sync_alt,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenInfusionSwapTitle,
      subtitle: _l10n.levelUpScreenSwapSubtitle(
        swap.removedName,
        swap.addedName,
      ),
    );
  }

  /// Ligne de récapitulatif du bloc "Métamagie" (Ensorceleur), `null` si
  /// aucune NOUVELLE option n'a été choisie à ce niveau — même patron que
  /// [_infusionSummaryGainRow].
  GainRow? _metamagicSummaryGainRow(LevelUpStepData data) {
    final names = _buildMetamagicNames(data);
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.auto_fix_high,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenNewMetamagicOptionsSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif de l'échange de Métamagie — même patron que
  /// [_infusionSwapSummaryGainRow].
  GainRow? _metamagicSwapSummaryGainRow(LevelUpStepData data) {
    final swap = _buildMetamagicSwap(data);
    if (swap == null) return null;
    return GainRow(
      icon: Icons.sync_alt,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenMetamagicSwapTitle,
      subtitle: _l10n.levelUpScreenSwapSubtitle(
        swap.removedName,
        swap.addedName,
      ),
    );
  }

  /// Ligne de récapitulatif du bloc "Expertise" (Barde/Roublard), `null` si
  /// aucune compétence n'a été choisie à ce niveau (ou substitution seule).
  GainRow? _expertiseSummaryGainRow(LevelUpStepData data) {
    final skillIds = _effectiveSelectedExpertiseSkillIds(data).toSet();
    final names = [
      for (final option in data.availableExpertiseSkills)
        if (skillIds.contains(option.skillId.toString())) option.name,
      if (_expertiseThievesToolsSelected) _l10n.levelUpScreenThievesToolsLabel,
    ];
    if (names.isEmpty) return null;
    return GainRow(
      icon: Icons.star,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenExpertiseSummaryTitle(names.length),
      subtitle: names.join(', '),
    );
  }

  /// Ligne de récapitulatif du bloc "Ascendance draconique" (Ensorceleur,
  /// Lignage draconique), `null` si aucun type de dégâts n'a été choisi.
  GainRow? _draconicAncestrySummaryGainRow(LevelUpStepData data) {
    final damageType = _buildDraconicAncestryDamageType(data);
    if (damageType == null) return null;
    return GainRow(
      icon: Icons.whatshot,
      color: AppColors.accentViolet,
      title: _l10n.levelUpScreenDraconicAncestryTitle,
      subtitle: damageType,
    );
  }

  Widget _buildSummary(LevelUpStepData data) {
    final gain = _hpGain(
      hitDie: data.hitDie,
      constitutionModifier: data.constitutionModifier,
      bonus: data.hpBonusPerLevel,
    );
    final newMaxHp = data.currentMaxHp + gain;

    return Column(
      children: [
        LevelUpHeader(
          eyebrow: _l10n.levelUpScreenEyebrow,
          levelLabel: _l10n.levelUpScreenLevelLabel(_targetLevel),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                if (data.isMulticlassing) ...[
                  _multiclassInfoBanner(data),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _ParchmentCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GainRow(
                        icon: Icons.favorite,
                        color: AppColors.accentBrick,
                        title: _l10n.levelUpScreenMaxHpTitle,
                        subtitle: _l10n.levelUpScreenMaxHpDelta(
                          data.currentMaxHp,
                          newMaxHp,
                          gain,
                        ),
                      ),
                      for (final feature in data.automaticFeatures) ...[
                        const SizedBox(height: AppSpacing.md),
                        GainRow(
                          icon: Icons.star,
                          color: AppColors.accentTeal,
                          title: _l10n.levelUpScreenNewFeatureTitle,
                          subtitle: feature.name,
                        ),
                      ],
                      if (_choiceSummaryGainRow(data) case final gainRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        gainRow,
                      ],
                      for (final spellGainRow in _spellsKnownSummaryGainRows(
                        data,
                      )) ...[
                        const SizedBox(height: AppSpacing.md),
                        spellGainRow,
                      ],
                      for (final spellSlotGainRow in _spellSlotSummaryGainRows(
                        data,
                      )) ...[
                        const SizedBox(height: AppSpacing.md),
                        spellSlotGainRow,
                      ],
                      if (_invocationSummaryGainRow(data)
                          case final invocationRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        invocationRow,
                      ],
                      if (_elementalDisciplineSummaryGainRow(data)
                          case final disciplineRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        disciplineRow,
                      ],
                      if (_maneuverSummaryGainRow(data)
                          case final maneuverRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        maneuverRow,
                      ],
                      if (_arcaneShotSummaryGainRow(data)
                          case final arcaneShotRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        arcaneShotRow,
                      ],
                      if (_runeSummaryGainRow(data) case final runeRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        runeRow,
                      ],
                      if (_infusionSummaryGainRow(data)
                          case final infusionRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        infusionRow,
                      ],
                      if (_infusionSwapSummaryGainRow(data)
                          case final infusionSwapRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        infusionSwapRow,
                      ],
                      if (_metamagicSummaryGainRow(data)
                          case final metamagicRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        metamagicRow,
                      ],
                      if (_metamagicSwapSummaryGainRow(data)
                          case final metamagicSwapRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        metamagicSwapRow,
                      ],
                      if (_expertiseSummaryGainRow(data)
                          case final expertiseRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        expertiseRow,
                      ],
                      if (_draconicAncestrySummaryGainRow(data)
                          case final draconicRow?) ...[
                        const SizedBox(height: AppSpacing.md),
                        draconicRow,
                      ],
                    ],
                  ),
                ),
                if (_applyError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AlertBanner(message: _applyError!),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: PrimaryButton(
            label: _l10n.levelUpScreenContinueButton,
            isLoading: _isApplying,
            onPressed: _isApplying ? null : () => _continueFromSummary(data),
          ),
        ),
      ],
    );
  }

  /// L'annonce (voir [_buildAnnouncement]) vient de montrer `NIVEAU
  /// $_targetLevel`, mais ce niveau *bloqué* n'est justement jamais atteint
  /// (aucune écriture en base — voir la documentation de classe) : il ne
  /// faut donc pas confondre ce cas avec un niveau réellement validé.
  /// [isImmediate] distingue le blocage dès le premier niveau de la session
  /// (aucun niveau sauvegardé pour l'instant, en-tête neutre) d'un blocage
  /// survenant après un ou plusieurs niveaux du chaînage déjà validés avec
  /// succès (en-tête "NIVEAU ATTEINT" sur le dernier niveau *réellement*
  /// sauvegardé, `_targetLevel - 1` — signal explicite que la progression
  /// précédente a bien été enregistrée, même si celle-ci s'arrête ici).
  ///
  /// **Important** : le niveau interpolé dans "Niveau N : choix requis" est
  /// `data.currentLevel + 1` — le niveau DANS la classe concernée (celle qui
  /// bloque), jamais `_targetLevel` (le niveau TOTAL du personnage) — spec
  /// visuelle direction-artistique section 6.5 : en branche multiclasse,
  /// `data.currentLevel` vaut 0 (nouvelle classe), donc ce niveau vaut
  /// toujours 1, jamais le niveau total (ex. "Barbare niveau 6" serait
  /// RAW-incohérent si le choix bloqué concerne en réalité le niveau 1 du
  /// Barbare). Pour un personnage à une seule classe (branche "continuer"),
  /// `data.currentLevel + 1 == _targetLevel`, comportement inchangé.
  Widget _buildBlocked(LevelUpStepData data) {
    final isImmediate = _levelsAppliedThisSession == 0;
    final blockedClassLevel = data.currentLevel + 1;
    return Column(
      children: [
        LevelUpHeader(
          eyebrow: isImmediate
              ? _l10n.levelUpScreenEyebrow
              : _l10n.levelUpScreenLevelReachedEyebrow,
          levelLabel: isImmediate
              ? null
              : _l10n.levelUpScreenLevelLabel(_targetLevel - 1),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _ParchmentCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 40,
                      color: AppColors.accentBrick,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _l10n.levelUpScreenBlockedLevelTitle(blockedClassLevel),
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _l10n.levelUpScreenContinueClassBlockedSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      data.blockReason!.detail,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: PrimaryButton(
            label: _l10n.levelUpScreenBackToSheetButton,
            onPressed: _goBackToSheet,
          ),
        ),
      ],
    );
  }
}

/// Carte parchemin générique du flux "Montée de niveau" — même style que
/// `AppColors.parchmentCard`/`AppRadius.md`/`AppColors.woodLight` réutilisé
/// partout ailleurs dans le dépôt (voir ex. `_AbilityRow` de
/// `ability_score_step_screen.dart`), dupliquée en privé ici plutôt que
/// promue en composant partagé (aucun autre écran n'a encore besoin de ce
/// gabarit "carte pleine largeur, padding md" exact).
class _ParchmentCard extends StatelessWidget {
  const _ParchmentCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: child,
    );
  }
}

/// État vide de l'étape "Aptitudes de classe automatiques" (cas le plus
/// fréquent) — patron `_EmptyState` de `equipment_step_screen.dart`
/// transposé (spec visuelle).
class _EmptyFeaturesState extends StatelessWidget {
  const _EmptyFeaturesState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: [
          const Icon(Icons.star_border, size: 40, color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.levelUpScreenNoNewFeaturesMessage,
            textAlign: TextAlign.center,
            style: AppTypography.body(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Ligne teaser du bloc "À venir dans les prochaines étapes" de l'annonce de
/// niveau ([_LevelUpScreenState._buildAnnouncement]) — gabarit léger,
/// volontairement plus simple que [GainRow] : jamais de résultat, seulement
/// la présence d'une étape à venir (spec visuelle direction-artistique,
/// "Montée de niveau (style scène)").
class _UpcomingStepRow extends StatelessWidget {
  const _UpcomingStepRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// État vide de l'étape "Choix à faire" (increment 2, cas défensif — une
/// liste de 0 option ne devrait normalement pas arriver) — patron
/// `_EmptyFeaturesState` ci-dessus, hébergé dans une `_ParchmentCard` par
/// l'appelant (spec visuelle direction-artistique section "États").
///
/// [message] : personnalisable depuis le chantier "sorts/dons/invocations"
/// (étape "Invocations", message spécifique "Vous connaissez déjà toutes les
/// invocations occultistes disponibles." — voir la spec visuelle
/// direction-artistique section 3, un cas attendu et non défensif pour cette
/// étape précise, contrairement aux 3 autres usages de ce widget). Retombe
/// sur le texte générique historique si non fourni.
class _EmptyChoiceState extends StatelessWidget {
  const _EmptyChoiceState({this.message});

  /// `null` retombe sur [AppLocalizations.levelUpScreenNoOptionAvailableMessage]
  /// (texte générique historique) — voir la documentation de classe pour le
  /// détail des 2 cas, générique et spécifique (étape "Invocations").
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.info_outline, size: 40, color: AppColors.textMuted),
        const SizedBox(height: AppSpacing.sm),
        Text(
          message ?? l10n.levelUpScreenNoOptionAvailableMessage,
          textAlign: TextAlign.center,
          style: AppTypography.body(fontSize: 13, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

/// Une ligne de caractéristique de la variante allocation ASI de l'étape
/// "Choix à faire" — calquée sur `_AbilityRow` de
/// `character_creation/presentation/ability_score_step_screen.dart` (spec
/// visuelle direction-artistique section B), avec une différence
/// importante : [alloc] est le nombre de points alloués à *cette*
/// caractéristique (0 à [_abilityScoreImprovementBudget]), pas le score
/// final affiché par `StepperCounter.value` à l'étape 4/9 "Caractéristiques"
/// de l'assistant de création — à ne pas confondre.
class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.definition,
    required this.currentScore,
    required this.alloc,
    required this.onIncrement,
    required this.onDecrement,
  });

  final AbilityScoreDefinition definition;
  final int currentScore;
  final int alloc;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final newScore = currentScore + alloc;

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
                  alloc == 0
                      ? '$currentScore'
                      : l10n.levelUpScreenAbilityScoreDelta(
                          currentScore,
                          newScore,
                          alloc,
                        ),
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
            onIncrement: onIncrement,
            onDecrement: onDecrement,
          ),
        ],
      ),
    );
  }
}

/// Footer `Row[SecondaryButton("Retour", surface: scene), PrimaryButton
/// ("Continuer")]` des étapes 1, 2 et 3 — spec visuelle section 0.
/// [onContinue] nullable depuis l'increment 2 : l'étape "Choix à faire"
/// désactive "Continuer" tant qu'aucune sélection valide n'a été faite
/// (`PrimaryButton` gère déjà `onPressed: null`).
class _StepFooter extends StatelessWidget {
  const _StepFooter({required this.onBack, required this.onContinue});

  final VoidCallback onBack;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: SecondaryButton(
              label: l10n.levelUpScreenBackButton,
              onPressed: onBack,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: PrimaryButton(
              label: l10n.levelUpScreenContinueButton,
              onPressed: onContinue,
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge "X / Y" de [_LevelUpScreenState._spellSelectionSection] et de
/// l'étape "Invocations" ([_LevelUpScreenState._buildInvocationsStep]) —
/// même patron que `_QuotaBadge` de
/// `character_creation/presentation/spells_step_screen.dart`, dupliqué ici
/// plutôt que partagé (même rationale que le reste des duplicatas de ce
/// dépôt entre l'assistant de création et la montée de niveau).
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

/// Carte parchemin d'état d'erreur — patron `_ErrorState` standard,
/// hébergé dans une carte parchemin plutôt que flottant nu sur le fond bois
/// (spec visuelle section 0, "Règle de contenu").
class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: _ParchmentCard(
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
              SecondaryButton(
                label: l10n.levelUpScreenRetryButton,
                surface: SecondaryButtonSurface.parchment,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
