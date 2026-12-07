import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../characters/domain/item_edition_filter.dart';
import '../../../characters/domain/level_up_feat_option.dart';
import '../../../characters/domain/level_up_invocation_option.dart';
import '../../../characters/domain/patron_extended_spells.dart';
import '../../../characters/domain/warlock_pact_rewards.dart';
import '../../../characters/presentation/providers/character_providers.dart';
import '../../data/character_creation_repository.dart';
import '../../domain/alignment_catalog.dart';
import '../../domain/background_catalog.dart';
import '../../domain/background_equipment_entry.dart';
import '../../domain/background_equipment_parser.dart';
import '../../domain/background_equipment_resolver.dart';
import '../../domain/background_option.dart';
import '../../domain/character_creation_failure.dart';
import '../../domain/class_catalog.dart';
import '../../domain/class_feature_choice_loop_planner.dart';
import '../../domain/class_feature_option.dart';
import '../../domain/class_option.dart';
import '../../domain/class_starting_equipment.dart';
import '../../domain/direct_creation_asi_step_planner.dart';
import '../../domain/expertise_creation_planner.dart';
import '../../domain/final_ability_scores_resolver.dart';
import '../../domain/invocations_creation_planner.dart';
import '../../domain/item_catalog.dart';
import '../../domain/language_catalog.dart';
import '../../domain/multiclass_spellcasting_loop_planner.dart';
import '../../domain/race_catalog.dart';
import '../../domain/race_option.dart';
import '../../domain/skill_catalog.dart';
import '../../domain/skill_proficiency_resolver.dart';
import '../../domain/spell_catalog.dart';
import '../../domain/spell_option.dart';
import '../../domain/subclass_choice_catalog.dart';
import '../../domain/tool_catalog.dart';
import 'character_creation_draft_provider.dart';
import 'subclass_choice_providers.dart';

part 'character_creation_providers.g.dart';

@Riverpod(keepAlive: true)
CharacterCreationRepository characterCreationRepository(Ref ref) {
  return SupabaseCharacterCreationRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(referenceDataCacheProvider),
    ref.watch(racialInnateSpellRepositoryProvider),
  );
}

/// Catalogue races/sous-races de l'étape 1/9, exposé à `RaceStepScreen`.
///
/// `autoDispose` (comportement par défaut du générateur) : pas besoin de
/// survivre à la fermeture de l'écran, contrairement au brouillon de
/// création (`character_creation_draft_provider.dart`) qui doit persister
/// pendant toute la session de création. `retry: null` pour la même raison
/// que `charactersProvider` (`features/characters/presentation/providers/character_providers.dart`) :
/// l'écran expose son propre bouton "Réessayer" plutôt que de masquer une
/// erreur persistante derrière des tentatives automatiques silencieuses.
@Riverpod(retry: _noRetry)
Future<RaceCatalog> raceCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchRaceCatalog();
}

/// Catalogue des classes de l'étape 2/9, exposé à `ClassStepScreen` — même
/// rationale que [raceCatalog] (`autoDispose`, pas de retry automatique).
@Riverpod(retry: _noRetry)
Future<ClassCatalog> classCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchClassCatalog();
}

/// Catalogue des historiques de l'étape 3/9, exposé à `BackgroundStepScreen`
/// — même rationale que [raceCatalog]/[classCatalog] (`autoDispose`, pas de
/// retry automatique).
@Riverpod(retry: _noRetry)
Future<BackgroundCatalog> backgroundCatalog(Ref ref) {
  return ref
      .watch(characterCreationRepositoryProvider)
      .fetchBackgroundCatalog();
}

/// Catalogue des outils/instruments de l'étape 5/9, exposé à
/// `SkillsAndToolsStepScreen` — même rationale que [raceCatalog]
/// (`autoDispose`, pas de retry automatique).
@Riverpod(retry: _noRetry)
Future<ToolCatalog> toolCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchToolCatalog();
}

/// Catalogue des langues de l'étape 5/9, exposé à `SkillsAndToolsStepScreen`
/// — même rationale que [raceCatalog] (`autoDispose`, pas de retry
/// automatique).
@Riverpod(retry: _noRetry)
Future<LanguageCatalog> languageCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchLanguageCatalog();
}

