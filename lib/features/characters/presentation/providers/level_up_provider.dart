import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../character_creation/domain/ability_score_rules.dart';
import '../../../character_creation/domain/spell_catalog.dart';
import '../../../../core/rules/spell_status.dart';
import '../../../character_creation/domain/spell_option.dart';
import '../../../character_creation/presentation/providers/character_creation_providers.dart';
import '../../domain/arcane_shots_known_progression.dart';
import '../../domain/character_class_feature.dart';
import '../../domain/character_failure.dart';
import '../../domain/elemental_disciplines_known_progression.dart';
import '../../domain/expertise_known_progression.dart';
import '../../domain/hit_point_bonus_rules.dart';
import '../../domain/infusions_known_progression.dart';
import '../../domain/invocation_selection_rules.dart';
import '../../domain/invocations_known_progression.dart';
import '../../domain/level_up_arcane_shot_option.dart';
import '../../domain/level_up_block_reason.dart';
import '../../domain/level_up_choice_kind.dart';
import '../../domain/level_up_continue_option.dart';
import '../../domain/level_up_draconic_ancestry_option.dart';
import '../../domain/level_up_elemental_discipline_option.dart';
import '../../domain/level_up_expertise_option.dart';
import '../../domain/level_up_feat_option.dart';
import '../../domain/level_up_infusion_option.dart';
import '../../domain/level_up_invocation_option.dart';
import '../../domain/level_up_maneuver_option.dart';
import '../../domain/level_up_metamagic_option.dart';
import '../../domain/level_up_multiclass_option.dart';
import '../../domain/level_up_rune_option.dart';
import '../../domain/level_up_subclass_option.dart';
import '../../domain/maneuvers_known_progression.dart';
import '../../domain/metamagic_known_progression.dart';
import '../../domain/multiclass_prerequisites.dart';
import '../../domain/multiclass_proficiencies.dart';
import '../../domain/patron_extended_spells.dart';
import '../../domain/racial_innate_spell_grant.dart';
import '../../domain/runes_known_progression.dart';
import '../../domain/spell_slot_change.dart';
import '../../domain/spell_slot_progression.dart';
import '../../domain/spells_known_progression.dart';
import '../../domain/warlock_pact.dart';
import '../../domain/warlock_pact_rewards.dart';
import 'character_detail_provider.dart';
import 'character_providers.dart';

part 'level_up_provider.g.dart';

