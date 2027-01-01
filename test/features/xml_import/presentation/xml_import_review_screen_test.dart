// Tests de widget de l'écran de vérification de l'import XML aidedd.org
// (`XmlImportReviewScreen`) — mêmes principes que
// `character_creation/presentation/summary_step_screen_test.dart` : dépôts
// factices injectés via `overrideWithValue`/`ProviderContainer`, aucun appel
// réseau réel. Couvre les 4 états critiques demandés par la consigne
// d'origine de la tâche : chargement, happy path (0 alerte), alertes
// multiples, erreur (XML invalide).

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/selectable_option_tile.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/core/widgets/snack_bar_aware_scaffold_messenger.dart';
import 'package:personnages/core/widgets/system_bars.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/alignment_option.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_failure.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_option.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_option.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/features/characters/domain/inventory_catalog_item.dart';
import 'package:personnages/features/characters/domain/level_up_apply_result.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_elemental_discipline_option.dart';
import 'package:personnages/features/characters/domain/level_up_maneuver_option.dart';
import 'package:personnages/features/characters/domain/level_up_arcane_shot_option.dart';
import 'package:personnages/features/characters/domain/level_up_infusion_option.dart';
import 'package:personnages/features/characters/domain/level_up_infusion_swap.dart';
import 'package:personnages/features/characters/domain/level_up_metamagic_option.dart';
import 'package:personnages/features/characters/domain/level_up_metamagic_swap.dart';
import 'package:personnages/features/characters/domain/level_up_draconic_ancestry_option.dart';
import 'package:personnages/features/characters/domain/level_up_rune_option.dart';
import 'package:personnages/features/characters/domain/level_up_choice_selection.dart';
import 'package:personnages/features/characters/domain/level_up_level_data.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/reward_item_draft.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/xml_import/data/xml_import_placeholder_catalog_repository.dart';
import 'package:personnages/features/xml_import/data/xml_import_repository.dart';
import 'package:personnages/features/xml_import/domain/xml_import_save_data.dart';
import 'package:personnages/features/xml_import/presentation/providers/xml_import_providers.dart';
import 'package:personnages/features/xml_import/presentation/xml_import_review_screen.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../core/widgets/display_scale_helpers.dart';
import '../../../support/phone_window_checks.dart';
import '../../../support/sheet_button_finders.dart';
import '../../../support/system_bar_checks.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async => const [];

  @override
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) async => const [];

  @override
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog() async =>
      const [];

  RaceCatalog raceCatalogToReturn = const RaceCatalog(races: [], subraces: []);
  ClassCatalog classCatalogToReturn = const ClassCatalog(classes: []);
  BackgroundCatalog backgroundCatalogToReturn = const BackgroundCatalog(
    backgrounds: [],
  );
  ToolCatalog toolCatalogToReturn = const ToolCatalog(tools: []);
  LanguageCatalog languageCatalogToReturn = const LanguageCatalog(
    languages: [],
  );
  SpellCatalog spellCatalogToReturn = const SpellCatalog(spells: []);
  ItemCatalog itemCatalogToReturn = const ItemCatalog(items: []);
  SkillCatalog skillCatalogToReturn = const SkillCatalog(skills: []);
  AlignmentCatalog alignmentCatalogToReturn = const AlignmentCatalog(
    alignments: [],
  );
  SubclassCatalog subclassCatalogToReturn = const SubclassCatalog(
    subclasses: [],
  );

  /// Retarde artificiellement `fetchRaceCatalog` (premier appel du
  /// contrôleur) pour figer l'écran en état "Chargement" le temps du test.
  Completer<RaceCatalog>? raceCatalogCompleter;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async {
    if (raceCatalogCompleter != null) return raceCatalogCompleter!.future;
    return raceCatalogToReturn;
  }

  @override
  Future<ClassCatalog> fetchClassCatalog() async => classCatalogToReturn;

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() async =>
      backgroundCatalogToReturn;

  @override
  Future<ToolCatalog> fetchToolCatalog() async => toolCatalogToReturn;

  @override
  Future<LanguageCatalog> fetchLanguageCatalog() async =>
      languageCatalogToReturn;

  @override
  Future<SpellCatalog> fetchSpellCatalog({required int classId}) async =>
      spellCatalogToReturn;

  @override
  Future<ItemCatalog> fetchItemCatalog() async => itemCatalogToReturn;

  @override
  Future<SkillCatalog> fetchSkillCatalog() async => skillCatalogToReturn;

  @override
  Future<AlignmentCatalog> fetchAlignmentCatalog() async =>
      alignmentCatalogToReturn;

  @override
  Future<SubclassCatalog> fetchSubclassCatalog() async =>
      subclassCatalogToReturn;

  @override
  Future<String> createCharacter({
    required dynamic draft,
    required String characterName,
    required RaceCatalog raceCatalog,
    required ClassOption classOption,
    required BackgroundOption backgroundOption,
    required SkillCatalog skillCatalog,
    required ToolCatalog toolCatalog,
    required LanguageCatalog languageCatalog,
    required SpellCatalog spellCatalog,
    required ItemCatalog itemCatalog,
    ClassCatalog classCatalog = const ClassCatalog(classes: []),
  }) {
    throw UnimplementedError();
  }
}

class _FakeXmlImportRepository implements XmlImportRepository {
  int saveCallCount = 0;
  XmlImportSaveData? capturedData;
  String? capturedCharacterName;
  Object? errorToThrow;

  @override
  Future<String> saveImportedCharacter({
    required XmlImportSaveData data,
    required String characterName,
  }) async {
    saveCallCount++;
    capturedData = data;
    capturedCharacterName = characterName;
    if (errorToThrow != null) throw errorToThrow!;
    return 'new-character-id';
  }
}