/// Données déjà résolues nécessaires à l'étape 5/9 "Compétences et outils" :
/// la [ClassOption]/[BackgroundOption] déjà choisies aux étapes 2/3 (pas les
/// catalogues complets, cet écran n'a besoin que d'une seule entrée de
/// chacun), plus les catalogues d'outils/langues complets pour peupler les
/// sections interactives correspondantes.
///
/// Combine 4 providers déjà existants ([classCatalogProvider]/
/// [backgroundCatalogProvider]/[toolCatalogProvider]/[languageCatalogProvider])
/// plutôt que de refaire une requête dédiée : `classes`/`backgrounds` ont
/// déjà été chargées aux étapes 2/3, `tools`/`languages` sont de petites
/// tables de référence bon marché à récupérer en entier (même principe que
/// `raceCatalogProvider` rechargé en entier à l'étape 4/9 pour les bonus
/// raciaux). Premier écran de l'assistant à combiner plusieurs catalogues :
/// pattern Riverpod standard (`ref.watch(xProvider.future)` dans un provider
/// `Future`), pas une rupture de convention, mais signalé ici puisqu'aucun
/// écran précédent n'en avait eu besoin.
///
/// [raceOption] (ajouté après coup, pour les sections "(RACE)" de l'étape
/// 5/9) : résolu depuis [raceCatalogProvider] seulement si la race choisie à
/// l'étape 1/9 vient du catalogue (`draft.raceId` non `null`) — `null` pour
/// une race personnalisée, pour ne jamais échouer cette étape sur ce cas (au
/// contraire de [classOption]/[backgroundOption], toujours obligatoires à ce
/// stade de l'assistant).
typedef SkillsAndToolsStepData = ({
  ClassOption classOption,
  BackgroundOption backgroundOption,
  ToolCatalog toolCatalog,
  LanguageCatalog languageCatalog,
  RaceOption? raceOption,
});

@Riverpod(retry: _noRetry)
Future<SkillsAndToolsStepData> skillsAndToolsStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);

  final classCatalog = await ref.watch(classCatalogProvider.future);
  final backgroundCatalog = await ref.watch(backgroundCatalogProvider.future);
  final toolCatalog = await ref.watch(toolCatalogProvider.future);
  final languageCatalog = await ref.watch(languageCatalogProvider.future);

  final classOption = classCatalog.classes.firstWhere(
    (option) => option.id == draft.classId,
    orElse: () => throw const CharacterCreationFailure(
      "Classe introuvable pour l'étape Compétences et outils. Revenez à "
      "l'étape Classe.",
    ),
  );
  final backgroundOption = backgroundCatalog.backgrounds.firstWhere(
    (option) => option.id == draft.backgroundId,
    orElse: () => throw const CharacterCreationFailure(
      "Historique introuvable pour l'étape Compétences et outils. Revenez "
      "à l'étape Historique.",
    ),
  );

  RaceOption? raceOption;
  if (draft.raceId != null) {
    final raceCatalog = await ref.watch(raceCatalogProvider.future);
    for (final option in raceCatalog.races) {
      if (option.id == draft.raceId) {
        raceOption = option;
        break;
      }
    }
  }

  return (
    classOption: classOption,
    backgroundOption: backgroundOption,
    toolCatalog: toolCatalog,
    languageCatalog: languageCatalog,
    raceOption: raceOption,
  );
}

/// Sorts (mineurs et niveau 1 mélangés) accessibles à la classe [classId],
/// exposé à `SpellsStepScreen` — étape 6/9 "Sorts". `family` (paramétré par
/// `classId`) plutôt qu'un provider simple : contrairement à
/// [toolCatalogProvider]/[languageCatalogProvider] (petites tables complètes,
/// indépendantes de tout choix précédent), les sorts sont filtrés côté
/// requête par la classe déjà choisie à l'étape 2/9 (voir
/// `SupabaseCharacterCreationRepository.fetchSpellCatalog`) — même rationale
/// que [raceCatalog]/[classCatalog] pour le reste (`autoDispose`, pas de
/// retry automatique).
@Riverpod(retry: _noRetry)
Future<SpellCatalog> spellCatalog(Ref ref, {required int classId}) {
  return ref
      .watch(characterCreationRepositoryProvider)
      .fetchSpellCatalog(classId: classId);
}