/// Données nécessaires pour afficher une étape du flux "Montée de niveau"
/// (`presentation/level_up_screen.dart`) pour un [characterId]/[targetLevel]
/// donnés, et éventuellement une classe de multiclassage choisie
/// ([multiclassClassId], voir la doc de [levelUpStepData]).
///
/// Combine `characterDetailProvider` (classes déjà possédées, modificateur de
/// Constitution, scores de caractéristiques, PV actuels — déjà chargés
/// pour la fiche), `classCatalogProvider` (les 12 classes RAW, pour
/// déterminer les options de multiclassage) et
/// `CharacterRepository.fetchLevelUpLevelData` (aptitudes/choix du niveau
/// ciblé, pour la classe qui progresse effectivement ce niveau) — même
/// pattern combinateur que les `*StepData` de l'assistant de création.
typedef LevelUpStepData = ({
  /// Classe qui progresse CE niveau : la classe possédée choisie à l'étape
  /// `classDecision` (primaire par défaut, ou une classe secondaire si
  /// [continueClassId] a été transmis — voir la doc de [levelUpStepData])
  /// si le joueur continue (`isMulticlassing == false`), ou la nouvelle
  /// classe choisie à cette même étape sinon.
  Object classId,
  String className,
  int hitDie,
  int constitutionModifier,

  /// PV maximum ajoutés au gain de ce niveau hors dé de vie et Constitution
  /// (Nain des collines, don Robuste, Résilience draconique) — voir
  /// `domain/hit_point_bonus_rules.dart`.
  int hpBonusPerLevel,
  int currentLevel,
  int currentMaxHp,
  LevelUpBlockReason? blockReason,
  List<CharacterClassFeature> automaticFeatures,

  /// Type de choix à proposer à l'étape "Choix à faire" (increment 2),
  /// `null` si ce niveau n'en déclenche aucun (comportement de l'increment
  /// 1, inchangé) — toujours `null` quand [blockReason] est non nul (voir
  /// `domain/level_up_choice_kind.dart::LevelUpPendingChoiceResolver`,
  /// appelée seulement si [LevelUpBlockRules.evaluate] n'a pas bloqué).
  LevelUpChoiceKind? choiceKind,

  /// `class_features.id` de la ligne `choice_type` de ce niveau — voir
  /// `domain/level_up_level_data.dart::choiceClassFeatureId`. Pertinent
  /// seulement pour [LevelUpChoiceKind.fightingStyle]/
  /// [LevelUpChoiceKind.favoredEnemy]/[LevelUpChoiceKind.pact].
  int? choiceClassFeatureId,

  /// Sous-classes disponibles à ce niveau — non vide seulement pour
  /// [LevelUpChoiceKind.subclass].
  List<LevelUpSubclassOption> availableSubclasses,

  /// Dons NON déjà possédés par le personnage — non vide seulement pour
  /// [LevelUpChoiceKind.abilityScoreImprovement] (sous-mode "don", voir
  /// `domain/level_up_choice_selection.dart::LevelUpChoiceSelection.featId`
  /// et la spec visuelle direction-artistique section 2 de
  /// `presentation/level_up_screen.dart`). Vide pour tout autre
  /// [choiceKind] (aucune requête réseau supplémentaire dans ce cas, voir
  /// `levelUpStepData`).
  List<LevelUpFeatOption> availableFeats,

  /// Scores de caractéristiques actuels (`character_ability_scores`),
  /// nécessaires à l'étape "Choix à faire" variante
  /// [LevelUpChoiceKind.abilityScoreImprovement] (affichage "score actuel →
  /// nouveau score").
  Map<String, int> abilityScores,

  /// Changements de total d'emplacements de sorts déclenchés par ce niveau
  /// (increment 3, étape "Sorts") — voir
  /// `domain/spell_slot_progression.dart::SpellSlotProgression.resolveChangesForLevelUp`
  /// (calcul combiné multiclasse dès que le personnage compte 2 classes
  /// lanceuses "non-pacte" après ce niveau, sinon comportement mono-classe
  /// historique inchangé). Vide pour une classe non lanceuse ou l'Occultiste,
  /// indépendamment de [blockReason].
  List<SpellSlotChange> spellSlotChanges,

  /// Changement de magie de pacte de l'Occultiste déclenché par ce niveau
  /// (voir `domain/spell_slot_progression.dart::SpellSlotProgression
  /// .pactChangeFor`) — `null` si le personnage n'a pas la classe Occultiste
  /// après ce niveau, ou si rien ne change à ce niveau précis. Toujours
  /// indépendant de [spellSlotChanges] (mécanisme séparé, jamais combiné) :
  /// un personnage peut porter les deux à la fois (Occultiste multiclassé
  /// avec un autre lanceur "non-pacte").
  PactSlotChange? pactSlotChange,

  /// Classes actuellement possédées (au moins une des classes du personnage)
  /// éligibles au multiclassage à ce niveau — voir
  /// `domain/multiclass_prerequisites.dart`. Vide dans l'immense majorité des
  /// cas (aucune classe éligible), auquel cas la phase `classDecision` de
  /// l'écran reste invisible (voir spec direction-artistique section 1).
  /// Calculée indépendamment de [blockReason]/[choiceKind] (qui concernent
  /// uniquement la classe "continuée" par défaut).
  List<LevelUpMulticlassOption> multiclassOptions,

  /// Classes déjà possédées par le personnage, éligibles comme option
  /// "Continuer" à l'étape `classDecision` — une entrée PAR classe possédée,
  /// primaire incluse (voir `domain/level_up_continue_option.dart`). Jamais
  /// vide pour un personnage ayant au moins une classe (déjà garanti par la
  /// vérification de [levelUpStepData] ci-dessous). Contrairement à
  /// [multiclassOptions] (souvent vide), toujours non vide : c'est cette
  /// liste qui pilote l'affichage des tuiles "Continuer" de la phase
  /// `classDecision`, plus jamais une tuile unique câblée en dur sur la
  /// primaire.
  List<LevelUpContinueOption> continueOptions,

  /// `true` si ce niveau multiclasse dans une NOUVELLE classe plutôt que de
  /// continuer une classe déjà possédée — déterminé par
  /// [multiclassClassId] passé à [levelUpStepData], pas par un champ dérivé
  /// des données de fiche.
  bool isMulticlassing,

  /// Nom de la nouvelle classe si [isMulticlassing], `null` sinon — redondant
  /// avec [className] dans la branche multiclasse (ajouté pour la clarté des
  /// sites d'appel de l'écran, ex. le bandeau `InfoBanner` "Nouvelle classe :
  /// $multiclassClassName (niveau 1)").
  String? multiclassClassName,

  /// Maîtrises accordées par le multiclassage dans [className] — non vide
  /// seulement si [isMulticlassing], voir
  /// `domain/multiclass_proficiencies.dart`.
  List<String> multiclassProficiencies,

  /// `true` si l'étape "Sorts" doit proposer une sélection de nouveaux
  /// sorts/cantrips connus — TOUTE montée de niveau (continuée ou
  /// multiclassée) d'une classe "à sorts connus" (Barde/Ensorceleur/
  /// Occultiste/Rôdeur) qui augmente le nombre de sorts et/ou de cantrips
  /// connus à ce niveau précis (voir
  /// `domain/spells_known_progression.dart::SpellsKnownProgression`).
  /// Couvrait uniquement le niveau 1 d'une nouvelle classe multiclassée
  /// avant ce chantier ("sorts/dons/invocations") — généralisé depuis, voir
  /// `domain/level_up_block_reason.dart` (ancienne condition de blocage
  /// "classes à sorts connus > niveau 1", supprimée). `false` pour toute
  /// classe non "à sorts connus" (préparée, ou non lanceuse), et pour tout
  /// niveau à delta nul (ex. Rôdeur niveau 1, RAW 5e sans aucun sort/
  /// emplacement à ce niveau).
  bool requiresSpellSelection,

  /// Catalogue de sorts de [className] pour la sélection — non nul
  /// seulement si [requiresSpellSelection]. Réutilise `character_creation`'s
  /// `spellCatalogProvider`/`SpellCatalog` (même catalogue que l'étape 6/9
  /// de l'assistant de création, TOUS niveaux de sort confondus — le filtre
  /// par niveau est fait côté écran), voir la doc de classe de ce fichier.
  SpellCatalog? spellSelectionCatalog,

  /// Nouveaux cantrips/sorts connus à ce niveau (deltas de
  /// [SpellsKnownProgression]) — 0 si [requiresSpellSelection] est `false`.
  int newCantripQuota,
  int newSpellQuota,

  /// Plus haut niveau de sort castable par [className] à ce niveau de
  /// classe (pour filtrer le catalogue de la section "Sorts" de l'étape —
  /// voir `domain/spell_slot_progression.dart::SpellSlotProgression.maxCastableSpellLevel`
  /// et [SpellSlotProgression.pactMagicFor] pour l'Occultiste), 0 si
  /// [requiresSpellSelection] est `false`.
  int maxCastableSpellLevel,

  /// `true` si l'étape "Invocations" doit être affichée à ce niveau —
  /// Occultiste uniquement, delta strictement positif de
  /// `domain/invocations_known_progression.dart::InvocationsKnownProgression`
  /// (niveaux 2, 5, 7, 9, 12, 15, 18 RAW). Indépendant de [choiceKind] : le
  /// `class_features.choice_type = 'invocation'` en base (niveau 2
  /// uniquement) ne mène plus à l'étape "Choix à faire" (voir
  /// `domain/level_up_choice_kind.dart::LevelUpPendingChoiceResolver`), cette
  /// étape dédiée couvre tous les niveaux concernés.
  bool requiresInvocationSelection,

  /// Invocations NON déjà connues du personnage — non vide seulement si
  /// [requiresInvocationSelection] (peut néanmoins être vide : personnage
  /// haut niveau ayant épuisé les 32 invocations en base, voir
  /// [invocationQuota]).
  List<LevelUpInvocationOption> availableInvocations,

  /// Quota EFFECTIF d'invocations à choisir à ce niveau — `min(delta RAW,
  /// invocations ÉLIGIBLES)`, jamais le delta RAW brut (spec visuelle
  /// direction-artistique section 3 : l'app ne doit jamais promettre un
  /// quota qu'elle ne peut pas tenir). 0 si [requiresInvocationSelection] est
  /// `false`.
  ///
  /// Calculé sur l'état DÉJÀ EN BASE (pacte et sorts mineurs connus) : l'écran
  /// le recalcule avec les choix faits dans la même montée de niveau (pacte
  /// choisi à l'étape "Choix à faire", sorts mineurs de l'étape "Sorts"), voir
  /// `domain/invocation_selection_rules.dart`.
  int invocationQuota,

  /// Delta RAW d'invocations de ce niveau (0 si
  /// [requiresInvocationSelection] est `false`) — base du quota effectif
  /// recalculé par l'écran.
  int invocationDelta,

  /// `true` si l'étape "Disciplines élémentaires" doit être affichée à ce
  /// niveau — Moine, Voie des quatre éléments uniquement, delta strictement
  /// positif de
  /// `domain/elemental_disciplines_known_progression.dart::ElementalDisciplinesKnownProgression`
  /// (niveaux 3, 6, 11, 17 RAW). Correctif du bug bloquant "tout Moine Voie
  /// des quatre éléments restait bloqué à sa montée de niveau 3" — même
  /// traitement que [requiresInvocationSelection] ci-dessus (indépendant de
  /// [choiceKind] : `class_features.choice_type = 'discipline_elementaire'`,
  /// présent en base au seul niveau 3, ne mène plus à l'étape "Choix à
  /// faire").
  bool requiresElementalDisciplineSelection,

  /// Delta RAW de disciplines élémentaires de ce niveau (0 si
  /// [requiresElementalDisciplineSelection] est `false`).
  int elementalDisciplineDelta,

  /// Disciplines élémentaires NON déjà connues du personnage, PAR
  /// `subclasses.id` candidat — non vide seulement si
  /// [requiresElementalDisciplineSelection]. Porte plusieurs entrées
  /// uniquement au niveau 3 (choix de sous-classe ET premier palier de
  /// disciplines dans LA MÊME montée de niveau, voir [choiceKind] ==
  /// [LevelUpChoiceKind.subclass] et [availableSubclasses]) : une entrée par
  /// sous-classe candidate, en plus de [knownSubclassId] déjà enregistré —
  /// même mécanisme que [patronExtendedSpells] pour le patron de
  /// l'Occultiste. Aux niveaux 6/11/17 (sous-classe déjà choisie), ne porte
  /// jamais plus d'une entrée (celle de [knownSubclassId]). L'écran affine
  /// avec la sous-classe réellement sélectionnée localement (même rôle que
  /// `_patronSubclassIdFor`/`_patronMergeFor`,
  /// `presentation/level_up_screen.dart`).
  Map<int, List<LevelUpElementalDisciplineOption>>
  elementalDisciplinesBySubclass,

  /// `true` si l'étape "Manœuvres" doit être affichée à ce niveau —
  /// Guerrier, Maître de guerre uniquement, delta strictement positif de
  /// `domain/maneuvers_known_progression.dart::ManeuversKnownProgression`
  /// (niveaux 3, 7, 10, 15 RAW). Même traitement/même garde-fou contre la
  /// régression "toute sous-classe de la classe concernée déclenche l'étape"
  /// que [requiresElementalDisciplineSelection] ci-dessus (indépendant de
  /// [choiceKind] : `class_features.choice_type = 'manoeuvre'`, présent en
  /// base au seul niveau 3, ne mène pas à l'étape "Choix à faire" — voir
  /// `domain/level_up_block_reason.dart`).
  bool requiresManeuverSelection,

  /// Delta RAW de manœuvres de ce niveau (0 si [requiresManeuverSelection]
  /// est `false`).
  int maneuverDelta,

  /// Manœuvres NON déjà connues du personnage, PAR `subclasses.id` candidat
  /// — non vide seulement si [requiresManeuverSelection]. Même mécanisme que
  /// [elementalDisciplinesBySubclass] (plusieurs entrées possibles au
  /// niveau 3, choix de sous-classe ET premier palier de manœuvres dans LA
  /// MÊME montée de niveau).
  Map<int, List<LevelUpManeuverOption>> maneuversBySubclass,

  /// `true` si l'étape "Tirs arcaniques" doit être affichée à ce niveau —
  /// Guerrier, Archer arcanique uniquement, delta strictement positif de
  /// `domain/arcane_shots_known_progression.dart::ArcaneShotsKnownProgression`
  /// (niveaux 3, 7, 10, 15, 18 RAW). Même traitement/même garde-fou contre la
  /// régression "toute sous-classe de la classe concernée déclenche l'étape"
  /// que [requiresManeuverSelection]/[requiresElementalDisciplineSelection]
  /// ci-dessus (indépendant de [choiceKind] : `class_features.choice_type =
  /// 'tir_arcanique'`, présent en base au seul niveau 3, ne mène pas à
  /// l'étape "Choix à faire").
  bool requiresArcaneShotSelection,

  /// Delta RAW de tirs arcaniques de ce niveau (0 si
  /// [requiresArcaneShotSelection] est `false`).
  int arcaneShotDelta,

  /// Tirs arcaniques NON déjà connus du personnage, PAR `subclasses.id`
  /// candidat — même mécanisme que [maneuversBySubclass].
  Map<int, List<LevelUpArcaneShotOption>> arcaneShotsBySubclass,

  /// `true` si l'étape "Runes" doit être affichée à ce niveau — Guerrier,
  /// Chevalier runique uniquement, delta strictement positif de
  /// `domain/runes_known_progression.dart::RunesKnownProgression` (niveaux
  /// 3, 10, 18 RAW — PAS 7, contrairement aux tirs arcaniques/manœuvres).
  /// Même traitement/même garde-fou que [requiresArcaneShotSelection]
  /// ci-dessus.
  bool requiresRuneSelection,

  /// Delta RAW de runes de ce niveau (0 si [requiresRuneSelection] est
  /// `false`).
  int runeDelta,

  /// Runes NON déjà connues du personnage, PAR `subclasses.id` candidat —
  /// même mécanisme que [maneuversBySubclass].
  Map<int, List<LevelUpRuneOption>> runesBySubclass,

  /// `true` si l'étape "Infusions" doit être affichée à ce niveau —
  /// Artificier uniquement, delta strictement positif de
  /// `domain/infusions_known_progression.dart::InfusionsKnownProgression`
  /// (niveaux 2, 6, 10, 14, 18 RAW). **Aptitude de CLASSE, pas de
  /// sous-classe** — contrairement à [requiresArcaneShotSelection]/
  /// [requiresRuneSelection]/[requiresManeuverSelection] ci-dessus, ne
  /// dépend que de [effectiveClassName] (jamais d'une sous-classe candidate/
  /// déjà connue), donc pas de `mayBecome...ThisLevel` équivalent ni de
  /// `Map<int, ...>` par sous-classe (voir [availableInfusions], une simple
  /// liste).
  bool requiresInfusionSelection,

  /// Delta RAW d'infusions de ce niveau (0 si [requiresInfusionSelection]
  /// est `false`).
  int infusionDelta,

  /// Infusions NON déjà connues du personnage dont `min_level <=` ce
  /// niveau — non vide seulement si [requiresInfusionSelection].
  List<LevelUpInfusionOption> availableInfusions,

  /// `true` si l'étape "Infusions" doit proposer l'échange d'une infusion
  /// déjà connue contre une autre (voir `domain/level_up_infusion_swap.dart`
  /// et D93 du registre de dette technique, `docs/dette-technique.md`) —
  /// divergence de modèle assumée : contrairement aux 3 autres mécaniques de
  /// ce chantier (jamais d'échange), proposé à CHAQUE niveau d'Artificier
  /// (indépendant de [requiresInfusionSelection]/[infusionDelta] : un niveau
  /// sans nouvelle infusion connue peut malgré tout proposer un échange).
  /// `true` dès que [effectiveClassName] vaut 'Artificier' ET que
  /// [knownInfusionNames] n'est pas vide (rien à échanger avant d'avoir
  /// appris au moins une infusion — en particulier, jamais vrai au niveau 2
  /// lui-même, où les 4 premières infusions sont apprises dans CETTE même
  /// montée de niveau, pas encore en base).
  bool canSwapInfusion,

  /// Infusions déjà connues du personnage (`character_class_options.
  /// chosen_value` pour la ligne `class_features.choice_type = 'infusion'`)
  /// — candidates au retrait de l'étape "Infusions" quand [canSwapInfusion]
  /// est vrai. Vide sinon.
  List<String> knownInfusionNames,

  /// `true` si l'étape "Métamagie" doit être affichée à ce niveau —
  /// Ensorceleur UNIQUEMENT, delta strictement positif de
  /// `domain/metamagic_known_progression.dart::MetamagicKnownProgression`
  /// (niveaux 3, 10, 17 RAW). Aptitude de CLASSE (comme [requiresInfusionSelection],
  /// pas de sous-classe) : ne dépend que de [effectiveClassName].
  bool requiresMetamagicSelection,

  /// Delta RAW d'options de Métamagie de ce niveau (0 si
  /// [requiresMetamagicSelection] est `false`).
  int metamagicDelta,

  /// Options de Métamagie NON déjà connues du personnage dont `min_level <=`
  /// ce niveau — non vide seulement si [requiresMetamagicSelection].
  List<LevelUpMetamagicOption> availableMetamagicOptions,

  /// `true` si l'étape "Métamagie" doit proposer l'échange d'une option déjà
  /// connue contre une autre (voir `domain/level_up_metamagic_swap.dart`) —
  /// même divergence de modèle assumée que l'Artificier
  /// ([canSwapInfusion], D93 du registre de dette technique) : proposé à
  /// CHAQUE niveau d'Ensorceleur, indépendant de
  /// [requiresMetamagicSelection]. `true` dès que [effectiveClassName] vaut
  /// 'Ensorceleur' ET que [knownMetamagicNames] n'est pas vide ET que
  /// `CharacterDetail.edition` vaut `'2024'` — chantier "choix d'édition
  /// 2014/2024 par personnage" (vérifié par texte primaire 2014 PHB :
  /// l'option Métamagie du Manuel des Joueurs 2014 n'a AUCUNE clause
  /// d'échange, "Vous gagnez deux options de Métamagie... une autre aux
  /// niveaux 10 et 17", point final — l'échange est une addition du Manuel
  /// des Joueurs 2024, jamais RAW en 2014).
  bool canSwapMetamagic,

  /// Options de Métamagie déjà connues du personnage — candidates au
  /// retrait de l'étape "Métamagie" quand [canSwapMetamagic] est vrai. Vide
  /// sinon.
  List<String> knownMetamagicNames,

  /// `true` si l'étape "Expertise" doit être affichée à ce niveau —
  /// Barde (niveaux 3/10) ou Roublard (niveaux 1/6) UNIQUEMENT, voir
  /// `domain/expertise_known_progression.dart`. Seul le niveau 1 de
  /// MULTICLASSAGE tardif en Roublard déclenche ce champ ici (comme tout
  /// autre niveau 1 de nouvelle classe, [effectiveTargetLevel] vaut alors
  /// 1) : ce provider ne couvre que le flux de montée de niveau. La
  /// création native d'un personnage Roublard niveau 1 n'écrit PAS ce choix
  /// aujourd'hui (aucun écran de création dédié, voir D99 de
  /// `docs/dette-technique.md`).
  bool requiresExpertiseSelection,

  /// Quota RAW de compétences à passer en Expertise à ce niveau — toujours 2
  /// ou 0, JAMAIS plafonné ici (voir `ExpertiseKnownProgression.quotaAt`,
  /// qui renvoie la valeur brute). Le plafonnage au nombre de compétences
  /// ÉLIGIBLES (`min(2, availableExpertiseSkills.length)`, même rationale
  /// que [invocationQuota]) est délégué à l'écran
  /// (`_effectiveExpertiseSkillQuota` dans `level_up_screen.dart`) — jamais
  /// rencontré en pratique (18 compétences, largement assez), mais
  /// défensif. 0 si [requiresExpertiseSelection] est `false`.
  int expertiseQuota,

  /// Compétences déjà maîtrisées (`proficiency == 'competente'`) et donc
  /// éligibles à l'Expertise — lues depuis `CharacterDetail.skills`
  /// (aucune requête réseau supplémentaire, voir
  /// `domain/level_up_expertise_option.dart`). Exclut déjà, par construction,
  /// toute compétence déjà en Expertise (pool GLOBAL au personnage). Non
  /// vide seulement si [requiresExpertiseSelection].
  List<LevelUpExpertiseOption> availableExpertiseSkills,

  /// `true` si la substitution "Expertise des outils de voleur" doit être
  /// proposée à ce niveau (Roublard UNIQUEMENT, voir
  /// `domain/expertise_known_progression.dart::ExpertiseKnownProgression.allowsThievesToolsSubstitution`)
  /// — réintroduit par le chantier "choix d'édition 2014/2024 par
  /// personnage" (retiré en D104 de `docs/dette-technique.md` sur la base
  /// d'une citation RAW erronée : le texte 2014 PHB autorise bien cette
  /// substitution, aux DEUX niveaux 1 et 6 — "At 1st level... or one of
  /// your skill proficiencies and your proficiency with thieves' tools" /
  /// "At 6th level... in skills or with thieves' tools", vérifié par texte
  /// primaire). `false` pour le Barde et hors de
  /// [requiresExpertiseSelection], et surtout `false` dès que
  /// `CharacterDetail.edition` vaut `'2024'` (le texte 2024 l'a
  /// complètement supprimée, aux deux niveaux).
  bool allowsThievesToolsSubstitution,

  /// `true` si l'étape "Ascendance draconique" doit être affichée à ce
  /// niveau — Ensorceleur, Lignage draconique, niveau 1 de sous-classe
  /// UNIQUEMENT (choix figé à vie, jamais réoffert). Même mécanisme que
  /// [requiresElementalDisciplineSelection] pour la simultanéité avec le
  /// choix de sous-classe lui-même : `true` dès lors que [effectiveClassName]
  /// vaut 'Ensorceleur', [effectiveTargetLevel] vaut 1, ET que la sous-classe
  /// Lignage draconique est soit déjà connue, soit candidate à ce niveau. Ce
  /// provider ne couvre que le flux de montée de niveau (donc en pratique le
  /// multiclassage tardif vers Ensorceleur, le niveau 1 étant presque
  /// toujours atteint à la création) : la création native d'un personnage
  /// Ensorceleur niveau 1 n'écrit PAS ce choix aujourd'hui (même lacune
  /// générique que [requiresExpertiseSelection], voir D99 de
  /// `docs/dette-technique.md`).
  bool requiresDraconicAncestrySelection,

  /// Options d'Ascendance draconique, PAR `subclasses.id` candidat — même
  /// mécanisme que [elementalDisciplinesBySubclass] (plusieurs entrées
  /// possibles au niveau 1, choix de sous-classe ET choix du type de dégâts
  /// dans LA MÊME montée de niveau). Vide tant que le contenu
  /// (`class_options`, `option_type = 'ancetre_draconique'`) n'est pas
  /// peuplé.
  Map<int, List<LevelUpDraconicAncestryOption>> draconicAncestryBySubclass,

  /// Pacte de l'Occultiste déjà enregistré en base
  /// (`character_class_options`), `null` si aucun — le pacte choisi dans la
  /// même montée de niveau est géré par l'écran.
  WarlockPact? knownPact,

  /// `spells.id` des sorts mineurs (niveau 0) déjà connus du personnage.
  Set<int> knownCantripSpellIds,

  /// `spells.id` de TOUS les sorts déjà connus du personnage (tous niveaux) —
  /// évite les doublons des sorts accordés par la faveur de pacte.
  Set<int> knownSpellIds,

  /// `spells.id` des sorts déjà connus par leur route ORDINAIRE
  /// (`connu`/`préparé`, donc déjà au grimoire/dans la liste de la classe) —
  /// sous-ensemble de [knownSpellIds] qui exclut un sort connu UNIQUEMENT par
  /// sa route innée (trait racial, D43 : il garde le droit à sa ligne
  /// ordinaire). Sert à ne plus proposer comme « nouveau » (étape « Sorts »)
  /// un sort que l'écriture ignorerait silencieusement (`applyLevelUp` et la
  /// RPC `apply_level_up` filtrent déjà contre ces lignes ordinaires) : bug
  /// F12 du 09/11/2026.
  Set<int> ordinaryKnownSpellIds,

  /// Sorts mineurs du catalogue (TOUTES classes) pas encore connus, proposés
  /// par le Pacte du grimoire — non vide seulement quand [choiceKind] est
  /// [LevelUpChoiceKind.pact] (aucune requête réseau supplémentaire sinon).
  List<SpellOption> pactCantripCandidates,

  /// `spells.id` de Appel de familier (Pacte de la chaîne), `null` si
  /// [choiceKind] n'est pas [LevelUpChoiceKind.pact] ou si le sort est
  /// introuvable dans le catalogue.
  int? familiarSpellId,

  /// `subclasses.id` déjà enregistré pour la classe qui progresse (patron de
  /// l'Occultiste), `null` si aucun (ou multiclassage : la nouvelle ligne n'a
  /// pas de sous-classe). Le patron choisi dans cette même montée de niveau
  /// est géré par l'écran.
  int? knownSubclassId,

  /// Sorts des listes étendues de patron, par `subclasses.id` — uniquement
  /// pour l'Occultiste à l'étape "Sorts" : celui du patron déjà connu et ceux
  /// des sous-classes proposées à ce niveau. Vide sinon. Le filtrage par
  /// niveau est fait par `PatronExtendedSpells.merge` côté écran.
  Map<int, List<PatronExtendedSpell>> patronExtendedSpells,

  /// Sorts innés raciaux (`racial_innate_spells`, lignes sans choix de
  /// lignée) devenus accessibles au niveau TOTAL atteint par ce niveau de
  /// personnage ([newTotalLevel], voir le corps de [levelUpStepData]) et pas
  /// encore connus — vide si le personnage n'a pas de race du catalogue
  /// (`race_id` nul, ex. race personnalisée), ou si aucune nouvelle ligne
  /// n'est accessible à ce niveau précis (cas le plus fréquent). Pilote la
  /// ligne de récapitulatif "Sort inné racial" (voir
  /// `presentation/level_up_screen.dart::_spellsKnownSummaryGainRows`), même
  /// patron que [familiarSpellId]/[willAddFamiliar] du Pacte de la chaîne :
  /// l'écran transmet ces identifiants à `CharacterRepository.applyLevelUp`
  /// (paramètre `racialInnateSpellIds`) au moment de confirmer.
  List<RacialInnateSpellGrant> newRacialInnateSpells,
});

