// Tests de widget de la fiche personnage (onglet "Personnage").
//
// Le dépôt de test (`_FakeCharacterRepository`) est injecté via
// `overrideWithValue` sur `characterRepositoryProvider` — même principe que
// `character_list_screen_test.dart`. `characterDetailProvider` (famille
// Riverpod générée) n'a pas besoin d'override dédié : il délègue directement
// à ce dépôt.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/features/combat/presentation/providers/grimoire_combat_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/cache_providers.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/character_detail_tab_bar.dart'
    show CharacterDetailTab;
import 'package:personnages/features/characters/presentation/widgets/history_button.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/sync/sync_status_providers.dart';
import 'package:personnages/core/widgets/sync_status_banner.dart';
import 'package:personnages/core/widgets/checkable_option_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/info_banner.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/core/widgets/wood_header_icon_button.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_adventure.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_feat_summary.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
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
import 'package:personnages/features/characters/domain/magical_tinkering_property.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/reward_item_draft.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/core/widgets/portrait_frame.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_header_actions.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_tab_body.dart';
import 'package:personnages/features/characters/presentation/providers/character_detail_provider.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';

import '../../../support/fake_connectivity_checker.dart';
import '../../../support/combat_fixtures.dart';
import '../../../support/fake_combat_repository.dart';
import '../../../support/fake_current_user.dart';
import '../../../support/fake_grimoire_combat_gateway.dart';
import '../../../support/fake_group_character_lookup.dart';

import 'package:personnages/features/combat/presentation/providers/combat_providers.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';

import 'package:personnages/features/characters/presentation/widgets/character_class_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_radial_vitals_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_stat_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/condition_chips.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_button.dart';

import '../../../core/widgets/display_scale_helpers.dart';
import '../../../support/sheet_button_finders.dart';

class _FakeCharacterRepository implements CharacterRepository {
  CharacterDetail? detailToReturn;
  Object? detailErrorToThrow;
  Completer<CharacterDetail>? detailCompleter;
  int fetchDetailCallCount = 0;

  int? lastUpdatedCurrentHp;
  int? lastUpdatedTemporaryHp;
  int updateHpCallCount = 0;
  WriteOutcome updateHpOutcomeToReturn = WriteOutcome.synced;

  String? lastRemovedPortraitUrl;
  int removePortraitCallCount = 0;

  LevelUpLevelData? levelUpLevelDataToReturn;
  Object? levelUpLevelDataErrorToThrow;

  LevelUpApplyResult? applyLevelUpResultToReturn;
  Object? applyLevelUpErrorToThrow;
  int applyLevelUpCallCount = 0;

  RestType? lastAppliedRestType;
  String? lastAppliedRestClassName;
  int applyRestCallCount = 0;
  Object? applyRestErrorToThrow;
  WriteOutcome applyRestOutcomeToReturn = WriteOutcome.synced;

  /// Captures de l'appel a [applyRest] - voir le groupe de tests
  /// "repos d'un personnage multiclasse (dieux de vie par classe)" de ce
  /// fichier : verifie que `_applyRest`/`_onRestApplied`
  /// (`character_detail_screen.dart`) transmettent fidelement au depot les
  /// maps construites par la feuille (`rest_sheet.dart`), jamais verifie
  /// plus haut que `rest_sheet_test.dart` (qui ne connait pas
  /// `CharacterRepository`).
  Map<String, int>? lastAppliedHitDiceSpentByClassId;
  int? lastAppliedAppliedGain;
  Map<String, int>? lastAppliedHitDiceRecoveredByClassId;

  /// Fiche renvoyée par [fetchCharacterDetail] une fois un repos appliqué
  /// avec succès — simule l'effet en base de `applyRest` (le vrai dépôt
  /// recalcule les emplacements de sorts), `null` pour ne rien changer.
  CharacterDetail? detailAfterRest;

  String? lastLeftCharacterCampaignId;
  int leaveStoryCallCount = 0;
  Object? leaveStoryErrorToThrow;

  int? lastCastSlotLevel;
  int? lastCastSlotsUsed;
  int castSpellCallCount = 0;
  Object? castSpellErrorToThrow;
  WriteOutcome castSpellOutcomeToReturn = WriteOutcome.synced;

  int? lastUsedClassFeatureId;
  int? lastUsedFeatureRemaining;
  int useClassFeatureCallCount = 0;
  Object? useClassFeatureErrorToThrow;
  WriteOutcome useClassFeatureOutcomeToReturn = WriteOutcome.synced;

  /// Ticket Project #7 #372 — équivalent EXACT des 5 champs ci-dessus pour
  /// [useFeat] plutôt que [useClassFeature].
  int? lastUsedFeatId;
  int? lastUsedFeatRemaining;
  int useFeatCallCount = 0;
  Object? useFeatErrorToThrow;
  WriteOutcome useFeatOutcomeToReturn = WriteOutcome.synced;

  /// Ticket Project #7 #374 — équivalent de [lastUsedFeatId]/etc. pour
  /// [investMagicalTinkeringProperty].
  String? lastInvestedInventoryItemId;
  String? lastRemovedInventoryItemId;
  DateTime? lastInvestedCreatedAt;
  int investMagicalTinkeringCallCount = 0;
  Object? investMagicalTinkeringErrorToThrow;
  WriteOutcome investMagicalTinkeringOutcomeToReturn = WriteOutcome.synced;

  String? lastUpdatedStoryAppearanceText;
  int updateStoryFieldsCallCount = 0;
  WriteOutcome updateStoryFieldsOutcomeToReturn = WriteOutcome.synced;

  bool? lastSetDeadValue;
  int setDeadCallCount = 0;
  WriteOutcome setDeadOutcomeToReturn = WriteOutcome.synced;
  Object? setDeadErrorToThrow;

  bool? lastSetArchivedValue;
  int setArchivedCallCount = 0;
  WriteOutcome setArchivedOutcomeToReturn = WriteOutcome.synced;
  Object? setArchivedErrorToThrow;

  String? lastDeletedCharacterId;
  int deleteCharacterCallCount = 0;
  WriteOutcome deleteCharacterOutcomeToReturn = WriteOutcome.synced;
  Object? deleteCharacterErrorToThrow;

  bool? lastSetInspirationValue;
  int setInspirationCallCount = 0;
  WriteOutcome setInspirationOutcomeToReturn = WriteOutcome.synced;
  Object? setInspirationErrorToThrow;

  int? lastSetArmorClassBonusValue;
  int setArmorClassBonusCallCount = 0;
  WriteOutcome setArmorClassBonusOutcomeToReturn = WriteOutcome.synced;
  Object? setArmorClassBonusErrorToThrow;

  WeaponSlot? lastSetActiveWeaponSlotValue;
  int setActiveWeaponSlotCallCount = 0;
  WriteOutcome setActiveWeaponSlotOutcomeToReturn = WriteOutcome.synced;
  Object? setActiveWeaponSlotErrorToThrow;

  int? lastPreparedSpellId;
  bool? lastSetSpellPreparedValue;
  int setSpellPreparedCallCount = 0;
  WriteOutcome setSpellPreparedOutcomeToReturn = WriteOutcome.synced;
  Object? setSpellPreparedErrorToThrow;

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    fetchDetailCallCount++;
    if (detailCompleter != null) return detailCompleter!.future;
    if (detailErrorToThrow != null) throw detailErrorToThrow!;
    return detailToReturn ?? _baseDetail;
  }

  @override
  Future<WriteOutcome> setDead({
    required String characterId,
    required bool isDead,
  }) async {
    setDeadCallCount++;
    lastSetDeadValue = isDead;
    if (setDeadErrorToThrow != null) throw setDeadErrorToThrow!;
    return setDeadOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> setArchived({
    required String characterId,
    required bool isArchived,
  }) async {
    setArchivedCallCount++;
    lastSetArchivedValue = isArchived;
    if (setArchivedErrorToThrow != null) throw setArchivedErrorToThrow!;
    return setArchivedOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> deleteCharacter({required String characterId}) async {
    deleteCharacterCallCount++;
    lastDeletedCharacterId = characterId;
    if (deleteCharacterErrorToThrow != null) throw deleteCharacterErrorToThrow!;
    return deleteCharacterOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> setInspiration({
    required String characterId,
    required bool inspiration,
  }) async {
    setInspirationCallCount++;
    lastSetInspirationValue = inspiration;
    if (setInspirationErrorToThrow != null) throw setInspirationErrorToThrow!;
    return setInspirationOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> setArmorClassBonus({
    required String characterId,
    required int bonus,
  }) async {
    setArmorClassBonusCallCount++;
    lastSetArmorClassBonusValue = bonus;
    if (setArmorClassBonusErrorToThrow != null) {
      throw setArmorClassBonusErrorToThrow!;
    }
    return setArmorClassBonusOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> setActiveWeaponSlot({
    required String characterId,
    required WeaponSlot slot,
  }) async {
    setActiveWeaponSlotCallCount++;
    lastSetActiveWeaponSlotValue = slot;
    if (setActiveWeaponSlotErrorToThrow != null) {
      throw setActiveWeaponSlotErrorToThrow!;
    }
    return setActiveWeaponSlotOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> setSpellPrepared({
    required String characterId,
    required int spellId,
    required bool prepared,
  }) async {
    setSpellPreparedCallCount++;
    lastPreparedSpellId = spellId;
    lastSetSpellPreparedValue = prepared;
    if (setSpellPreparedErrorToThrow != null) {
      throw setSpellPreparedErrorToThrow!;
    }
    return setSpellPreparedOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> updateHp({
    required String characterId,
    required int currentHp,
    required int temporaryHp,
  }) async {
    updateHpCallCount++;
    lastUpdatedCurrentHp = currentHp;
    lastUpdatedTemporaryHp = temporaryHp;
    return updateHpOutcomeToReturn;
  }

  @override
  Future<String> uploadPortrait({
    required String characterId,
    required Uint8List bytes,
  }) async => 'https://example.com/portrait.png';

  @override
  Future<void> removePortrait({
    required String characterId,
    required String portraitUrl,
  }) async {
    removePortraitCallCount++;
    lastRemovedPortraitUrl = portraitUrl;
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
  }) async {
    if (levelUpLevelDataErrorToThrow != null) {
      throw levelUpLevelDataErrorToThrow!;
    }
    return levelUpLevelDataToReturn ??
        const LevelUpLevelData(choiceType: null, automaticFeatures: []);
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
  }) async {
    applyLevelUpCallCount++;
    if (applyLevelUpErrorToThrow != null) throw applyLevelUpErrorToThrow!;
    return applyLevelUpResultToReturn ??
        const LevelUpApplyResult(newLevel: 6, newMaxHp: 40, newCurrentHp: 28);
  }

  @override
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  }) async {
    applyRestCallCount++;
    if (applyRestErrorToThrow != null) throw applyRestErrorToThrow!;
    lastAppliedRestType = type;
    lastAppliedRestClassName = className;
    lastAppliedHitDiceSpentByClassId = hitDiceSpentByClassId;
    lastAppliedAppliedGain = appliedGain;
    lastAppliedHitDiceRecoveredByClassId = hitDiceRecoveredByClassId;
    if (detailAfterRest != null) detailToReturn = detailAfterRest;
    return applyRestOutcomeToReturn;
  }

  @override
  Future<void> leaveStory({required String characterCampaignId}) async {
    leaveStoryCallCount++;
    lastLeftCharacterCampaignId = characterCampaignId;
    if (leaveStoryErrorToThrow != null) throw leaveStoryErrorToThrow!;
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
  }) async {
    updateStoryFieldsCallCount++;
    lastUpdatedStoryAppearanceText = appearanceText;
    return updateStoryFieldsOutcomeToReturn;
  }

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
  }) async {
    castSpellCallCount++;
    if (castSpellErrorToThrow != null) throw castSpellErrorToThrow!;
    lastCastSlotLevel = slotLevel;
    lastCastSlotsUsed = slotsUsed;
    return castSpellOutcomeToReturn;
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
  }) async {
    useClassFeatureCallCount++;
    if (useClassFeatureErrorToThrow != null) throw useClassFeatureErrorToThrow!;
    lastUsedClassFeatureId = classFeatureId;
    lastUsedFeatureRemaining = usesRemaining;
    return useClassFeatureOutcomeToReturn;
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
  }) async {
    investMagicalTinkeringCallCount++;
    if (investMagicalTinkeringErrorToThrow != null) {
      throw investMagicalTinkeringErrorToThrow!;
    }
    lastInvestedInventoryItemId = inventoryItemId;
    lastRemovedInventoryItemId = removedInventoryItemId;
    lastInvestedCreatedAt = createdAt;
    return investMagicalTinkeringOutcomeToReturn;
  }

  @override
  Future<WriteOutcome> useFeat({
    required String characterId,
    required int featId,
    required int usesRemaining,
  }) async {
    useFeatCallCount++;
    if (useFeatErrorToThrow != null) throw useFeatErrorToThrow!;
    lastUsedFeatId = featId;
    lastUsedFeatRemaining = usesRemaining;
    return useFeatOutcomeToReturn;
  }
}

const _baseDetail = CharacterDetail(
  id: '1',
  name: 'Halltesse Ambrelune',
  raceName: 'Elfe',
  subraceName: null,
  backgroundName: null,
  alignmentName: null,
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Magicienne',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['int', 'wis'],
    ),
  ],
  currentHp: 18,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {
    'str': 8,
    'dex': 14,
    'con': 12,
    'int': 18,
    'wis': 13,
    'cha': 10,
  },
);

/// Libellés d'usage portés par `Semantics.label` sous la ligne "Rage" de la
/// carte "APTITUDES DE CLASSE" — depuis le remplacement du compteur
/// textuel par des pastilles de charges (matrice d'états, ticket Project #7
/// #371), lus via les widgets `Semantics` (pas la couche sémantique
/// d'accessibilité, jamais activée dans ce fichier) plutôt que par un
/// `Text` enfant de la ligne, voir `_UsagePipsTrailing`.
List<String> _rageUsageLabels(WidgetTester tester) {
  final row = find
      .ancestor(of: find.text('Rage'), matching: find.byType(Row))
      .first;
  return tester
      .widgetList<Semantics>(
        find.descendant(of: row, matching: find.byType(Semantics)),
      )
      .map((s) => s.properties.label)
      .whereType<String>()
      .where((label) => label.contains('/'))
      .toList();
}

/// Équivalent EXACT de [_rageUsageLabels] pour la carte "DONS" (ticket
/// Project #7 #372, `character_feats_card.dart::_UsagePipsTrailing`) —
/// dupliqué plutôt que généralisé (un paramètre de nom suffirait, mais même
/// rationale de duplication que le reste de ce dépôt/fichier).
List<String> _luckyFeatUsageLabels(WidgetTester tester) {
  final row = find
      .ancestor(of: find.text('Chanceux'), matching: find.byType(Row))
      .first;
  return tester
      .widgetList<Semantics>(
        find.descendant(of: row, matching: find.byType(Semantics)),
      )
      .map((s) => s.properties.label)
      .whereType<String>()
      .where((label) => label.contains('/'))
      .toList();
}