/// Sorts candidats de la classe [classId] pour la création : la liste de
/// classe, à laquelle s'ajoutent, pour tout [subclassId] non nul, les sorts de
/// niveau 1 de la liste ÉTENDUE de cette sous-classe
/// (`subclass_spells.grant_kind = 'extends_list'`, `class_level <= 1`) — c'est
/// la base qui décide quelles sous-classes en ont (patrons d'Occultiste), pas
/// le nom de la classe. Même logique que la montée de niveau
/// (`PatronExtendedSpells.merge`), plafond de niveau de sort 1. Utilisé par
/// l'étape Sorts ET par le récapitulatif : `createCharacter` résout les noms
/// choisis contre ce catalogue.
///
/// Un échec de lecture des sorts de patron (ni réseau ni cache) n'échoue pas
/// l'écran : on continue avec le catalogue de classe seul, comme la montée de
/// niveau. [subclassId] est un paramètre de la `family` (celui du brouillon)
/// pour ne pas recharger à chaque modification d'un autre champ.
@Riverpod(retry: _noRetry)
Future<SpellCatalog> creationSpellCatalog(
  Ref ref, {
  required int classId,
  int? subclassId,
}) async {
  final base = await ref.watch(spellCatalogProvider(classId: classId).future);
  if (subclassId == null) return base;

  try {
    final extended = await ref
        .watch(warlockPactSpellRepositoryProvider)
        .fetchPatronExtendedSpells(subclassIds: [subclassId]);
    return PatronExtendedSpells.merge(
      base: base,
      extended: extended[subclassId] ?? const [],
      warlockLevel: 1,
      maxSpellLevel: 1,
    ).catalog;
  } catch (_) {
    // `CharacterFailure` (caractères) ou autre : dégradé sans sorts de patron.
    return base;
  }
}

/// Données déjà résolues nécessaires à l'étape 6/9 "Sorts" : la [ClassOption]
/// déjà choisie à l'étape 2/9 (pour son nom, utilisé par
/// `SpellcastingRules` pour les quotas), plus le [SpellCatalog] complet de
/// cette classe — même pattern combinateur que [SkillsAndToolsStepData].
typedef SpellsStepData = ({ClassOption classOption, SpellCatalog spellCatalog});

@Riverpod(retry: _noRetry)
Future<SpellsStepData> spellsStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);

  final classCatalog = await ref.watch(classCatalogProvider.future);
  final classOption = classCatalog.classes.firstWhere(
    (option) => option.id == draft.classId,
    orElse: () => throw const CharacterCreationFailure(
      "Classe introuvable pour l'étape Sorts. Revenez à l'étape Classe.",
    ),
  );

  final spellCatalog = await ref.watch(
    creationSpellCatalogProvider(
      classId: classOption.id,
      subclassId: draft.subclassId,
    ).future,
  );

  return (classOption: classOption, spellCatalog: spellCatalog);
}

/// Catalogue complet des objets de l'étape 7/9 "Équipement de départ",
/// exposé à `EquipmentStepScreen` — même rationale que [toolCatalog]
/// (`autoDispose`, pas de retry automatique).
///
/// [edition] : édition de règles choisie à l'étape "Édition" du brouillon
/// (`CharacterCreationDraft.edition`) — filtre les armes/armures/boucliers
/// du catalogue par [ItemEditionFilter] (voir
/// `characters/presentation/providers/character_providers.dart
/// ::inventoryCatalog` pour le rationale de ce filtre appliqué ici plutôt
/// que dans `CharacterCreationRepository`).
@Riverpod(retry: _noRetry)
Future<ItemCatalog> itemCatalog(Ref ref, {required String edition}) async {
  final catalog = await ref
      .watch(characterCreationRepositoryProvider)
      .fetchItemCatalog();
  return ItemCatalog(
    items: ItemEditionFilter.filterByEdition(
      catalog.items,
      categoryOf: (item) => item.category,
      editionOf: (item) => item.edition,
      characterEdition: edition,
    ),
  );
}

/// Données déjà résolues nécessaires à l'étape 7/9 "Équipement de départ" :
/// le [BackgroundOption] déjà choisi à l'étape 3/9 (pour son nom et son
/// équipement brut), l'[ItemCatalog] complet (onglet "Acheter" ET résolution
/// de l'équipement d'historique, un seul fetch pour les deux, voir
/// `domain/item_catalog.dart`), l'or de départ déjà extrait
/// (`domain/background_equipment_parser.dart`) et l'équipement d'historique
/// déjà résolu (`domain/background_equipment_resolver.dart`) — même pattern
/// combinateur que [SkillsAndToolsStepData]/[SpellsStepData].
typedef EquipmentStepData = ({
  BackgroundOption backgroundOption,
  ItemCatalog itemCatalog,
  int startingGold,
  List<BackgroundEquipmentEntry> historyEquipment,

  /// Options d'équipement de départ de la classe choisie à l'étape 2 (vide
  /// si la classe n'en a pas) — voir `domain/class_starting_equipment.dart`.
  List<ClassEquipmentOption> classEquipmentOptions,
});