/// Options de multiclassage disponibles pour [detail] à cet instant — calcul
/// indépendant du niveau ciblé (les prérequis de caractéristiques ne
/// dépendent que des scores actuels, jamais du niveau) : une classe déjà
/// possédée est toujours exclue, et **aucune** classe n'est proposée si une
/// classe déjà possédée ne remplit plus elle-même son propre prérequis (cas
/// défensif "quitte une classe dont le prérequis n'est plus rempli" — spec
/// direction-artistique section 6.4).
List<LevelUpMulticlassOption> _computeMulticlassOptions({
  required List<({String className})> possessedClasses,
  required Map<String, int> abilityScores,
  required List<({Object id, String name})> allClasses,
}) {
  final allCurrentClassesEligible = possessedClasses.every(
    (c) => MulticlassPrerequisites.meetsRequirement(c.className, abilityScores),
  );
  if (!allCurrentClassesEligible) return const [];

  final possessedNames = {for (final c in possessedClasses) c.className};

  return [
    for (final option in allClasses)
      if (!possessedNames.contains(option.name))
        if (MulticlassPrerequisites.satisfiedAbilityIds(
              option.name,
              abilityScores,
            )
            case final satisfied when satisfied.isNotEmpty)
          LevelUpMulticlassOption(
            classId: option.id,
            className: option.name,
            satisfiedAbilityLabels: [
              for (final abilityId in satisfied) _abilityLabel(abilityId),
            ],
          ),
  ];
}