void main() {
  late _FakeCharacterRepository fakeRepository;

  setUp(() {
    fakeRepository = _FakeCharacterRepository();
  });

  GoRouter buildTestRouter() {
    return GoRouter(
      initialLocation: '/characters/1',
      routes: [
        GoRoute(
          // `/characters`, pas `/` : depuis l'inversion accueil Groupes/
          // Personnages (ticket Project #7 du 08/12/2026),
          // `CharacterDetailScreen._goBack` navigue vers
          // `context.go('/characters')` — voir
          // `core/router/app_router.dart`.
          path: '/characters',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Liste'))),
        ),
        GoRoute(
          path: '/characters/:id',
          builder: (context, state) =>
              CharacterDetailScreen(characterId: state.pathParameters['id']!),
        ),
        GoRoute(
          // Stub : la navigation *vers* le flux de montée de niveau (avec
          // le bon `level`) est testée ici ; le flux lui-même a ses propres
          // tests dans `level_up_screen_test.dart`.
          path: '/characters/:id/level-up',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text(
                'Montée de niveau : ${state.uri.queryParameters['level']}',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildTestWidget({
    Locale locale = const Locale('fr'),
    List<Override> extraOverrides = const [],
    ThemeData? theme,
  }) {
    return ProviderScope(
      overrides: [
        characterRepositoryProvider.overrideWithValue(fakeRepository),
        ...extraOverrides,
      ],
      child: MaterialApp.router(
        theme: theme,
        // `CharacterDetailScreen` et ses widgets lisent désormais
        // `AppLocalizations.of(context)!` (chantier "traduction de l'app"
        // Phase B, lot "Characters — fiche (identité/statistiques)") : sans
        // ces delegates, l'appel renverrait `null` et le `!` planterait.
        // `fr` par défaut, `en` passé explicitement par le groupe "locale
        // anglaise" plus bas.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        routerConfig: buildTestRouter(),
      ),
    );
  }

  // Surface de test agrandie : la carte "Jets de sauvegarde" (en bas de la
  // liste défilante de l'onglet "Personnage") est autrement en dehors du
  // `cacheExtent` par défaut d'un `ListView` sur la taille d'écran de test
  // standard (800×600) — ses widgets ne seraient alors jamais matérialisés
  // dans l'arbre, et introuvables par `find.text(...)`.
  Future<void> pumpDetail(
    WidgetTester tester, {
    Locale locale = const Locale('fr'),
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestWidget(locale: locale));
  }

  /// Ouvre la feuille d'ajustement des PV et applique "Soins" +1. Tap via
  /// `Key('characterHpPill')` (`CharacterRadialVitalsHub`, ticket #340) :
  /// le libellé "POINTS DE VIE" n'est plus affiché visiblement depuis ce
  /// ticket (seulement en sémantique), voir `_HpPill`.
  Future<void> healOneHpFromSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('characterHpPill')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SOINS'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Augmenter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SOIGNER'));
    await tester.pumpAndSettle();
  }

  /// Invalide `characterDetailProvider` de l'extérieur de l'écran, comme le
  /// fait `character_write_sync_coordinator.dart` après une synchro réussie.
  void invalidateDetail(WidgetTester tester) {
    ProviderScope.containerOf(
      tester.element(find.byType(CharacterDetailScreen)),
    ).invalidate(characterDetailProvider('1'));
  }

  // Non-régression de la généricisation du 11/12/2026 (ancienne
  // `CharacterDetailTabBar` -> `BottomTabBar<CharacterDetailTab>`, voir
  // `core/widgets/bottom_tab_bar.dart`) : aucun changement visuel sur la
  // fiche personnage — mêmes 5 icônes, même pastille dorée sur l'onglet
  // actif, même hauteur minimale 62dp, même fond `woodMedium`.
  testWidgets(
    'pied de fiche : BottomTabBar<CharacterDetailTab> avec les 5 icônes, '
    'pastille sur l\'onglet actif, hauteur 62dp',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      final tabBarFinder = find.byType(BottomTabBar<CharacterDetailTab>);
      expect(tabBarFinder, findsOneWidget);
      expect(tester.getSize(tabBarFinder).height, 62);

      for (final icon in const [
        Icons.person,
        Icons.star_outline,
        Icons.auto_fix_high_outlined,
        Icons.checkroom_outlined,
        Icons.backpack_outlined,
      ]) {
        // Scopé au pied de fiche (`tabBarFinder`) : `Icons.person` (onglet
        // "Personnage") apparaît aussi ailleurs sur cet écran depuis le
        // ticket Project #7 #346, point 5 — placeholder "disque plein" du
        // portrait vide du composite radial (`_baseDetail` n'a pas de
        // portrait).
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(icon)),
          findsOneWidget,
        );
      }

      // Une seule pastille dorée (onglet "Personnage" actif par défaut).
      final badges = tester
          .widgetList<Container>(
            find.descendant(of: tabBarFinder, matching: find.byType(Container)),
          )
          .where(
            (container) =>
                container.decoration is BoxDecoration &&
                (container.decoration! as BoxDecoration).color ==
                    AppColors.goldEnd,
          )
          .toList();
      expect(badges, hasLength(1));

      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();

      final badgesAfter = tester
          .widgetList<Container>(
            find.descendant(of: tabBarFinder, matching: find.byType(Container)),
          )
          .where(
            (container) =>
                container.decoration is BoxDecoration &&
                (container.decoration! as BoxDecoration).color ==
                    AppColors.goldEnd,
          )
          .toList();
      expect(badgesAfter, hasLength(1));
    },
  );

  // Ticket "Bouton dé libre fixe (lancer un dé hors sort/arme)" (feu vert de
  // Matthias, 11/12/2026) : bouton rond flottant, visible dès qu'une fiche
  // est chargée, posé au-dessus de la `BottomTabBar` via
  // `FloatingActionButtonLocation.endFloat`.
  testWidgets('bouton dé libre fixe : visible une fois la fiche chargée, posé '
      'au-dessus de la BottomTabBar (FloatingActionButtonLocation.endFloat), '
      'sémantique "Lancer un dé"', (tester) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.byType(FreeDiceRollButton), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(
      find
          .descendant(
            of: find.byType(CharacterDetailScreen),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(
      scaffold.floatingActionButtonLocation,
      FloatingActionButtonLocation.endFloat,
    );

    final handle = tester.ensureSemantics();
    final node = tester.getSemantics(find.byType(FreeDiceRollButton));
    expect(node.label, 'Lancer un dé');
    handle.dispose();
  });

  testWidgets('bandeau de synchro (T2) : hors ligne sans modification en '
      'attente -> « Hors ligne. » sur la fiche, entre l\'en-tête et le '
      'contenu, même pendant le chargement', (tester) async {
    fakeRepository.detailCompleter = Completer<CharacterDetail>();
    final db = AppDatabase(NativeDatabase.memory());
    final connectivity = FakeConnectivityChecker();
    addTearDown(() async {
      await connectivity.close();
      await db.close();
    });

    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildTestWidget(
        extraOverrides: [
          appDatabaseProvider.overrideWithValue(db),
          syncOwnerIdProvider.overrideWithValue('owner-1'),
          connectivityCheckerProvider.overrideWithValue(connectivity),
        ],
      ),
    );
    await tester.pump();
    expect(find.byType(SyncStatusBanner), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsNothing);

    connectivity.goOffline();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text(
        'Hors ligne. Tes modifications seront envoyées au retour du réseau.',
      ),
      findsOneWidget,
    );
    final headerBottom = tester.getBottomLeft(find.byType(WoodBackHeader)).dy;
    final bannerTop = tester.getTopLeft(find.byType(InfoBanner)).dy;
    expect(bannerTop, greaterThanOrEqualTo(headerBottom));
    expect(
      tester.getTopLeft(find.byType(CircularProgressIndicator)).dy,
      greaterThan(bannerTop),
      reason: 'le bandeau est au-dessus du contenu',
    );

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('affiche un indicateur de chargement pendant la récupération', (
    tester,
  ) async {
    fakeRepository.detailCompleter = Completer<CharacterDetail>();

    await pumpDetail(tester);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Pas de barre d'onglets pendant le chargement (spec des états).
    expect(find.text('PERSO'), findsNothing);
    // Ni le bouton dé libre fixe (même garde que la BottomTabBar).
    expect(find.byType(FreeDiceRollButton), findsNothing);
  });

  testWidgets(
    'affiche un état d\'erreur avec un bouton "Réessayer" qui relance la '
    'requête',
    (tester) async {
      fakeRepository.detailErrorToThrow = const CharacterFailure(
        'Personnage introuvable.',
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('Personnage introuvable.'), findsOneWidget);
      expect(fakeRepository.fetchDetailCallCount, 1);
      // Ni le bouton dé libre fixe pendant l'état d'erreur.
      expect(find.byType(FreeDiceRollButton), findsNothing);

      await tester.tap(find.text('RÉESSAYER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.fetchDetailCallCount, 2);
    },
  );

  testWidgets('affiche le nom, le sous-titre et masque la ligne historique/'
      'alignement quand les deux sont absents', (tester) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    expect(find.text('Elfe · Magicienne · Niveau 5'), findsOneWidget);
    expect(find.textContaining('Historique :'), findsNothing);
  });

  testWidgets(
    "n'affiche plus la ligne historique/alignement dans le bandeau bois "
    "(correctif visuel ticket Project #7 : seule la 1ʳᵉ ligne "
    '`CharacterIdentityFormatter.subtitleLine1` tient dans '
    '`WoodBackHeader`, voir `character_identity_formatter_test.dart` pour '
    'la couverture de `subtitleLine2` elle-même, toujours produite par le '
    'formateur — écart signalé par ce correctif plutôt que corrigé)',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        backgroundName: 'Noble',
        alignmentName: 'Loyal Bon',
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('Historique : Noble · Loyal Bon'), findsNothing);
    },
  );

  testWidgets(
    'format multiclasse : "{ClasseA} {niveauA} / {ClasseB} {niveauB}"',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 8,
            className: 'Guerrier',
            level: 3,
            isPrimary: true,
            savingThrowProficiencies: ['str', 'con'],
          ),
          CharacterDetailClassRow(
            classId: 2,
            hitDie: 8,
            className: 'Magicien',
            level: 2,
            isPrimary: false,
            savingThrowProficiencies: ['int', 'wis'],
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('Guerrier 3 / Magicien 2'), findsOneWidget);
    },
  );

  testWidgets('affiche les 6 caractéristiques avec score et modificateur', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    // Recherche restreinte au composite radial : les jets de sauvegarde
    // affichent aussi des bonus signés, parfois identiques par coïncidence
    // (ex. dex +2 non maîtrisée dans les deux cartes).
    final grid = find.byType(CharacterRadialVitalsHub);
    // int: 18 -> +4 ; str: 8 -> −1.
    expect(
      find.descendant(of: grid, matching: find.text('18')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: grid, matching: find.text('+4')),
      findsOneWidget,
    );
    expect(find.descendant(of: grid, matching: find.text('8')), findsOneWidget);
    expect(
      find.descendant(of: grid, matching: find.text('−1')),
      findsOneWidget,
    );
  });

  testWidgets(
    'taper une tuile de la grille de caractéristiques ouvre le mini lancer '
    'de dé virtuel avec le nom complet de la caractéristique et son '
    'modificateur brut (docs/cahier-des-charges/'
    '11-fonctionnalites-a-ajouter.md, section "Onglet Compétences")',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      // int: 18 -> modificateur +4, aucun bonus de maîtrise pour un jet de
      // caractéristique brut (contrairement à un jet de compétence).
      await tester.tap(
        find.descendant(
          of: find.byType(CharacterRadialVitalsHub),
          matching: find.text('INT'),
        ),
      );
      await tester.pumpAndSettle();

      // La tuile affiche l'abréviation ("INT"), la sheet garde le nom
      // complet ; la ligne de détail du jet, propre à la sheet, identifie
      // sans ambiguïté qu'elle s'est bien ouverte.
      expect(find.text('INTELLIGENCE'), findsOneWidget);
      expect(find.textContaining('+4 ='), findsOneWidget);
    },
  );

  testWidgets(
    'la carte "Jets de sauvegarde" affiche les 6 caractéristiques, maîtrisées '
    'depuis la classe principale uniquement',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('JETS DE SAUVEGARDE'), findsOneWidget);
      expect(find.text('For'), findsOneWidget);
      expect(find.text('Dex'), findsOneWidget);
      expect(find.text('Con'), findsOneWidget);
      expect(find.text('Int'), findsOneWidget);
      expect(find.text('Sag'), findsOneWidget);
      expect(find.text('Cha'), findsOneWidget);
    },
  );

  testWidgets(
    'la carte "ARMES ÉQUIPÉES" affiche uniquement les armes équipées, après '
    'la carte "Jets de sauvegarde"',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        inventory: const [
          CharacterInventoryItem(
            id: 'inv-1',
            itemId: 10,
            name: 'Arc long',
            category: 'arme',
            quantity: 1,
            equipped: true,
            weaponProperties: CharacterInventoryWeaponProperties(
              damageDice: '1d8',
              damageType: 'perforant',
              properties: ['lourde', 'munitions'],
              rangeNormal: 150,
              rangeMax: 600,
            ),
          ),
          CharacterInventoryItem(
            id: 'inv-2',
            itemId: 11,
            name: 'Dague rangée',
            category: 'arme',
            quantity: 1,
            equipped: false,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('ARMES ÉQUIPÉES'), findsOneWidget);
      expect(find.text('Arc long'), findsOneWidget);
      // Dex 14 -> +2, aucune maîtrise déclarée -> bonus d'attaque +2 seul ;
      // même modificateur intégré aux dégâts. Les propriétés ne sont que dans
      // le panneau "Infos" au tap sur la tuile, voir
      // `character_equipped_weapons_card_test.dart`.
      final equippedWeaponsCard = find.byType(CharacterEquippedWeaponsCard);
      expect(
        find.descendant(of: equippedWeaponsCard, matching: find.text('+2')),
        findsOneWidget,
      );
      expect(find.text('1d8+2'), findsOneWidget);
      expect(find.text('Distance 150 / 600 m · perforant'), findsOneWidget);
      expect(find.text('lourde, munitions'), findsNothing);
      expect(find.textContaining('Portée'), findsNothing);
      expect(find.text('Dague rangée'), findsNothing);

      final savingThrowsPosition = tester.getTopLeft(
        find.text('JETS DE SAUVEGARDE'),
      );
      final weaponsPosition = tester.getTopLeft(find.text('ARMES ÉQUIPÉES'));
      expect(weaponsPosition.dy, greaterThan(savingThrowsPosition.dy));
    },
  );

  testWidgets(
    'aucune arme équipée : la carte "ARMES ÉQUIPÉES" affiche son état vide',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('ARMES ÉQUIPÉES'), findsOneWidget);
      expect(find.text('Aucune arme équipée'), findsOneWidget);
    },
  );

  testWidgets(
    'le lien "Équipement ›" de la carte "ARMES ÉQUIPÉES" bascule bien sur '
    'l\'onglet "Équip." (câblage bout-en-bout, pas seulement le callback '
    'isolé de `character_equipped_weapons_card_test.dart`)',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        inventory: const [
          CharacterInventoryItem(
            id: 'inv-1',
            itemId: 10,
            name: 'Arc long',
            category: 'arme',
            quantity: 1,
            equipped: true,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      // Toujours sur l'onglet "Personnage" : la carte "ARMES ÉQUIPÉES" est
      // visible, pas la carte "ÉQUIPEMENT PORTÉ" propre à l'onglet "Équip.".
      expect(find.text('ARMES ÉQUIPÉES'), findsOneWidget);
      expect(find.text('ÉQUIPEMENT PORTÉ'), findsNothing);

      await tester.tap(find.text('Équipement ›'));
      await tester.pumpAndSettle();

      expect(find.text('ARMES ÉQUIPÉES'), findsNothing);
      expect(find.text('ÉQUIPEMENT PORTÉ'), findsOneWidget);
      // Le lien de cette carte mène, lui, toujours au sac.
      final bag = find.byType(CharacterInventoryTabBody);
      expect(bag, findsNothing);
      await tester.ensureVisible(find.text('Voir le sac ›'));
      await tester.tap(find.text('Voir le sac ›'));
      await tester.pumpAndSettle();
      expect(bag, findsOneWidget);
    },
  );

  testWidgets('harmonisation invalide : « Voir l\'objet » de l\'onglet Équip. '
      'mène au Sac et ouvre la feuille de l\'objet', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      inventory: const [
        CharacterInventoryItem(
          id: 'inv-1',
          itemId: 10,
          name: 'Anneau du mage',
          category: 'objet_magique',
          quantity: 1,
          equipped: true,
          requiresAttunement: true,
          isAttuned: true,
          attunementInvalid: true,
        ),
      ],
    );
    await pumpDetail(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ÉQUIP.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Voir l'objet"));
    await tester.pumpAndSettle();

    expect(find.byType(CharacterInventoryTabBody), findsOneWidget);
    expect(find.text("Rompre l'harmonisation"), findsOneWidget);
  });

  group('carte "ARME DE PACTE" (Occultiste, Pacte de la lame)', () {
    CharacterDetail warlockDetail() => _baseDetail.copyWith(
      classes: const [
        CharacterDetailClassRow(
          classId: 1,
          className: 'Occultiste',
          level: 3,
          isPrimary: true,
          savingThrowProficiencies: [],
          hitDie: 8,
        ),
      ],
      classChoices: const [
        CharacterClassChoice(
          featureName: 'Faveur de pacte',
          chosenValue: 'lame',
        ),
      ],
    );

    testWidgets('affichée sur l\'onglet "Personnage" (plus sur l\'onglet '
        '"Inventaire")', (tester) async {
      fakeRepository.detailToReturn = warlockDetail();

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('ARME DE PACTE'), findsOneWidget);
      expect(find.text('Aucune forme choisie'), findsOneWidget);

      await tester.tap(find.text('SAC'));
      await tester.pumpAndSettle();

      expect(find.text('ARME DE PACTE'), findsNothing);
    });

    testWidgets('autre classe/pacte : aucune carte', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('ARME DE PACTE'), findsNothing);
    });
  });

  testWidgets(
    'la carte "Apparence physique" (données structurées) n\'est plus '
    'affichée sur l\'onglet "Personnage" depuis le recettage '
    'direction-artistique du 13/09 — absente de la maquette actuelle de cet '
    'onglet ; réintégrée dans l\'onglet "Histoire" à la place (voir '
    '`character_story_tab_body_test.dart`), pas perdue pour le propriétaire',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(sexe: 'Femme');

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('APPARENCE PHYSIQUE'), findsNothing);
    },
  );

  testWidgets(
    'la carte "Apparence physique" (données structurées) est affichée sur '
    'l\'écran "Histoire" (bouton dédié de l\'onglet "Personnage" depuis le '
    'ticket Project #7 #368), à côté du champ texte libre du même nom (voir '
    '`character_story_tab_body_test.dart` pour le détail de ce contenu)',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(sexe: 'Femme');

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(HistoryButton));
      await tester.pumpAndSettle();

      // "APPARENCE PHYSIQUE" apparaît deux fois : le titre de la carte
      // structurée (7 champs, ici seul "Sexe" est renseigné) et le titre de
      // la carte de champ texte libre (masquée ici, `appearanceText` vide
      // sur `_baseDetail`) ne coexistent que si les deux ont du contenu —
      // seul le champ structuré est renseigné ici, donc une seule occurrence.
      expect(find.text('APPARENCE PHYSIQUE'), findsOneWidget);
      expect(find.text('Sexe'), findsOneWidget);
      expect(find.text('Femme'), findsOneWidget);
    },
  );

  testWidgets(
    'affiche la carte "Aventures" seulement si au moins une histoire est '
    'rattachée, après la carte "Jets de sauvegarde"',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('AVENTURES'), findsNothing);
    },
  );

  testWidgets(
    'la carte "Aventures" affiche une ligne par histoire rattachée, sous '
    'la carte "Jets de sauvegarde"',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        adventures: const [
          CharacterAdventure(
            characterCampaignId: 'cc-1',
            storyId: 'story-1',
            storyTitle: 'La Malédiction du Nord',
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('AVENTURES'), findsOneWidget);
      expect(find.text('La Malédiction du Nord'), findsOneWidget);

      final savingThrowsPosition = tester.getTopLeft(
        find.text('JETS DE SAUVEGARDE'),
      );
      final adventuresPosition = tester.getTopLeft(find.text('AVENTURES'));
      expect(adventuresPosition.dy, greaterThan(savingThrowsPosition.dy));
    },
  );

  testWidgets('affiche la pastille PV', (tester) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('characterHpPill')), findsOneWidget);
    expect(find.text('18 / 30 PV'), findsOneWidget);
  });

  testWidgets(
    'affiche le badge "+N" fusionné dans la pastille PV (ticket Project #7 '
    '#348, point 3) seulement si temporary_hp > 0',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(temporaryHp: 4);

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      // Visuellement "+4" seul (pas "+4 PV temp.", contre la pastille
      // séparée du ticket #346 point 4) — scopé à la pastille PV
      // (`characterHpPill`) : "+4" est aussi le modificateur affiché sous
      // le cercle INT (int 18 -> +4) ailleurs dans ce composite. Voir
      // `character_radial_vitals_hub_test.dart` pour la couverture complète
      // (fusion dans la pastille, phrase complète en sémantique).
      expect(
        find.descendant(
          of: find.byKey(const Key('characterHpPill')),
          matching: find.text('+4'),
        ),
        findsOneWidget,
      );
      expect(find.text('+4 PV temp.'), findsNothing);
    },
  );

  testWidgets(
    'tap sur le bandeau PV ouvre la feuille d\'ajustement ; "Soins" +1 '
    'appelle updateHp',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      // Pastille PV entièrement tappable (demande utilisateur du 15/09,
      // remplace l'ancien stepper rapide "+"/"-" et le bouton crayon isolé —
      // désormais `CharacterRadialVitalsHub._HpPill`, ticket #340).
      await tester.tap(find.byKey(const Key('characterHpPill')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SOINS'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SOIGNER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.updateHpCallCount, 1);
      expect(fakeRepository.lastUpdatedCurrentHp, 19);
      expect(fakeRepository.lastUpdatedTemporaryHp, 0);
    },
  );

  testWidgets(
    'updateHp mis en file (mode hors-ligne) : affiche le SnackBar hors '
    'ligne, en gardant la valeur optimiste affichée',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.updateHpOutcomeToReturn = WriteOutcome.queued;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('characterHpPill')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SOINS'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SOIGNER'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Hors ligne : sera synchronisé dès que la connexion '
          'revient.',
        ),
        findsOneWidget,
      );
      // La valeur optimiste (19) reste affichée : aucune raison de revenir
      // à la valeur serveur, l'écriture n'a jamais échoué, elle est
      // seulement en attente.
      expect(find.text('19 / 30 PV'), findsOneWidget);
    },
  );

  // Ouvre le menu "…" du bandeau bois de l'onglet "Personnage" (recettage
  // direction-artistique du 13/09) — "Archiver ce personnage"/"Désarchiver"
  // et "Marquer comme mort"/"Ressusciter" y ont été relogés depuis le pied
  // de `CharacterVitalsCard` (liens texte retirés).
  Future<void> openCharacterHeaderMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Plus d\'options'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'le menu "…" propose "Modifier" en premier (au-dessus de "Exporter en '
    'XML")',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await openCharacterHeaderMenu(tester);

      final modifier = tester.getTopLeft(find.text('Modifier'));
      final export = tester.getTopLeft(find.text('Exporter en XML'));
      expect(modifier.dy, lessThan(export.dy));
    },
  );

  // D192 PR 3 : les entrées du menu "…" héritent du thème en police corps
  // (plus de police pixel sans plafond), grandissent librement et ne débordent
  // pas à x2,0 / x3,0 sur 320 et 360 dp.
  group('menu "…" en grande police', () {
    for (final scale in [2.0, 3.0]) {
      for (final width in [320.0, 360.0]) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          fakeRepository.detailToReturn = _baseDetail;
          await useScaledView(tester, scale: scale, width: width, height: 900);
          await tester.pumpWidget(buildTestWidget(theme: AppTheme.light));
          await tester.pumpAndSettle();
          // Débordements de la fiche elle-même à grande police (ex. carte des
          // signes vitaux), hors périmètre de ce test : on les écarte pour ne
          // juger que le menu.
          while (tester.takeException() != null) {}
          await openCharacterHeaderMenu(tester);

          for (final label in ['Modifier', 'Exporter en XML']) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(label),
                matching: find.byType(RichText),
              ),
            );
            expect(paragraph.text.style?.fontFamily, 'WorkSans', reason: label);
            expect(paragraph.textScaler.scale(10), closeTo(10 * scale, 0.01));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('Marquer comme mort / Ressusciter (menu "…" du bandeau bois)', () {
    testWidgets(
      'affiche "Marquer comme mort" pour un personnage vivant, appelle '
      'setDead(isDead: true) au tap',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        expect(find.text('Marquer comme mort'), findsOneWidget);
        expect(find.text('Ressusciter'), findsNothing);

        await tester.tap(find.text('Marquer comme mort'));
        await tester.pumpAndSettle();

        expect(fakeRepository.setDeadCallCount, 1);
        expect(fakeRepository.lastSetDeadValue, isTrue);
      },
    );

    testWidgets(
      'affiche "Ressusciter" pour un personnage déjà marqué mort, appelle '
      'setDead(isDead: false) au tap',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(isDead: true);

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        expect(find.text('Ressusciter'), findsOneWidget);
        expect(find.text('Marquer comme mort'), findsNothing);

        await tester.tap(find.text('Ressusciter'));
        await tester.pumpAndSettle();

        expect(fakeRepository.setDeadCallCount, 1);
        expect(fakeRepository.lastSetDeadValue, isFalse);
      },
    );

    testWidgets(
      'setDead mis en file (mode hors-ligne) : ne doit PAS promettre une '
      "synchronisation qui n'aura jamais lieu — CharacterRepository.setDead "
      'documente explicitement ne jamais mettre cette écriture en file '
      '(même catégorie que castSpell/useClassFeature, voir '
      '_offlineNotPersistedMessage), le message affiché doit donc être '
      'celui-là et non _offlineQueuedMessage ("sera synchronisé"), qui '
      'induirait le joueur en erreur en lui laissant croire que son '
      "personnage sera marqué mort/ressuscité au retour du réseau alors que "
      'rien ne sera jamais écrit.',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.setDeadOutcomeToReturn = WriteOutcome.rejectedOffline;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Marquer comme mort'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Hors ligne : cette action n'a pas pu être enregistrée. "
            'Réessayez une fois reconnecté.',
          ),
          findsOneWidget,
          reason:
              "setDead() n'étant jamais mis en file côté repository, le "
              'message doit être celui qui ne promet aucune synchro '
              '(convention déjà appliquée à castSpell/useClassFeature) — pas '
              '"sera synchronisé dès que la connexion revient", qui est '
              'trompeur ici.',
        );
        expect(
          find.text(
            'Hors ligne : sera synchronisé dès que la connexion revient.',
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'setDead échoue (CharacterFailure) : affiche le message du repository',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.setDeadErrorToThrow = const CharacterFailure(
          'Impossible de mettre à jour le statut.',
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Marquer comme mort'));
        await tester.pumpAndSettle();

        expect(
          find.text('Impossible de mettre à jour le statut.'),
          findsOneWidget,
        );
      },
    );
  });

  group('Archiver ce personnage / Désarchiver (menu "…" du bandeau bois)', () {
    testWidgets(
      'affiche "Archiver ce personnage" pour un personnage actif, appelle '
      'setArchived(isArchived: true) au tap',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        expect(find.text('Archiver ce personnage'), findsOneWidget);
        expect(find.text('Désarchiver'), findsNothing);

        await tester.tap(find.text('Archiver ce personnage'));
        await tester.pumpAndSettle();

        expect(fakeRepository.setArchivedCallCount, 1);
        expect(fakeRepository.lastSetArchivedValue, isTrue);
      },
    );

    testWidgets(
      'affiche "Désarchiver" pour un personnage déjà archivé, appelle '
      'setArchived(isArchived: false) au tap',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(isArchived: true);

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        expect(find.text('Désarchiver'), findsOneWidget);
        expect(find.text('Archiver ce personnage'), findsNothing);

        await tester.tap(find.text('Désarchiver'));
        await tester.pumpAndSettle();

        expect(fakeRepository.setArchivedCallCount, 1);
        expect(fakeRepository.lastSetArchivedValue, isFalse);
      },
    );

    testWidgets(
      'setArchived mis en file (mode hors-ligne) : même convention que '
      'setDead — jamais mis en file côté repository, le message affiché ne '
      'doit donc jamais promettre une synchronisation ultérieure',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.setArchivedOutcomeToReturn =
            WriteOutcome.rejectedOffline;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Archiver ce personnage'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Hors ligne : cette action n'a pas pu être enregistrée. "
            'Réessayez une fois reconnecté.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('setArchived échoue (CharacterFailure) : affiche le message du '
        'repository', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.setArchivedErrorToThrow = const CharacterFailure(
        'Impossible de mettre à jour le statut.',
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await openCharacterHeaderMenu(tester);

      await tester.tap(find.text('Archiver ce personnage'));
      await tester.pumpAndSettle();

      expect(
        find.text('Impossible de mettre à jour le statut.'),
        findsOneWidget,
      );
      // L'échec ne montre jamais le retour de succès (V5-6).
      expect(find.textContaining('archivé'), findsNothing);
      expect(find.text('ANNULER'), findsNothing);
    });

    group('retour visible (V5-6)', () {
      Future<void> archiveFromMenu(WidgetTester tester) async {
        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);
        await tester.tap(find.text('Archiver ce personnage'));
        await tester.pumpAndSettle();
      }

      testWidgets('archiver : SnackBar « {nom} archivé » avec « Annuler »', (
        tester,
      ) async {
        fakeRepository.detailToReturn = _baseDetail;

        await archiveFromMenu(tester);

        expect(find.text('Halltesse Ambrelune archivé'), findsOneWidget);
        expect(find.text('ANNULER'), findsOneWidget);
      });

      testWidgets('annuler : setArchived(false), fiche relue, réussite '
          'silencieuse', (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        await archiveFromMenu(tester);
        final fetchesBefore = fakeRepository.fetchDetailCallCount;

        await tester.tap(find.text('ANNULER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.setArchivedCallCount, 2);
        expect(fakeRepository.lastSetArchivedValue, isFalse);
        expect(fakeRepository.fetchDetailCallCount, greaterThan(fetchesBefore));
        expect(find.text('Halltesse Ambrelune archivé'), findsNothing);
      });

      testWidgets('annuler hors ligne : message habituel, reste archivé', (
        tester,
      ) async {
        fakeRepository.detailToReturn = _baseDetail;
        await archiveFromMenu(tester);
        fakeRepository.setArchivedOutcomeToReturn =
            WriteOutcome.rejectedOffline;
        final fetchesBefore = fakeRepository.fetchDetailCallCount;

        await tester.tap(find.text('ANNULER'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Hors ligne : cette action n'a pas pu être enregistrée. "
            'Réessayez une fois reconnecté.',
          ),
          findsOneWidget,
        );
        expect(fakeRepository.fetchDetailCallCount, fetchesBefore);
      });

      testWidgets('annuler en échec : message d\'erreur', (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        await archiveFromMenu(tester);
        fakeRepository.setArchivedErrorToThrow = const CharacterFailure(
          'Impossible de mettre à jour le statut.',
        );

        await tester.tap(find.text('ANNULER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Impossible de mettre à jour le statut.'),
          findsOneWidget,
        );
      });

      testWidgets('désarchiver : SnackBar simple « {nom} désarchivé », sans '
          'Annuler', (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(isArchived: true);
        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Désarchiver'));
        await tester.pumpAndSettle();

        expect(find.text('Halltesse Ambrelune désarchivé'), findsOneWidget);
        expect(find.text('ANNULER'), findsNothing);
      });

      testWidgets('archiver hors ligne : aucun retour de succès', (
        tester,
      ) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.setArchivedOutcomeToReturn =
            WriteOutcome.rejectedOffline;

        await archiveFromMenu(tester);

        expect(find.text('Halltesse Ambrelune archivé'), findsNothing);
        expect(find.text('ANNULER'), findsNothing);
      });

      testWidgets('anglais : archivé/annuler/désarchivé', (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        await pumpDetail(tester, locale: const Locale('en'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('More options'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive this character'));
        await tester.pumpAndSettle();

        expect(find.text('Halltesse Ambrelune archived'), findsOneWidget);
        expect(find.text('UNDO'), findsOneWidget);

        fakeRepository.detailToReturn = _baseDetail.copyWith(isArchived: true);
        ProviderScope.containerOf(
          tester.element(find.byType(CharacterDetailScreen)),
        ).invalidate(characterDetailProvider('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('More options'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unarchive'));
        await tester.pumpAndSettle();

        expect(find.text('Halltesse Ambrelune unarchived'), findsOneWidget);
      });
    });
  });

  group('Supprimer le personnage (menu "…" du bandeau bois)', () {
    testWidgets(
      'affiche un dialogue de confirmation, annuler ne supprime rien',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Supprimer le personnage'));
        await tester.pumpAndSettle();

        expect(find.text('Supprimer Halltesse Ambrelune ?'), findsOneWidget);

        await tester.tap(find.text('ANNULER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.deleteCharacterCallCount, 0);
        // Toujours sur la fiche, pas de retour à la liste.
        expect(find.text('Liste'), findsNothing);
      },
    );

    testWidgets('confirmer appelle deleteCharacter puis revient à la liste', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await openCharacterHeaderMenu(tester);

      await tester.tap(find.text('Supprimer le personnage'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SUPPRIMER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.deleteCharacterCallCount, 1);
      expect(fakeRepository.lastDeletedCharacterId, '1');
      expect(find.text('Liste'), findsOneWidget);
    });

    testWidgets(
      'deleteCharacter mis en file (mode hors-ligne) : ne doit PAS promettre '
      'une synchronisation qui n\'aura jamais lieu, ni revenir à la liste '
      '(le personnage n\'a pas été supprimé) — même convention que '
      'setDead/setArchived',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.deleteCharacterOutcomeToReturn =
            WriteOutcome.rejectedOffline;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Supprimer le personnage'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SUPPRIMER'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Hors ligne : cette action n'a pas pu être enregistrée. "
            'Réessayez une fois reconnecté.',
          ),
          findsOneWidget,
        );
        expect(find.text('Liste'), findsNothing);
      },
    );

    testWidgets(
      'deleteCharacter échoue (CharacterFailure) : affiche le message du '
      'repository, reste sur la fiche',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.deleteCharacterErrorToThrow = const CharacterFailure(
          'Impossible de supprimer le personnage.',
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await openCharacterHeaderMenu(tester);

        await tester.tap(find.text('Supprimer le personnage'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SUPPRIMER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Impossible de supprimer le personnage.'),
          findsOneWidget,
        );
        expect(find.text('Liste'), findsNothing);
      },
    );
  });

  group('Vitesse / Classe d\'Armure / Inspiration (CharacterStatPillsRow)', () {
    testWidgets(
      'affiche la vitesse résolue (speed), la CA calculée depuis Dex sans '
      'armure équipée (10 + modificateur), et "—" pour une inspiration '
      'inactive',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(speed: 30);

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        expect(find.text('VITESSE'), findsOneWidget);
        expect(find.text('9 m'), findsOneWidget);
        expect(find.text('CA'), findsOneWidget);
        // dex 14 -> modificateur +2, aucune armure équipée -> 10 + 2 = 12.
        // Recherche restreinte à la rangée de tuiles : "12" est aussi la
        // valeur de la caractéristique CON de _baseDetail, affichée par la
        // grille de caractéristiques plus bas sur le même onglet.
        expect(
          find.descendant(
            of: find.byType(CharacterStatPillsRow),
            matching: find.text('12'),
          ),
          findsOneWidget,
        );
        // Initiative = modificateur de Dextérité (dex 14 -> +2).
        expect(find.text('INITIATIVE'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(CharacterStatPillsRow),
            matching: find.text('+2'),
          ),
          findsOneWidget,
        );
        expect(find.text('INSPIRATION'), findsOneWidget);
        expect(find.text('—'), findsOneWidget);
      },
    );

    testWidgets(
      'speed non résolu (race personnalisée/non renseignée) affiche "—" '
      'plutôt qu\'une fausse valeur',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail; // speed: null par défaut

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        expect(find.text('VITESSE'), findsOneWidget);
        // Deux "—" attendus ici : vitesse ET inspiration inactive.
        expect(find.text('—'), findsNWidgets(2));
      },
    );

    testWidgets('inspiration active affiche "✓"', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(inspiration: true);

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('✓'), findsOneWidget);
    });

    testWidgets(
      'taper la tuile "Inspiration" appelle setInspiration avec la valeur '
      'inverse de l\'état courant',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.text('INSPIRATION'));
        await tester.pumpAndSettle();

        expect(fakeRepository.setInspirationCallCount, 1);
        expect(fakeRepository.lastSetInspirationValue, isTrue);
      },
    );

    testWidgets(
      'setInspiration mis en file (hors ligne, T5a) : succès, message '
      '"sera synchronisé", jamais "non enregistré"',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.setInspirationOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.text('INSPIRATION'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Hors ligne : sera synchronisé dès que la connexion revient.',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining("n'a pas pu être enregistrée"),
          findsNothing,
        );
      },
    );

    testWidgets(
      'taper la tuile "CA" ouvre la sheet "Ajustement de CA" pré-remplie '
      'avec le bonus courant',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          armorClassBonus: 2,
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.text('CA'));
        await tester.pumpAndSettle();

        expect(find.text('Ajustement de CA'), findsOneWidget);
        expect(find.text('BONUS'), findsOneWidget);
        expect(find.text('MALUS'), findsOneWidget);
      },
    );

    testWidgets('valider "+3" dans la sheet "Ajustement de CA" appelle '
        'setArmorClassBonus(bonus: 3)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('CA'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('VALIDER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.setArmorClassBonusCallCount, 1);
      expect(fakeRepository.lastSetArmorClassBonusValue, 3);
    });

    testWidgets('"Effacer" dans la sheet "Ajustement de CA" appelle '
        'setArmorClassBonus(bonus: 0)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(armorClassBonus: -2);

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('CA'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('EFFACER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.setArmorClassBonusCallCount, 1);
      expect(fakeRepository.lastSetArmorClassBonusValue, 0);
    });

    testWidgets(
      'setArmorClassBonus mis en file (hors ligne, T5a) : succès, message '
      '"sera synchronisé", jamais "non enregistré"',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.setArmorClassBonusOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.text('CA'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('VALIDER'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Hors ligne : sera synchronisé dès que la connexion revient.',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining("n'a pas pu être enregistrée"),
          findsNothing,
        );
      },
    );
  });

  testWidgets('la pastille PV ouvre la feuille d\'ajustement détaillée', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    // Plus d'icône crayon isolée depuis le composite radial (ticket #340) :
    // toute la pastille PV est tappable, voir `_HpPill`.
    await tester.tap(find.byKey(const Key('characterHpPill')));
    await tester.pumpAndSettle();

    expect(find.text('AJUSTER LES PV'), findsOneWidget);
    expect(find.text('DÉGÂTS'), findsOneWidget);
    expect(find.text('SOINS'), findsOneWidget);
  });

  testWidgets(
    'taper le portrait ouvre le bottom sheet d\'upload, sans "Retirer le '
    'portrait" quand le personnage n\'a pas encore de portrait',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PortraitFrame));
      await tester.pumpAndSettle();

      expect(find.text('Prendre une photo'), findsOneWidget);
      expect(find.text('Choisir dans la galerie'), findsOneWidget);
      expect(find.text('Utiliser une URL'), findsOneWidget);
      expect(find.text('Retirer le portrait'), findsNothing);
    },
  );

  testWidgets('"Retirer le portrait" est proposé quand le personnage a déjà un '
      'portrait, et appelle removePortrait après confirmation', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      portraitUrl: 'https://example.com/halltesse.png',
    );

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PortraitFrame));
    await tester.pumpAndSettle();

    expect(find.text('Retirer le portrait'), findsOneWidget);
    await tester.tap(find.text('Retirer le portrait'));
    await tester.pumpAndSettle();

    expect(find.text('Retirer le portrait ?'), findsOneWidget);
    await tester.tap(find.text('RETIRER'));
    await tester.pumpAndSettle();

    expect(fakeRepository.removePortraitCallCount, 1);
    expect(
      fakeRepository.lastRemovedPortraitUrl,
      'https://example.com/halltesse.png',
    );
    expect(find.text('Portrait retiré.'), findsOneWidget);
  });

  testWidgets('la navigation entre les 5 onglets fonctionne : "Personnage", '
      '"Compétences", "Sorts", "Équip." et "Inventaire" ont chacun un vrai '
      'contenu (ou provisoire pour "Équip."), avec le titre du bandeau qui '
      'suit l\'onglet actif ; le bouton "Histoire" de l\'onglet "Personnage" '
      'ouvre un écran dédié (ticket Project #7 #368)', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      appearanceText: 'Cheveux argentés.',
      // `className` réaliste ("Magicien", forme canonique stockée en base —
      // voir `character_detail_row_mapper.dart`, jamais une forme genrée
      // comme "Magicienne" du reste de `_baseDetail`, pure fantaisie
      // narrative de ce fixture partagé) : nécessaire ici pour que l'onglet
      // "Sorts" retombe sur l'état vide générique « Aucun sort » attendu par ce
      // test plutôt que sur l'état "cette classe ne lance pas de sorts" (voir
      // `character_spells_tab_body.dart`, qui reconnaît les classes lanceuses
      // par leur nom canonique).
      classes: const [
        CharacterDetailClassRow(
          classId: 1,
          hitDie: 8,
          className: 'Magicien',
          level: 5,
          isPrimary: true,
          savingThrowProficiencies: ['int', 'wis'],
        ),
      ],
    );
    final semanticsHandle = tester.ensureSemantics();

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    // Le titre générique "FICHE" n'est plus affiché visuellement sur
    // l'onglet "Personnage" (remplacé dans `WoodBackHeader` par le nom +
    // sous-titre du personnage, correctif visuel ticket Project #7) mais
    // reste l'étiquette d'accessibilité du bandeau (voir
    // `WoodBackHeader.titleContent`).
    expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    expect(find.text('FICHE'), findsNothing);
    expect(find.bySemanticsLabel('FICHE'), findsOneWidget);

    await tester.tap(find.text('APT.'));
    await tester.pumpAndSettle();
    expect(find.text('LES 18 COMPÉTENCES'), findsOneWidget);
    expect(find.text('Halltesse Ambrelune'), findsNothing);
    // "APTITUDES" apparaît 2 fois depuis le `SheetSegmentedControl`
    // "Compétences"/"Aptitudes" de cet onglet (ticket Project #7 #371) :
    // le titre `WoodBackHeader` de cet onglet (déjà "APTITUDES" avant ce
    // chantier) ET le libellé (toujours en majuscules) du second segment,
    // non sélectionné par défaut mais déjà dans l'arbre.
    expect(find.text('APTITUDES'), findsNWidgets(2));
    expect(find.text('FICHE'), findsNothing);

    await tester.tap(find.text('SORTS'));
    await tester.pumpAndSettle();
    // Preuve que l'onglet a bien basculé sur `CharacterSpellsTabBody` (voir
    // `character_spells_tab_body_test.dart` pour le détail de ce contenu) :
    // aucun sort sur `_baseDetail` -> état vide de l'onglet Sorts. Le
    // libellé de l'onglet et le titre du bandeau sont tous les deux "SORTS"
    // (seul onglet dans ce cas, voir `CharacterDetailTab.spells`) : 2
    // occurrences de "SORTS" à ce stade (bouton actif + bandeau), le titre
    // du bandeau est vérifié précisément via `WoodBackHeader`.
    expect(find.text('Aucun sort'), findsOneWidget);
    expect(find.text('LES 18 COMPÉTENCES'), findsNothing);
    expect(find.text('SORTS'), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(WoodBackHeader),
        matching: find.text('SORTS'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('ÉQUIP.'));
    await tester.pumpAndSettle();
    // Preuve que l'onglet a bien basculé sur `CharacterEquipmentTabBody`
    // (ticket Project #7 #370, contenu réel — contre l'état provisoire du
    // ticket #368) : la tuile de résumé et la carte "ÉQUIPEMENT PORTÉ" sont
    // propres à cet onglet, voir `character_equipment_tab_body_test.dart`
    // pour le détail de ce contenu.
    expect(find.text('ÉQUIPEMENT'), findsOneWidget);
    expect(find.text('CHARGE'), findsOneWidget);
    expect(find.text('ÉQUIPEMENT PORTÉ'), findsOneWidget);

    await tester.tap(find.text('SAC'));
    await tester.pumpAndSettle();
    // Rangée de stat boxes toujours affichée, même sans monnaie/inventaire
    // (voir `character_inventory_tab_body_test.dart` pour le détail de ce
    // contenu) : "0" (PO) prouve que l'onglet a bien basculé sur
    // `CharacterInventoryTabBody`, pas sur un autre onglet.
    expect(find.text("PIÈCES D'OR"), findsOneWidget);
    expect(find.byKey(CharacterInventoryHeaderActions.addKey), findsOneWidget);
    // Libellé de l'onglet et titre du bandeau.
    expect(find.text('SAC'), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(WoodBackHeader),
        matching: find.text('SAC'),
      ),
      findsOneWidget,
    );

    // "Histoire" n'est plus un onglet (ticket Project #7 #368) : retour sur
    // "Personnage" pour atteindre le bouton dédié de
    // `CharacterRestAndConditionsRow`.
    await tester.tap(find.text('PERSO'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(HistoryButton));
    await tester.pumpAndSettle();
    // Preuve que le bouton a bien ouvert `showCharacterStoryScreen` (voir
    // `character_story_tab_body_test.dart` pour le détail de ce contenu).
    expect(find.text('APPARENCE PHYSIQUE'), findsOneWidget);
    expect(find.text('Cheveux argentés.'), findsOneWidget);
    expect(find.text('HISTOIRE'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    expect(find.text('FICHE'), findsNothing);
    expect(find.bySemanticsLabel('FICHE'), findsOneWidget);
    semanticsHandle.dispose();
  });

  group('migration de cache : retrait de CharacterDetailTab.story (ticket '
      'Project #7 #368, chantier "Fiche V3")', () {
    // Point relevé par `qa-testeur` (21/12/2026) : un personnage ouvert
    // hors-ligne avec l'ancien onglet "Histoire" en cache local ne doit
    // pas crasher au retrait de `CharacterDetailTab.story`. Investigation
    // (grep complet de `lib/`) : AUCUN mécanisme de ce dépôt ne
    // sérialise/restaure jamais une valeur de `CharacterDetailTab` —
    // `_tab` (`_CharacterDetailScreenState`/
    // `_SharedCharacterViewScreenState`) est un simple champ `State` en
    // mémoire, toujours réinitialisé à `CharacterDetailTab.character` à
    // la construction de l'écran (ligne `CharacterDetailTab _tab =
    // CharacterDetailTab.character;`) ; ni `character_last_opened_provider.dart`
    // (qui ne stocke qu'un horodatage `{characterId: epochMs}`, jamais un
    // onglet), ni le cache hors-ligne `drift`, ni `RestorationMixin`/
    // `PageStorageKey` (aucun des deux dans ce dépôt) ne portent la
    // moindre trace d'un onglet actif persisté. Ce test documente donc
    // l'ABSENCE de ce risque plutôt qu'une migration qui n'a rien à
    // migrer : il fige le contrat (5 valeurs, dans cet ordre précis,
    // aucune nommée "story") pour qu'une régression future (qui
    // réintroduirait un tel mécanisme sans y penser) soit détectée ici.
    test('CharacterDetailTab expose exactement 5 valeurs, dans l\'ordre '
        'Perso/Apt./Sorts/Équip./Sac, aucune nommée "story"', () {
      expect(CharacterDetailTab.values, hasLength(5));
      expect(CharacterDetailTab.values.map((t) => t.name), [
        'character',
        'skills',
        'spells',
        'equipment',
        'inventory',
      ]);
      expect(CharacterDetailTab.values.any((t) => t.name == 'story'), isFalse);
    });

    testWidgets('une fiche fraîchement ouverte démarre toujours sur l\'onglet '
        '"Personnage", jamais sur un onglet restauré depuis un état '
        'antérieur quelconque', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;
      final semanticsHandle = tester.ensureSemantics();

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('FICHE'), findsOneWidget);
      expect(find.byType(HistoryButton), findsOneWidget);
      semanticsHandle.dispose();
    });
  });

  group('icônes du bandeau bois par onglet (recettage direction-artistique '
      'du 13/09)', () {
    testWidgets(
      'icône recherche de l\'onglet "Compétences" donne le focus au champ '
      'de recherche de cet onglet',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('APT.'));
        await tester.pumpAndSettle();

        final searchField = find.widgetWithText(
          TextField,
          'Rechercher une compétence',
        );
        expect(
          tester.widget<TextField>(searchField).focusNode?.hasFocus,
          isFalse,
        );

        await tester.tap(find.byTooltip('Rechercher'));
        await tester.pumpAndSettle();

        expect(
          tester.widget<TextField>(searchField).focusNode?.hasFocus,
          isTrue,
        );
      },
    );

    testWidgets('critère 28 (ticket #417) : loupe de 18 des onglets « Apt. » '
        'et « Sorts », centre à 25 du bord droit, zone de 44×44, sans icône '
        '« Infos »', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
      );
      await pumpDetail(tester);
      await tester.pumpAndSettle();

      for (final tab in ['APT.', 'SORTS']) {
        await tester.tap(find.text(tab).first);
        await tester.pumpAndSettle();
        final header = find.byType(WoodBackHeader);
        final buttons = find.descendant(
          of: header,
          matching: find.byType(WoodHeaderIconButton),
        );
        expect(buttons, findsOneWidget, reason: tab);
        // Retour et loupe, rien d'autre.
        expect(
          find.descendant(of: header, matching: find.byType(IconButton)),
          findsNWidgets(2),
          reason: tab,
        );
        final box = tester.getRect(buttons);
        expect(box.size, const Size.square(44), reason: tab);
        expect(box.right, 800, reason: tab);
        final glyph = find.descendant(
          of: buttons,
          matching: find.byType(SheetGlyphIcon),
        );
        expect(tester.widget<SheetGlyphIcon>(glyph).glyph, SheetGlyph.search);
        expect(tester.getSize(glyph), const Size.square(18), reason: tab);
        expect(800 - tester.getCenter(glyph).dx, 25, reason: tab);
      }
    });

    testWidgets('icône recherche de l\'onglet "Sorts" ouvre le champ '
        '"Rechercher un sort" de cet onglet et lui donne le focus', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();

      final searchField = find.widgetWithText(TextField, 'Rechercher un sort');
      expect(searchField, findsNothing);

      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(searchField).focusNode?.hasFocus, isTrue);
    });

    testWidgets(
      'loupe de l\'onglet « Sac » : ouvre la recherche par nom ; plus '
      'd\'icône filtre (ticket #416)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 1,
              name: 'Dague',
              category: 'arme',
              quantity: 1,
              equipped: false,
            ),
            CharacterInventoryItem(
              id: 'inv-2',
              itemId: 2,
              name: 'Corde',
              category: 'equipement_general',
              quantity: 1,
              equipped: false,
            ),
          ],
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAC'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Filtrer'), findsNothing);
        expect(find.byIcon(Icons.filter_list), findsNothing);

        await tester.tap(find.byTooltip('Rechercher'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'cor');
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Corde'), findsOneWidget);
        expect(find.text('Dague'), findsNothing);
      },
    );

    testWidgets('onglets « Apt. » et « Sorts » : rechargement en échec, la '
        'loupe disparaît avec le contenu, et revient avec lui', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
      );
      await pumpDetail(tester);
      await tester.pumpAndSettle();
      final loupe = find.byType(WoodHeaderIconButton);
      for (final (tab, content) in [
        ('APT.', 'LES 18 COMPÉTENCES'),
        ('SORTS', 'Bouclier'),
      ]) {
        await tester.tap(find.text(tab).first);
        await tester.pumpAndSettle();
        expect(find.text(content), findsOneWidget, reason: tab);
        expect(loupe, findsOneWidget, reason: tab);

        fakeRepository.detailErrorToThrow = const CharacterFailure(
          'Une erreur est survenue. Réessayez.',
        );
        invalidateDetail(tester);
        await tester.pumpAndSettle();
        expect(find.text(content), findsNothing, reason: tab);
        expect(loupe, findsNothing, reason: tab);

        fakeRepository.detailErrorToThrow = null;
        invalidateDetail(tester);
        await tester.pumpAndSettle();
        expect(find.text(content), findsOneWidget, reason: tab);
        expect(loupe, findsOneWidget, reason: tab);
      }
    });

    testWidgets('onglet « Sorts » sans aucun sort : pas de loupe', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail;
      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      expect(find.byType(WoodHeaderIconButton), findsNothing);
    });

    testWidgets('onglet « Sac » : rechargement en échec, la loupe et le « + » '
        'disparaissent avec le contenu, et reviennent avec lui', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        inventory: const [
          CharacterInventoryItem(
            id: 'inv-1',
            itemId: 1,
            name: 'Dague',
            category: 'arme',
            quantity: 1,
            equipped: false,
          ),
        ],
      );
      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAC'));
      await tester.pumpAndSettle();
      final actions = find.byType(CharacterInventoryHeaderActions);
      expect(actions, findsOneWidget);

      fakeRepository.detailErrorToThrow = const CharacterFailure(
        'Une erreur est survenue. Réessayez.',
      );
      invalidateDetail(tester);
      await tester.pumpAndSettle();
      expect(find.text('Dague'), findsNothing);
      expect(actions, findsNothing);

      fakeRepository.detailErrorToThrow = null;
      invalidateDetail(tester);
      await tester.pumpAndSettle();
      expect(find.text('Dague'), findsOneWidget);
      expect(actions, findsOneWidget);
    });

    testWidgets(
      'onglet "Personnage" : icône "Modifier"/crayon absente (aucun écran '
      'd\'édition d\'identité n\'existe encore dans ce dépôt — voir le '
      'rapport de la tâche qui a introduit ce recettage)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        // Note : plus d'icône crayon isolée "Ajuster PV" depuis le composite
        // radial (ticket #340, toute la pastille PV est tappable) — seule
        // l'absence du tooltip "Modifier"
        // est vérifiée ici.
        expect(find.byTooltip('Modifier'), findsNothing);
      },
    );
  });

  testWidgets('écran "Histoire" (bouton dédié de l\'onglet "Personnage", '
      'ticket Project #7 #368) : aucune icône "Modifier" sur son bandeau '
      'bois (recettage direction-artistique du 13/09) — taper une carte de '
      'champ ouvre directement la sheet d\'édition préremplie, un succès '
      'invalide la fiche et affiche le SnackBar de confirmation', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      appearanceText: 'Cheveux argentés.',
    );

    await pumpDetail(tester);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Modifier'), findsNothing);

    await tester.tap(find.byType(HistoryButton));
    await tester.pumpAndSettle();
    // Plus d'icône crayon sur ce bandeau bois — retirée au profit de
    // cartes de champ individuellement tappables (voir
    // `character_story_tab_body.dart`).
    expect(find.byTooltip('Modifier'), findsNothing);

    await tester.tap(find.text('Cheveux argentés.'));
    await tester.pumpAndSettle();

    expect(find.text("MODIFIER L'HISTOIRE"), findsOneWidget);
    expect(
      tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .first
          .controller!
          .text,
      'Cheveux argentés.',
    );

    await tester.tap(primarySheetButton('ENREGISTRER'));
    await tester.pumpAndSettle();

    expect(fakeRepository.updateStoryFieldsCallCount, 1);
    expect(fakeRepository.lastUpdatedStoryAppearanceText, 'Cheveux argentés.');
    expect(
      fakeRepository.fetchDetailCallCount,
      greaterThan(1),
      reason:
          'un succès doit invalider `characterDetailProvider`, '
          'déclenchant un refetch',
    );
    expect(find.text('Histoire mise à jour.'), findsOneWidget);
  });

  group('montée de niveau manuelle (ticket #341, feuille Classes & niveaux '
      'depuis le ticket #340)', () {
    testWidgets(
      'tap sur la bulle de niveau ouvre la feuille "Classes & niveaux", '
      'dont le bouton "MONTER DE NIVEAU" ouvre le flux ciblant totalLevel + 1',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        // Zone de tap dédiée (`_LevelBubbleTapTarget`, correctif
        // direction-artistique ticket #340, repli 320dp) : le visuel
        // `characterLevelBubble` n'est plus interactif, voir
        // `character_radial_vitals_hub_test.dart`.
        await tester.tap(
          find.byKey(const Key('characterLevelBubbleTapTarget')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Classes & niveaux'), findsOneWidget);
        // `SheetButton` affiche son libellé en majuscules.
        expect(find.text('MONTER DE NIVEAU'), findsOneWidget);

        await tester.tap(find.text('MONTER DE NIVEAU'));
        await tester.pumpAndSettle();

        expect(find.text('Montée de niveau : 6'), findsOneWidget);
      },
    );

    testWidgets(
      'tap sur la ligne de pastilles de classe (multiclasse) ouvre la même '
      'feuille que la bulle de niveau',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 3,
              isPrimary: true,
              savingThrowProficiencies: ['str', 'con'],
            ),
            CharacterDetailClassRow(
              classId: 2,
              hitDie: 6,
              className: 'Magicien',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: ['int', 'wis'],
            ),
          ],
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(CharacterClassPillsRow));
        await tester.pumpAndSettle();

        expect(find.text('Classes & niveaux'), findsOneWidget);
        // Dé de vie des 2 classes, badge "PRINCIPALE" sur le Guerrier.
        expect(find.text('Dé de vie : d10'), findsOneWidget);
        expect(find.text('Dé de vie : d6'), findsOneWidget);
        expect(find.text('PRINCIPALE'), findsOneWidget);
      },
    );
  });

  group('PV mis en file hors ligne (registre de dette technique)', () {
    testWidgets('fiche rouverte hors ligne : affiche les PV renvoyés par le '
        'dépôt (file superposée), et l\'ajustement suivant en repart', (
      tester,
    ) async {
      // Ce que `SupabaseCharacterRepository.fetchCharacterDetail` renvoie
      // pour une fiche dont 15 PV sont en file (voir
      // `character_repository_pending_writes_test.dart`).
      fakeRepository.detailToReturn = _baseDetail.copyWith(currentHp: 15);
      fakeRepository.updateHpOutcomeToReturn = WriteOutcome.queued;

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      expect(find.text('15 / 30 PV'), findsOneWidget);

      await healOneHpFromSheet(tester);

      expect(fakeRepository.lastUpdatedCurrentHp, 16);
      expect(find.text('16 / 30 PV'), findsOneWidget);
    });

    testWidgets(
      'PV mis en file puis synchronisés au retour du réseau : la fiche '
      'relue porte la même valeur, aucun saut visible, et l\'ajustement '
      'suivant en repart',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.updateHpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await healOneHpFromSheet(tester);
        expect(find.text('19 / 30 PV'), findsOneWidget);

        fakeRepository.detailToReturn = _baseDetail.copyWith(currentHp: 19);
        fakeRepository.updateHpOutcomeToReturn = WriteOutcome.synced;
        invalidateDetail(tester);
        await tester.pump();
        expect(find.text('19 / 30 PV'), findsOneWidget);
        expect(find.text('18 / 30 PV'), findsNothing);
        await tester.pumpAndSettle();
        expect(find.text('19 / 30 PV'), findsOneWidget);

        fakeRepository.detailToReturn = _baseDetail.copyWith(currentHp: 20);
        await healOneHpFromSheet(tester);

        expect(fakeRepository.lastUpdatedCurrentHp, 20);
        expect(find.text('20 / 30 PV'), findsOneWidget);
      },
    );

    testWidgets(
      'synchro en échec (aucune invalidation) : les PV en attente restent '
      'affichés et les ajustements hors ligne suivants se cumulent',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.updateHpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await healOneHpFromSheet(tester);
        await healOneHpFromSheet(tester);

        expect(fakeRepository.updateHpCallCount, 2);
        expect(fakeRepository.lastUpdatedCurrentHp, 20);
        expect(find.text('20 / 30 PV'), findsOneWidget);
        expect(fakeRepository.fetchDetailCallCount, 1);
      },
    );
  });

  group('bouton "Repos" unique et feuille "Repos"', () {
    testWidgets('le bouton "Repos" ouvre RestSheet avec les PV actuels/max, '
        'présélectionnée sur "Repos long" par défaut (demande utilisateur du '
        '15/09 : remplace les deux boutons "Repos court"/"Repos long" — le '
        'choix du type se fait désormais uniquement via la bascule segmentée '
        'de la sheet)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();

      // Le libellé du bouton "Repos" (ticket Project #7 #346, point 7 :
      // `RestPillButton` n'affiche plus "REPOS" en majuscules) reste monté
      // sous la feuille, dont le titre est en majuscules.
      expect(find.text('Repos'), findsOneWidget);
      expect(find.text('REPOS'), findsOneWidget);
      expect(find.text('PV actuels : 18 / 30'), findsOneWidget);
    });

    // Ticket Project #7 #417 : le repos long n'annonce que ce que le
    // personnage a vraiment.
    const slot = CharacterSpellSlot(level: 1, total: 4, used: 1);
    const spentSlots = CharacterSpellSlot(level: 1, total: 0, used: 0);
    for (final (name, detail, expected) in [
      ('ni emplacement ni PV temporaires', _baseDetail, <String>[]),
      (
        'emplacements de sorts',
        _baseDetail.copyWith(spellSlots: const [slot]),
        ['EMPLACEMENTS'],
      ),
      (
        'lignes d\'emplacements à 0',
        _baseDetail.copyWith(spellSlots: const [spentSlots]),
        <String>[],
      ),
      (
        'magie de pacte seule',
        _baseDetail.copyWith(pactSpellSlot: slot),
        ['EMPLACEMENTS'],
      ),
      (
        'PV temporaires',
        _baseDetail.copyWith(temporaryHp: 5),
        ['PV TEMPORAIRES'],
      ),
    ]) {
      testWidgets('tuiles du repos long : $name', (tester) async {
        fakeRepository.detailToReturn = detail;
        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Repos'));
        await tester.pumpAndSettle();

        final sheet = find.byType(BottomSheet);
        expect(
          find.descendant(of: sheet, matching: find.text('PV APRÈS REPOS')),
          findsOneWidget,
        );
        for (final label in ['EMPLACEMENTS', 'PV TEMPORAIRES']) {
          expect(
            find.descendant(of: sheet, matching: find.text(label)),
            expected.contains(label) ? findsOneWidget : findsNothing,
            reason: label,
          );
        }
        expect(
          find.descendant(
            of: sheet,
            matching: find.textContaining('réinitialise les emplacements'),
          ),
          expected.contains('EMPLACEMENTS') ? findsOneWidget : findsNothing,
        );
      });
    }

    // Ticket Project #7 #358 (demande de Matthias du 16/12/2026) : annule
    // les 3 branchements des tickets #340/#350/#354 (largeur de "Repos"
    // variable, styles de chip/bouton "+" différents pour 1 condition) —
    // comportement UNIQUE quel que soit le nombre de conditions actives.
    group('ligne "Repos" + "État" unifiée, quel que soit le nombre de '
        'conditions actives (ticket Project #7 #358)', () {
      // Boucle à l'EXTÉRIEUR de `testWidgets` (une invocation par cas, même
      // patron que le groupe "V3-4" de `condition_chips_test.dart`) : enchaîner
      // plusieurs `pumpDetail` DANS un seul test n'est pas un patron déjà
      // éprouvé dans ce fichier et s'est avéré peu fiable en pratique (le
      // second `pumpDetail` ne relit pas toujours la nouvelle fiche posée sur
      // `fakeRepository.detailToReturn`) — une invocation par cas l'évite.
      for (final entry in const <String, List<ConditionType>>{
        '0 condition': [],
        '1 condition': [ConditionType.poisoned],
        '2 conditions': [ConditionType.poisoned, ConditionType.prone],
      }.entries) {
        testWidgets(
          '${entry.key} : le bouton "Repos" fait TOUJOURS exactement 74dp, '
          'le séparateur vertical dividerMuted est TOUJOURS présent, '
          'toujours `ConditionDotChip` + `ConditionsAddSquareButton` — plus '
          'jamais `ConditionSoloChip`/`ConditionsAddFixedButton` (retirés, '
          'aucun appelant restant)',
          (tester) async {
            fakeRepository.detailToReturn = _baseDetail.copyWith(
              conditions: entry.value,
            );

            await pumpDetail(tester);
            await tester.pumpAndSettle();

            final width = tester.getSize(find.byType(RestButton)).width;
            expect(width, 74);
            final dividers = tester
                .widgetList<Container>(find.byType(Container))
                .where((c) => c.color == AppColors.dividerMuted);
            expect(dividers, hasLength(1));
            expect(
              dividers.single.constraints,
              const BoxConstraints.tightFor(width: 1, height: 22),
            );
            expect(
              find.byType(ConditionDotChip),
              findsNWidgets(entry.value.length),
            );
            expect(find.byType(ConditionsAddSquareButton), findsOneWidget);
            expect(find.byType(ConditionsScrollStrip), findsOneWidget);
          },
        );
      }

      testWidgets(
        'peu de conditions (2, tient largement dans la largeur dispo) : le '
        'bouton "+" vient APRÈS la bande, collé à elle (espace AppSpacing.xs '
        'exact), de la place libre reste à droite du bouton — jamais de '
        'chevron (ticket Project #7 #358, points 3 et 4 : `Flexible`, pas '
        '`Expanded`, sur `ConditionsScrollStrip`)',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetail.copyWith(
            conditions: const [ConditionType.poisoned, ConditionType.prone],
          );

          await pumpDetail(tester);
          await tester.pumpAndSettle();

          final stripRect = tester.getRect(find.byType(ConditionsScrollStrip));
          final buttonRect = tester.getRect(
            find.byType(ConditionsAddSquareButton),
          );

          expect(
            stripRect.left,
            lessThan(buttonRect.left),
            reason:
                'la bande défilante doit être placée avant le bouton "+" '
                'dans la ligne, pas après',
          );
          // Collé : l'espacement entre la bande et le bouton est EXACTEMENT
          // le `SizedBox(width: AppSpacing.xs)` de `_RestAndConditionsRow`,
          // pas un grand espace vide.
          expect(buttonRect.left - stripRect.right, 4);
          // Écran de test 800dp large (voir `pumpDetail`), padding de page
          // `AppSpacing.lg` (22dp) : il reste largement plus de 50dp libres
          // après le bouton, la bande n'ayant pas été étirée pour le
          // repousser au bord droit de la carte (régression visée par ce
          // ticket, cf. `Expanded` avant correctif).
          expect(800 - 22 - buttonRect.right, greaterThan(50));
          expect(find.byIcon(Icons.chevron_right), findsNothing);
        },
      );

      testWidgets(
        'beaucoup de conditions (les 14, ne tiennent pas dans la largeur '
        'dispo) : chevron affiché, le bouton "+" reste collé au bord droit '
        'de la carte (la bande a dû rétrécir sous sa largeur naturelle pour '
        'lui laisser la place, ticket Project #7 #358, point 4)',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetail.copyWith(
            conditions: ConditionType.values,
          );

          await pumpDetail(tester);
          await tester.pumpAndSettle();

          expect(find.byIcon(Icons.chevron_right), findsOneWidget);
          expect(
            find.byType(ConditionDotChip),
            findsNWidgets(ConditionType.values.length),
          );
          final buttonRect = tester.getRect(
            find.byType(ConditionsAddSquareButton),
          );
          // Plus d'espace libre notable après le bouton : le total
          // (Repos + bande + bouton) occupe toute la largeur disponible.
          expect(800 - 22 - buttonRect.right, lessThan(5));
        },
      );
    });

    testWidgets('D187 : un repos refusé car un repos est déjà en attente '
        '(restAlreadyPending) affiche le message dédié, annule l\'affichage '
        'optimiste et ne dit jamais « effectué »', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.applyRestOutcomeToReturn = WriteOutcome.restAlreadyPending;

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(
        find.text(
          'Un repos est déjà en attente de synchronisation pour ce '
          "personnage. Attendez le retour de la connexion avant d'en faire "
          'un autre.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('effectué'), findsNothing);
      expect(
        find.text('30 / 30 PV'),
        findsNothing,
        reason: 'PV optimistes du repos long annulés',
      );
    });

    testWidgets('appliquer directement (segment "Repos long" par défaut) '
        'appelle applyRest(RestType.long), rafraîchit la fiche et affiche la '
        'confirmation', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(fakeRepository.lastAppliedRestType, RestType.long);
      expect(fakeRepository.lastAppliedRestClassName, 'Magicienne');
      expect(fakeRepository.fetchDetailCallCount, greaterThan(1));
      expect(
        find.text('Repos long effectué. PV restaurés au maximum.'),
        findsOneWidget,
      );
      // Bascule optimiste immédiate du bandeau PV (résultat connu à
      // l'avance pour un repos long), avant même que le rafraîchissement
      // réseau ne confirme la même valeur.
      expect(find.text('30 / 30 PV'), findsOneWidget);
    });

    testWidgets('personnage multiclassé (Guerrier 5 / Magicien 3) : après un '
        'repos long, la fiche affiche les emplacements restaurés du Magicien '
        '(surcouche optimiste d\'un lancer purgée, fiche rechargée) et passe '
        'le nom de la classe primaire au dépôt', (tester) async {
      final multiclassDetail = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 10,
            className: 'Guerrier',
            level: 5,
            isPrimary: true,
            savingThrowProficiencies: ['str', 'con'],
          ),
          CharacterDetailClassRow(
            classId: 2,
            hitDie: 6,
            className: 'Magicien',
            level: 3,
            isPrimary: false,
            savingThrowProficiencies: ['int', 'wis'],
          ),
        ],
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.prepared,
          ),
          CharacterSpellEntry(
            id: 2,
            name: 'Image miroir',
            level: 2,
            school: 'Illusion',
            status: SpellStatus.prepared,
          ),
        ],
        spellSlots: const [
          CharacterSpellSlot(level: 1, total: 4, used: 3),
          CharacterSpellSlot(level: 2, total: 2, used: 1),
        ],
      );
      fakeRepository.detailToReturn = multiclassDetail;
      fakeRepository.detailAfterRest = multiclassDetail.copyWith(
        currentHp: multiclassDetail.maxHp,
        spellSlots: const [
          CharacterSpellSlot(level: 1, total: 4, used: 0),
          CharacterSpellSlot(level: 2, total: 2, used: 0),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      // Lance "Image miroir" (niveau 2, seul niveau d'emplacement éligible
      // donc pas de sheet de choix) : dernier emplacement de niveau 2
      // consommé, la surcouche optimiste locale passe à 2 utilisés sur 2.
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Image miroir'));
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();
      expect(fakeRepository.castSpellCallCount, 1);
      expect(
        find.bySemanticsLabel('Niveau 1 : 1 sur 4 emplacements disponibles'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Niveau 2 : 0 sur 2 emplacements disponibles'),
        findsOneWidget,
      );

      await tester.tap(find.text('PERSO'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(fakeRepository.lastAppliedRestType, RestType.long);
      expect(fakeRepository.lastAppliedRestClassName, 'Guerrier');

      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Niveau 1 : 4 sur 4 emplacements disponibles'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Niveau 2 : 2 sur 2 emplacements disponibles'),
        findsOneWidget,
      );
    });

    // Scenario bout-en-bout (QA, voir docs/dette-technique.md pour le
    // contexte du chantier) : jusqu'ici seul `rest_sheet_test.dart`
    // verifiait la construction de ces deux maps par la feuille elle-meme
    // -- ce groupe verifie que le reste de la chaine
    // (`_RestSheetContentState._apply` -> `_CharacterDetailScreenState
    // ._applyRest`/`._onRestApplied` -> `CharacterRepository.applyRest`)
    // transmet fidelement ce que le joueur a choisi, sans jamais inverser
    // depende/recupere (les deux sont des `Map<String, int>`, un copier-
    // coller fautif entre les deux ne serait jamais detecte par
    // `flutter analyze`).
    testWidgets('personnage multiclasse (Guerrier 5 / Magicien 3) : repos '
        'court avec dés dépensés dans LES DEUX classes transmet '
        'hitDiceSpentByClassId/appliedGain fidèlement au dépôt', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 10,
            className: 'Guerrier',
            level: 5,
            isPrimary: true,
            savingThrowProficiencies: ['str', 'con'],
            hitDiceSpent: 1,
          ),
          CharacterDetailClassRow(
            classId: 2,
            hitDie: 6,
            className: 'Magicien',
            level: 3,
            isPrimary: false,
            savingThrowProficiencies: ['int', 'wis'],
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();

      // Guerrier (premier pool) : 1 dé. Magicien (second pool) : 2 dés.
      await tester.tap(find.bySemanticsLabel('Augmenter').at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      // Valeur moyenne : déterministe (contrairement à "Lancer les dés"),
      // pour que [lastAppliedAppliedGain] soit vérifiable sans dépendre
      // d'une graine aléatoire.
      await tester.tap(find.text('VALEUR MOYENNE'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(fakeRepository.lastAppliedRestType, RestType.short);
      expect(fakeRepository.lastAppliedHitDiceSpentByClassId, {'1': 1, '2': 2});
      // d10 moyenne (6) + modificateur Con (+1) = 7 ; d6 moyenne (4) + 1 =
      // 5, deux fois = 10 ; brut 17, plafonné à la marge réelle (18 -> 30 =
      // 12).
      expect(fakeRepository.lastAppliedAppliedGain, 12);
      // Toujours vide pour un repos court (voir `RestSheetResult`) : ne
      // doit jamais fuiter une valeur résiduelle d'un repos long précédent.
      expect(fakeRepository.lastAppliedHitDiceRecoveredByClassId, const {});
    });

    testWidgets('personnage multiclasse (Guerrier 5 / Magicien 3) : repos '
        'long avec récupération insuffisante affiche le choix de '
        'répartition et transmet hitDiceRecoveredByClassId au dépôt', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 10,
            className: 'Guerrier',
            level: 5,
            isPrimary: true,
            savingThrowProficiencies: ['str', 'con'],
            hitDiceSpent: 3,
          ),
          CharacterDetailClassRow(
            classId: 2,
            hitDie: 6,
            className: 'Magicien',
            level: 3,
            isPrimary: false,
            savingThrowProficiencies: ['int', 'wis'],
            hitDiceSpent: 2,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();

      // Niveau total 8 -> récupéré = max(1, 8 ~/ 2) = 4, insuffisant face
      // aux 5 dés dépensés (3 + 2) répartis sur deux pools réellement
      // concernés : la feuille doit proposer le choix de répartition.
      expect(
        find.text(
          'Dés de vie récupérés : 4 — répartissez-les entre vos classes',
        ),
        findsOneWidget,
      );

      // Répartition par défaut gardée telle quelle (Guerrier 3, Magicien
      // 1 — voir `rest_sheet_test.dart` pour la même règle isolée).
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(fakeRepository.lastAppliedRestType, RestType.long);
      expect(fakeRepository.lastAppliedHitDiceRecoveredByClassId, {
        '1': 3,
        '2': 1,
      });
      // Toujours vide pour un repos long (voir `RestSheetResult`).
      expect(fakeRepository.lastAppliedHitDiceSpentByClassId, const {});
      expect(fakeRepository.lastAppliedAppliedGain, 0);
    });

    testWidgets('repos long avec "Changer mes sorts" : ouvre la sheet '
        '"PRÉPARER MES SORTS" une fois le repos appliqué', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CHANGER MES SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(find.text('PRÉPARER MES SORTS'), findsOneWidget);
      expect(find.text('Bouclier'), findsOneWidget);
    });

    testWidgets('repos long d\'un Barde (sorts connus, rien à préparer) : '
        'aucune offre "Changer mes sorts", aucune sheet de préparation', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 8,
            className: 'Barde',
            level: 5,
            isPrimary: true,
            savingThrowProficiencies: ['dex', 'cha'],
          ),
        ],
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Charme-personne',
            level: 1,
            school: 'Enchantement',
            status: SpellStatus.known,
            requiresPreparation: false,
          ),
          CharacterSpellEntry(
            id: 2,
            name: 'Héroïsme',
            level: 1,
            school: 'Enchantement',
            status: SpellStatus.prepared,
            requiresPreparation: false,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      expect(find.text('CHANGER MES SORTS'), findsNothing);
      expect(find.text('GARDER MA LISTE'), findsNothing);
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(find.text('PRÉPARER MES SORTS'), findsNothing);
    });

    testWidgets('repos long d\'un Barde + Clerc avec "Changer mes sorts" : '
        'la sheet ne propose que les sorts qui se préparent', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Charme-personne',
            level: 1,
            school: 'Enchantement',
            status: SpellStatus.known,
            requiresPreparation: false,
          ),
          CharacterSpellEntry(
            id: 2,
            name: 'Soins',
            level: 1,
            school: 'Évocation',
            status: SpellStatus.known,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CHANGER MES SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(find.text('PRÉPARER MES SORTS'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CheckableOptionTile),
          matching: find.text('Soins'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(CheckableOptionTile),
          matching: find.text('Charme-personne'),
        ),
        findsNothing,
      );
    });

    testWidgets('repos long avec "Garder ma liste" (défaut) : aucune sheet de '
        'préparation', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      expect(find.text('GARDER MA LISTE'), findsOneWidget);
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(find.text('PRÉPARER MES SORTS'), findsNothing);
    });

    testWidgets('choisir le segment "Repos court" dans la sheet puis appliquer '
        'appelle applyRest(RestType.short) et affiche une confirmation sobre', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyRestCallCount, 1);
      expect(fakeRepository.lastAppliedRestType, RestType.short);
      expect(find.text('Repos court effectué.'), findsOneWidget);
    });

    testWidgets('un échec de applyRest affiche un SnackBar d\'erreur', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.applyRestErrorToThrow = const CharacterFailure(
        "Impossible d'effectuer le repos. Réessayez.",
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(
        find.text("Impossible d'effectuer le repos. Réessayez."),
        findsOneWidget,
      );
    });
  });

  group('lancer un sort (increment 1 — actions d\'écriture)', () {
    Future<void> pumpSpellsTab(WidgetTester tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            // 'préparé' : ce groupe de tests porte sur le flux de lancer, qui
            // exige désormais `SpellStatusFormatter.canCast`.
            status: SpellStatus.prepared,
          ),
        ],
        spellSlots: const [CharacterSpellSlot(level: 1, total: 3, used: 1)],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      // Le tap sur la ligne de sort ouvre directement le panneau "Infos"
      // (`showSpellInfoPanel`, plus de sheet intermédiaire "Infos"/"Lancer")
      // — son bouton "Lancer" est un `SheetButton`, rendu en majuscules.
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'appelle castSpell avec le niveau retenu et le nouveau total consommé, '
      'affiche une confirmation',
      (tester) async {
        await pumpSpellsTab(tester);

        expect(fakeRepository.castSpellCallCount, 1);
        expect(fakeRepository.lastCastSlotLevel, 1);
        // 1 déjà consommé + 1 = 2.
        expect(fakeRepository.lastCastSlotsUsed, 2);
        expect(find.text('Emplacement de niveau 1 utilisé'), findsOneWidget);
      },
    );

    // D11 du registre de dette technique (09/10/2026) : `castSpell` est
    // désormais réellement mise en file hors ligne — contrairement au
    // comportement antérieur (jamais mis en file, revert), l'état optimiste
    // reste affiché tel quel, avec le même message honnête que PV.
    testWidgets(
      'hors ligne (queued, D11) : message de mise en file, état optimiste '
      'conservé (castSpell est désormais réellement mise en file)',
      (tester) async {
        fakeRepository.castSpellOutcomeToReturn = WriteOutcome.queued;

        await pumpSpellsTab(tester);

        expect(
          find.text(
            'Hors ligne : sera synchronisé dès que la connexion revient.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            "Hors ligne : cette action n'a pas pu être enregistrée. "
            'Réessayez une fois reconnecté.',
          ),
          findsNothing,
        );
        // Conservé : l'état optimiste (1 restant) reste affiché puisqu'il
        // sera rejoué au retour du réseau.
        expect(
          find.bySemanticsLabel('Niveau 1 : 1 sur 3 emplacements disponibles'),
          findsOneWidget,
        );
      },
    );

    // D186 : le remplacement local d'un lancer mis en file n'est tenu que
    // jusqu'à la prochaine fiche livrée (la file, superposée par le dépôt,
    // fait ensuite foi). Ici la fiche relue (après un abandon, invalidée par
    // le coordinateur) porte la valeur serveur : l'écran doit la montrer au
    // lieu de garder indéfiniment le compteur local que la base n'a jamais
    // reçu.
    testWidgets(
      'D186 : lancer mis en file puis fiche relue sans cette écriture '
      '(abandon) : le compteur local est relâché, la valeur de la fiche '
      'est affichée',
      (tester) async {
        fakeRepository.castSpellOutcomeToReturn = WriteOutcome.queued;
        await pumpSpellsTab(tester);
        expect(
          find.bySemanticsLabel('Niveau 1 : 1 sur 3 emplacements disponibles'),
          findsOneWidget,
        );

        invalidateDetail(tester);
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel('Niveau 1 : 2 sur 3 emplacements disponibles'),
          findsOneWidget,
        );
      },
    );

    // F18 (campagne « simulation utilisateur » du 09/11/2026) : hors ligne, le
    // compteur d'emplacements doit refléter la consommation en attente, sur
    // la carte EMPLACEMENTS et pour plusieurs lancers d'affilée.
    group('hors ligne (F18) : consommation en attente affichée', () {
      Future<void> openSpellsTab(WidgetTester tester) async {
        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SORTS'));
        await tester.pumpAndSettle();
      }

      Future<void> castBouclier(WidgetTester tester) async {
        await tester.tap(find.text('Bouclier'));
        await tester.pumpAndSettle();
        await tester.tap(primarySheetButton('LANCER'));
        await tester.pumpAndSettle();
      }

      CharacterDetail detailWithSlots(List<CharacterSpellSlot> slots) =>
          _baseDetail.copyWith(
            spells: const [
              CharacterSpellEntry(
                id: 1,
                name: 'Bouclier',
                level: 1,
                school: 'Abjuration',
                status: SpellStatus.prepared,
              ),
            ],
            spellSlots: slots,
          );

      Finder remaining(int count) => find.bySemanticsLabel(
        'Niveau 1 : $count sur 2 emplacements disponibles',
      );

      testWidgets(
        "deux lancers hors ligne d'affilée : 2/2 -> 1/2 -> 0/2 sur la carte, "
        'sans retour en arrière',
        (tester) async {
          fakeRepository.castSpellOutcomeToReturn = WriteOutcome.queued;
          fakeRepository.detailToReturn = detailWithSlots(const [
            CharacterSpellSlot(level: 1, total: 2, used: 0),
          ]);
          await openSpellsTab(tester);

          expect(remaining(2), findsOneWidget);

          await castBouclier(tester);
          expect(fakeRepository.lastCastSlotsUsed, 1);
          expect(remaining(1), findsOneWidget);

          await castBouclier(tester);
          expect(
            fakeRepository.lastCastSlotsUsed,
            2,
            reason:
                'Le second lancer part de la valeur affichée (1), pas '
                'de la valeur serveur périmée (0) : pas de double décompte '
                'ni de perte.',
          );
          expect(remaining(0), findsOneWidget);
        },
      );

      testWidgets(
        'lancer mis en file puis synchronisation réussie (fiche relue avec '
        'la valeur serveur) : pas de double décompte, pas de retour en arrière',
        (tester) async {
          fakeRepository.castSpellOutcomeToReturn = WriteOutcome.queued;
          fakeRepository.detailToReturn = detailWithSlots(const [
            CharacterSpellSlot(level: 1, total: 2, used: 0),
          ]);
          await openSpellsTab(tester);
          await castBouclier(tester);
          expect(remaining(1), findsOneWidget);

          // Retour du réseau : le serveur porte désormais la valeur envoyée.
          fakeRepository.detailToReturn = detailWithSlots(const [
            CharacterSpellSlot(level: 1, total: 2, used: 1),
          ]);
          invalidateDetail(tester);
          await tester.pumpAndSettle();

          expect(remaining(1), findsOneWidget);
          expect(remaining(0), findsNothing);

          // Un lancer ultérieur repart bien de la valeur confirmée.
          await castBouclier(tester);
          expect(fakeRepository.lastCastSlotsUsed, 2);
          expect(remaining(0), findsOneWidget);
        },
      );

      testWidgets(
        'surclassement hors ligne : seul le niveau supérieur consommé est '
        'décompté (niveau 1 épuisé -> niveau 2)',
        (tester) async {
          fakeRepository.castSpellOutcomeToReturn = WriteOutcome.queued;
          fakeRepository.detailToReturn = detailWithSlots(const [
            CharacterSpellSlot(level: 1, total: 1, used: 1),
            CharacterSpellSlot(level: 2, total: 2, used: 0),
          ]);
          await openSpellsTab(tester);

          // Deux niveaux éligibles (le niveau 1, épuisé, reste listé) : la
          // feuille de choix s'ouvre, le niveau 2 y est présélectionné.
          await tester.tap(find.text('Bouclier'));
          await tester.pumpAndSettle();
          await tester.tap(primarySheetButton('LANCER'));
          await tester.pumpAndSettle();
          await tester.tap(primarySheetButton('LANCER'));
          await tester.pumpAndSettle();

          expect(fakeRepository.lastCastSlotLevel, 2);
          expect(fakeRepository.lastCastSlotsUsed, 1);
          expect(
            find.bySemanticsLabel(
              'Niveau 2 : 1 sur 2 emplacements disponibles',
            ),
            findsOneWidget,
          );
        },
      );
    });

    testWidgets('échec : affiche un message d\'erreur dédié', (tester) async {
      fakeRepository.castSpellErrorToThrow = const CharacterFailure(
        'Impossible de lancer ce sort. Réessayez.',
      );

      await pumpSpellsTab(tester);

      expect(
        find.text('Impossible de lancer ce sort. Réessayez.'),
        findsOneWidget,
      );
    });

    testWidgets(
      "échec : l'état optimiste revient à l'affichage d'avant (pastilles "
      "d'emplacement), pas seulement le message d'erreur",
      (tester) async {
        fakeRepository.castSpellErrorToThrow = const CharacterFailure(
          'Impossible de lancer ce sort. Réessayez.',
        );

        await pumpSpellsTab(tester);

        // 1 déjà consommé sur 3 avant le tap : la bascule optimiste était
        // passée à 2 consommés (1 restant) le temps de l'appel. Après
        // l'échec, doit revenir à 2 restants sur 3 (état d'avant), pas rester
        // sur la valeur optimiste jamais confirmée.
        expect(
          find.bySemanticsLabel('Niveau 1 : 2 sur 3 emplacements disponibles'),
          findsOneWidget,
          reason:
              "L'état optimiste (1 restant) ne doit pas rester affiché après "
              "l'échec de l'appel réseau.",
        );
        expect(
          find.bySemanticsLabel('Niveau 1 : 1 sur 3 emplacements disponibles'),
          findsNothing,
        );
      },
    );

    testWidgets('sort niveau 0 : aucun appel réseau, confirmation immédiate', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Lumière',
            level: 0,
            school: 'Évocation',
            status: SpellStatus.known,
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lumière'));
      await tester.pumpAndSettle();
      // Le tap sur la ligne de sort ouvre directement le panneau "Infos"
      // (`showSpellInfoPanel`, plus de sheet intermédiaire "Infos"/"Lancer")
      // — son bouton "Lancer" est un `SheetButton`, rendu en majuscules.
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.castSpellCallCount, 0);
      expect(find.text('Lumière lancé.'), findsOneWidget);
    });
  });

  group('distinction connu/préparé (increment 6 — actions d\'écriture)', () {
    Future<void> pumpSpellsTab(WidgetTester tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
        spellSlots: const [CharacterSpellSlot(level: 1, total: 3, used: 1)],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
    }

    testWidgets('taper "Préparer ce sort" dans le panneau "Infos" appelle '
        'setSpellPrepared(prepared: true) pour un sort \'connu\'', (
      tester,
    ) async {
      await pumpSpellsTab(tester);

      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Préparer ce sort'));
      await tester.pumpAndSettle();

      expect(fakeRepository.setSpellPreparedCallCount, 1);
      expect(fakeRepository.lastPreparedSpellId, 1);
      expect(fakeRepository.lastSetSpellPreparedValue, isTrue);
    });

    testWidgets('un sort déjà \'préparé\' : "Ne plus préparer" appelle '
        'setSpellPrepared(prepared: false)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.prepared,
          ),
        ],
        spellSlots: const [CharacterSpellSlot(level: 1, total: 3, used: 1)],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ne plus préparer'));
      await tester.pumpAndSettle();

      expect(fakeRepository.setSpellPreparedCallCount, 1);
      expect(fakeRepository.lastPreparedSpellId, 1);
      expect(fakeRepository.lastSetSpellPreparedValue, isFalse);
    });
  });

  group('utiliser une aptitude de classe (increment 1 — actions '
      'd\'écriture)', () {
    Future<void> pumpSkillsTab(WidgetTester tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classFeatures: const [
          CharacterClassFeature(
            id: 7,
            name: 'Rage',
            level: 1,
            usesMax: 2,
            usesRemaining: 1,
            restType: 'repos_long',
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('APT.'));
      await tester.pumpAndSettle();
      // Segment "Aptitudes" du `SheetSegmentedControl` en tête de cet onglet
      // (ticket Project #7 #371, "Fiche V3") : "Compétences" est
      // sélectionné par défaut, les aptitudes de classe (dont "Rage")
      // vivent désormais dans "Aptitudes". `widgetWithText(InkWell, ...)` :
      // le titre `WoodBackHeader` de cet onglet est LUI AUSSI littéralement
      // "APTITUDES" (`characterDetailTabSkillsTitle`), `find.text` seul y
      // serait ambigu — seul le segment lui-même est enrobé d'un `InkWell`.
      await tester.tap(find.widgetWithText(InkWell, 'APTITUDES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'appelle useClassFeature avec le nouveau total restant, affiche une '
      'confirmation',
      (tester) async {
        await pumpSkillsTab(tester);

        expect(fakeRepository.useClassFeatureCallCount, 1);
        expect(fakeRepository.lastUsedClassFeatureId, 7);
        expect(fakeRepository.lastUsedFeatureRemaining, 0);
        expect(find.text('Rage utilisée.'), findsOneWidget);
      },
    );

    // D11 du registre de dette technique (09/10/2026) : `useClassFeature`
    // est désormais réellement mise en file hors ligne — contrairement au
    // comportement antérieur (jamais mis en file, revert), l'état optimiste
    // reste affiché tel quel, avec le même message honnête que PV.
    testWidgets(
      'hors ligne (queued, D11) : message de mise en file, état optimiste '
      'conservé (useClassFeature est désormais réellement mise en file)',
      (tester) async {
        fakeRepository.useClassFeatureOutcomeToReturn = WriteOutcome.queued;

        await pumpSkillsTab(tester);

        expect(
          find.text(
            'Hors ligne : sera synchronisé dès que la connexion revient.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            "Hors ligne : cette action n'a pas pu être enregistrée. "
            'Réessayez une fois reconnecté.',
          ),
          findsNothing,
        );
        // Conservé : l'état optimiste (0 restant) reste affiché puisqu'il
        // sera rejoué au retour du réseau — compteur textuel remplacé par
        // des pastilles de charges sur la carte (matrice d'états, ticket
        // Project #7 #371), toujours porté par un `Semantics.label`
        // littéralement identique (voir `_UsagePipsTrailing`/
        // `_rageUsageLabels`).
        expect(_rageUsageLabels(tester), contains('0 / 2 · repos long'));
      },
    );

    testWidgets('échec : affiche un message d\'erreur dédié', (tester) async {
      fakeRepository.useClassFeatureErrorToThrow = const CharacterFailure(
        "Impossible d'utiliser cette aptitude. Réessayez.",
      );

      await pumpSkillsTab(tester);

      expect(
        find.text("Impossible d'utiliser cette aptitude. Réessayez."),
        findsOneWidget,
      );
    });

    testWidgets(
      "échec : l'état optimiste revient au compteur d'usage d'avant, pas "
      "seulement le message d'erreur",
      (tester) async {
        fakeRepository.useClassFeatureErrorToThrow = const CharacterFailure(
          "Impossible d'utiliser cette aptitude. Réessayez.",
        );

        await pumpSkillsTab(tester);

        // usesRemaining: 1 avant le tap : la bascule optimiste était passée à
        // 0 ("0 / 2 · repos long") le temps de l'appel. Après l'échec, doit
        // revenir à "1 / 2 · repos long" (état d'avant), pas rester sur la
        // valeur optimiste jamais confirmée. Compteur textuel remplacé par
        // des pastilles de charges sur la carte (matrice d'états, ticket
        // Project #7 #371), toujours porté par un `Semantics.label`
        // littéralement identique.
        final labels = _rageUsageLabels(tester);
        expect(
          labels,
          contains('1 / 2 · repos long'),
          reason:
              "L'état optimiste (0 / 2) ne doit pas rester affiché après "
              "l'échec de l'appel réseau.",
        );
        expect(labels, isNot(contains('0 / 2 · repos long')));
      },
    );
  });

  group('utiliser un don à usage limité par repos (ticket Project #7 '
      '#372) — même principe EXACT que le groupe précédent, pour un don '
      'plutôt qu\'une aptitude de classe', () {
    Future<void> pumpSkillsTab(WidgetTester tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        feats: const [
          CharacterFeatSummary(
            id: 11,
            name: 'Chanceux',
            description: 'Vous avez des points de chance.',
            usesMax: 3,
            usesRemaining: 1,
            restType: 'repos_long',
          ),
        ],
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('APT.'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, 'APTITUDES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chanceux'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();
    }

    testWidgets('appelle useFeat avec le nouveau total restant, affiche une '
        'confirmation', (tester) async {
      await pumpSkillsTab(tester);

      expect(fakeRepository.useFeatCallCount, 1);
      expect(fakeRepository.lastUsedFeatId, 11);
      expect(fakeRepository.lastUsedFeatRemaining, 0);
      expect(find.text('Chanceux utilisé.'), findsOneWidget);
    });

    testWidgets('hors ligne (queued) : message de mise en file, état optimiste '
        'conservé (même principe que useClassFeature, D11)', (tester) async {
      fakeRepository.useFeatOutcomeToReturn = WriteOutcome.queued;

      await pumpSkillsTab(tester);

      expect(
        find.text(
          'Hors ligne : sera synchronisé dès que la connexion revient.',
        ),
        findsOneWidget,
      );
      expect(_luckyFeatUsageLabels(tester), contains('0 / 3 · repos long'));
    });

    testWidgets('échec : affiche un message d\'erreur dédié', (tester) async {
      fakeRepository.useFeatErrorToThrow = const CharacterFailure(
        "Impossible d'utiliser ce don. Réessayez.",
      );

      await pumpSkillsTab(tester);

      expect(
        find.text("Impossible d'utiliser ce don. Réessayez."),
        findsOneWidget,
      );
    });

    testWidgets(
      "échec : l'état optimiste revient au compteur d'usage d'avant, pas "
      "seulement le message d'erreur",
      (tester) async {
        fakeRepository.useFeatErrorToThrow = const CharacterFailure(
          "Impossible d'utiliser ce don. Réessayez.",
        );

        await pumpSkillsTab(tester);

        final labels = _luckyFeatUsageLabels(tester);
        expect(
          labels,
          contains('1 / 3 · repos long'),
          reason:
              "L'état optimiste (0 / 3) ne doit pas rester affiché après "
              "l'échec de l'appel réseau.",
        );
        expect(labels, isNot(contains('0 / 3 · repos long')));
      },
    );

    // Ticket Project #7 #372 (suite — correctif symétrique à celui déjà
    // appliqué côté aptitudes de classe) : `_applyRest` purge
    // `_localFeatUsesRemaining` de façon optimiste AVANT l'appel réseau
    // (voir sa documentation dans `character_detail_screen.dart`), ce qui
    // efface la surcouche locale posée juste au-dessus par `UTILISER` sur
    // "Chanceux" (0 / 3). Sans la restauration de cette surcouche dans le
    // chemin d'échec du repos (symétrique à `previousFeatureUsesOverride`),
    // un repos qui échoue APRÈS un don déjà consommé réaffiche à tort ce
    // don comme disponible (retombe sur la valeur serveur pas encore
    // resynchronisée), alors que le serveur n'a lui jamais rien réinitialisé
    // puisque le repos a échoué.
    testWidgets("un repos qui échoue après qu'un don à usage limité a déjà été "
        "consommé ne doit pas réafficher ce don comme disponible", (
      tester,
    ) async {
      // "Chanceux" déjà utilisé juste avant : surcouche locale à 0 / 3.
      await pumpSkillsTab(tester);
      expect(_luckyFeatUsageLabels(tester), contains('0 / 3 · repos long'));
      // Laisse le SnackBar "Chanceux utilisé." (durée par défaut) se
      // dissiper complètement : `_showSnackBar` ne purge jamais le
      // précédent (`ScaffoldMessenger.showSnackBar` sans
      // `hideCurrentSnackBar`), un second SnackBar mis en file pendant
      // que celui-ci est encore affiché n'apparaît qu'une fois celui-ci
      // réellement écoulé.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      fakeRepository.applyRestErrorToThrow = const CharacterFailure(
        "Impossible d'effectuer le repos. Réessayez.",
      );

      await tester.tap(find.text('PERSO'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      // Segment "Repos long" par défaut — même type que `restType` de
      // "Chanceux" (`repos_long`).
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(
        find.text("Impossible d'effectuer le repos. Réessayez."),
        findsOneWidget,
      );

      await tester.tap(find.text('APT.'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, 'APTITUDES'));
      await tester.pumpAndSettle();

      final labels = _luckyFeatUsageLabels(tester);
      expect(
        labels,
        contains('0 / 3 · repos long'),
        reason:
            "Le don déjà consommé avant la tentative de repos doit rester "
            "affiché comme consommé (0 / 3) après l'échec du repos : le "
            "serveur n'a rien réinitialisé.",
      );
      expect(labels, isNot(contains('1 / 3 · repos long')));
    });
  });

  group('investir "Bricolage magique" (ticket Project #7 #374) — tap sur la '
      'ligne ouvre directement le sélecteur d\'objet, pas de sheet '
      'intermédiaire', () {
    const feature = CharacterClassFeature(
      id: 1294,
      name: 'Bricolage magique',
      level: 1,
      counterKind: 'plafond_concurrence',
    );
    final eligibleItem = CharacterInventoryItem(
      id: 'inv-eligible',
      name: 'Gourdin',
      category: 'arme',
      quantity: 1,
      equipped: false,
    );

    Future<void> pumpSkillsTabAndOpenPicker(WidgetTester tester) async {
      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('APT.'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, 'APTITUDES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bricolage magique'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'tap ouvre directement le sélecteur (titre "CHOISIR UN OBJET"), '
      'sélectionner un objet investit la propriété (sans objet à éteindre, '
      'plafond — Intelligence 18 -> 4 — pas encore atteint) et affiche une '
      'confirmation',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classFeatures: [feature],
          inventory: [eligibleItem],
        );

        await pumpSkillsTabAndOpenPicker(tester);

        expect(find.text('CHOISIR UN OBJET'), findsOneWidget);

        await tester.tap(find.text('Gourdin'));
        await tester.pumpAndSettle();

        expect(fakeRepository.investMagicalTinkeringCallCount, 1);
        expect(fakeRepository.lastInvestedInventoryItemId, 'inv-eligible');
        expect(
          fakeRepository.lastRemovedInventoryItemId,
          isNull,
          reason:
              'premier investissement, plafond (4) pas encore atteint : '
              'aucun effet à éteindre',
        );
        expect(find.text('Gourdin investi.'), findsOneWidget);
      },
    );

    testWidgets(
      'plafond déjà atteint (Intelligence 10 -> plafond 1, un objet déjà '
      'actif) : investir un NOUVEL objet éteint automatiquement le plus '
      'ancien, dans le même appel',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {..._baseDetail.abilityScores, 'int': 10},
          classFeatures: [feature],
          inventory: [eligibleItem],
          magicalTinkeringActiveProperties: [
            MagicalTinkeringProperty(
              inventoryItemId: 'inv-old',
              createdAt: DateTime(2026, 12, 1),
            ),
          ],
        );

        await pumpSkillsTabAndOpenPicker(tester);
        await tester.tap(find.text('Gourdin'));
        await tester.pumpAndSettle();

        expect(fakeRepository.lastInvestedInventoryItemId, 'inv-eligible');
        expect(fakeRepository.lastRemovedInventoryItemId, 'inv-old');
      },
    );

    testWidgets('réinvestir dans un objet DÉJÀ actif ne calcule jamais de '
        "removedInventoryItemId (ce n'est pas un nouvel objet)", (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        abilityScores: {..._baseDetail.abilityScores, 'int': 10},
        classFeatures: [feature],
        inventory: [eligibleItem],
        magicalTinkeringActiveProperties: [
          MagicalTinkeringProperty(
            inventoryItemId: 'inv-eligible',
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );

      await pumpSkillsTabAndOpenPicker(tester);
      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();

      expect(fakeRepository.lastInvestedInventoryItemId, 'inv-eligible');
      expect(fakeRepository.lastRemovedInventoryItemId, isNull);
    });

    testWidgets(
      'échec réseau : message d\'erreur dédié ET rollback de la surcouche '
      'optimiste (compteur revient à "0/4", pas seulement le message)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classFeatures: [feature],
          inventory: [eligibleItem],
        );
        fakeRepository.investMagicalTinkeringErrorToThrow =
            const CharacterFailure(
              "Impossible d'investir cet objet. Réessayez.",
            );

        await pumpSkillsTabAndOpenPicker(tester);
        await tester.tap(find.text('Gourdin'));
        await tester.pumpAndSettle();

        expect(
          find.text("Impossible d'investir cet objet. Réessayez."),
          findsOneWidget,
        );
        expect(
          find.text('0/4'),
          findsOneWidget,
          reason:
              "La bascule optimiste (1/4) ne doit pas rester affichée "
              "après l'échec de l'appel réseau.",
        );
        expect(find.text('1/4'), findsNothing);
      },
    );

    testWidgets('hors ligne (queued) : message de mise en file, état '
        'optimiste conservé (même principe que useFeat/useClassFeature, '
        'D11)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classFeatures: [feature],
        inventory: [eligibleItem],
      );
      fakeRepository.investMagicalTinkeringOutcomeToReturn =
          WriteOutcome.queued;

      await pumpSkillsTabAndOpenPicker(tester);
      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Hors ligne : sera synchronisé dès que la connexion '
          'revient.',
        ),
        findsOneWidget,
      );
      expect(find.text('1/4'), findsOneWidget);
    });
  });

  group('locale anglaise', () {
    // Même rationale que `character_list_screen_test.dart` (chantier
    // "traduction de l'app" Phase B) : vérifie qu'un texte anglais s'affiche
    // réellement, pas seulement que l'écran ne plante pas. Échantillon
    // représentatif (en-tête/tuiles de stats/bandeau PV/jets de
    // sauvegarde/menu "..."/onglet "Aptitudes"/état d'erreur), pas
    // exhaustif — chaque widget migré a par ailleurs sa propre couverture
    // anglaise dédiée dans son fichier de test quand il en a un.
    testWidgets('en-tête, tuiles de stats, bandeau PV et jets de sauvegarde en '
        'anglais', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      final semanticsHandle = tester.ensureSemantics();
      await pumpDetail(tester, locale: const Locale('en'));
      await tester.pumpAndSettle();

      // "SHEET" n'est plus affiché visiblement sur l'onglet "Personnage"
      // (remplacé dans `WoodBackHeader` par le nom + sous-titre du
      // personnage, correctif visuel ticket Project #7) mais reste
      // l'étiquette d'accessibilité du bandeau.
      expect(find.text('SHEET'), findsNothing);
      expect(find.bySemanticsLabel('SHEET'), findsOneWidget);
      expect(find.text('SPEED'), findsOneWidget);
      expect(find.text('AC'), findsOneWidget);
      expect(find.text('INITIATIVE'), findsOneWidget);
      expect(find.text('INSPIRATION'), findsOneWidget);
      // "HIT POINTS" n'est plus affiché visiblement depuis le composite
      // radial (ticket #340) — vérifié en sémantique, voir
      // `character_radial_vitals_hub_test.dart`.
      expect(find.byKey(const Key('characterHpPill')), findsOneWidget);
      expect(find.text('18 / 30 HP'), findsOneWidget);
      expect(find.text('Rest'), findsOneWidget);
      expect(find.text('SAVING THROWS'), findsOneWidget);
      semanticsHandle.dispose();
    });

    testWidgets('menu "..." en anglais', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester, locale: const Locale('en'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Export as XML'), findsOneWidget);
      expect(find.text('Archive this character'), findsOneWidget);
      expect(find.text('Mark as dead'), findsOneWidget);
      expect(find.text('Delete character'), findsOneWidget);
    });

    testWidgets('onglet "Aptitudes" (libellé de pied, titre et carte) en '
        'anglais', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester, locale: const Locale('en'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SKILLS'));
      await tester.pumpAndSettle();

      expect(find.text('ALL 18 SKILLS'), findsOneWidget);
    });

    testWidgets('fiche jamais ouverte, hors ligne : message honnête en '
        'anglais (et non « Couldn\'t reach the server »), RETRY conservé', (
      tester,
    ) async {
      fakeRepository.detailErrorToThrow = const CharacterFailure(
        'fr',
        code: CharacterErrorCode.detailNotCachedOffline,
      );

      await pumpDetail(tester, locale: const Locale('en'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This sheet has never been opened on this device. It will be '
          'available offline after you open it once while online.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining("Couldn't reach"), findsNothing);
      expect(find.text('RETRY'), findsOneWidget);
    });

    testWidgets('fiche jamais ouverte, hors ligne : message honnête en '
        'français, RÉESSAYER conservé', (tester) async {
      fakeRepository.detailErrorToThrow = const CharacterFailure(
        'fr',
        code: CharacterErrorCode.detailNotCachedOffline,
      );

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Cette fiche n'a jamais été ouverte sur cet appareil. Elle sera "
          'disponible hors ligne après une première ouverture en ligne.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('contacter le serveur'), findsNothing);
      expect(find.text('RÉESSAYER'), findsOneWidget);
    });

    testWidgets('état d\'erreur générique en anglais', (tester) async {
      fakeRepository.detailErrorToThrow = Exception('boom');

      await pumpDetail(tester, locale: const Locale('en'));
      await tester.pumpAndSettle();

      expect(
        find.text('Unable to load this character. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('RETRY'), findsOneWidget);
    });

    testWidgets('confirmation de lancer de sort (onglet "Sorts") en anglais', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.prepared,
          ),
        ],
        spellSlots: const [CharacterSpellSlot(level: 1, total: 3, used: 1)],
      );

      await pumpDetail(tester, locale: const Locale('en'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SPELLS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('CAST'));
      await tester.pumpAndSettle();

      expect(find.text('Level 1 slot used'), findsOneWidget);
    });
  });

  group('bandeau de combat de la fiche', () {
    late FakeCombatRepository combats;
    late FakeGroupCharacterLookup groups;
    late FakeConnectivityChecker connectivity;

    setUp(() {
      combats = FakeCombatRepository()
        ..snapshotsByGroup['g1'] = fakeSnapshot(
          combat: fakeCombat(groupId: 'g1', round: 2),
          participants: [fakeParticipant('a', initiative: 5)],
        );
      groups = FakeGroupCharacterLookup()..groupsByCharacter['1'] = ['g1'];
      connectivity = FakeConnectivityChecker();
    });

    tearDown(() async {
      debugOnRebuildDirtyWidget = null;
      await connectivity.close();
    });

    Future<void> pumpWithCombat(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        buildTestWidget(
          extraOverrides: [
            currentUserFromTestOverride,
            combatRepositoryProvider.overrideWithValue(combats),
            grimoireCombatGatewayProvider.overrideWithValue(
              FakeGrimoireCombatGateway(),
            ),
            groupRepositoryProvider.overrideWithValue(groups),
            connectivityCheckerProvider.overrideWithValue(connectivity),
            combatRefetchDebounceProvider.overrideWithValue(
              const Duration(milliseconds: 10),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('visible sous l\'en-tête quand le groupe du personnage a un '
        'combat actif', (tester) async {
      await pumpWithCombat(tester);
      expect(find.text('Combat en cours · round 2'), findsOneWidget);
      final headerBottom = tester.getBottomLeft(find.byType(WoodBackHeader)).dy;
      expect(
        tester.getTopLeft(find.byKey(const Key('combatSheetBanner'))).dy,
        greaterThanOrEqualTo(headerBottom),
      );
    });

    testWidgets('absent sans combat actif', (tester) async {
      combats.snapshotsByGroup['g1'] = null;
      await pumpWithCombat(tester);
      expect(find.byKey(const Key('combatSheetBanner')), findsNothing);
    });

    testWidgets('un évènement de combat ne reconstruit jamais la fiche', (
      tester,
    ) async {
      await pumpWithCombat(tester);
      var rebuilds = 0;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        if (element.widget is CharacterDetailScreen) rebuilds++;
      };

      // Témoin : le compteur voit bien une reconstruction de la fiche.
      tester.element(find.byType(CharacterDetailScreen)).markNeedsBuild();
      await tester.pump();
      expect(rebuilds, 1);

      // Initiative d'un participant : rien ne change pour le bandeau.
      combats.snapshotsByGroup['g1'] = fakeSnapshot(
        combat: fakeCombat(groupId: 'g1', round: 2),
        participants: [fakeParticipant('a', initiative: 19)],
      );
      combats.lastChannel.emitChange();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(rebuilds, 1);

      // Changement de round : le bandeau est mis à jour, pas la fiche.
      combats.snapshotsByGroup['g1'] = fakeSnapshot(
        combat: fakeCombat(groupId: 'g1', round: 3),
      );
      combats.lastChannel.emitChange();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Combat en cours · round 3'), findsOneWidget);
      expect(rebuilds, 1);
    });
  });
}