@Riverpod(retry: _noRetry)
Future<EquipmentStepData> equipmentStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);

  final backgroundCatalog = await ref.watch(backgroundCatalogProvider.future);
  final itemCatalog = await ref.watch(
    itemCatalogProvider(edition: draft.edition).future,
  );

  final backgroundOption = backgroundCatalog.backgrounds.firstWhere(
    (option) => option.id == draft.backgroundId,
    orElse: () => throw const CharacterCreationFailure(
      "Historique introuvable pour l'étape Équipement. Revenez à l'étape "
      'Historique.',
    ),
  );

  final startingGold =
      BackgroundEquipmentParser.extractStartingGold(
        backgroundOption.equipment,
      ) ??
      0;
  final equipmentLines = BackgroundEquipmentParser.withoutStartingGoldLine(
    backgroundOption.equipment,
  );
  final historyEquipment = BackgroundEquipmentResolver.resolve(
    equipmentLines: equipmentLines,
    catalog: itemCatalog,
  );

  final classCatalog = await ref.watch(classCatalogProvider.future);
  var classEquipmentOptions = const <ClassEquipmentOption>[];
  for (final option in classCatalog.classes) {
    if (option.id == draft.classId) {
      classEquipmentOptions = option.startingEquipment;
    }
  }

  return (
    backgroundOption: backgroundOption,
    itemCatalog: itemCatalog,
    startingGold: startingGold,
    historyEquipment: historyEquipment,
    classEquipmentOptions: classEquipmentOptions,
  );
}

/// Données déjà résolues nécessaires à `MulticlassChoiceLoopScreen` (boucle
/// généralisée "Sous-classe"/"Choix nommé", ticket Project #7 PR 2/6) : le
/// [ClassCatalog] complet (résolution des noms de classe pour
/// `MulticlassChoiceLoopPlanner.plan`) et le catalogue "any level" des
/// choix de sous-classe (voir [multiclassSubclassChoiceCatalogProvider],
/// DISTINCT du catalogue "niveau 1 uniquement" utilisé par
/// `ClassStepScreen`/`SubclassStepScreen`).
typedef MulticlassChoiceLoopData = ({
  ClassCatalog classCatalog,
  SubclassChoiceCatalog subclassCatalog,
});

@Riverpod(retry: _noRetry)
Future<MulticlassChoiceLoopData> multiclassChoiceLoopData(Ref ref) async {
  final classCatalog = await ref.watch(classCatalogProvider.future);
  final subclassCatalog = await ref.watch(
    multiclassSubclassChoiceCatalogProvider.future,
  );
  return (classCatalog: classCatalog, subclassCatalog: subclassCatalog);
}

/// Un élément de sort déjà résolu de la boucle généralisée "Sorts" (ticket
/// Project #7 PR 2/6, `presentation/spells_step_screen.dart` branche
/// `totalLevel > 1`) : les champs de `SpellcastingLoopItem`/
/// `WarlockSpellcastingLoopItem` sont déjà connus (brouillon), seul le
/// [SpellCatalog] de cette classe doit encore être chargé — même rationale
/// que [SpellsStepData].
typedef MulticlassSpellsStepData = ({
  List<({SpellcastingLoopItem item, SpellCatalog catalog})> casters,
  ({WarlockSpellcastingLoopItem item, SpellCatalog catalog})? warlock,
});