/// Libellé français d'une caractéristique depuis son `ability_id` — mapping
/// minimal dupliqué depuis `character_creation/domain/ability_score_definitions.dart`
/// (import direct évité pour ne pas tirer les icônes/couleurs Flutter dans ce
/// provider, qui n'en a pas besoin).
String _abilityLabel(String abilityId) => switch (abilityId) {
  'str' => 'Force',
  'dex' => 'Dextérité',
  'con' => 'Constitution',
  'int' => 'Intelligence',
  'wis' => 'Sagesse',
  'cha' => 'Charisme',
  _ => abilityId,
};

/// Même rationale que [characterDetailProvider] : `autoDispose` par défaut,
/// `retry: null` pour ne jamais masquer une erreur persistante derrière des
/// tentatives automatiques silencieuses (l'écran expose son propre bouton
/// "Réessayer").
///
/// [multiclassClassId] : `null` (défaut) pour continuer une classe déjà
/// possédée (voir [continueClassId]) ; sinon, `classes.id` de la classe
/// choisie à l'étape `classDecision` pour multiclasser — doit alors être un
/// `classId` présent dans [LevelUpStepData.multiclassOptions] calculé pour le
/// même personnage, sans quoi une [CharacterFailure] est levée (cas
/// défensif : une classe qui a cessé d'être éligible entre l'affichage de
/// `classDecision` et cet appel, ex. un score de caractéristique modifié
/// entre-temps par un autre appareil).
///
/// [continueClassId] : ignoré si [multiclassClassId] est non nul (branche
/// multiclassage, inchangée). Sinon, `null` (défaut, comportement historique)
/// pour continuer la classe primaire (`detail.primaryClass`) ; sinon,
/// `classes.id` d'une classe déjà possédée (primaire OU secondaire — voir
/// `domain/level_up_continue_option.dart`) pour la continuer À LA PLACE de la
/// primaire, ex. un personnage Guerrier 4/Magicien 1 qui choisit de faire
/// progresser son Magicien plutôt que son Guerrier à ce niveau. Doit alors
/// être un `classId` présent dans `detail.classes` pour le même personnage,
/// sans quoi une [CharacterFailure] est levée (même rationale défensive que
/// [multiclassClassId] ci-dessus).
@Riverpod(retry: _noRetry)
Future<LevelUpStepData> levelUpStepData(
  Ref ref, {
  required String characterId,
  required int targetLevel,
  Object? multiclassClassId,
  Object? continueClassId,
}) async {
  final detail = await ref.watch(characterDetailProvider(characterId).future);
  final primaryClass = detail.primaryClass;
  if (primaryClass == null) {
    throw const CharacterFailure(
      'Aucune classe trouvée pour ce personnage : impossible de calculer '
      'la montée de niveau.',
    );
  }

  final classCatalog = await ref.watch(classCatalogProvider.future);
  final multiclassOptions = _computeMulticlassOptions(
    possessedClasses: [
      for (final row in detail.classes) (className: row.className),
    ],
    abilityScores: detail.abilityScores,
    allClasses: [
      for (final option in classCatalog.classes)
        (id: option.id, name: option.name),
    ],
  );

  // Une option "Continuer" par classe possédée, primaire incluse — voir la
  // doc de [LevelUpStepData.continueOptions]. Jamais vide : `detail.classes`
  // contient au moins la primaire (sans quoi l'exception ci-dessus aurait
  // déjà été levée).
  final continueOptions = [
    for (final row in detail.classes)
      LevelUpContinueOption(
        classId: row.classId,
        className: row.className,
        currentLevel: row.level,
        isPrimary: row.isPrimary,
      ),
  ];

  final isMulticlassing = multiclassClassId != null;

  Object effectiveClassId;
  String effectiveClassName;
  int effectiveHitDie;
  int effectiveClassLevel;
  int effectiveTargetLevel;
  int? knownSubclassId;
  String? effectiveSubclassName;

  if (isMulticlassing) {
    final chosen = multiclassOptions.firstWhere(
      (option) => _sameClassId(option.classId, multiclassClassId),
      orElse: () => throw const CharacterFailure(
        'Cette classe ne peut plus être multiclassée (prérequis non rempli, '
        'ou déjà possédée) : revenez en arrière et choisissez à nouveau.',
      ),
    );
    final classOption = classCatalog.classes.firstWhere(
      (option) => _sameClassId(option.id, multiclassClassId),
      orElse: () => throw const CharacterFailure(
        'Classe de multiclassage introuvable dans le catalogue.',
      ),
    );
    effectiveClassId = chosen.classId;
    effectiveClassName = chosen.className;
    effectiveHitDie = classOption.hitDie;
    effectiveClassLevel = 0;
    effectiveTargetLevel = 1;
  } else {
    // Classe CONTINUÉE (pas multiclassée) : la primaire par défaut, ou une
    // classe déjà possédée précise si [continueClassId] a été transmis (voir
    // la doc de [levelUpStepData]) — un personnage multiclassé peut ainsi
    // faire progresser n'importe laquelle de ses classes, pas seulement la
    // primaire.
    final targetClass = continueClassId == null
        ? primaryClass
        : detail.classes.firstWhere(
            (row) => _sameClassId(row.classId, continueClassId),
            orElse: () => throw const CharacterFailure(
              'Cette classe ne peut plus être continuée (elle a peut-être '
              'été retirée entre-temps) : revenez en arrière et choisissez '
              'à nouveau.',
            ),
          );
    final hitDie = targetClass.hitDie;
    if (hitDie == null) {
      // Voir le commentaire de `CharacterDetailClassRow.hitDie` : ce champ
      // alimente une écriture irréversible (PV/character_level_hp), donc on
      // refuse explicitement de démarrer plutôt que de deviner une valeur.
      throw const CharacterFailure(
        'Dé de vie introuvable pour la classe de ce personnage : impossible '
        'de calculer la montée de niveau.',
      );
    }
    effectiveClassId = targetClass.classId;
    effectiveClassName = targetClass.className;
    effectiveHitDie = hitDie;
    // `targetClass.level + 1`, jamais `targetLevel` (paramètre de ce
    // provider) : `targetLevel` est le niveau TOTAL du personnage + 1
    // (`_targetLevel` de l'écran = `currentTotalLevel + 1`), qui ne
    // correspond au véritable niveau suivant de la classe continuée QUE tant
    // qu'aucune autre classe n'existe. Dès qu'un multiclassage a eu lieu,
    // `totalLevel = somme des niveaux de toutes les classes`, donc
    // `targetLevel` diverge du vrai niveau suivant de CETTE classe (primaire
    // ou secondaire) dès la PROCHAINE montée de niveau — c'est le chemin de
    // jeu normal après tout multiclassage, pas un cas limite.
    // `character_repository.dart` (`applyLevelUp`) calcule lui-même
    // `newClassLevel` depuis la vraie ligne DB (`existingTargetRow['level'] +
    // 1`, pour LA ligne dont le `class_id` correspond à `classId` — jamais
    // câblée sur la primaire, voir sa documentation) : utiliser la même
    // source ici garantit que les données affichées (blocage ASI, aptitudes,
    // sous-classes proposées) correspondent à ce qui sera réellement écrit.
    effectiveClassLevel = targetClass.level;
    effectiveTargetLevel = targetClass.level + 1;
    // Seule la sous-classe de LA ligne qui progresse compte (multiclassage).
    knownSubclassId = targetClass.subclassId;
    effectiveSubclassName = targetClass.subclassName;
  }

  final levelData = await ref
      .watch(characterRepositoryProvider)
      .fetchLevelUpLevelData(
        classId: effectiveClassId,
        targetLevel: effectiveTargetLevel,
      );

  // Peut lever une [CharacterFailure] (cas défensif "deux choix simultanés"
  // — voir sa documentation) : se propage naturellement comme n'importe
  // quelle autre erreur de ce provider `Future`. `effectiveTargetLevel` (le
  // niveau DANS la classe qui progresse, jamais `targetLevel` — le niveau
  // TOTAL du personnage) : voir la spec direction-artistique section 6.5,
  // sans quoi un niveau 1 de multiclassage produirait un message
  // RAW-incohérent ("Barbare niveau 6" alors que le choix bloqué concerne le
  // niveau 1 du Barbare).
  final blockReason = LevelUpBlockRules.evaluate(
    targetLevel: effectiveTargetLevel,
    className: effectiveClassName,
    classFeatureChoiceType: levelData.choiceType,
  );

  // Seulement pertinent quand le flux n'est pas bloqué : `evaluate`
  // n'aurait pas laissé passer une valeur de `choiceType` que
  // [LevelUpPendingChoiceResolver.resolve] ne saurait pas mapper.
  final choiceKind = blockReason == null
      ? LevelUpPendingChoiceResolver.resolve(
          targetLevel: effectiveTargetLevel,
          classFeatureChoiceType: levelData.choiceType,
        )
      : null;

  // Emplacements de sorts combinés — voir
  // `SpellSlotProgression.resolveChangesForLevelUp` : construit à partir de
  // TOUTES les classes du personnage, avant/après ce niveau.
  final beforeClasses = [
    for (final row in detail.classes)
      (className: row.className, level: row.level),
  ];
  final afterClasses = isMulticlassing
      ? [...beforeClasses, (className: effectiveClassName, level: 1)]
      : [
          // La classe primaire est toujours unique parmi les classes du
          // personnage (RAW : jamais deux lignes pour le même `class_id`) —
          // une comparaison par nom suffit donc à identifier la ligne qui
          // progresse ce niveau.
          for (final entry in beforeClasses)
            entry.className == effectiveClassName
                ? (className: effectiveClassName, level: effectiveTargetLevel)
                : entry,
        ];
  final spellSlotChanges = SpellSlotProgression.resolveChangesForLevelUp(
    beforeClasses: beforeClasses,
    afterClasses: afterClasses,
  );

  // Niveau TOTAL du personnage APRÈS ce niveau — jamais [effectiveTargetLevel]
  // (le niveau DANS la classe qui progresse, voir sa doc) : les sorts innés
  // raciaux progressent avec le niveau TOTAL, pas le niveau d'une classe.
  // Même calcul que `CharacterRepository.applyLevelUp::newTotalLevel`.
  final newTotalLevel = afterClasses.fold(
    0,
    (int sum, entry) => sum + entry.level,
  );

  // Magie de pacte de l'Occultiste — mécanisme séparé, jamais combiné avec
  // [spellSlotChanges] (voir `SpellSlotProgression.pactMagicFor`). Niveau
  // AVANT ce niveau : `0` si l'Occultiste vient d'être multiclassé ce niveau
  // précis (absent de [beforeClasses]).
  int? occultisteBeforeLevel;
  for (final entry in beforeClasses) {
    if (entry.className == 'Occultiste') {
      occultisteBeforeLevel = entry.level;
      break;
    }
  }
  int? occultisteAfterLevel;
  for (final entry in afterClasses) {
    if (entry.className == 'Occultiste') {
      occultisteAfterLevel = entry.level;
      break;
    }
  }
  final pactSlotChange = occultisteAfterLevel == null
      ? null
      : SpellSlotProgression.pactChangeFor(
          oldCharacterLevel: occultisteBeforeLevel ?? 0,
          newCharacterLevel: occultisteAfterLevel,
        );

  // Nouveaux sorts/cantrips connus à ce niveau — voir la doc de
  // [LevelUpStepData.requiresSpellSelection] : delta RAW de
  // `SpellsKnownProgression`, plus seulement pertinent pour le niveau 1
  // d'une nouvelle classe multiclassée (couvre désormais tout niveau > 1
  // d'une classe "à sorts connus" continuée).
  final newCantripQuota = SpellsKnownProgression.newCantripsAt(
    effectiveClassName,
    effectiveTargetLevel,
  );
  final newSpellQuota = SpellsKnownProgression.newSpellsKnownAt(
    effectiveClassName,
    effectiveTargetLevel,
  );
  final requiresSpellSelection = newCantripQuota > 0 || newSpellQuota > 0;
  SpellCatalog? spellSelectionCatalog;
  var maxCastableSpellLevel = 0;
  if (requiresSpellSelection) {
    spellSelectionCatalog = await ref.watch(
      spellCatalogProvider(classId: (effectiveClassId as num).toInt()).future,
    );
    // Magie de pacte de l'Occultiste : mécanisme séparé, jamais dans
    // `SpellSlotProgression.totalsForClasses` (voir sa documentation) — le
    // niveau de sort max castable est directement celui de la charge de
    // pacte à ce niveau de classe (jamais combiné avec d'autres classes,
    // RAW). Pour les 3 autres classes "à sorts connus" (non-pacte), réutilise
    // le total combiné déjà calculé ci-dessus pour [spellSlotChanges].
    maxCastableSpellLevel = effectiveClassName == 'Occultiste'
        ? (SpellSlotProgression.pactMagicFor(effectiveTargetLevel)?.slotLevel ??
              0)
        : SpellSlotProgression.maxCastableSpellLevel(
            SpellSlotProgression.totalsForClasses(afterClasses),
          );
  }

  // Listes de sorts étendues des patrons d'Occultiste : lues pour le patron
  // déjà connu ET pour ceux proposés à ce niveau (choisi dans la même montée
  // de niveau, avant l'étape "Sorts"). Un échec ne bloque pas la montée de
  // niveau : les sorts du patron sont simplement absents des candidats.
  var patronExtendedSpells = const <int, List<PatronExtendedSpell>>{};
  if (requiresSpellSelection &&
      effectiveClassName == PatronExtendedSpells.warlockClassName) {
    final subclassIds = <int>{
      ?knownSubclassId,
      if (choiceKind == LevelUpChoiceKind.subclass)
        for (final option in levelData.availableSubclasses)
          (option.id as num).toInt(),
    };
    try {
      patronExtendedSpells = await ref
          .watch(warlockPactSpellRepositoryProvider)
          .fetchPatronExtendedSpells(subclassIds: subclassIds.toList());
    } catch (_) {
      patronExtendedSpells = const {};
    }
  }

  // Invocations occultistes — étape "Invocations", indépendante de
  // [choiceKind] (voir `domain/level_up_block_reason.dart` et
  // `domain/level_up_choice_kind.dart::LevelUpPendingChoiceResolver`).
  final invocationDelta = effectiveClassName == 'Occultiste'
      ? InvocationsKnownProgression.newInvocationsAt(effectiveTargetLevel)
      : 0;
  final requiresInvocationSelection = invocationDelta > 0;
  WarlockPact? knownPact;
  for (final choice in detail.classChoices) {
    knownPact ??= choice.pact;
  }
  final knownCantripSpellIds = {
    for (final spell in detail.spells)
      if (spell.level == 0) spell.id,
  };
  final knownSpellIds = {for (final spell in detail.spells) spell.id};
  // `status` retient toujours la ligne ordinaire quand un sort a aussi une
  // ligne 'inné' (voir `CharacterSpellEntry.hasInnateRoute`) : seul un sort
  // dont le statut affiché est 'inné' n'a PAS de route ordinaire.
  final ordinaryKnownSpellIds = {
    for (final spell in detail.spells)
      if (spell.status != SpellStatus.innate) spell.id,
  };

  // Sorts innés raciaux (`racial_innate_spells`, lignes sans choix de
  // lignée) — voir la doc de [LevelUpStepData.newRacialInnateSpells]. Aucune
  // lecture si le personnage n'a pas de race du catalogue (`race_id` nul,
  // ex. race personnalisée) : `RacialInnateSpellRepository` a besoin d'un
  // identifiant de race, jamais d'un nom. Un échec de cette lecture ne doit
  // pas faire échouer toute la montée de niveau (même discipline que les
  // sorts étendus de patron ci-dessus) : le personnage n'obtient simplement
  // pas le sort, comme s'il était introuvable.
  //
  // [fetchApplicableGrants] est CUMULATIF (`character_level <=
  // newTotalLevel`, pas seulement les grants du palier atteint par CETTE
  // montée de niveau) : [grants] contient donc aussi les grants déjà
  // accordés à un niveau antérieur. [alreadyInnateSpellIds] filtre
  // UNIQUEMENT ceux-là (un sort déjà DOTÉ D'UNE LIGNE 'inné',
  // [CharacterSpellEntry.hasInnateRoute]) — sans ce filtre, une ligne 'inné'
  // déjà existante serait réinsérée en double à chaque montée de niveau
  // suivante, en violation de l'index unique partiel dédié (D10).
  //
  // Ne filtre PLUS sur [knownSpellIds] (TOUS les sorts connus, route
  // ordinaire comprise) : décision de Matthias du 10/10/2026, pour la
  // cohérence complète avec D43 du registre de dette technique
  // (`docs/dette-technique.md`) — un sort à la fois inné (trait racial) et
  // connu/préparé (classe) accorde RAW les deux routes de lancement
  // indépendamment, jamais une seule des deux. L'ancien filtre sur
  // [knownSpellIds] empêchait d'accorder la route innée dans ce cas précis
  // (le joueur ne recevait jamais son lancer gratuit racial) — même
  // résultat que le bug D43, mais par un chemin différent (la ligne
  // n'était simplement jamais créée, plutôt que masquée à la lecture).
  var newRacialInnateSpells = const <RacialInnateSpellGrant>[];
  final raceId = detail.raceId;
  if (raceId != null) {
    try {
      final grants = await ref
          .watch(racialInnateSpellRepositoryProvider)
          .fetchApplicableGrants(
            raceId: raceId,
            subraceId: detail.subraceId,
            lineageId: detail.lineageId,
            maxCharacterLevel: newTotalLevel,
          );
      final alreadyInnateSpellIds = {
        for (final spell in detail.spells)
          if (spell.hasInnateRoute) spell.id,
      };
      newRacialInnateSpells = [
        for (final grant in grants)
          if (!alreadyInnateSpellIds.contains(grant.spellId)) grant,
      ];
    } catch (_) {
      newRacialInnateSpells = const [];
    }
  }

  // Faveur de pacte (niveau 3) : le catalogue des sorts mineurs de TOUTES les
  // classes (Pacte du grimoire) et l'identifiant de Appel de familier
  // (Pacte de la chaîne) ne sont lus que quand ce niveau propose le choix de
  // pacte — le pacte réellement retenu n'est connu que côté écran.
  var pactCantripCandidates = const <SpellOption>[];
  int? familiarSpellId;
  if (choiceKind == LevelUpChoiceKind.pact) {
    final pactRepository = ref.watch(warlockPactSpellRepositoryProvider);
    final allCantrips = await pactRepository.fetchAllCantrips();
    pactCantripCandidates = WarlockPactRewards.availableCantrips(
      allCantrips,
      idOf: (spell) => spell.id,
      knownSpellIds: knownSpellIds,
    );
    // Bonus du pacte de la chaîne : un échec de cette recherche ne doit pas
    // faire échouer toute la montée de niveau (le sort n'est simplement pas
    // ajouté, comme s'il était introuvable).
    try {
      familiarSpellId = await pactRepository.findFamiliarSpellId();
    } catch (_) {
      familiarSpellId = null;
    }
  }
  var availableInvocations = const <LevelUpInvocationOption>[];
  var invocationQuota = 0;
  if (requiresInvocationSelection) {
    availableInvocations = await ref
        .watch(characterRepositoryProvider)
        .fetchAvailableInvocations(characterId: characterId);
    // Quota EFFECTIF (spec visuelle direction-artistique section 3) : jamais
    // le delta RAW brut, un personnage haut niveau peut avoir épuisé les 32
    // invocations peuplées en base.
    invocationQuota = InvocationSelectionRules.effectiveQuota(
      availableInvocations,
      delta: invocationDelta,
      warlockLevel: effectiveTargetLevel,
      knownPact: knownPact,
      knownCantripSpellIds: knownCantripSpellIds,
    );
  }

  // Disciplines élémentaires — étape "Disciplines élémentaires",
  // indépendante de [choiceKind] (voir `domain/level_up_block_reason.dart`
  // et `domain/level_up_choice_kind.dart::LevelUpPendingChoiceResolver`) —
  // Moine, Voie des quatre éléments UNIQUEMENT (bug bloquant corrigé le
  // 19/10/2026 : "tout Moine Voie des quatre éléments restait bloqué à sa
  // montée de niveau 3" ; régression corrigée le même jour en revue de code
  // : `effectiveClassName == 'Moine'` seul capturait TOUTES les sous-classes
  // de Moine, pas seulement Voie des quatre éléments — un Moine Main
  // ouverte/Ombre/Ivresse/Kensei/etc. déclenchait l'étape à chaque niveau
  // 3/6/11/17 pour toute sa progression, avec le catalogue systématiquement
  // vide pour sa vraie sous-classe).
  //
  // Niveaux 6/11/17 (sous-classe déjà connue, [effectiveSubclassName]
  // résolu) : ne se déclenche que si cette sous-classe est exactement
  // [ElementalDisciplinesKnownProgression.subclassName].
  //
  // Niveau 3 (sous-classe PAS encore choisie dans cette même montée de
  // niveau) : contrairement à [patronExtendedSpells] (tous les patrons de
  // l'Occultiste donnent des sorts étendus), une seule des ~10 sous-classes
  // de Moine a des disciplines élémentaires — mais `choice_type = 'sous_
  // classe'` propose systématiquement TOUTES les sous-classes de Moine au
  // niveau 3, donc filtrer sur "Voie des quatre éléments fait partie des
  // candidates" ne discrimine jamais rien à ce niveau précis (elle y est
  // toujours). [requiresElementalDisciplineSelection] reste donc
  // optimiste (`true`) tant que le choix n'est pas fait, exactement comme
  // pour le patron ; la disponibilité RÉELLE de l'étape est déterminée
  // ENSUITE, côté écran, à partir de la sous-classe EFFECTIVEMENT choisie
  // (voir `_hasElementalDisciplinesStep`/`_availableElementalDisciplinesFor`,
  // `presentation/level_up_screen.dart`, qui résout un quota effectif de 0
  // — donc une étape absente — pour toute sous-classe autre que Voie des
  // quatre éléments, y compris au niveau 3). Le chaînage d'étapes se
  // recalcule ainsi APRÈS le choix de sous-classe, jamais avant.
  final isKnownFourElementsMonk =
      effectiveSubclassName ==
      ElementalDisciplinesKnownProgression.subclassName;
  final mayBecomeFourElementsMonkThisLevel =
      choiceKind == LevelUpChoiceKind.subclass &&
      levelData.availableSubclasses.any(
        (option) =>
            option.name == ElementalDisciplinesKnownProgression.subclassName,
      );
  final elementalDisciplineDelta =
      effectiveClassName == 'Moine' &&
          (isKnownFourElementsMonk || mayBecomeFourElementsMonkThisLevel)
      ? ElementalDisciplinesKnownProgression.newDisciplinesAt(
          effectiveTargetLevel,
        )
      : 0;
  final requiresElementalDisciplineSelection = elementalDisciplineDelta > 0;
  var elementalDisciplinesBySubclass =
      const <int, List<LevelUpElementalDisciplineOption>>{};
  if (requiresElementalDisciplineSelection) {
    // Même rationale que [patronExtendedSpells] plus haut : au niveau 3, le
    // choix de sous-classe (`choiceKind == LevelUpChoiceKind.subclass`) et
    // le premier palier de disciplines sont déclenchés par LA MÊME montée
    // de niveau, avant que le joueur n'ait choisi sa sous-classe —
    // impossible de savoir ici laquelle sera retenue. Récupère donc le
    // catalogue pour [knownSubclassId] (déjà choisi, cas normal : niveaux
    // 6/11/17) ET pour chaque sous-classe candidate de
    // `levelData.availableSubclasses` (cas du niveau 3 lui-même) — l'écran
    // affine ensuite avec la sous-classe réellement sélectionnée localement
    // (même mécanisme que `_patronSubclassIdFor`/`_patronMergeFor`,
    // `presentation/level_up_screen.dart`).
    final candidateSubclassIds = <int>{
      ?knownSubclassId,
      if (choiceKind == LevelUpChoiceKind.subclass)
        for (final option in levelData.availableSubclasses)
          (option.id as num).toInt(),
    };
    final repository = ref.watch(characterRepositoryProvider);
    final entries = await Future.wait([
      for (final subclassId in candidateSubclassIds)
        repository
            .fetchAvailableElementalDisciplines(
              characterId: characterId,
              classId: effectiveClassId,
              subclassId: subclassId,
              targetLevel: effectiveTargetLevel,
            )
            .then((options) => MapEntry(subclassId, options)),
    ]);
    elementalDisciplinesBySubclass = Map.fromEntries(entries);
  }

  // Manœuvres — étape "Manœuvres", indépendante de [choiceKind] (même
  // traitement que les disciplines élémentaires ci-dessus) — Guerrier,
  // Maître de guerre UNIQUEMENT. Même garde-fou contre la régression "toute
  // sous-classe de la classe concernée déclenche l'étape" que les
  // disciplines élémentaires (voir le commentaire détaillé ci-dessus,
  // identique à ceci près que `className` vaut 'Guerrier' et que la table
  // de progression est `ManeuversKnownProgression`) : [isKnownWarMaster]/
  // [mayBecomeWarMasterThisLevel] jouent exactement le même rôle que
  // [isKnownFourElementsMonk]/[mayBecomeFourElementsMonkThisLevel].
  final isKnownWarMaster =
      effectiveSubclassName == ManeuversKnownProgression.subclassName;
  final mayBecomeWarMasterThisLevel =
      choiceKind == LevelUpChoiceKind.subclass &&
      levelData.availableSubclasses.any(
        (option) => option.name == ManeuversKnownProgression.subclassName,
      );
  final maneuverDelta =
      effectiveClassName == 'Guerrier' &&
          (isKnownWarMaster || mayBecomeWarMasterThisLevel)
      ? ManeuversKnownProgression.newManeuversAt(effectiveTargetLevel)
      : 0;
  final requiresManeuverSelection = maneuverDelta > 0;
  var maneuversBySubclass = const <int, List<LevelUpManeuverOption>>{};
  if (requiresManeuverSelection) {
    // Même rationale que [elementalDisciplinesBySubclass] ci-dessus : au
    // niveau 3, le choix de sous-classe et le premier palier de manœuvres
    // sont déclenchés par LA MÊME montée de niveau, avant que le joueur
    // n'ait choisi sa sous-classe.
    final candidateSubclassIds = <int>{
      ?knownSubclassId,
      if (choiceKind == LevelUpChoiceKind.subclass)
        for (final option in levelData.availableSubclasses)
          (option.id as num).toInt(),
    };
    final repository = ref.watch(characterRepositoryProvider);
    final maneuverEntries = await Future.wait([
      for (final subclassId in candidateSubclassIds)
        repository
            .fetchAvailableManeuvers(
              characterId: characterId,
              classId: effectiveClassId,
              subclassId: subclassId,
              targetLevel: effectiveTargetLevel,
            )
            .then((options) => MapEntry(subclassId, options)),
    ]);
    maneuversBySubclass = Map.fromEntries(maneuverEntries);
  }

  // Tirs arcaniques — étape "Tirs arcaniques", même traitement/même
  // garde-fou que les manœuvres/disciplines élémentaires ci-dessus —
  // Guerrier, Archer arcanique UNIQUEMENT. [isKnownArcaneArcher]/
  // [mayBecomeArcaneArcherThisLevel] jouent exactement le même rôle que
  // [isKnownFourElementsMonk]/[mayBecomeFourElementsMonkThisLevel].
  final isKnownArcaneArcher =
      effectiveSubclassName == ArcaneShotsKnownProgression.subclassName;
  final mayBecomeArcaneArcherThisLevel =
      choiceKind == LevelUpChoiceKind.subclass &&
      levelData.availableSubclasses.any(
        (option) => option.name == ArcaneShotsKnownProgression.subclassName,
      );
  final arcaneShotDelta =
      effectiveClassName == 'Guerrier' &&
          (isKnownArcaneArcher || mayBecomeArcaneArcherThisLevel)
      ? ArcaneShotsKnownProgression.newArcaneShotsAt(effectiveTargetLevel)
      : 0;
  final requiresArcaneShotSelection = arcaneShotDelta > 0;
  var arcaneShotsBySubclass = const <int, List<LevelUpArcaneShotOption>>{};
  if (requiresArcaneShotSelection) {
    // Même rationale que [maneuversBySubclass] ci-dessus : au niveau 3, le
    // choix de sous-classe et le premier palier de tirs arcaniques sont
    // déclenchés par LA MÊME montée de niveau, avant que le joueur n'ait
    // choisi sa sous-classe.
    final candidateSubclassIds = <int>{
      ?knownSubclassId,
      if (choiceKind == LevelUpChoiceKind.subclass)
        for (final option in levelData.availableSubclasses)
          (option.id as num).toInt(),
    };
    final repository = ref.watch(characterRepositoryProvider);
    final arcaneShotEntries = await Future.wait([
      for (final subclassId in candidateSubclassIds)
        repository
            .fetchAvailableArcaneShots(
              characterId: characterId,
              classId: effectiveClassId,
              subclassId: subclassId,
              targetLevel: effectiveTargetLevel,
            )
            .then((options) => MapEntry(subclassId, options)),
    ]);
    arcaneShotsBySubclass = Map.fromEntries(arcaneShotEntries);
  }

  // Runes — étape "Runes", même traitement/même garde-fou que les tirs
  // arcaniques ci-dessus — Guerrier, Chevalier runique UNIQUEMENT.
  // [isKnownRuneKnight]/[mayBecomeRuneKnightThisLevel] jouent le même rôle
  // que [isKnownArcaneArcher]/[mayBecomeArcaneArcherThisLevel] — la table de
  // progression (`RunesKnownProgression`) déclenche aux niveaux 3/10/18,
  // PAS 7 (contrairement aux tirs arcaniques/manœuvres).
  final isKnownRuneKnight =
      effectiveSubclassName == RunesKnownProgression.subclassName;
  final mayBecomeRuneKnightThisLevel =
      choiceKind == LevelUpChoiceKind.subclass &&
      levelData.availableSubclasses.any(
        (option) => option.name == RunesKnownProgression.subclassName,
      );
  final runeDelta =
      effectiveClassName == 'Guerrier' &&
          (isKnownRuneKnight || mayBecomeRuneKnightThisLevel)
      ? RunesKnownProgression.newRunesAt(effectiveTargetLevel)
      : 0;
  final requiresRuneSelection = runeDelta > 0;
  var runesBySubclass = const <int, List<LevelUpRuneOption>>{};
  if (requiresRuneSelection) {
    final candidateSubclassIds = <int>{
      ?knownSubclassId,
      if (choiceKind == LevelUpChoiceKind.subclass)
        for (final option in levelData.availableSubclasses)
          (option.id as num).toInt(),
    };
    final repository = ref.watch(characterRepositoryProvider);
    final runeEntries = await Future.wait([
      for (final subclassId in candidateSubclassIds)
        repository
            .fetchAvailableRunes(
              characterId: characterId,
              classId: effectiveClassId,
              subclassId: subclassId,
              targetLevel: effectiveTargetLevel,
            )
            .then((options) => MapEntry(subclassId, options)),
    ]);
    runesBySubclass = Map.fromEntries(runeEntries);
  }

  // Infusions — étape "Infusions", Artificier UNIQUEMENT. Aptitude de
  // CLASSE (pas de sous-classe, voir la doc de classe de
  // [LevelUpStepData.requiresInfusionSelection]) : contrairement aux tirs
  // arcaniques/runes/manœuvres/disciplines élémentaires ci-dessus, aucun
  // `isKnownXxx`/`mayBecomeXxxThisLevel` ni `Map<int, ...>` par sous-classe
  // n'est nécessaire — [effectiveClassName] seul suffit à gater.
  final infusionDelta =
      effectiveClassName == InfusionsKnownProgression.className
      ? InfusionsKnownProgression.newInfusionsAt(effectiveTargetLevel)
      : 0;
  final requiresInfusionSelection = infusionDelta > 0;
  var availableInfusions = const <LevelUpInfusionOption>[];
  var knownInfusionNames = const <String>[];
  var canSwapInfusion = false;
  if (effectiveClassName == InfusionsKnownProgression.className) {
    final repository = ref.watch(characterRepositoryProvider);
    // [knownInfusionNames] est toujours lu dès que la classe est
    // l'Artificier (pas seulement quand [requiresInfusionSelection] est
    // vrai) : l'échange d'infusion ([canSwapInfusion]) est proposé à CHAQUE
    // niveau d'Artificier, indépendamment du delta de ce niveau précis (voir
    // D93 du registre de dette technique, `docs/dette-technique.md`).
    knownInfusionNames = await repository.fetchKnownInfusionNames(
      characterId: characterId,
    );
    canSwapInfusion = knownInfusionNames.isNotEmpty;
    // [availableInfusions] sert aux DEUX sous-sections de l'étape
    // "Infusions" (nouvelles infusions ET infusion de remplacement en cas
    // d'échange) : chargé dès que l'une ou l'autre est pertinente, jamais
    // seulement [requiresInfusionSelection].
    if (requiresInfusionSelection || canSwapInfusion) {
      availableInfusions = await repository.fetchAvailableInfusions(
        characterId: characterId,
        classId: effectiveClassId,
        targetLevel: effectiveTargetLevel,
      );
    }
  }

  // Métamagie — étape "Métamagie", Ensorceleur UNIQUEMENT. Aptitude de
  // CLASSE (même traitement que les infusions ci-dessus : aucun
  // `isKnownXxx`/`mayBecomeXxxThisLevel` ni `Map<int, ...>` par sous-classe
  // n'est nécessaire — [effectiveClassName] seul suffit à gater).
  final metamagicDelta =
      effectiveClassName == MetamagicKnownProgression.className
      ? MetamagicKnownProgression.newMetamagicOptionsAt(
          effectiveTargetLevel,
          edition: detail.edition,
        )
      : 0;
  final requiresMetamagicSelection = metamagicDelta > 0;
  var availableMetamagicOptions = const <LevelUpMetamagicOption>[];
  var knownMetamagicNames = const <String>[];
  var canSwapMetamagic = false;
  if (effectiveClassName == MetamagicKnownProgression.className) {
    final repository = ref.watch(characterRepositoryProvider);
    // [knownMetamagicNames] toujours lu dès que la classe est l'Ensorceleur
    // (pas seulement quand [requiresMetamagicSelection] est vrai) :
    // l'échange de Métamagie ([canSwapMetamagic]) est proposé à CHAQUE
    // niveau d'Ensorceleur, même rationale que [canSwapInfusion] (D93 du
    // registre de dette technique).
    knownMetamagicNames = await repository.fetchKnownMetamagicNames(
      characterId: characterId,
      classId: effectiveClassId,
    );
    // Échange de Métamagie : RAW 2024 UNIQUEMENT (voir la documentation de
    // [LevelUpStepData.canSwapMetamagic]) — un personnage 2014 ne le voit
    // jamais, quel que soit [knownMetamagicNames].
    canSwapMetamagic =
        detail.edition == '2024' && knownMetamagicNames.isNotEmpty;
    if (requiresMetamagicSelection || canSwapMetamagic) {
      availableMetamagicOptions = await repository
          .fetchAvailableMetamagicOptions(
            characterId: characterId,
            classId: effectiveClassId,
            targetLevel: effectiveTargetLevel,
          );
    }
  }

  // Expertise — étape "Expertise", Barde (niveaux 3/10) ou Roublard
  // (niveaux 1/6) UNIQUEMENT. Contrairement à toutes les mécaniques
  // ci-dessus, aucune requête réseau supplémentaire : le pool éligible
  // (compétences déjà `'competente'`) est déjà porté par
  // `CharacterDetail.skills` (voir `domain/level_up_expertise_option.dart`).
  final expertiseQuota = ExpertiseKnownProgression.quotaAt(
    effectiveClassName,
    effectiveTargetLevel,
    edition: detail.edition,
  );
  final requiresExpertiseSelection = expertiseQuota > 0;
  var availableExpertiseSkills = const <LevelUpExpertiseOption>[];
  if (requiresExpertiseSelection) {
    availableExpertiseSkills = [
      for (final skill in detail.skills)
        if (skill.proficiency == 'competente')
          LevelUpExpertiseOption(skillId: skill.id, name: skill.name),
    ];
  }
  // Substitution outils de voleur (Roublard, RAW 2014 UNIQUEMENT) — voir la
  // documentation de [LevelUpStepData.allowsThievesToolsSubstitution].
  final allowsThievesToolsSubstitution =
      requiresExpertiseSelection &&
      detail.edition == '2014' &&
      ExpertiseKnownProgression.allowsThievesToolsSubstitution(
        effectiveClassName,
      );
  // Ascendance draconique — aptitude "Ancêtre draconique", Ensorceleur,
  // Lignage draconique, niveau 1 de sous-classe UNIQUEMENT (choix figé à
  // vie, jamais réoffert — contrairement à [elementalDisciplinesBySubclass]/
  // [maneuversBySubclass]/[arcaneShotsBySubclass]/[runesBySubclass], qui se
  // déclenchent à plusieurs paliers). Même rationale de simultanéité avec le
  // choix de sous-classe (niveau 1 ici, niveau 3 pour les disciplines
  // élémentaires) : [isKnownDraconicBloodline]/
  // [mayBecomeDraconicBloodlineThisLevel] jouent le même rôle que
  // [isKnownFourElementsMonk]/[mayBecomeFourElementsMonkThisLevel].
  const draconicBloodlineSubclassName = 'Lignage draconique';
  final isKnownDraconicBloodline =
      effectiveSubclassName == draconicBloodlineSubclassName;
  final mayBecomeDraconicBloodlineThisLevel =
      choiceKind == LevelUpChoiceKind.subclass &&
      levelData.availableSubclasses.any(
        (option) => option.name == draconicBloodlineSubclassName,
      );
  final requiresDraconicAncestrySelection =
      effectiveClassName == 'Ensorceleur' &&
      effectiveTargetLevel == 1 &&
      (isKnownDraconicBloodline || mayBecomeDraconicBloodlineThisLevel);
  var draconicAncestryBySubclass =
      const <int, List<LevelUpDraconicAncestryOption>>{};
  if (requiresDraconicAncestrySelection) {
    final candidateSubclassIds = <int>{
      ?knownSubclassId,
      if (choiceKind == LevelUpChoiceKind.subclass)
        for (final option in levelData.availableSubclasses)
          (option.id as num).toInt(),
    };
    final repository = ref.watch(characterRepositoryProvider);
    final draconicEntries = await Future.wait([
      for (final subclassId in candidateSubclassIds)
        repository
            .fetchAvailableDraconicAncestryOptions(subclassId: subclassId)
            .then((options) => MapEntry(subclassId, options)),
    ]);
    draconicAncestryBySubclass = Map.fromEntries(draconicEntries);
  }

  // Dons — étape "Choix à faire", sous-mode "don" (voir
  // `domain/level_up_choice_selection.dart::LevelUpChoiceSelection.featId`) :
  // une seule requête réseau supplémentaire, uniquement quand ce niveau
  // déclenche effectivement le choix ASI-ou-don.
  final availableFeats = choiceKind == LevelUpChoiceKind.abilityScoreImprovement
      ? await ref
            .watch(characterRepositoryProvider)
            .fetchAvailableFeats(characterId: characterId)
      : const <LevelUpFeatOption>[];

  return (
    classId: effectiveClassId,
    className: effectiveClassName,
    hitDie: effectiveHitDie,
    constitutionModifier: AbilityScoreRules.abilityModifier(
      detail.abilityScores['con'] ?? 10,
    ),
    hpBonusPerLevel: HitPointBonusRules.perLevelBonus(
      subraceName: detail.subraceName,
      hasToughFeat: detail.featNames.contains(HitPointBonusRules.toughFeatName),
      levelingClassName: effectiveClassName,
      levelingSubclassName: effectiveSubclassName,
    ),
    currentLevel: effectiveClassLevel,
    currentMaxHp: detail.maxHp,
    blockReason: blockReason,
    automaticFeatures: levelData.automaticFeatures,
    choiceKind: choiceKind,
    choiceClassFeatureId: levelData.choiceClassFeatureId,
    availableSubclasses: levelData.availableSubclasses,
    availableFeats: availableFeats,
    abilityScores: detail.abilityScores,
    spellSlotChanges: spellSlotChanges,
    pactSlotChange: pactSlotChange,
    multiclassOptions: multiclassOptions,
    continueOptions: continueOptions,
    isMulticlassing: isMulticlassing,
    multiclassClassName: isMulticlassing ? effectiveClassName : null,
    multiclassProficiencies: isMulticlassing
        ? MulticlassProficiencies.multiclassProficienciesFor(effectiveClassName)
        : const <String>[],
    requiresSpellSelection: requiresSpellSelection,
    spellSelectionCatalog: spellSelectionCatalog,
    newCantripQuota: newCantripQuota,
    newSpellQuota: newSpellQuota,
    maxCastableSpellLevel: maxCastableSpellLevel,
    requiresInvocationSelection: requiresInvocationSelection,
    availableInvocations: availableInvocations,
    invocationQuota: invocationQuota,
    invocationDelta: invocationDelta,
    requiresElementalDisciplineSelection: requiresElementalDisciplineSelection,
    elementalDisciplineDelta: elementalDisciplineDelta,
    elementalDisciplinesBySubclass: elementalDisciplinesBySubclass,
    requiresManeuverSelection: requiresManeuverSelection,
    maneuverDelta: maneuverDelta,
    maneuversBySubclass: maneuversBySubclass,
    requiresArcaneShotSelection: requiresArcaneShotSelection,
    arcaneShotDelta: arcaneShotDelta,
    arcaneShotsBySubclass: arcaneShotsBySubclass,
    requiresRuneSelection: requiresRuneSelection,
    runeDelta: runeDelta,
    runesBySubclass: runesBySubclass,
    requiresInfusionSelection: requiresInfusionSelection,
    infusionDelta: infusionDelta,
    availableInfusions: availableInfusions,
    canSwapInfusion: canSwapInfusion,
    knownInfusionNames: knownInfusionNames,
    requiresMetamagicSelection: requiresMetamagicSelection,
    metamagicDelta: metamagicDelta,
    availableMetamagicOptions: availableMetamagicOptions,
    canSwapMetamagic: canSwapMetamagic,
    knownMetamagicNames: knownMetamagicNames,
    requiresExpertiseSelection: requiresExpertiseSelection,
    expertiseQuota: expertiseQuota,
    availableExpertiseSkills: availableExpertiseSkills,
    allowsThievesToolsSubstitution: allowsThievesToolsSubstitution,
    requiresDraconicAncestrySelection: requiresDraconicAncestrySelection,
    draconicAncestryBySubclass: draconicAncestryBySubclass,
    knownPact: knownPact,
    knownCantripSpellIds: knownCantripSpellIds,
    knownSpellIds: knownSpellIds,
    ordinaryKnownSpellIds: ordinaryKnownSpellIds,
    pactCantripCandidates: pactCantripCandidates,
    familiarSpellId: familiarSpellId,
    knownSubclassId: knownSubclassId,
    patronExtendedSpells: patronExtendedSpells,
    newRacialInnateSpells: newRacialInnateSpells,
  );
}

/// Compare deux `classId` (`Object`, toujours un entier côté Supabase en
/// pratique — voir `CharacterDetailClassRow.classId`) indépendamment de leur
/// type Dart exact (`int` vs `num`) : `==` structurel entre deux `Object`
/// numériques de types différents peut échouer même pour la même valeur
/// (ex. `1 == 1.0` vaut `true` en Dart, mais un id lu deux fois via des
/// chemins réseau différents pourrait varier) — normaliser en `int` avant de
/// comparer élimine ce risque.
bool _sameClassId(Object a, Object b) =>
    (a as num).toInt() == (b as num).toInt();

Duration? _noRetry(int retryCount, Object error) => null;