class _FakePlaceholderCatalogRepository
    implements XmlImportPlaceholderCatalogRepository {
  Object? errorToThrow;

  /// Nombre d'appels réellement effectués à [findOrCreateRace] — utilisé par
  /// le test de garde de ré-entrance (double-tap rapide sur "Garder comme
  /// élément personnalisé") pour vérifier qu'un seul appel concurrent part
  /// bien vers le dépôt, malgré plusieurs déclenchements côté UI.
  int findOrCreateRaceCallCount = 0;

  /// Non `null` = `findOrCreateRace` reste en attente de ce `Completer`
  /// plutôt que de résoudre immédiatement — permet au test de figer l'appel
  /// "en vol" le temps de simuler un second déclenchement concurrent avant
  /// de laisser le premier appel se terminer.
  Completer<RaceOption>? findOrCreateRaceCompleter;

  @override
  Future<RaceOption> findOrCreateRace(String rawName) async {
    findOrCreateRaceCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
    if (findOrCreateRaceCompleter != null) {
      return findOrCreateRaceCompleter!.future;
    }
    return RaceOption(
      id: 901,
      name: rawName,
      abilityBonuses: const {},
      traits: const [],
      source: '',
      isIncomplete: true,
    );
  }

  @override
  Future<BackgroundOption> findOrCreateBackground(String rawName) async {
    if (errorToThrow != null) throw errorToThrow!;
    return BackgroundOption(
      id: 902,
      name: rawName,
      skillProficiencies: const [],
      featureName: '',
      featureDescription: '',
      isIncomplete: true,
    );
  }

  @override
  Future<SpellOption> findOrCreateSpell(String rawName) async {
    if (errorToThrow != null) throw errorToThrow!;
    return SpellOption(
      id: 903,
      name: rawName,
      level: 0,
      school: '',
      castingTime: '',
      isIncomplete: true,
    );
  }
}