@Riverpod(retry: _noRetry)
Future<MulticlassSpellsStepData> multiclassSpellsStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);
  final classCatalog = await ref.watch(classCatalogProvider.future);

  final raceCatalog = await ref.watch(raceCatalogProvider.future);
  final finalAbilityScores = FinalAbilityScoresResolver.resolve(
    baseScores: draft.abilityScores ?? const <String, int>{},
    raceCatalog: raceCatalog,
    raceId: draft.raceId,
    subraceId: draft.subraceId,
    edition: draft.edition,
    racialBonusChoices: draft.racialBonusChoices,
  );

  final loop = MulticlassSpellcastingLoopPlanner.plan(
    draft: draft,
    classCatalog: classCatalog,
    finalAbilityScores: finalAbilityScores,
  );

  final casters = <({SpellcastingLoopItem item, SpellCatalog catalog})>[];
  for (final item in loop.casters) {
    final catalog = await ref.watch(
      creationSpellCatalogProvider(
        classId: item.classId,
        subclassId: item.subclassId,
      ).future,
    );
    casters.add((item: item, catalog: catalog));
  }

  ({WarlockSpellcastingLoopItem item, SpellCatalog catalog})? warlock;
  if (loop.warlock != null) {
    final catalog = await ref.watch(
      creationSpellCatalogProvider(
        classId: loop.warlock!.classId,
        subclassId: loop.warlock!.subclassId,
      ).future,
    );
    warlock = (item: loop.warlock!, catalog: catalog);
  }

  return (casters: casters, warlock: warlock);
}

/// Options d'une mécanique du Groupe A (Manœuvres/Tirs arcaniques/Runes/
/// Disciplines élémentaires/Métamagie/Infusions, ticket Project #7 PR 5/6),
/// exposées à `ClassFeatureChoiceLoopScreen` — même rationale que
/// [spellCatalog] (`family`, `autoDispose`, pas de retry automatique).
@Riverpod(retry: _noRetry)
Future<List<ClassFeatureOption>> classFeatureOptionCatalog(
  Ref ref, {
  required String optionType,
  int? classId,
  int? subclassId,
  required int targetLevel,
}) {
  return ref
      .watch(characterCreationRepositoryProvider)
      .fetchClassFeatureOptionCatalog(
        optionType: optionType,
        classId: classId,
        subclassId: subclassId,
        targetLevel: targetLevel,
      );
}

/// Catalogue complet des invocations occultistes (ticket Project #7 PR
/// 5/6), exposé à `InvocationsStepScreen` — même rationale que [skillCatalog]
/// (`autoDispose`, pas de retry automatique).
@Riverpod(retry: _noRetry)
Future<List<LevelUpInvocationOption>> invocationCatalog(Ref ref) {
  return ref
      .watch(characterCreationRepositoryProvider)
      .fetchInvocationCatalog();
}

/// Données déjà résolues nécessaires à `InvocationsStepScreen` (Groupe B,
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 2) :
/// l'unique itération possible ([InvocationsCreationItem], `null` si
/// l'Occultiste n'est pas dans le build ou que son quota est nul à son
/// niveau final — l'écran n'est alors jamais poussé, voir
/// `presentation/multiclass_spells_step_view.dart::_submit`) et le
/// catalogue complet des invocations ([invocationCatalogProvider]).
typedef InvocationsStepData = ({
  InvocationsCreationItem? item,
  List<LevelUpInvocationOption> catalog,
});

@Riverpod(retry: _noRetry)
Future<InvocationsStepData> invocationsStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);
  final classCatalog = await ref.watch(classCatalogProvider.future);

  int? warlockClassId;
  int? warlockLevel;
  int? warlockSubclassId;
  if (draft.classId != null &&
      _nameFromCatalog(classCatalog, draft.classId!) == 'Occultiste') {
    warlockClassId = draft.classId;
    warlockLevel = draft.primaryClassLevel;
    warlockSubclassId = draft.subclassId;
  } else {
    for (final entry in draft.additionalClasses) {
      if (_nameFromCatalog(classCatalog, entry.classId) == 'Occultiste') {
        warlockClassId = entry.classId;
        warlockLevel = entry.level;
        warlockSubclassId = entry.subclassId;
        break;
      }
    }
  }

  if (warlockClassId == null || warlockLevel == null) {
    return (item: null, catalog: const <LevelUpInvocationOption>[]);
  }

  // Sorts mineurs déjà connus de l'Occultiste (classe lanceuse "Arcanes
  // mystiques", boucle généralisée "Sorts") — pour
  // `LevelUpInvocationOption.eligibilityFor`. Résolution par nom contre le
  // catalogue de sorts de l'Occultiste, même principe que
  // [multiclassSpellsStepData].
  final knownCantripSpellIds = <int>{};
  final warlockSelection = draft.multiclassSpellSelections[warlockClassId];
  if (warlockSelection != null && warlockSelection.cantrips.isNotEmpty) {
    final spellCatalog = await ref.watch(
      creationSpellCatalogProvider(
        classId: warlockClassId,
        subclassId: warlockSubclassId,
      ).future,
    );
    final idByName = {
      for (final spell in spellCatalog.spells) spell.name: spell.id,
    };
    for (final name in warlockSelection.cantrips) {
      final id = idByName[name];
      if (id != null) knownCantripSpellIds.add(id);
    }
  }

  final item = InvocationsCreationPlanner.plan(
    classId: warlockClassId,
    classLevel: warlockLevel,
    warlockPactKey: draft.warlockPactKey,
    knownCantripSpellIds: knownCantripSpellIds,
  );
  if (item == null) {
    return (item: null, catalog: const <LevelUpInvocationOption>[]);
  }

  final catalog = await ref.watch(invocationCatalogProvider.future);
  return (item: item, catalog: catalog);
}

