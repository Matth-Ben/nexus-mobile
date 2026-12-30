// Tests de câblage des actions de l'onglet "Inventaire" côté
// `character_detail_screen.dart` — vérifie que les handlers
// (`_useInventoryItem`/`_toggleInventoryItemEquipped`/`_removeInventoryItem`/
// `_adjustCurrency`/`_addCustomInventoryItem`/`_addReward`) appellent le
// repository avec les bons arguments, affichent le bon message, et
// verrouillent tout l'onglet (`_isWritingInventory`) le temps de l'appel
// réseau — même patron que `character_detail_action_lock_test.dart` (verrou
// `_isCastingSpell`/`_isUsingFeature`).

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/features/characters/domain/custom_armor_properties.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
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
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/reward_item_draft.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_header_actions.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';

class FakeRepository implements CharacterRepository {
  final Completer<void> useItemGate = Completer<void>();

  int useInventoryItemCallCount = 0;
  int setEquippedCallCount = 0;
  int setAttunedCallCount = 0;
  final List<bool> attunedValues = [];
  int applyRestCallCount = 0;
  RestType? lastRestType;
  int setPriceOverrideCallCount = 0;
  int removeInventoryItemCallCount = 0;
  int adjustCurrencyCallCount = 0;
  int addCustomInventoryItemCallCount = 0;
  CustomItemEnrichment? lastCustomEnrichment;
  int addRewardCallCount = 0;
  int fetchCharacterDetailCallCount = 0;
  int equipWeaponToSlotCallCount = 0;

  String? lastInventoryId;
  int? lastNewQuantity;
  bool? lastEquipped;
  bool? lastAttuned;
  num? lastPriceOverrideAmount;
  CurrencyKind? lastPriceOverrideCurrency;
  List<String> setEquippedCallOrder = [];
  List<String> equipWeaponToSlotCallOrder = [];
  WeaponSlot? lastEquippedWeaponSlot;
  CurrencyKind? lastCurrency;
  int? lastNewAmount;
  String? lastCustomName;
  int? lastCustomQuantity;
  String? lastCustomDescription;
  String? lastCustomDamageDice;
  String? lastCustomDamageType;
  List<String>? lastCustomProperties;
  Map<CurrencyKind, int>? lastRewardCurrencyTotals;
  List<RewardItemDraft>? lastRewardItems;

  WriteOutcome outcomeToReturn = WriteOutcome.synced;
  bool gateUseInventoryItem = false;

  /// Personnage "serveur" courant, retourné par [fetchCharacterDetail] —
  /// mutable pour que les tests de staleness ci-dessous puissent vérifier
  /// ce que `_refreshCharacterDetail` révèle réellement une fois le refetch
  /// résolu, plutôt que de se contenter de compter les appels.
  CharacterDetail current = detail;