class _FakeCharacterRepository implements CharacterRepository {
  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setDead({
    required String characterId,
    required bool isDead,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setArchived({
    required String characterId,
    required bool isArchived,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> deleteCharacter({required String characterId}) =>
      throw UnimplementedError();

  @override
  Future<WriteOutcome> setInspiration({
    required String characterId,
    required bool inspiration,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> setArmorClassBonus({
    required String characterId,
    required int bonus,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> setActiveWeaponSlot({
    required String characterId,
    required WeaponSlot slot,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> setSpellPrepared({
    required String characterId,
    required int spellId,
    required bool prepared,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> updateHp({
    required String characterId,
    required int currentHp,
    required int temporaryHp,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<String> uploadPortrait({
    required String characterId,
    required Uint8List bytes,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> removePortrait({
    required String characterId,
    required String portraitUrl,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> addGalleryPhoto({
    required String characterId,
    required Uint8List bytes,
  }) => throw UnimplementedError();

  @override
  Future<void> removeGalleryPhoto({
    required String characterId,
    required String photoId,
    required String url,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> addJournalEntry({
    required String characterId,
    required String body,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> updateJournalEntry({
    required String characterId,
    required String entryId,
    required String body,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> removeJournalEntry({
    required String characterId,
    required String entryId,
  }) => throw UnimplementedError();

  @override
  Future<LevelUpLevelData> fetchLevelUpLevelData({
    required Object classId,
    required int targetLevel,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<LevelUpFeatOption>> fetchAvailableFeats({
    required String characterId,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpInvocationOption>> fetchAvailableInvocations({
    required String characterId,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpElementalDisciplineOption>>
  fetchAvailableElementalDisciplines({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpManeuverOption>> fetchAvailableManeuvers({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpArcaneShotOption>> fetchAvailableArcaneShots({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpRuneOption>> fetchAvailableRunes({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpInfusionOption>> fetchAvailableInfusions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  }) async => throw UnimplementedError();

  @override
  Future<List<String>> fetchKnownInfusionNames({
    required String characterId,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpMetamagicOption>> fetchAvailableMetamagicOptions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  }) async => throw UnimplementedError();

  @override
  Future<List<String>> fetchKnownMetamagicNames({
    required String characterId,
    required Object classId,
  }) async => throw UnimplementedError();

  @override
  Future<List<LevelUpDraconicAncestryOption>>
  fetchAvailableDraconicAncestryOptions({required Object subclassId}) async =>
      throw UnimplementedError();

  @override
  Future<LevelUpApplyResult> applyLevelUp({
    required String characterId,
    required Object classId,
    required String className,
    required bool isMulticlassing,
    required int hpRolled,
    required String hpMethod,
    required int hpGain,
    LevelUpChoiceSelection? choice,
    List<int> initialSpellIds = const [],
    List<int> invocationIds = const [],
    List<String> elementalDisciplineNames = const [],
    List<String> maneuverNames = const [],
    List<String> arcaneShotNames = const [],
    List<String> runeNames = const [],
    List<String> infusionNames = const [],
    LevelUpInfusionSwap? infusionSwap,
    List<String> metamagicNames = const [],
    LevelUpMetamagicSwap? metamagicSwap,
    List<int> expertiseSkillIds = const [],
    bool expertiseThievesToolsSubstitution = false,
    String? draconicAncestryDamageType,
    List<int> racialInnateSpellIds = const [],
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> leaveStory({required String characterCampaignId}) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> updateStoryFields({
    required String characterId,
    String? appearanceText,
    String? traitsText,
    String? idealsText,
    String? bondsText,
    String? flawsText,
    String? backstoryText,
    String? alliesText,
    String? featuresText,
    String? treasureText,
  }) => throw UnimplementedError();

  @override
  Future<void> setCharacterInfusedItem({
    required String characterId,
    required String characterClassOptionId,
    String? inventoryId,
    bool? replicaRequiresAttunement,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> useInventoryItem({
    required String characterId,
    required String inventoryId,
    required int newQuantity,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setInventoryItemEquipped({
    required String characterId,
    required String inventoryId,
    required bool equipped,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> equipWeaponToSlot({
    required String characterId,
    required String inventoryId,
    required WeaponSlot slot,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setInventoryItemPriceOverride({
    required String characterId,
    required String inventoryId,
    required num? amount,
    required CurrencyKind? currency,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> removeInventoryItem({
    required String characterId,
    required String inventoryId,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> adjustCurrency({
    required String characterId,
    required CurrencyKind currency,
    required int newAmount,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> addInventoryItem({
    required String characterId,
    required int itemId,
    required int quantity,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> addCustomInventoryItem({
    required String characterId,
    required String customName,
    required int quantity,
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
    CustomItemEnrichment? enrichment,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> updateCustomInventoryItem({
    required String characterId,
    required String inventoryId,
    required String customName,
    required CustomItemEnrichment enrichment,
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> addReward({
    required String characterId,
    required Map<CurrencyKind, int> newCurrencyTotals,
    required List<RewardItemDraft> items,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setInnateSpellUsesSpent({
    required String characterId,
    required int spellId,
    required int usesSpent,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> useClassFeature({
    required String characterId,
    required int classFeatureId,
    required int usesRemaining,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> useRacialTrait({
    required String characterId,
    required int raceTraitLimitedUseId,
    required int usesRemaining,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> investMagicalTinkeringProperty({
    required String characterId,
    required String inventoryItemId,
    required DateTime createdAt,
    String? removedInventoryItemId,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> useFeat({
    required String characterId,
    required int featId,
    required int usesRemaining,
  }) {
    throw UnimplementedError();
  }
}

const _elfe = RaceOption(
  id: 1,
  name: 'Elfe',
  abilityBonuses: {},
  traits: [],
  source: '',
);
const _magicien = ClassOption(
  id: 2,
  name: 'Magicien',
  description: '',
  hitDie: 6,
);
const _sage = BackgroundOption(
  id: 3,
  name: 'Sage',
  skillProficiencies: [],
  featureName: '',
  featureDescription: '',
);
const _neutre = AlignmentOption(id: 4, name: 'Neutre');

/// Export minimal mais valide (`<builder><character>` avec les 4 champs
/// requis par `XmlCharacterImportParser.parse`) — race/classe/historique
/// correspondent aux catalogues factices ci-dessus, armure/bouclier/
/// alignement/sexe portent des identifiants valides ("état vide" légitime ou
/// milieu de table), aucun objet/compétence/sort : aucun champ ne devrait
/// ressortir `unrecognized`.
const _cleanXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<builder>
<character>
<name>Test Héros</name>
<race>Elfe</race>
<class>Magicien</class>
<background>Sage</background>
<level>1</level>
<str>10</str><dex>10</dex><con>10</con><int>10</int><wis>10</wis><cha>10</cha>
<armor>0</armor>
<shield>0</shield>
<alignment>4</alignment>
<sexe>0</sexe>
<gp>0</gp><pp>0</pp><ep>0</ep><sp>0</sp><cp>0</cp>
</character>
</builder>
''';

/// Même base que [_cleanXml], mais avec un alignement à un identifiant hors
/// table (`AideddReferenceTables.alignments` ne va que de 0 à 8) et deux
/// objets d'inventaire à des identifiants inconnus de
/// `AideddReferenceTables.items` — déclenche à la fois une alerte simple
/// (Alignement) et une alerte consolidée (Objets, 2 éléments). Race/classe
/// restent reconnues à dessein : ces alertes-ci ne doivent jamais bloquer
/// "Valider le personnage" (voir [_raceAndClassUnresolvedXml] pour le seul
/// cas qui bloque réellement, race/classe).
const _multipleAlertsXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<builder>
<character>
<name>Test Héros</name>
<race>Elfe</race>
<class>Magicien</class>
<background>Sage</background>
<level>1</level>
<str>10</str><dex>10</dex><con>10</con><int>10</int><wis>10</wis><cha>10</cha>
<armor>0</armor>
<shield>0</shield>
<alignment>99</alignment>
<sexe>0</sexe>
<item>9001,9002</item>
<itemQ>1,1</itemQ>
<gp>0</gp><pp>0</pp><ep>0</ep><sp>0</sp><cp>0</cp>
</character>
</builder>
''';

/// Même base que [_cleanXml], mais avec une race ET une classe homebrew (non
/// cataloguées) — seul cas qui doit réellement bloquer "Valider le
/// personnage" (voir la doc de
/// `_XmlImportReviewScreenState._handleValidate`).
const _raceAndClassUnresolvedXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<builder>
<character>
<name>Test Héros</name>
<race>Race Maison Inventée</race>
<class>Classe Maison Inventée</class>
<background>Sage</background>
<level>1</level>
<str>10</str><dex>10</dex><con>10</con><int>10</int><wis>10</wis><cha>10</cha>
<armor>0</armor>
<shield>0</shield>
<alignment>4</alignment>
<sexe>0</sexe>
<gp>0</gp><pp>0</pp><ep>0</ep><sp>0</sp><cp>0</cp>
</character>
</builder>
''';

/// Même base que [_cleanXml], mais avec un paquetage de départ (`pack`, id
/// 22 = "Pack (a) d'occultiste", table complète depuis l'increment 1), un
/// style de combat (`styleCombat1`), une invocation connue et une
/// augmentation de caractéristique (`aug_carac0`) — aucun de ces champs n'a
/// de catalogue/table de correspondance fiable (voir la doc de classe de
/// `_buildUnhandledInfoMessage`), ils ne doivent donc jamais compter comme
/// "à corriger" ni disparaître silencieusement. Pas de `<classPath>` ici
/// (contrairement à une version antérieure de cette fixture) : la
/// sous-classe a désormais son propre câblage (voir
/// [_lifeDomainSubclass]/[_magicienSubclassXml] plus bas), elle ne fait plus
/// partie du lot "non importé automatiquement".
const _packAndUnhandledFieldsXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<builder>
<character>
<name>Test Héros</name>
<race>Elfe</race>
<class>Magicien</class>
<background>Sage</background>
<level>1</level>
<str>10</str><dex>10</dex><con>10</con><int>10</int><wis>10</wis><cha>10</cha>
<lvl lvl="1"><hp_brut>6</hp_brut><aug_carac0>5</aug_carac0><aug_carac1>-1</aug_carac1><aug_carac2>-1</aug_carac2></lvl>
<armor>0</armor>
<shield>0</shield>
<alignment>4</alignment>
<sexe>0</sexe>
<pack>22</pack>
<styleCombat1>11</styleCombat1>
<knownInvocation>Armure d'ombres</knownInvocation>
<gp>0</gp><pp>0</pp><ep>0</ep><sp>0</sp><cp>0</cp>
</character>
</builder>
''';

/// Sous-classe du Magicien (`class_id` = `_magicien.id`) pour les deux tests
/// dédiés à l'affichage/correction de "Sous-classe" ci-dessous.
const _evocation = SubclassOption(
  id: 40,
  name: 'École d\'évocation',
  classId: 2,
);

/// Même base que [_cleanXml], avec `<classPath>` reconnu contre
/// [_evocation] (câblée dans `fakeCharacterCreationRepository
/// .subclassCatalogToReturn`, voir le test qui l'utilise).
const _recognizedSubclassXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<builder>
<character>
<name>Test Héros</name>
<race>Elfe</race>
<class>Magicien</class>
<classPath>École d'évocation</classPath>
<background>Sage</background>
<level>1</level>
<str>10</str><dex>10</dex><con>10</con><int>10</int><wis>10</wis><cha>10</cha>
<armor>0</armor>
<shield>0</shield>
<alignment>4</alignment>
<sexe>0</sexe>
<gp>0</gp><pp>0</pp><ep>0</ep><sp>0</sp><cp>0</cp>
</character>
</builder>
''';

/// Même base que [_recognizedSubclassXml], mais avec une sous-classe sans
/// correspondance dans le catalogue complet `subclasses` (faute de frappe,
/// ou simplement absente du catalogue factice de ce test).
const _unrecognizedSubclassXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<builder>
<character>
<name>Test Héros</name>
<race>Elfe</race>
<class>Magicien</class>
<classPath>Voie Maison</classPath>
<background>Sage</background>
<level>1</level>
<str>10</str><dex>10</dex><con>10</con><int>10</int><wis>10</wis><cha>10</cha>
<armor>0</armor>
<shield>0</shield>
<alignment>4</alignment>
<sexe>0</sexe>
<gp>0</gp><pp>0</pp><ep>0</ep><sp>0</sp><cp>0</cp>
</character>
</builder>
''';

const _invalidXml = 'ceci n\'est pas du XML';

void main() {
  late _FakeCharacterCreationRepository fakeCharacterCreationRepository;
  late _FakeXmlImportRepository fakeXmlImportRepository;
  late _FakePlaceholderCatalogRepository fakePlaceholderCatalogRepository;
  late ProviderContainer container;

  setUp(() {
    fakeCharacterCreationRepository = _FakeCharacterCreationRepository()
      ..raceCatalogToReturn = const RaceCatalog(races: [_elfe], subraces: [])
      ..classCatalogToReturn = const ClassCatalog(classes: [_magicien])
      ..backgroundCatalogToReturn = const BackgroundCatalog(
        backgrounds: [_sage],
      )
      ..alignmentCatalogToReturn = const AlignmentCatalog(
        alignments: [_neutre],
      );
    fakeXmlImportRepository = _FakeXmlImportRepository();
    fakePlaceholderCatalogRepository = _FakePlaceholderCatalogRepository();
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(
          fakeCharacterCreationRepository,
        ),
        xmlImportRepositoryProvider.overrideWithValue(fakeXmlImportRepository),
        xmlImportPlaceholderCatalogRepositoryProvider.overrideWithValue(
          fakePlaceholderCatalogRepository,
        ),
        characterRepositoryProvider.overrideWithValue(
          _FakeCharacterRepository(),
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  // Surface de test agrandie en hauteur — même rationale que
  // `summary_step_screen_test.dart` : cet écran affiche potentiellement plus
  // de 20 cartes (résumé + alertes), une `ListView` ne construit que les
  // éléments visibles dans le banc de test par défaut (~600 logiques).
  void growTestViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildTestWidget({
    required String xmlSource,
    String fileName = 'test.xml',
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light,
        builder: (_, child) => SnackBarAwareScaffoldMessenger(child: child!),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/import',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) =>
                  const Scaffold(body: Center(child: Text('Liste'))),
            ),
            GoRoute(
              path: '/import',
              builder: (context, state) => XmlImportReviewScreen(
                fileName: fileName,
                xmlSource: xmlSource,
              ),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets(
    'état "Chargement" : spinner foncé, sous-titre "Analyse en cours"',
    (WidgetTester tester) async {
      fakeCharacterCreationRepository.raceCatalogCompleter = Completer();

      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget(xmlSource: _cleanXml));
      await tester.pump();

      expect(
        find.textContaining('Analyse de test.xml en cours'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('VALIDER LE PERSONNAGE'), findsNothing);
    },
  );

  testWidgets(
    'happy path (0 alerte) : toutes les cartes en lecture seule, texte '
    'positif, "VALIDER LE PERSONNAGE" toujours actif',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget(xmlSource: _cleanXml));
      await tester.pumpAndSettle();

      expect(
        find.text('Tous les champs ont été reconnus automatiquement.'),
        findsOneWidget,
      );
      expect(find.text('Elfe'), findsOneWidget);
      expect(find.text('Magicien'), findsOneWidget);
      expect(find.text('Sage'), findsOneWidget);

      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.onPressed, isNotNull);
    },
  );

  testWidgets(
    'tap "VALIDER LE PERSONNAGE" (0 alerte) : sauvegarde directe, pas de '
    'dialogue de confirmation',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget(xmlSource: _cleanXml));
      await tester.pumpAndSettle();

      await tester.tap(find.text('VALIDER LE PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(fakeXmlImportRepository.saveCallCount, 1);
      expect(fakeXmlImportRepository.capturedCharacterName, 'Test Héros');
      expect(find.text('CHAMPS NON RÉSOLUS'), findsNothing);
    },
  );

  testWidgets(
    'échec de sauvegarde : message d\'erreur affiché, le bouton redevient '
    'actif (pas de spinner figé)',
    (WidgetTester tester) async {
      fakeXmlImportRepository.errorToThrow = const CharacterCreationFailure(
        'Erreur simulée de sauvegarde.',
      );

      await tester.pumpWidget(buildTestWidget(xmlSource: _cleanXml));
      await tester.pumpAndSettle();

      await tester.tap(find.text('VALIDER LE PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(fakeXmlImportRepository.saveCallCount, 1);
      expect(find.text('Erreur simulée de sauvegarde.'), findsOneWidget);

      // Le bouton est repassé à l'état actif (pas `isLoading`) : son
      // libellé redevient visible et son `onPressed` n'est plus `null`.
      expect(find.text('VALIDER LE PERSONNAGE'), findsOneWidget);
      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.isLoading, isFalse);
      expect(button.onPressed, isNotNull);

      // Un nouveau tap, une fois l'erreur levée côté dépôt, doit pouvoir
      // aboutir normalement (le bouton n'est pas resté verrouillé par
      // l'échec précédent).
      fakeXmlImportRepository.errorToThrow = null;
      await tester.tap(find.text('VALIDER LE PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(fakeXmlImportRepository.saveCallCount, 2);
    },
  );

  testWidgets('alertes multiples : carte d\'alerte simple (Alignement) + carte '
      'consolidée (Objets, 2 éléments), texte de statut compte les champs '
      'individuels', (WidgetTester tester) async {
    growTestViewport(tester);
    await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '3 champs nécessitent une correction manuelle avant '
        'validation',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Alignement non reconnu'), findsOneWidget);
    expect(
      find.text('2 éléments non catalogués — à corriger manuellement.'),
      findsOneWidget,
    );
  });

  testWidgets('carte d\'alerte : icône d\'avertissement seule à droite, pas de '
      'chevron (correctif de conformité visuelle direction-artistique du '
      '13/09, maquette qui ne montre pas d\'affordance chevron)', (
    WidgetTester tester,
  ) async {
    growTestViewport(tester);
    await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.byIcon(Icons.warning_amber_rounded), findsWidgets);

    final iconCenter = tester.getCenter(
      find.byIcon(Icons.warning_amber_rounded).first,
    );
    final titleCenter = tester.getCenter(
      find.textContaining('Alignement non reconnu'),
    );
    expect(iconCenter.dx, greaterThan(titleCenter.dx));
  });

  testWidgets(
    'tap "VALIDER LE PERSONNAGE" (≥1 alerte) : ouvre le dialogue "CHAMPS NON '
    'RÉSOLUS" avant toute sauvegarde',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
      await tester.pumpAndSettle();

      await tester.tap(find.text('VALIDER LE PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(find.text('CHAMPS NON RÉSOLUS'), findsOneWidget);
      expect(fakeXmlImportRepository.saveCallCount, 0);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(fakeXmlImportRepository.saveCallCount, 1);
    },
  );

  testWidgets('dialogue "CHAMPS NON RÉSOLUS" : "RETOURNER CORRIGER" annule la '
      'sauvegarde', (WidgetTester tester) async {
    growTestViewport(tester);
    await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
    await tester.pumpAndSettle();

    await tester.tap(find.text('VALIDER LE PERSONNAGE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RETOURNER CORRIGER'));
    await tester.pumpAndSettle();

    expect(find.text('CHAMPS NON RÉSOLUS'), findsNothing);
    expect(fakeXmlImportRepository.saveCallCount, 0);
  });

  // Ticket Project #7 #417 : le dialogue passe par `SheetFooter`. CONTINUER est à
  // droite, ou au-dessus quand la grande police coupait « RETOURNER » en plein
  // mot (régression du #415).
  Future<void> openUnresolvedDialog(
    WidgetTester tester, {
    required Size size,
    required double scale,
  }) async {
    // Repart d'un écran neuf, dialogue précédent fermé.
    await tester.pumpWidget(const SizedBox.shrink());
    await useScaledView(
      tester,
      scale: scale,
      width: size.width,
      height: size.height,
    );
    usePhoneMargins(tester);
    await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
    await tester.pumpAndSettle();
    final submit = find.text('VALIDER LE PERSONNAGE');
    await tester.dragUntilVisible(
      submit,
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('CHAMPS NON RÉSOLUS'), findsOneWidget);
  }

  Future<(Rect, Rect)> dialogButtons(
    WidgetTester tester, {
    required Size size,
    required double scale,
  }) async {
    await openUnresolvedDialog(tester, size: size, scale: scale);
    for (final label in ['RETOURNER CORRIGER', 'CONTINUER']) {
      expectNoSplitWord(
        tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        ),
      );
    }
    return (
      tester.getRect(secondarySheetButton('RETOURNER CORRIGER')),
      tester.getRect(primarySheetButton('CONTINUER')),
    );
  }

  testWidgets(
    'dialogue "CHAMPS NON RÉSOLUS" à 360 dp : en rangée, même hauteur, '
    'CONTINUER à droite',
    (WidgetTester tester) async {
      final (back, next) = await dialogButtons(
        tester,
        size: const Size(360, 640),
        scale: 1,
      );
      expect(next.left - back.right, moreOrLessEquals(10));
      expect(next.top, back.top);
      expect(next.size, back.size);
    },
  );

  testWidgets(
    'dialogue "CHAMPS NON RÉSOLUS" à 320 dp et ×2,0 : empilé, CONTINUER '
    'au-dessus',
    (WidgetTester tester) async {
      final (back, next) = await dialogButtons(
        tester,
        size: const Size(320, 568),
        scale: 2,
      );
      expect(back.top - next.bottom, moreOrLessEquals(10));
      expect(next.width, back.width);
    },
  );

  for (final size in phoneSizes) {
    testWidgets('dialogue "CHAMPS NON RÉSOLUS" sur '
        '${size.width.toInt()}x${size.height.toInt()}, de ×1 à ×3 : pied fixe, '
        'les deux boutons répondent', (WidgetTester tester) async {
      for (final scale in [1.0, 1.5, 2.0, 3.0]) {
        await openUnresolvedDialog(tester, size: size, scale: scale);
        expect(tester.takeException(), isNull, reason: '×$scale');
        final pinned = await expectFooterReachable(tester, [
          primarySheetButton('CONTINUER'),
          secondarySheetButton('RETOURNER CORRIGER'),
        ], reason: '×$scale');
        expect(pinned, isTrue, reason: '×$scale');
      }
    });
  }

  testWidgets(
    'race et classe non reconnues : tap "VALIDER LE PERSONNAGE" bloque '
    'directement (message, pas de dialogue), aucune sauvegarde tentée',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _raceAndClassUnresolvedXml),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('VALIDER LE PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(find.text('CHAMPS NON RÉSOLUS'), findsNothing);
      expect(fakeXmlImportRepository.saveCallCount, 0);
      expect(
        find.text(
          'Corrigez d\'abord la race et la classe avant d\'enregistrer ce '
          'personnage.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'pack affiché en carte lecture seule ; style de combat/invocation/ASI '
    'listés dans une carte informative neutre, jamais silencieusement '
    'perdus, jamais comptés comme "à corriger"',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _packAndUnhandledFieldsXml),
      );
      await tester.pumpAndSettle();

      // Aucun de ces champs n'est compté comme "à corriger" (aucune table
      // fiable, voir la doc de `XmlImportAlertSummary.countUnresolved`) :
      // le texte de statut positif reste affiché malgré leur présence.
      expect(
        find.text('Tous les champs ont été reconnus automatiquement.'),
        findsOneWidget,
      );

      // Paquetage de départ : carte lecture seule, jamais une alerte.
      expect(find.text('Pack (a) d\'occultiste'), findsOneWidget);

      // Carte informative neutre : liste bien les 2 champs réellement
      // présents dans ce fichier (Style de combat, Invocation connue) mais
      // pas "Ennemi juré" (absent de ce fichier précis) ni "Sous-classe"
      // (plus dans ce lot depuis que `subclasses` est câblée, voir les deux
      // tests "Sous-classe" ci-dessous), plus la note ASI séparée.
      expect(
        find.textContaining(
          'Non importé automatiquement dans cette version : Style de '
          'combat, Invocation connue.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Sous-classe'), findsNothing);
      expect(find.textContaining('Ennemi juré'), findsNothing);
      expect(
        find.textContaining('Augmentations de caractéristiques'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'sous-classe reconnue (classPath résolu contre le catalogue complet '
    'subclasses, filtré sur la classe) : carte résumé lecture seule, '
    'compte comme champ reconnu',
    (WidgetTester tester) async {
      fakeCharacterCreationRepository.subclassCatalogToReturn =
          const SubclassCatalog(subclasses: [_evocation]);

      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _recognizedSubclassXml),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Tous les champs ont été reconnus automatiquement.'),
        findsOneWidget,
      );
      expect(find.text('École d\'évocation'), findsOneWidget);
    },
  );

  testWidgets('sous-classe non reconnue (classPath sans correspondance dans le '
      'catalogue) : carte d\'alerte "Sous-classe", comptée comme "à '
      'corriger", corrigible via la bottom sheet', (WidgetTester tester) async {
    fakeCharacterCreationRepository.subclassCatalogToReturn =
        const SubclassCatalog(subclasses: [_evocation]);

    growTestViewport(tester);
    await tester.pumpWidget(
      buildTestWidget(xmlSource: _unrecognizedSubclassXml),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('1 champ nécessite une correction manuelle avant validation'),
      findsOneWidget,
    );
    expect(
      find.text('Sous-classe non reconnu(e) : "Voie Maison"'),
      findsOneWidget,
    );

    await tester.tap(find.text('Sous-classe non reconnu(e) : "Voie Maison"'));
    await tester.pumpAndSettle();
    expect(find.text('CORRIGER : SOUS-CLASSE'), findsOneWidget);

    await tester.tap(find.text('École d\'évocation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRMER'));
    await tester.pumpAndSettle();

    expect(
      find.text('Tous les champs ont été reconnus automatiquement.'),
      findsOneWidget,
    );
    expect(find.text('École d\'évocation'), findsOneWidget);
  });

  testWidgets(
    'état "Erreur" (XML invalide) : bandeau "IMPORT XML" sans sous-titre, '
    'titre "Fichier illisible", encart nommant le fichier, bouton primaire '
    '"CHOISIR UN AUTRE FICHIER" et lien "Annuler" séparé, pas de liste de '
    'cartes',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget(xmlSource: _invalidXml));
      await tester.pumpAndSettle();

      expect(find.text('IMPORT XML'), findsOneWidget);
      expect(find.text('Fichier illisible'), findsOneWidget);
      expect(
        find.text('Ce fichier ne semble pas être un export aidedd.org valide.'),
        findsOneWidget,
      );
      expect(find.text('test.xml'), findsOneWidget);
      expect(find.text('CHOISIR UN AUTRE FICHIER'), findsOneWidget);
      expect(find.byType(PrimaryButton), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    },
  );

  testWidgets(
    'état "Erreur" (XML invalide) : "Annuler" et "CHOISIR UN AUTRE FICHIER" '
    'sont câblés au même comportement de retour (pas de sélecteur de '
    'fichier dédié à cet écran, voir la doc de `_InvalidFileErrorState` — '
    "les deux actions n'ont donc rien pour les distinguer aujourd'hui)",
    (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget(xmlSource: _invalidXml));
      await tester.pumpAndSettle();

      final primaryButton = tester.widget<PrimaryButton>(
        find.byType(PrimaryButton),
      );
      final cancelButton = tester.widget<TextButton>(find.byType(TextButton));

      expect(primaryButton.onPressed, equals(cancelButton.onPressed));
    },
  );

  testWidgets(
    '"Garder comme élément personnalisé" sur Race non reconnue : crée une '
    'nouvelle entrée placeholder, la carte devient une carte de résumé avec '
    'le badge "Donnée incomplète", l\'alerte disparaît',
    (WidgetTester tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _raceAndClassUnresolvedXml),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Race non reconnu'), findsOneWidget);

      await tester.tap(find.textContaining('Race non reconnu'));
      await tester.pumpAndSettle();
      expect(find.text('CORRIGER : RACE'), findsOneWidget);

      await tester.tap(find.text('Garder comme élément personnalisé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      // L'alerte a disparu, remplacée par une carte de résumé portant le
      // nom brut du XML et le badge "Donnée incomplète".
      expect(find.textContaining('Race non reconnu'), findsNothing);
      expect(find.text('Race Maison Inventée'), findsOneWidget);
      expect(find.text('Donnée incomplète'), findsOneWidget);
    },
  );

  testWidgets(
    '"Garder comme élément personnalisé" sur Race non reconnue : échec '
    'réseau -> SnackBar d\'erreur, le champ reste non résolu (alerte '
    'toujours affichée)',
    (WidgetTester tester) async {
      fakePlaceholderCatalogRepository.errorToThrow = Exception(
        'Erreur réseau simulée.',
      );

      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _raceAndClassUnresolvedXml),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Race non reconnu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Garder comme élément personnalisé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      expect(
        find.text("Impossible d'enregistrer cet élément. Réessayez."),
        findsOneWidget,
      );
      // Le champ reste non résolu : l'alerte "Race" est toujours affichée.
      expect(find.textContaining('Race non reconnu'), findsOneWidget);
      expect(find.text('Donnée incomplète'), findsNothing);
    },
  );

  testWidgets(
    'double-tap rapide sur "Garder comme élément personnalisé" (Race) : un '
    'seul appel au dépôt, la carte d\'alerte affiche "Enregistrement en '
    'cours..." et cesse d\'être tappable tant que l\'appel n\'est pas résolu '
    '(relecture code-reviewer — évite un doublon dans le catalogue partagé)',
    (WidgetTester tester) async {
      final completer = Completer<RaceOption>();
      fakePlaceholderCatalogRepository.findOrCreateRaceCompleter = completer;

      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _raceAndClassUnresolvedXml),
      );
      await tester.pumpAndSettle();

      // Premier passage : ouvre la bottom sheet, choisit "Garder comme
      // élément personnalisé", confirme — l'appel réseau part mais reste en
      // attente du `Completer` (jamais résolu à ce stade).
      await tester.tap(find.textContaining('Race non reconnu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Garder comme élément personnalisé'));
      await tester.pumpAndSettle();
      // `pump` explicite plutôt que `pumpAndSettle` à partir d'ici : la
      // carte "en cours" affiche un `CircularProgressIndicator` indéterminé
      // (animation perpétuelle tant que le `Completer` n'est pas résolu),
      // sur lequel `pumpAndSettle` ne se termine jamais.
      await tester.tap(find.text('CONFIRMER'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakePlaceholderCatalogRepository.findOrCreateRaceCallCount, 1);
      expect(find.text('Enregistrement en cours...'), findsOneWidget);
      expect(find.textContaining('Race non reconnu'), findsNothing);

      // Second déclenchement pendant que le premier appel est toujours en
      // vol : la carte n'est plus tappable, donc aucune bottom sheet ne
      // s'ouvre et aucun second appel concurrent ne part vers le dépôt.
      await tester.tap(find.text('Enregistrement en cours...'));
      await tester.pump();

      expect(find.text('CORRIGER : RACE'), findsNothing);
      expect(fakePlaceholderCatalogRepository.findOrCreateRaceCallCount, 1);

      // Une fois le premier appel résolu, la carte redevient une carte de
      // résumé normale (le badge confirme que la seule entrée créée est
      // bien celle du premier appel).
      completer.complete(
        RaceOption(
          id: 901,
          name: 'Race Maison Inventée',
          abilityBonuses: const {},
          traits: const [],
          source: '',
          isIncomplete: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Enregistrement en cours...'), findsNothing);
      expect(find.text('Race Maison Inventée'), findsOneWidget);
      expect(find.text('Donnée incomplète'), findsOneWidget);
      expect(fakePlaceholderCatalogRepository.findOrCreateRaceCallCount, 1);
    },
  );

  /// Touche la carte d'alerte [alert], où qu'elle soit dans la page.
  Future<void> openFrom(WidgetTester tester, String alert) async {
    final card = find.textContaining(alert);
    await tester.dragUntilVisible(
      card,
      find.byType(Scrollable).first,
      const Offset(0, -100),
    );
    await Scrollable.ensureVisible(tester.element(card), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  // Plafond de la police pixel (D192, PR 2) : x2,0 et x3,0 sur 320/360 dp,
  // sans débordement, mot coupé ni display sous 11 px (voir
  // `display_scale_helpers.dart`).
  // Ticket Project #7 #417, critères 15 et 20 de la spec (§ 4.3).
  group('fenêtres de correction : boutons V3 pleine largeur', () {
    Future<void> openAlert(
      WidgetTester tester,
      String alert, {
      required double width,
      required double scale,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await useScaledView(tester, scale: scale, width: width, height: 844);
      await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
      await tester.pumpAndSettle();
      await openFrom(tester, alert);
    }

    void expectReadable(WidgetTester tester, Finder button, double width) {
      expect(tester.getSize(button).width, width - 2 * AppSpacing.sheetSide);
      final label = tester.renderObject<RenderParagraph>(
        find.descendant(of: button, matching: find.byType(RichText)),
      );
      expect(label.didExceedMaxLines, isFalse);
      expectNoSplitWord(label);
    }

    for (final width in [390.0, 320.0]) {
      testWidgets('plusieurs objets, écran ${width.toInt()}, de ×1 à ×3', (
        tester,
      ) async {
        for (final scale in [1.0, 1.3, 2.0, 3.0]) {
          await openAlert(tester, 'non catalogués', width: width, scale: scale);
          expect(tester.takeException(), isNull, reason: '×$scale');
          expectReadable(
            tester,
            secondarySheetButton('TOUT GARDER COMME ÉLÉMENTS PERSONNALISÉS'),
            width,
          );
        }
      });

      testWidgets('un seul champ, écran ${width.toInt()}, de ×1 à ×3 : '
          '« Garder… » en tête de la liste, CONFIRMER dans le pied', (
        tester,
      ) async {
        for (final scale in [1.0, 1.3, 2.0, 3.0]) {
          await openAlert(
            tester,
            'Alignement non reconnu',
            width: width,
            scale: scale,
          );
          expect(tester.takeException(), isNull, reason: '×$scale');
          expectReadable(tester, primarySheetButton('CONFIRMER'), width);
          final keep = find.widgetWithText(
            SelectableOptionTile,
            'Garder comme élément personnalisé',
          );
          expect(keep.hitTestable(), findsOneWidget);
          expect(
            tester
                .widgetList<SelectableOptionTile>(
                  find.byType(SelectableOptionTile),
                )
                .first,
            tester.widget(keep),
          );
        }
      });
    }
  });

  // Fenêtres n° 60 et 61 du tableau de #418 ; les autres du lot 4 sont dans
  // `test/features/sheet_app_windows_test.dart`.
  group('fenêtres de correction au cadre V3', () {
    final window = find.byType(SheetWindow);
    final keep = find.widgetWithText(
      SelectableOptionTile,
      'Garder comme élément personnalisé',
    );

    /// Faute de place, la page dessous déborde déjà (hors #418) : seules les
    /// erreurs de la fenêtre comptent.
    void ignorePageOverflow() {
      final previous = FlutterError.onError!;
      FlutterError.onError = (details) {
        final culprit = details.informationCollector
            ?.call()
            .map((node) => node.value)
            .whereType<RenderObject>()
            .firstOrNull;
        final frames = {
          for (final element in window.evaluate()) element.renderObject,
        };
        RenderObject? ancestor = culprit;
        while (ancestor != null && !frames.contains(ancestor)) {
          ancestor = ancestor.parent;
        }
        if (culprit == null || ancestor != null) previous(details);
      };
      addTearDown(() => FlutterError.onError = previous);
    }

    /// Ouvre la fenêtre de [alert] sur chaque téléphone, de ×1 à ×3.
    Future<void> forEachPhone(
      WidgetTester tester,
      String alert,
      Future<void> Function(String reason) check,
    ) async {
      for (final size in phoneSizes) {
        for (final scale in [1.0, 1.5, 3.0]) {
          await tester.pumpWidget(const SizedBox.shrink());
          await useScaledView(
            tester,
            scale: 1,
            width: size.width,
            height: size.height,
          );
          ignorePageOverflow();
          usePhoneMargins(tester);
          await tester.pumpWidget(
            buildTestWidget(xmlSource: _multipleAlertsXml),
          );
          await tester.pumpAndSettle();
          await openFrom(tester, alert);
          // À ×3, la page n'aurait plus la place de montrer la carte à toucher.
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          await tester.pumpAndSettle();
          final reason = '${size.width}x${size.height}, ×$scale';
          expect(tester.takeException(), isNull, reason: reason);
          expect(
            tester.getRect(window).top,
            greaterThanOrEqualTo(24 + SheetWindow.defaultTopGap - 0.01),
            reason: reason,
          );
          await check(reason);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }

    Future<void> expectReachable(
      WidgetTester tester,
      Finder finder,
      String reason,
    ) async {
      // Centré : à ×3 clavier ouvert, une ligne dépasse la hauteur visible.
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await tester.pumpAndSettle();
      expect(finder.hitTestable(), findsOneWidget, reason: reason);
    }

    testWidgets('n° 60 et 61 : titres lus en casse normale', (tester) async {
      final semantics = tester.ensureSemantics();
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget(xmlSource: _multipleAlertsXml));
      await tester.pumpAndSettle();
      for (final (alert, title) in [
        ('non catalogués', 'Corriger : Objets'),
        ('Alignement non reconnu', 'Corriger : Alignement'),
      ]) {
        await openFrom(tester, alert);
        expect(find.text(title.toUpperCase()), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel(title)),
          isSemantics(label: title, isHeader: true),
        );
        await tester.tap(find.byType(SheetRoundButton));
        await tester.pumpAndSettle();
        expect(window, findsNothing);
      }
      semantics.dispose();
    });

    testWidgets('n° 60 : tout atteignable sur de petits téléphones', (
      tester,
    ) async {
      await forEachPhone(tester, 'non catalogués', (reason) async {
        await expectFooterReachable(tester, [
          secondarySheetButton('TOUT GARDER COMME ÉLÉMENTS PERSONNALISÉS'),
        ], reason: reason);
        final correct = find.descendant(
          of: window,
          matching: find.text('Corriger'),
        );
        expect(correct, findsNWidgets(2));
        await expectReachable(tester, correct.last, reason);
      });
    });

    testWidgets('n° 61 : tout atteignable sur de petits téléphones, clavier '
        'fermé puis ouvert, avec et sans résultat', (tester) async {
      await forEachPhone(tester, 'Alignement non reconnu', (reason) async {
        final confirm = [primarySheetButton('CONFIRMER')];
        await expectFooterReachable(tester, confirm, reason: reason);
        await expectReachable(tester, keep, reason);
        // La liste ne construit que ce qui est proche de l'écran.
        final list = find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.text('Neutre'),
          60,
          scrollable: list,
        );
        await expectReachable(tester, find.text('Neutre'), reason);

        final field = find.byType(TextField);
        await tester.ensureVisible(field);
        await openKeyboardOn(tester, field);
        final keyboard = '$reason, clavier ouvert';
        expect(tester.takeException(), isNull, reason: keyboard);
        expectCaretVisible(tester, field, reason: keyboard);
        await expectFooterReachable(tester, confirm, reason: keyboard);

        await tester.enterText(field, 'zzz');
        await tester.pumpAndSettle();
        // La frappe ne ramène pas la liste en haut : à ×3, « Garder… » peut
        // être au-dessus.
        await tester.scrollUntilVisible(keep, -60, scrollable: list);
        await expectReachable(tester, keep, keyboard);
        await tester.scrollUntilVisible(
          find.text('Aucune correspondance trouvée.'),
          60,
          scrollable: list,
        );
        await expectReachable(
          tester,
          find.text('Aucune correspondance trouvée.'),
          keyboard,
        );
      });
    });

    testWidgets('n° 61 : « Garder comme élément personnalisé » se choisit même '
        'sans résultat', (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _raceAndClassUnresolvedXml),
      );
      await tester.pumpAndSettle();
      await openFrom(tester, 'Race non reconnu');
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      expect(find.byType(SelectableOptionTile), findsOneWidget);
      final confirm = primarySheetButton('CONFIRMER');
      expect(tester.widget<SheetButton>(confirm).onPressed, isNull);
      await tester.tap(keep);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(window, findsNothing);
      expect(fakePlaceholderCatalogRepository.findOrCreateRaceCallCount, 1);
      expect(find.text('Donnée incomplète'), findsOneWidget);
    });
  });

  group(
    'grande police : revue d import XML et dialogue des champs non résolus',
    () {
      for (final scale in displayScaleFactors) {
        for (final width in displayScaleWidths) {
          testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
            await openUnresolvedDialog(
              tester,
              // Toute la page construite, pour vérifier aussi ses textes ; le
              // dialogue à hauteur réelle est vérifié plus haut.
              size: Size(width, 3000),
              scale: scale,
            );
            // 8,5 : libellés des boutons V3 du dialogue (décision Q1).
            expect(expectDisplayTextSane(tester, minSize: 8.5), greaterThan(0));
          });
        }
      }
    },
  );

  // Ticket Project #7 #419.
  testWidgets('bord à bord : le bouton au-dessus de la barre de navigation', (
    tester,
  ) async {
    await loadAppFonts();
    useSystemBars(tester, bottom: 24);
    await tester.pumpWidget(
      SystemBars.onLight(child: buildTestWidget(xmlSource: _cleanXml)),
    );
    await settle(tester);
    expect(find.text('VALIDER LE PERSONNAGE'), findsOneWidget);
    await expectSystemBars(tester, icons: woodHeaderIcons);
  });

  // Ticket Project #7 #419 : en très grande police sur un petit écran, le pied
  // défile avec la page et ne réserve plus rien.
  for (final (size, scale, pinned) in const [
    (Size(390, 844), 1.0, true),
    (Size(390, 844), 3.0, true),
    (Size(375, 667), 3.0, false),
    (Size(320, 568), 2.0, true),
    (Size(320, 568), 3.0, false),
  ]) {
    testWidgets('message au-dessus de ce qui est fixe, ${size.width} x$scale', (
      tester,
    ) async {
      await loadAppFonts();
      useSystemBars(tester, bottom: 24, size: size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        buildTestWidget(xmlSource: _raceAndClassUnresolvedXml),
      );
      await settle(tester);
      await expectMessageAboveFooter(tester, pinned: pinned);
    });
  }
}