String? _nameFromCatalog(ClassCatalog catalog, int classId) {
  for (final option in catalog.classes) {
    if (option.id == classId) return option.name;
  }
  return null;
}

/// Données déjà résolues nécessaires à `ExpertiseStepScreen` (Groupe C,
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) :
/// le [ExpertiseCreationPlan] (quota combiné/pool de candidats, `quota == 0`
/// si aucun déclenchement concerné — l'écran n'est alors jamais poussé, voir
/// `presentation/skills_and_tools_step_screen.dart`/`class_choice_step_screen.dart`
/// ::`_submit`).
@Riverpod(retry: _noRetry)
Future<ExpertiseCreationPlan> expertiseLevelNStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);
  final classCatalog = await ref.watch(classCatalogProvider.future);
  final backgroundCatalog = await ref.watch(backgroundCatalogProvider.future);

  final backgroundOption = backgroundCatalog.backgrounds.firstWhere(
    (option) => option.id == draft.backgroundId,
    orElse: () => throw const CharacterCreationFailure(
      "Historique introuvable pour l'étape Expertise. Revenez à l'étape "
      'Historique.',
    ),
  );

  RaceOption? raceOption;
  if (draft.raceId != null) {
    final raceCatalog = await ref.watch(raceCatalogProvider.future);
    for (final option in raceCatalog.races) {
      if (option.id == draft.raceId) {
        raceOption = option;
        break;
      }
    }
  }

  final allProficientSkillNames = SkillProficiencyResolver.resolveNames(
    classSkillNames: draft.classSkillChoices,
    backgroundSkillNames: backgroundOption.skillProficiencies,
    raceSkillNames: [
      ...draft.raceSkillChoices,
      ...(raceOption?.skillProficiencies ?? const <String>[]),
    ],
  );

  return ExpertiseCreationPlanner.plan(
    draft: draft,
    classCatalog: classCatalog,
    allProficientSkillNames: allProficientSkillNames,
  );
}

/// Catalogue des dons de l'écran "Dons & augmentations" (ticket Project #7
/// PR 3/6), exposé à `AsiStepScreen` — même rationale que [skillCatalog]
/// (`autoDispose`, pas de retry automatique).
@Riverpod(retry: _noRetry)
Future<List<LevelUpFeatOption>> featCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchFeatCatalog();
}

/// Données déjà résolues nécessaires à `AsiStepScreen` (ticket Project #7
/// PR 3/6, `docs/spec-creation-niveau-n.md` section 4) : les cartes du build
/// complet ([DirectCreationAsiStepPlanner]), le catalogue des dons
/// ([featCatalogProvider]) et les scores de caractéristiques FINAUX (bonus
/// racial inclus, AVANT toute augmentation de cet écran — voir
/// `domain/asi_card_selection_rules.dart::AsiCardSelectionRules
/// .scoresBeforeCard`) — même calcul que [multiclassSpellsStepData].
typedef AsiStepData = ({
  List<AsiCardItem> cards,
  List<LevelUpFeatOption> feats,
  Map<String, int> baseAbilityScores,
});