  /// Gate tout appel à [fetchCharacterDetail] au-delà du premier (le
  /// chargement initial de la fiche, jamais gaté) — `null` par défaut
  /// (aucun refetch gaté). Simule la fenêtre où `ref.invalidate` vient de
  /// déclencher un refetch qui reste en vol, voir
  /// `character_detail_screen.dart::_refreshCharacterDetail`.
  Completer<void>? refetchGate;

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    fetchCharacterDetailCallCount++;
    final gate = refetchGate;
    if (fetchCharacterDetailCallCount > 1 && gate != null) {
      await gate.future;
    }
    return current;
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
  }) async {
    useInventoryItemCallCount++;
    lastInventoryId = inventoryId;
    lastNewQuantity = newQuantity;
    if (gateUseInventoryItem) await useItemGate.future;
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          if (item.id == inventoryId)
            CharacterInventoryItem(
              id: item.id,
              itemId: item.itemId,
              name: item.name,
              category: item.category,
              quantity: newQuantity,
              equipped: item.equipped,
              totalWeight: item.totalWeight,
              unitWeight: item.unitWeight,
              costAmount: item.costAmount,
              description: item.description,
              rarity: item.rarity,
              requiresAttunement: item.requiresAttunement,
              consumable: item.consumable,
              notes: item.notes,
              weaponProperties: item.weaponProperties,
              armorProperties: item.armorProperties,
            )
          else
            item,
      ],
    );
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> setInventoryItemEquipped({
    required String characterId,
    required String inventoryId,
    required bool equipped,
  }) async {
    setEquippedCallCount++;
    setEquippedCallOrder.add(inventoryId);
    lastInventoryId = inventoryId;
    lastEquipped = equipped;
    final failure = failNextSetEquipped;
    if (failure != null) {
      failNextSetEquipped = null;
      throw failure;
    }
    if (outcomeToReturn == WriteOutcome.rejectedOffline) return outcomeToReturn;
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          if (item.id == inventoryId)
            CharacterInventoryItem(
              id: item.id,
              itemId: item.itemId,
              name: item.name,
              category: item.category,
              quantity: item.quantity,
              equipped: equipped,
              totalWeight: item.totalWeight,
              unitWeight: item.unitWeight,
              costAmount: item.costAmount,
              description: item.description,
              rarity: item.rarity,
              requiresAttunement: item.requiresAttunement,
              isAttuned: item.isAttuned,
              consumable: item.consumable,
              notes: item.notes,
              weaponProperties: item.weaponProperties,
              armorProperties: item.armorProperties,
              weaponSlot: equipped ? item.weaponSlot : null,
            )
          else
            item,
      ],
    );
    return outcomeToReturn;
  }

  /// Échec levé par le *prochain* appel à [setInventoryItemEquipped]
  /// (consommé après usage) — simule le refus du dépôt quand la vérification
  /// de l'écran est passée (course, décision n° 37).
  CharacterFailure? failNextSetEquipped;

  /// Fait échouer le *prochain* appel à [equipWeaponToSlot] (consommé après
  /// usage) — simule un échec réseau une fois la séquence de déséquipement
  /// automatique déjà résolue, voir le groupe de tests "échec réseau" de
  /// `_equipWeaponToSlot` ci-dessous.
  bool failNextEquipWeaponToSlot = false;

  /// Fait retourner [WriteOutcome.queued] au *prochain* appel à
  /// [equipWeaponToSlot] (consommé après usage), sans affecter
  /// [setInventoryItemEquipped] — simule une connexion perdue juste après un
  /// déséquipement automatique déjà persisté avec succès (T5a : l'écriture
  /// finale est alors mise en file), voir le test "désynchro" de
  /// `_equipWeaponToSlot` ci-dessous.
  bool queueNextEquipWeaponToSlot = false;

  @override
  Future<WriteOutcome> equipWeaponToSlot({
    required String characterId,
    required String inventoryId,
    required WeaponSlot slot,
  }) async {
    equipWeaponToSlotCallCount++;
    equipWeaponToSlotCallOrder.add(inventoryId);
    lastInventoryId = inventoryId;
    lastEquippedWeaponSlot = slot;
    if (failNextEquipWeaponToSlot) {
      failNextEquipWeaponToSlot = false;
      throw const CharacterFailure('Écriture échouée (échec simulé).');
    }
    if (queueNextEquipWeaponToSlot) {
      queueNextEquipWeaponToSlot = false;
      return WriteOutcome.queued;
    }
    if (outcomeToReturn == WriteOutcome.rejectedOffline) return outcomeToReturn;
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          if (item.id == inventoryId)
            CharacterInventoryItem(
              id: item.id,
              itemId: item.itemId,
              name: item.name,
              category: item.category,
              quantity: item.quantity,
              equipped: true,
              totalWeight: item.totalWeight,
              unitWeight: item.unitWeight,
              costAmount: item.costAmount,
              description: item.description,
              rarity: item.rarity,
              requiresAttunement: item.requiresAttunement,
              isAttuned: item.isAttuned,
              consumable: item.consumable,
              notes: item.notes,
              weaponProperties: item.weaponProperties,
              armorProperties: item.armorProperties,
              weaponSlot: slot,
            )
          else
            item,
      ],
    );
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  }) async {
    setAttunedCallCount++;
    attunedValues.add(attuned);
    lastInventoryId = inventoryId;
    lastAttuned = attuned;
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          if (item.id == inventoryId)
            CharacterInventoryItem(
              id: item.id,
              itemId: item.itemId,
              name: item.name,
              category: item.category,
              quantity: item.quantity,
              equipped: item.equipped,
              totalWeight: item.totalWeight,
              unitWeight: item.unitWeight,
              costAmount: item.costAmount,
              description: item.description,
              rarity: item.rarity,
              requiresAttunement: item.requiresAttunement,
              isAttuned: attuned,
              consumable: item.consumable,
              notes: item.notes,
              weaponProperties: item.weaponProperties,
              armorProperties: item.armorProperties,
            )
          else
            item,
      ],
    );
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> setInventoryItemPriceOverride({
    required String characterId,
    required String inventoryId,
    required num? amount,
    required CurrencyKind? currency,
  }) async {
    setPriceOverrideCallCount++;
    lastInventoryId = inventoryId;
    lastPriceOverrideAmount = amount;
    lastPriceOverrideCurrency = currency;
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          if (item.id == inventoryId)
            CharacterInventoryItem(
              id: item.id,
              itemId: item.itemId,
              name: item.name,
              category: item.category,
              quantity: item.quantity,
              equipped: item.equipped,
              totalWeight: item.totalWeight,
              unitWeight: item.unitWeight,
              costAmount: item.costAmount,
              description: item.description,
              rarity: item.rarity,
              requiresAttunement: item.requiresAttunement,
              isAttuned: item.isAttuned,
              consumable: item.consumable,
              notes: item.notes,
              weaponProperties: item.weaponProperties,
              armorProperties: item.armorProperties,
              priceOverrideAmount: amount,
              priceOverrideCurrency: currency,
            )
          else
            item,
      ],
    );
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> removeInventoryItem({
    required String characterId,
    required String inventoryId,
  }) async {
    removeInventoryItemCallCount++;
    lastInventoryId = inventoryId;
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> adjustCurrency({
    required String characterId,
    required CurrencyKind currency,
    required int newAmount,
  }) async {
    adjustCurrencyCallCount++;
    lastCurrency = currency;
    lastNewAmount = newAmount;
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> addInventoryItem({
    required String characterId,
    required int itemId,
    required int quantity,
  }) async => outcomeToReturn;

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
  }) async {
    addCustomInventoryItemCallCount++;
    lastCustomName = customName;
    lastCustomQuantity = quantity;
    lastCustomDescription = description;
    lastCustomDamageDice = damageDice;
    lastCustomDamageType = damageType;
    lastCustomProperties = properties;
    lastCustomEnrichment = enrichment;
    return outcomeToReturn;
  }

  /// Fait échouer le *prochain* appel à [addReward] (consommé après usage) —
  /// simule l'échec partiel documenté par le bug corrigé : la requête UPDATE
  /// de la monnaie réussit côté serveur (persistée ci-dessous dans
  /// [current] avant de lancer l'exception, exactement comme le fait
  /// `CharacterRepository.addReward` en réalité), mais celle des objets
  /// échoue ensuite.
  bool failNextAddReward = false;

  int updateCustomInventoryItemCallCount = 0;
  String? lastUpdatedInventoryId;
  String? lastUpdatedName;
  String? lastUpdatedDescription;
  CustomItemEnrichment? lastUpdatedEnrichment;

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
  }) async {
    updateCustomInventoryItemCallCount++;
    lastUpdatedInventoryId = inventoryId;
    lastUpdatedName = customName;
    lastUpdatedDescription = description;
    lastUpdatedEnrichment = enrichment;
    return outcomeToReturn;
  }

  @override
  Future<WriteOutcome> addReward({
    required String characterId,
    required Map<CurrencyKind, int> newCurrencyTotals,
    required List<RewardItemDraft> items,
  }) async {
    addRewardCallCount++;
    lastRewardCurrencyTotals = newCurrencyTotals;
    lastRewardItems = items;
    if (failNextAddReward) {
      failNextAddReward = false;
      current = current.copyWith(
        currencyPp:
            newCurrencyTotals[CurrencyKind.platinum] ?? current.currencyPp,
        currencyGp: newCurrencyTotals[CurrencyKind.gold] ?? current.currencyGp,
        currencyEp:
            newCurrencyTotals[CurrencyKind.electrum] ?? current.currencyEp,
        currencySp:
            newCurrencyTotals[CurrencyKind.silver] ?? current.currencySp,
        currencyCp:
            newCurrencyTotals[CurrencyKind.copper] ?? current.currencyCp,
      );
      throw const CharacterFailure(
        'Objets non ajoutés (échec partiel simulé).',
      );
    }
    return outcomeToReturn;
  }

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() async => const [];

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
    lastRestType = type;
    return WriteOutcome.synced;
  }

  @override
  Future<WriteOutcome> setDead({
    required String characterId,
    required bool isDead,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<String> uploadPortrait({
    required String characterId,
    required Uint8List bytes,
  }) => throw UnimplementedError();

  @override
  Future<void> removePortrait({
    required String characterId,
    required String portraitUrl,
  }) async {}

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
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<LevelUpLevelData> fetchLevelUpLevelData({
    required Object classId,
    required int targetLevel,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<void> leaveStory({required String characterCampaignId}) =>
      throw UnimplementedError();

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
}

const _dagger = CharacterInventoryItem(
  id: 'inv-1',
  itemId: 1,
  name: 'Dague',
  category: 'arme',
  quantity: 2,
  equipped: false,
  totalWeight: 1,
);

const _potion = CharacterInventoryItem(
  id: 'inv-2',
  itemId: 2,
  name: 'Potion de soins',
  category: 'equipement_general',
  quantity: 1,
  equipped: false,
  consumable: true,
);

/// Quantité > 1 (contrairement à [_potion]) : permet au test de staleness
/// ci-dessous de distinguer un décrément correctement recalculé depuis une
/// donnée fraîche (3 -> 2) d'un décrément recalculé depuis la même donnée
/// périmée (3 -> 2 une seconde fois, perdant silencieusement le second
/// décrément qui aurait dû amener à 1).
const _rations = CharacterInventoryItem(
  id: 'inv-3',
  itemId: 3,
  name: 'Ration de voyage',
  category: 'equipement_general',
  quantity: 3,
  equipped: false,
  consumable: true,
);

/// Objet harmonisable (contrairement aux 3 précédents) — voir le groupe de
/// tests "harmoniser un objet" ci-dessous.
const _ring = CharacterInventoryItem(
  id: 'inv-4',
  itemId: 4,
  name: 'Anneau de protection',
  category: 'objet_magique',
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
);

const detail = CharacterDetail(
  id: '1',
  name: 'Test',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Guerrier',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 18,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {},
  currencyGp: 10,
  inventory: [_dagger, _potion, _rations, _ring],
);

Future<FakeRepository> pumpDetail(
  WidgetTester tester, {
  CharacterDetail? initialDetail,
}) async {
  final repository = FakeRepository();
  if (initialDetail != null) repository.current = initialDetail;
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [characterRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp.router(
        // `CharacterDetailScreen` lit désormais `AppLocalizations
        // .of(context)!` dès son premier `build()` (chantier "traduction de
        // l'app" Phase B, lot "Characters — fiche
        // (identité/statistiques)") : sans ces delegates, l'appel renverrait
        // `null` et le `!` planterait. Ce fichier reste en français, aucune
        // assertion n'est modifiée par ce lot, hors de son périmètre.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routerConfig: GoRouter(
          initialLocation: '/characters/1',
          routes: [
            GoRoute(
              path: '/characters/:id',
              builder: (context, state) => CharacterDetailScreen(
                characterId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Future<void> openInventoryTab(WidgetTester tester) async {
  await tester.tap(find.text('SAC'));
  await tester.pumpAndSettle();
}

/// « + » de l'en-tête bois de l'onglet Sac (ticket #416).
final _addButton = find.byKey(CharacterInventoryHeaderActions.addKey);

Future<void> openReward(WidgetTester tester) async {
  await tester.tap(_addButton);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Récompense'));
}

void main() {
  testWidgets(
    '"Équiper" une arme non équipée : choisir "Set principal" appelle '
    'equipWeaponToSlot, snackbar "équipé (Set principal)."',
    (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(find.text('CHOISIR UN SET'), findsOneWidget);
      await tester.tap(find.text('Set principal'));
      await tester.pumpAndSettle();

      expect(repository.equipWeaponToSlotCallCount, 1);
      expect(repository.lastInventoryId, 'inv-1');
      expect(repository.lastEquippedWeaponSlot, WeaponSlot.principal);
      expect(find.text('Dague équipé (Set principal).'), findsOneWidget);
    },
  );

  group('harmonisation (ticket Nexus #379)', () {
    testWidgets(
      '« S\'harmoniser pendant un repos » ouvre le repos court avec l\'objet '
      'présélectionné ; « Appliquer » applique le repos puis harmonise, '
      'snackbar du repos + « harmonisé. »',
      (tester) async {
        final repository = await pumpDetail(tester);
        await openInventoryTab(tester);

        await tester.tap(find.text('Anneau de protection'));
        await tester.pumpAndSettle();
        await tester.tap(find.text("S'harmoniser pendant un repos"));
        await tester.pumpAndSettle();

        expect(find.text('HARMONISATION'), findsOneWidget);
        await tester.ensureVisible(find.text('APPLIQUER'));
        await tester.tap(find.text('APPLIQUER'));
        await tester.pumpAndSettle();

        expect(repository.applyRestCallCount, 1);
        expect(repository.lastRestType, RestType.short);
        expect(repository.setAttunedCallCount, 1);
        expect(repository.lastInventoryId, 'inv-4');
        expect(repository.lastAttuned, isTrue);
        expect(
          find.text(
            'Repos court effectué. Harmonisation à Anneau de protection '
            'effectuée.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('« Rompre l\'harmonisation » : instantané, SnackBar avec '
        '« Annuler » qui rétablit l\'harmonisation', (tester) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(
          inventory: [
            _dagger,
            _potion,
            _rations,
            const CharacterInventoryItem(
              id: 'inv-4',
              itemId: 4,
              name: 'Anneau de protection',
              category: 'objet_magique',
              quantity: 1,
              equipped: false,
              requiresAttunement: true,
              isAttuned: true,
            ),
          ],
        ),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Anneau de protection'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Rompre l'harmonisation"));
      await tester.pumpAndSettle();

      expect(repository.attunedValues, [false]);
      expect(
        find.text('Harmonisation à Anneau de protection rompue.'),
        findsOneWidget,
      );

      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();

      expect(repository.attunedValues, [false, true]);
      expect(repository.applyRestCallCount, 0);
    });

    testWidgets(
      'plafond de 3 objets harmonisés atteint : action désactivée (libellé '
      '« Limite (3) atteinte »), aucun appel au tap',
      (tester) async {
        CharacterInventoryItem attunedItem(String id, String name) =>
            CharacterInventoryItem(
              id: id,
              itemId: int.parse(id.split('-').last),
              name: name,
              category: 'objet_magique',
              quantity: 1,
              equipped: false,
              requiresAttunement: true,
              isAttuned: true,
            );

        final repository = await pumpDetail(
          tester,
          initialDetail: detail.copyWith(
            inventory: [
              attunedItem('inv-10', 'Amulette A'),
              attunedItem('inv-11', 'Amulette B'),
              attunedItem('inv-12', 'Amulette C'),
              _ring,
            ],
          ),
        );
        await openInventoryTab(tester);

        await tester.tap(find.text('Anneau de protection'));
        await tester.pumpAndSettle();

        expect(find.text("S'harmoniser pendant un repos"), findsOneWidget);
        expect(find.text('Limite (3) atteinte'), findsOneWidget);

        await tester.tap(
          find.text("S'harmoniser pendant un repos"),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();

        expect(repository.setAttunedCallCount, 0);
        expect(find.text('HARMONISATION'), findsNothing);
        // La sheet reste ouverte (tap ignoré, pas de fermeture ni d'appel).
        expect(find.text('Limite (3) atteinte'), findsOneWidget);
      },
    );
  });

  testWidgets(
    '"Utiliser" une potion à quantité 1 : useInventoryItem(0), snackbar '
    '"utilisé — retiré de l\'inventaire."',
    (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(find.text('Potion de soins'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Utiliser'));
      await tester.pumpAndSettle();

      expect(repository.useInventoryItemCallCount, 1);
      expect(repository.lastInventoryId, 'inv-2');
      expect(repository.lastNewQuantity, 0);
      expect(
        find.text('Potion de soins utilisé — retiré de l\'inventaire.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('"Retirer" confirmé appelle removeInventoryItem, snackbar '
      '"retiré de l\'inventaire."', (tester) async {
    final repository = await pumpDetail(tester);
    await openInventoryTab(tester);

    await tester.tap(find.text('Dague'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();

    expect(repository.removeInventoryItemCallCount, 1);
    expect(repository.lastInventoryId, 'inv-1');
    expect(find.text('Dague retiré de l\'inventaire.'), findsOneWidget);
  });

  group('modifier un objet personnalisé (P7 PR 4)', () {
    const customShield = CharacterInventoryItem(
      id: 'inv-shield',
      name: 'Égide',
      quantity: 1,
      equipped: false,
      customKind: CustomItemKinds.shield,
      customAcBase: 2,
    );

    CharacterDetail withShield() =>
        detail.copyWith(inventory: [_dagger, customShield]);

    testWidgets('« Modifier » : updateCustomInventoryItem reçoit la ligne et '
        'la saisie, snackbar « Objet mis à jour »', (tester) async {
      final repository = await pumpDetail(tester, initialDetail: withShield());
      await openInventoryTab(tester);

      await tester.tap(find.text('Égide'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('customItemShieldBonusField')),
        '4',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(PrimaryButton, 'ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(repository.updateCustomInventoryItemCallCount, 1);
      expect(repository.lastUpdatedInventoryId, 'inv-shield');
      expect(repository.lastUpdatedName, 'Égide');
      expect(repository.lastUpdatedEnrichment?.kind, 'bouclier');
      expect(repository.lastUpdatedEnrichment?.acBase, 4);
      expect(repository.addCustomInventoryItemCallCount, 0);
      expect(find.text('Objet mis à jour'), findsOneWidget);
    });

    testWidgets('hors ligne (mis en file) : message « sera synchronisé », '
        'jamais « Objet mis à jour »', (tester) async {
      final repository = await pumpDetail(tester, initialDetail: withShield());
      repository.outcomeToReturn = WriteOutcome.queued;
      await openInventoryTab(tester);

      await tester.tap(find.text('Égide'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(repository.updateCustomInventoryItemCallCount, 1);
      expect(find.text('Objet mis à jour'), findsNothing);
    });

    testWidgets('un objet du catalogue : « Modifier » ouvre la sheet de '
        'surcharge de prix, jamais le formulaire d\'objet personnalisé '
        '(spec du prix d\'un objet modifiable, §2b)', (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();

      expect(find.text('Infos'), findsOneWidget);
      expect(find.text('Modifier'), findsOneWidget);

      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();

      expect(find.text('Prix de Dague'), findsOneWidget);
      expect(repository.updateCustomInventoryItemCallCount, 0);
    });

    testWidgets('Enregistrer une surcharge de prix appelle '
        'setInventoryItemPriceOverride', (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '2');
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'PA'));
      await tester.pump();
      await tester.tap(find.widgetWithText(PrimaryButton, 'ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(repository.setPriceOverrideCallCount, 1);
      expect(repository.lastInventoryId, 'inv-1');
      expect(repository.lastPriceOverrideAmount, 2);
      expect(repository.lastPriceOverrideCurrency, CurrencyKind.silver);
    });
  });

  testWidgets(
    'ajuster la monnaie PO : adjustCurrency reçoit le nouveau montant '
    'absolu (10 + 2 = 12)',
    (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(find.text("PIÈCES D'OR"));
      await tester.pumpAndSettle();

      final incrementButton = find.bySemanticsLabel('Augmenter');
      await tester.tap(incrementButton);
      await tester.tap(incrementButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'APPLIQUER'));
      await tester.pumpAndSettle();

      expect(repository.adjustCurrencyCallCount, 1);
      expect(repository.lastCurrency, CurrencyKind.gold);
      expect(repository.lastNewAmount, 12);
    },
  );

  testWidgets(
    'ajouter un objet personnalisé : addCustomInventoryItem reçoit le nom '
    'et la quantité saisis, snackbar de confirmation',
    (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(_addButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customItemKindOther')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Amulette de famille',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(PrimaryButton, 'AJOUTER'));
      await tester.pumpAndSettle();

      expect(repository.addCustomInventoryItemCallCount, 1);
      expect(repository.lastCustomName, 'Amulette de famille');
      expect(repository.lastCustomQuantity, 1);
      // Type « Objet magique ou autre » : seule la colonne de type est écrite.
      expect(repository.lastCustomEnrichment?.kind, 'autre');
      expect(repository.lastCustomEnrichment?.magicBonus, 0);
      expect(repository.lastCustomDescription, isNull);
      expect(repository.lastCustomDamageDice, isNull);
      expect(repository.lastCustomDamageType, isNull);
      expect(
        find.text('Amulette de famille ajouté à l\'inventaire.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ajouter un objet personnalisé "Arme" : addCustomInventoryItem reçoit '
    'la description, le dé/type de dégâts et les propriétés saisis',
    (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(_addButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      // Étape 1 « TYPE D'OBJET » : tuile « Arme ».
      await tester.tap(find.byKey(const Key('customItemKindWeapon')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Zanbato ancestral',
      );
      await tester.pump();

      // Bouton "Ajouter" désactivé tant qu'aucun type de dégâts n'est
      // choisi (requis pour une arme, pas de valeur par défaut).
      expect(
        tester
            .widget<PrimaryButton>(
              find.widgetWithText(PrimaryButton, 'AJOUTER'),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const Key('customItemDamageTypeField')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tranchant').last);
      await tester.pumpAndSettle();

      // Propriétés et description : section « Options avancées ».
      await tester.ensureVisible(
        find.byKey(const Key('advancedSectionHeader')),
      );
      await tester.tap(find.byKey(const Key('advancedSectionHeader')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('customItemPropertiesField')),
        'lourde, deux mains',
      );
      await tester.enterText(
        find.byKey(const Key('customItemDescriptionField')),
        'Une lame transmise de génération en génération.',
      );
      await tester.pump();
      await tester.ensureVisible(find.widgetWithText(PrimaryButton, 'AJOUTER'));

      await tester.tap(find.widgetWithText(PrimaryButton, 'AJOUTER'));
      await tester.pumpAndSettle();

      expect(repository.addCustomInventoryItemCallCount, 1);
      expect(repository.lastCustomName, 'Zanbato ancestral');
      expect(
        repository.lastCustomDescription,
        'Une lame transmise de génération en génération.',
      );
      // Dé de dégâts par défaut : 1 dé, d6 (`StepperCounter`/
      // `DropdownButtonFormField` non modifiés dans ce test).
      expect(repository.lastCustomDamageDice, '1d6');
      expect(repository.lastCustomDamageType, 'tranchant');
      expect(repository.lastCustomProperties, ['lourde', 'deux mains']);
      expect(repository.lastCustomEnrichment?.kind, 'arme');
    },
  );

  testWidgets(
    '« Récompense » du « + » de l\'en-tête : addReward reçoit le total '
    'absolu de monnaie (10 + 5 = 15) et les objets ajoutés',
    (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await openReward(tester);
      await tester.pumpAndSettle();

      expect(find.text('AJOUTER UNE RÉCOMPENSE'), findsOneWidget);

      // Les 5 champs de monnaie sont rendus dans l'ordre PO/PA/PC/PP/PE
      // (`_currencyFieldsOrder`) : le premier `TextFormField` est donc
      // celui de l'or.
      await tester.enterText(find.byType(TextFormField).first, '5');
      await tester.pump();
      await tester.tap(
        find.widgetWithText(PrimaryButton, 'AJOUTER LA RÉCOMPENSE'),
      );
      await tester.pumpAndSettle();

      expect(repository.addRewardCallCount, 1);
      expect(repository.lastRewardCurrencyTotals, {CurrencyKind.gold: 15});
      expect(repository.lastRewardItems, isEmpty);
    },
  );

  group('conversion de pièces (_convertCurrency)', () {
    /// PO (10) -> PA : ouvre la feuille d'ajustement, "Changer", saisit
    /// [amount] PO puis valide la conversion.
    Future<void> convertGold(WidgetTester tester, String amount) async {
      await tester.tap(find.text("PIÈCES D'OR"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CHANGER'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), amount);
      await tester.pump();
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'écriture unique via addReward(newCurrencyTotals: {source, cible}, '
      'items: []), puis rafraîchissement de la fiche',
      (tester) async {
        final repository = await pumpDetail(tester);
        await openInventoryTab(tester);
        final fetchesBefore = repository.fetchCharacterDetailCallCount;

        await convertGold(tester, '4');

        expect(repository.addRewardCallCount, 1);
        expect(repository.adjustCurrencyCallCount, 0);
        expect(repository.lastRewardCurrencyTotals, {
          CurrencyKind.gold: 6,
          CurrencyKind.silver: 40,
        });
        expect(repository.lastRewardItems, isEmpty);
        expect(repository.fetchCharacterDetailCallCount, fetchesBefore + 1);
        expect(
          find.textContaining("n'a pas pu être enregistrée"),
          findsNothing,
        );
      },
    );

    testWidgets(
      'WriteOutcome.rejectedOffline (hors ligne) : snackbar hors-ligne, aucun '
      'rafraîchissement de la fiche',
      (tester) async {
        final repository = await pumpDetail(tester);
        repository.outcomeToReturn = WriteOutcome.rejectedOffline;
        await openInventoryTab(tester);
        final fetchesBefore = repository.fetchCharacterDetailCallCount;

        await convertGold(tester, '4');

        expect(repository.addRewardCallCount, 1);
        expect(
          find.textContaining("n'a pas pu être enregistrée"),
          findsOneWidget,
        );
        expect(repository.fetchCharacterDetailCallCount, fetchesBefore);
      },
    );

    testWidgets(
      'CharacterFailure : message de la défaillance affiché, pas de rafraîchissement',
      (tester) async {
        final repository = await pumpDetail(tester);
        repository.failNextAddReward = true;
        await openInventoryTab(tester);
        final fetchesBefore = repository.fetchCharacterDetailCallCount;

        await convertGold(tester, '4');

        expect(repository.addRewardCallCount, 1);
        expect(
          find.text('Objets non ajoutés (échec partiel simulé).'),
          findsOneWidget,
        );
        expect(repository.fetchCharacterDetailCallCount, fetchesBefore);
      },
    );
  });

  testWidgets('WriteOutcome.rejectedOffline (hors ligne) : message honnête, jamais le message '
      '"sera synchronisé"', (tester) async {
    final repository = await pumpDetail(tester);
    repository.outcomeToReturn = WriteOutcome.rejectedOffline;
    await openInventoryTab(tester);

    await tester.tap(find.text('Dague'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();

    expect(find.textContaining("n'a pas pu être enregistrée"), findsOneWidget);
    expect(find.textContaining('sera synchronisé'), findsNothing);
  });

  testWidgets(
    'un second tap sur la même carte pendant qu\'une utilisation est encore '
    'en vol ne déclenche aucun second appel réseau (verrou '
    '_isWritingInventory)',
    (tester) async {
      final repository = await pumpDetail(tester);
      repository.gateUseInventoryItem = true;
      await openInventoryTab(tester);

      await tester.tap(find.text('Potion de soins'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Utiliser'));
      await tester.pumpAndSettle();

      expect(repository.useInventoryItemCallCount, 1);

      // La carte (verrouillée) ne doit rien déclencher au second tap.
      await tester.tap(find.text('Potion de soins'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(repository.useInventoryItemCallCount, 1);
      expect(find.text('Infos'), findsNothing);

      repository.useItemGate.complete();
      await tester.pumpAndSettle();

      expect(repository.useInventoryItemCallCount, 1);
    },
  );

  testWidgets(
    'double-tap "Utiliser" après résolution du 1er appel réseau mais avant '
    'que le refetch qu\'il déclenche ait résolu : un seul appel réseau au '
    'total, aucun décrément perdu (CORRIGÉ)',
    (tester) async {
      final repository = await pumpDetail(tester);
      // Gate uniquement le refetch déclenché par `_refreshCharacterDetail`
      // (le 2e appel à `fetchCharacterDetail`, jamais le 1er chargement) :
      // `useInventoryItem` lui-même résout immédiatement, comme en
      // production une fois la requête serveur d'écriture terminée.
      repository.refetchGate = Completer<void>();
      await openInventoryTab(tester);

      await tester.tap(find.text('Ration de voyage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Utiliser'));
      await tester.pumpAndSettle();

      // L'appel d'écriture a bien résolu (3 -> 2), et le refetch qu'il
      // déclenche a démarré mais reste en vol (gaté).
      expect(repository.useInventoryItemCallCount, 1);
      expect(repository.lastNewQuantity, 2);
      expect(repository.fetchCharacterDetailCallCount, 2);

      // Avant correctif, `_isWritingInventory` était déjà relâché à ce
      // stade (l'appel d'écriture, seul couvert par l'ancien verrou, avait
      // résolu) : ce second tap aurait déclenché un second appel
      // `useInventoryItem` recalculé depuis le même `detail` encore
      // périmé (quantité 3 au lieu de 2), perdant silencieusement ce
      // second décrément. Le verrou doit désormais rester actif tant que
      // le refetch n'a pas résolu.
      await tester.tap(find.text('Ration de voyage'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(repository.useInventoryItemCallCount, 1);
      expect(find.text('Infos'), findsNothing);

      repository.refetchGate!.complete();
      await tester.pumpAndSettle();

      expect(repository.useInventoryItemCallCount, 1);
      expect(repository.lastNewQuantity, 2);
    },
  );

  testWidgets(
    'addReward : retry après échec partiel (monnaie déjà persistée, objets '
    'non insérés) recalcule le nouveau total depuis la fiche fraîchement '
    'rafraîchie, pas depuis la fiche périmée au moment de l\'échec '
    '(CORRIGÉ)',
    (tester) async {
      final repository = await pumpDetail(tester);
      repository.failNextAddReward = true;
      await openInventoryTab(tester);

      // Premier essai : +5 PO, échoue après que la monnaie a déjà été
      // persistée côté serveur (10 -> 15, simulé par `failNextAddReward`).
      await openReward(tester);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '5');
      await tester.pump();
      await tester.tap(
        find.widgetWithText(PrimaryButton, 'AJOUTER LA RÉCOMPENSE'),
      );
      await tester.pumpAndSettle();

      expect(repository.addRewardCallCount, 1);
      expect(repository.lastRewardCurrencyTotals, {CurrencyKind.gold: 15});
      expect(
        find.text('Objets non ajoutés (échec partiel simulé).'),
        findsOneWidget,
      );

      // Sans le correctif (invalidation aussi sur le chemin d'échec), la
      // fiche affichée resterait périvée à 10 PO : un retry avec le même
      // delta (+5) recalculerait 10 + 5 = 15, un total identique à celui
      // déjà persisté par l'essai précédent — perdant silencieusement ce
      // second +5 au lieu de l'ajouter par-dessus le total déjà en base.
      await openReward(tester);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '5');
      await tester.pump();
      await tester.tap(
        find.widgetWithText(PrimaryButton, 'AJOUTER LA RÉCOMPENSE'),
      );
      await tester.pumpAndSettle();

      expect(repository.addRewardCallCount, 2);
      expect(
        repository.lastRewardCurrencyTotals,
        {CurrencyKind.gold: 20},
        reason:
            'le retry doit repartir des 15 PO fraîchement resynchronisés '
            'après l\'échec, pas des 10 PO périmés au moment de l\'échec.',
      );
    },
  );

  testWidgets(
    'le « + » de l\'en-tête n\'apparaît que sur l\'onglet « Sac » (ticket '
    '#416 : remplace les boutons « Objet » et « Récompense » du pied de liste)',
    (tester) async {
      await pumpDetail(tester);

      expect(_addButton, findsNothing);

      await openInventoryTab(tester);
      expect(_addButton, findsOneWidget);
      expect(find.text('Objet'), findsNothing);
      expect(find.text('RÉCOMPENSE'), findsNothing);

      await tester.tap(find.text('PERSO'));
      await tester.pumpAndSettle();
      expect(_addButton, findsNothing);
    },
  );

  group('_equipWeaponToSlot (sets d\'armes équipées)', () {
    const sword1 = CharacterInventoryItem(
      id: 'inv-10',
      itemId: 20,
      name: 'Épée courte',
      category: 'arme',
      quantity: 1,
      equipped: true,
      weaponSlot: WeaponSlot.principal,
    );

    const sword2 = CharacterInventoryItem(
      id: 'inv-11',
      itemId: 21,
      name: 'Hachette',
      category: 'arme',
      quantity: 1,
      equipped: true,
      weaponSlot: WeaponSlot.principal,
    );

    const newDagger = CharacterInventoryItem(
      id: 'inv-12',
      itemId: 22,
      name: 'Poignard',
      category: 'arme',
      quantity: 1,
      equipped: false,
    );

    testWidgets('équiper dans un set vide : equipWeaponToSlot seul, aucun '
        'déséquipement, message sans mention de déséquipement', (tester) async {
      final repository = await pumpDetail(tester);
      await openInventoryTab(tester);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set principal'));
      await tester.pumpAndSettle();

      expect(repository.setEquippedCallCount, 0);
      expect(repository.equipWeaponToSlotCallCount, 1);
      expect(repository.lastInventoryId, 'inv-1');
      expect(repository.lastEquippedWeaponSlot, WeaponSlot.principal);
      expect(find.text('Dague équipé (Set principal).'), findsOneWidget);
    });

    testWidgets(
      'équiper avec set plein : déséquipe automatiquement la première arme '
      'du set (ordre de l\'inventaire), message listant ce qui a été '
      'déséquipé',
      (tester) async {
        final repository = await pumpDetail(
          tester,
          initialDetail: detail.copyWith(
            inventory: [sword1, sword2, newDagger],
          ),
        );
        await openInventoryTab(tester);

        await tester.tap(find.text('Poignard'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Équiper'));
        await tester.pumpAndSettle();

        expect(find.text('CHOISIR UN SET'), findsOneWidget);
        expect(find.text('Épée courte, Hachette'), findsOneWidget);

        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(repository.setEquippedCallOrder, ['inv-10']);
        expect(repository.equipWeaponToSlotCallOrder, ['inv-12']);
        expect(repository.lastEquippedWeaponSlot, WeaponSlot.principal);
        expect(
          find.text(
            'Poignard équipé (Set principal) — Épée courte déséquipé(e)(s).',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'retaper le set déjà courant d\'une arme équipée : aucune écriture',
      (tester) async {
        final repository = await pumpDetail(
          tester,
          initialDetail: detail.copyWith(inventory: [sword1, sword2]),
        );
        await openInventoryTab(tester);

        await tester.tap(find.text('Épée courte'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Changer de set'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(repository.setEquippedCallCount, 0);
        expect(repository.equipWeaponToSlotCallCount, 0);
      },
    );

    testWidgets(
      'WriteOutcome.queued (hors ligne, T5a) pendant le déséquipement '
      'automatique : la séquence continue (une écriture par objet, toutes '
      'mises en file), un seul message "sera synchronisé"',
      (tester) async {
        final repository = await pumpDetail(
          tester,
          initialDetail: detail.copyWith(
            inventory: [sword1, sword2, newDagger],
          ),
        );
        repository.outcomeToReturn = WriteOutcome.queued;
        await openInventoryTab(tester);

        await tester.tap(find.text('Poignard'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Équiper'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(repository.setEquippedCallCount, 1);
        expect(repository.equipWeaponToSlotCallCount, 1);
        expect(find.textContaining('sera synchronisé'), findsOneWidget);
        expect(
          find.textContaining("n'a pas pu être enregistrée"),
          findsNothing,
        );
      },
    );

    testWidgets(
      'WriteOutcome.queued sur l\'écriture finale (après déséquipement '
      'automatique déjà persisté avec succès) : fiche tout de même '
      'rafraîchie, pas seulement le SnackBar "sera synchronisé"',
      (tester) async {
        final repository = await pumpDetail(
          tester,
          initialDetail: detail.copyWith(
            inventory: [sword1, sword2, newDagger],
          ),
        );
        repository.queueNextEquipWeaponToSlot = true;
        await openInventoryTab(tester);

        final fetchCountBefore = repository.fetchCharacterDetailCallCount;

        await tester.tap(find.text('Poignard'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Équiper'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(repository.setEquippedCallCount, 1);
        expect(repository.equipWeaponToSlotCallCount, 1);
        expect(find.textContaining('sera synchronisé'), findsOneWidget);
        expect(
          repository.fetchCharacterDetailCallCount,
          greaterThan(fetchCountBefore),
          reason:
              'le déséquipement automatique a réellement été persisté avant '
              'que l\'équipement final reparte en file d\'attente : la fiche '
              'doit être rafraîchie pour ne pas continuer à afficher '
              '"Épée courte" comme équipée alors qu\'elle ne l\'est plus '
              'côté serveur.',
        );
      },
    );

    testWidgets(
      'échec réseau sur l\'écriture finale (après déséquipement automatique '
      'déjà résolu) : message d\'erreur affiché, fiche rafraîchie',
      (tester) async {
        final repository = await pumpDetail(
          tester,
          initialDetail: detail.copyWith(
            inventory: [sword1, sword2, newDagger],
          ),
        );
        repository.failNextEquipWeaponToSlot = true;
        await openInventoryTab(tester);

        final fetchCountBefore = repository.fetchCharacterDetailCallCount;

        await tester.tap(find.text('Poignard'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Équiper'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(repository.setEquippedCallCount, 1);
        expect(repository.equipWeaponToSlotCallCount, 1);
        expect(find.text('Écriture échouée (échec simulé).'), findsOneWidget);
        expect(
          repository.fetchCharacterDetailCallCount,
          greaterThan(fetchCountBefore),
          reason:
              'la fiche doit être rafraîchie même après un échec partiel '
              '(déséquipement déjà persisté), même principe que addReward.',
        );
      },
    );
  });

  group("snackbar d'équipement (F16 : formulation sans accord de genre)", () {
    const chainMail = CharacterInventoryItem(
      id: 'inv-9',
      itemId: 9,
      name: 'Cotte de mailles',
      category: 'armure',
      quantity: 1,
      equipped: false,
      armorProperties: CharacterInventoryArmorProperties(
        acBase: 16,
        acDexBonus: 'aucun',
        stealthDisadvantage: true,
      ),
    );

    testWidgets('équiper puis déséquiper : « Équipé : X. » / « Déséquipé : '
        'X. », jamais « X équipé. »', (tester) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(inventory: [chainMail]),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Cotte de mailles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(repository.setEquippedCallCount, 1);
      expect(find.text('Équipé : Cotte de mailles.'), findsOneWidget);
      expect(find.text('Cotte de mailles équipé.'), findsNothing);
      // Laisse disparaître le premier snackbar avant le second.
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cotte de mailles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Déséquiper'));
      await tester.pumpAndSettle();

      expect(find.text('Déséquipé : Cotte de mailles.'), findsOneWidget);
    });
  });

  group('décision n° 37 : une seule armure et un seul bouclier équipés', () {
    const armorMessage =
        "Vous portez déjà une armure : déséquipez-la d'abord pour en équiper "
        'une autre.';
    const shieldMessage =
        "Vous portez déjà un bouclier : déséquipez-le d'abord pour en équiper "
        'un autre.';

    const chainMail = CharacterInventoryItem(
      id: 'inv-cotte',
      itemId: 104,
      name: 'Cotte de mailles',
      category: 'armure',
      quantity: 1,
      equipped: true,
      armorProperties: CharacterInventoryArmorProperties(
        acBase: 16,
        acDexBonus: 'aucun',
        stealthDisadvantage: true,
      ),
    );
    const leather = CharacterInventoryItem(
      id: 'inv-cuir',
      itemId: 101,
      name: 'Armure de cuir',
      category: 'armure',
      quantity: 1,
      equipped: false,
      armorProperties: CharacterInventoryArmorProperties(
        acBase: 11,
        acDexBonus: 'illimite',
        stealthDisadvantage: false,
      ),
    );
    CharacterInventoryItem shield({required bool equipped}) =>
        CharacterInventoryItem(
          id: 'inv-bouclier',
          itemId: 106,
          name: 'Bouclier',
          category: 'bouclier',
          quantity: 1,
          equipped: equipped,
          armorProperties: const CharacterInventoryArmorProperties(
            acBase: 2,
            acDexBonus: 'illimite',
            stealthDisadvantage: false,
          ),
        );
    // Bouclier personnalisé, propriétés construites comme par le mapper.
    final customShield = CharacterInventoryItem(
      id: 'inv-egide',
      name: 'Égide',
      quantity: 1,
      equipped: false,
      customKind: CustomItemKinds.shield,
      customAcBase: 3,
      armorProperties: customArmorPropertiesOf(
        kind: CustomItemKinds.shield,
        acBase: 3,
        armorCategory: null,
      ),
    );

    bool isEquipped(FakeRepository repository, String id) =>
        repository.current.inventory.singleWhere((i) => i.id == id).equipped;

    testWidgets('seconde armure (feuille d\'actions) : message, aucun '
        'équipement effectué', (tester) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(inventory: [chainMail, leather]),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Armure de cuir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(find.text(armorMessage), findsOneWidget);
      expect(repository.setEquippedCallCount, 0);
      expect(isEquipped(repository, 'inv-cuir'), isFalse);
      expect(isEquipped(repository, 'inv-cotte'), isTrue);
    });

    testWidgets('seconde armure (panneau « Infos ») : même refus', (
      tester,
    ) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(inventory: [chainMail, leather]),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Armure de cuir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'ÉQUIPER'));
      await tester.pumpAndSettle();

      expect(find.text(armorMessage), findsOneWidget);
      expect(repository.setEquippedCallCount, 0);
    });

    testWidgets('second bouclier (personnalisé face au catalogue) : message, '
        'aucun équipement effectué', (tester) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(
          inventory: [shield(equipped: true), customShield],
        ),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Égide'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(find.text(shieldMessage), findsOneWidget);
      expect(repository.setEquippedCallCount, 0);
      expect(isEquipped(repository, 'inv-egide'), isFalse);
    });

    testWidgets('T3 : vérification de l\'écran passée mais refus du dépôt '
        '(course) : la SnackBar affiche le message TRADUIT, jamais le texte '
        'brut', (tester) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(inventory: [leather]),
      );
      repository.failNextSetEquipped = const CharacterFailure(
        'brut serveur',
        code: CharacterErrorCode.armorAlreadyEquipped,
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Armure de cuir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(repository.setEquippedCallCount, 1, reason: 'écran passé');
      expect(find.text(armorMessage), findsOneWidget);
      expect(find.text('brut serveur'), findsNothing);
      expect(isEquipped(repository, 'inv-cuir'), isFalse);
    });

    testWidgets('une armure et un bouclier ensemble : équipement permis', (
      tester,
    ) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(
          inventory: [chainMail, shield(equipped: false)],
        ),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(repository.setEquippedCallCount, 1);
      expect(repository.lastInventoryId, 'inv-bouclier');
      expect(find.text('Équipé : Bouclier.'), findsOneWidget);
      expect(find.text(shieldMessage), findsNothing);
    });

    testWidgets('déséquiper puis équiper l\'autre armure : permis', (
      tester,
    ) async {
      final repository = await pumpDetail(
        tester,
        initialDetail: detail.copyWith(inventory: [chainMail, leather]),
      );
      await openInventoryTab(tester);

      await tester.tap(find.text('Cotte de mailles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Déséquiper'));
      await tester.pumpAndSettle();
      expect(repository.lastEquipped, isFalse);
      // Laisse disparaître le premier snackbar avant le second.
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Armure de cuir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Équiper'));
      await tester.pumpAndSettle();

      expect(repository.setEquippedCallCount, 2);
      expect(repository.setEquippedCallOrder, ['inv-cotte', 'inv-cuir']);
      expect(find.text('Équipé : Armure de cuir.'), findsOneWidget);
      expect(find.text(armorMessage), findsNothing);
      expect(isEquipped(repository, 'inv-cuir'), isTrue);
      expect(isEquipped(repository, 'inv-cotte'), isFalse);
    });
  });
}