@Riverpod(retry: _noRetry)
Future<AsiStepData> asiStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);
  final classCatalog = await ref.watch(classCatalogProvider.future);
  final raceCatalog = await ref.watch(raceCatalogProvider.future);
  final feats = await ref.watch(featCatalogProvider.future);

  final baseAbilityScores = FinalAbilityScoresResolver.resolve(
    baseScores: draft.abilityScores ?? const <String, int>{},
    raceCatalog: raceCatalog,
    raceId: draft.raceId,
    subraceId: draft.subraceId,
    edition: draft.edition,
    racialBonusChoices: draft.racialBonusChoices,
  );

  final cards = DirectCreationAsiStepPlanner.plan(
    draft: draft,
    classCatalog: classCatalog,
  );

  return (cards: cards, feats: feats, baseAbilityScores: baseAbilityScores);
}

/// Sorts mineurs candidats au Livre des ombres (pacte du grimoire,
/// Occultiste) — boucle généralisée "Sorts" (ticket Project #7 PR 2/6).
/// Réutilise `WarlockPactSpellRepository.fetchAllCantrips` tel quel, même
/// source que la montée de niveau (`presentation/providers
/// /level_up_provider.dart`). Simplification assumée par rapport à la
/// montée de niveau : aucune exclusion des cantrips déjà choisis par
/// ailleurs dans CETTE création (`knownSpellIds` toujours vide) — à la
/// création, rien n'est encore "déjà appris" avant cet écran, contrairement
/// à la montée de niveau d'un personnage existant.
@Riverpod(retry: _noRetry)
Future<List<SpellOption>> pactCantripCandidates(Ref ref) async {
  final repository = ref.watch(warlockPactSpellRepositoryProvider);
  final all = await repository.fetchAllCantrips();
  return WarlockPactRewards.availableCantrips(
    all,
    idOf: (spell) => spell.id,
    knownSpellIds: const <int>{},
  );
}

/// Catalogue des 18 compétences de l'étape 9/9 "Récapitulatif", exposé à
/// `SummaryStepScreen` — même rationale que [toolCatalog] (`autoDispose`,
/// pas de retry automatique).
@Riverpod(retry: _noRetry)
Future<SkillCatalog> skillCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchSkillCatalog();
}

/// Catalogue des alignements, exposé au choix d'alignement de l'étape 8/9
/// — même rationale que [skillCatalog].
@Riverpod(retry: _noRetry)
Future<AlignmentCatalog> alignmentCatalog(Ref ref) {
  return ref.watch(characterCreationRepositoryProvider).fetchAlignmentCatalog();
}

/// Données déjà résolues nécessaires à l'étape 9/9 "Récapitulatif" : la
/// [ClassOption]/[BackgroundOption] déjà choisies aux étapes 2/3 (comme
/// [SkillsAndToolsStepData]), plus les catalogues complets de races
/// (bonus raciaux, en-tête), compétences, outils, langues, sorts (de la
/// classe déjà choisie) et objets — tout ce dont
/// `CharacterCreationRepository.createCharacter` a besoin pour résoudre le
/// brouillon vers de vraies lignes en base, réutilisé tel quel plutôt que
/// rechargé une seconde fois au moment de la soumission finale (voir
/// `presentation/summary_step_screen.dart`).
///
/// Même pattern combinateur que [SkillsAndToolsStepData]/[SpellsStepData]/
/// [EquipmentStepData], simplement combinant davantage de catalogues (dernier
/// écran de l'assistant, celui qui a besoin de la vue d'ensemble la plus
/// large).
typedef SummaryStepData = ({
  RaceCatalog raceCatalog,
  ClassOption classOption,
  BackgroundOption backgroundOption,
  SkillCatalog skillCatalog,
  ToolCatalog toolCatalog,
  LanguageCatalog languageCatalog,
  SpellCatalog spellCatalog,
  ItemCatalog itemCatalog,

  /// Catalogue COMPLET des classes (ticket Project #7 PR 4/6) — nécessaire
  /// pour résoudre le nom des classes ADDITIONNELLES d'un build multiclasse
  /// (ligne "Classes" du récapitulatif, section 9 de la spec visuelle) et
  /// pour la persistance (`CharacterCreationRepository.createCharacter`,
  /// nouveau paramètre `classCatalog`).
  ClassCatalog classCatalog,

  /// Catalogue des dons (ticket Project #7 PR 4/6) — nécessaire pour
  /// résoudre le nom du don choisi sur chaque carte "Dons & augmentations"
  /// (`draft.asiCardSelections`), afin de détecter "Robuste physiquement"
  /// pour l'aperçu des points de vie max (voir
  /// `domain/direct_creation_ability_score_planner.dart`, logique PARTAGÉE
  /// avec `CharacterCreationRepository.createCharacter`).
  List<LevelUpFeatOption> feats,

  /// Nom de la sous-classe choisie à l'étape 2/9, `null` si aucune ou si son
  /// nom n'a pu être résolu (l'écran affiche alors un repli).
  String? subclassName,

  /// Itérations du Groupe A (ticket Project #7 PR 5/6) effectivement
  /// déclenchées par le build — pour les lignes "Manœuvres"/"Tirs
  /// arcaniques"/"Runes"/"Disciplines élémentaires"/"Métamagie"/
  /// "Infusions" du récapitulatif (`docs/spec-choix-classe-avances.md`
  /// section 4) : vide si aucune des 6 mécaniques n'est concernée, ou en
  /// cas d'échec best-effort de résolution de sous-classe (même rationale
  /// que [subclassName] — le récapitulatif ne doit jamais échouer pour
  /// ça).
  List<ClassFeatureLoopItem> classFeatureLoopItems,
});

@Riverpod(retry: _noRetry)
Future<SummaryStepData> summaryStepData(Ref ref) async {
  final draft = ref.watch(characterCreationDraftControllerProvider);

  final raceCatalog = await ref.watch(raceCatalogProvider.future);
  final classCatalog = await ref.watch(classCatalogProvider.future);
  final backgroundCatalog = await ref.watch(backgroundCatalogProvider.future);
  final skillCatalog = await ref.watch(skillCatalogProvider.future);
  final toolCatalog = await ref.watch(toolCatalogProvider.future);
  final languageCatalog = await ref.watch(languageCatalogProvider.future);
  final itemCatalog = await ref.watch(
    itemCatalogProvider(edition: draft.edition).future,
  );
  final feats = await ref.watch(featCatalogProvider.future);

  final classOption = classCatalog.classes.firstWhere(
    (option) => option.id == draft.classId,
    orElse: () => throw const CharacterCreationFailure(
      "Classe introuvable pour le récapitulatif. Revenez à l'étape Classe.",
    ),
  );
  final backgroundOption = backgroundCatalog.backgrounds.firstWhere(
    (option) => option.id == draft.backgroundId,
    orElse: () => throw const CharacterCreationFailure(
      "Historique introuvable pour le récapitulatif. Revenez à l'étape "
      'Historique.',
    ),
  );

  final spellCatalog = await ref.watch(
    creationSpellCatalogProvider(
      classId: classOption.id,
      subclassId: draft.subclassId,
    ).future,
  );

  // Nom de la sous-classe : lecture best-effort (hors-ligne sans cache, le
  // récapitulatif ne doit pas échouer) ; l'écran affiche un repli si `null`.
  String? subclassName;
  if (draft.subclassId != null) {
    try {
      final subclassCatalog = await ref.watch(
        subclassChoiceCatalogProvider.future,
      );
      subclassName = subclassCatalog.nameOf(
        classId: classOption.id,
        subclassId: draft.subclassId!,
      );
    } catch (_) {
      subclassName = null;
    }
  }

  // Itérations du Groupe A (ticket Project #7 PR 5/6) — lecture best-effort
  // (même rationale que [subclassName] : jamais bloquant pour le
  // récapitulatif).
  var classFeatureLoopItems = const <ClassFeatureLoopItem>[];
  try {
    final anyLevelSubclassCatalog = await ref.watch(
      multiclassSubclassChoiceCatalogProvider.future,
    );
    classFeatureLoopItems = ClassFeatureChoiceLoopPlanner.plan(
      draft: draft,
      classCatalog: classCatalog,
      anyLevelSubclassCatalog: anyLevelSubclassCatalog,
    );
  } catch (_) {
    classFeatureLoopItems = const <ClassFeatureLoopItem>[];
  }

  return (
    raceCatalog: raceCatalog,
    classOption: classOption,
    backgroundOption: backgroundOption,
    skillCatalog: skillCatalog,
    toolCatalog: toolCatalog,
    languageCatalog: languageCatalog,
    spellCatalog: spellCatalog,
    itemCatalog: itemCatalog,
    classCatalog: classCatalog,
    feats: feats,
    subclassName: subclassName,
    classFeatureLoopItems: classFeatureLoopItems,
  );
}

Duration? _noRetry(int retryCount, Object error) => null;
