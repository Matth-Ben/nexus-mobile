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
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/sync/sync_status_providers.dart';
import 'package:personnages/core/widgets/sync_status_banner.dart';
import 'package:personnages/core/widgets/checkable_option_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/info_banner.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_adventure.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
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
import 'package:personnages/core/widgets/portrait_frame.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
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

import 'package:personnages/features/characters/presentation/widgets/character_ability_score_grid.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_stat_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';

import '../../../core/widgets/display_scale_helpers.dart';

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

  int? lastAddedXpNewXp;
  int addXpCallCount = 0;
  Object? addXpErrorToThrow;
  WriteOutcome addXpOutcomeToReturn = WriteOutcome.synced;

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
  Future<WriteOutcome> addXp({
    required String characterId,
    required int newXp,
  }) async {
    addXpCallCount++;
    if (addXpErrorToThrow != null) throw addXpErrorToThrow!;
    lastAddedXpNewXp = newXp;
    return addXpOutcomeToReturn;
  }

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
  xp: 7000,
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

  /// Ouvre la feuille "+ XP", saisit [amount] et valide.
  Future<void> addXpFromSheet(WidgetTester tester, String amount) async {
    await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), amount);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AJOUTER'));
    await tester.pumpAndSettle();
  }

  /// Ouvre la feuille d'ajustement des PV et applique "Soins" +1.
  Future<void> healOneHpFromSheet(WidgetTester tester) async {
    await tester.tap(find.text('POINTS DE VIE'));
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
        Icons.backpack_outlined,
        Icons.description_outlined,
      ]) {
        expect(find.byIcon(icon), findsOneWidget);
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

  testWidgets('affiche la ligne historique/alignement quand renseignée', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      backgroundName: 'Noble',
      alignmentName: 'Loyal Bon',
    );

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.text('Historique : Noble · Loyal Bon'), findsOneWidget);
  });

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

    // Recherche restreinte à la grille de caractéristiques : les jets de
    // sauvegarde affichent aussi des bonus signés, parfois identiques par
    // coïncidence (ex. dex +2 non maîtrisée dans les deux cartes).
    final grid = find.byType(CharacterAbilityScoreGrid);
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
          of: find.byType(CharacterAbilityScoreGrid),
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
      // même modificateur intégré aux dégâts. Portée retirée de cette ligne
      // compacte (visible uniquement dans le panneau "Infos" au tap, voir
      // `character_equipped_weapons_card_test.dart`).
      final equippedWeaponsCard = find.byType(CharacterEquippedWeaponsCard);
      expect(
        find.descendant(
          of: equippedWeaponsCard,
          matching: find.text('Attaque'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: equippedWeaponsCard, matching: find.text('+2')),
        findsOneWidget,
      );
      expect(find.text('1d8+2 perforant'), findsOneWidget);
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
    'l\'onglet "Histoire", à côté du champ texte libre du même nom (voir '
    '`character_story_tab_body_test.dart` pour le détail de ce contenu)',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(sexe: 'Femme');

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('HIST.'));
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

  testWidgets('affiche les bandeaux PV et XP', (tester) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.text('POINTS DE VIE'), findsOneWidget);
    expect(find.text('18 / 30'), findsOneWidget);
    expect(find.text('EXPÉRIENCE'), findsOneWidget);
    expect(find.text('7000 / 14000'), findsOneWidget);
  });

  testWidgets('affiche la puce "+N PV temp." seulement si temporary_hp > 0', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(temporaryHp: 4);

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.text('+4 PV temp.'), findsOneWidget);
  });

  testWidgets(
    'tap sur le bandeau PV ouvre la feuille d\'ajustement ; "Soins" +1 '
    'appelle updateHp',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      // Bandeau PV entièrement tappable (demande utilisateur du 15/09,
      // remplace l'ancien stepper rapide "+"/"-" et le bouton crayon isolé,
      // voir `character_vitals_card.dart::_HpSection`).
      await tester.tap(find.text('POINTS DE VIE'));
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

      await tester.tap(find.text('POINTS DE VIE'));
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
      expect(find.text('19 / 30'), findsOneWidget);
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

      await tester.tap(find.text('Supprimer'));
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
        await tester.tap(find.text('Supprimer'));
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
        await tester.tap(find.text('Supprimer'));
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

        expect(find.text('VIT.'), findsOneWidget);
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
        expect(find.text('INIT.'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(CharacterStatPillsRow),
            matching: find.text('+2'),
          ),
          findsOneWidget,
        );
        expect(find.text('INSP.'), findsOneWidget);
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

        expect(find.text('VIT.'), findsOneWidget);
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

        await tester.tap(find.text('INSP.'));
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

        await tester.tap(find.text('INSP.'));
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

  testWidgets('le bouton crayon PV ouvre la feuille d\'ajustement détaillée', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Ajuster les PV'), findsOneWidget);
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
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();

    expect(fakeRepository.removePortraitCallCount, 1);
    expect(
      fakeRepository.lastRemovedPortraitUrl,
      'https://example.com/halltesse.png',
    );
    expect(find.text('Portrait retiré.'), findsOneWidget);
  });

  testWidgets('la navigation entre les 5 onglets fonctionne : "Personnage", '
      '"Compétences", "Sorts", "Inventaire" et "Histoire" ont chacun un vrai '
      'contenu, avec le titre du bandeau qui suit l\'onglet actif', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      appearanceText: 'Cheveux argentés.',
      // `className` réaliste ("Magicien", forme canonique stockée en base —
      // voir `character_detail_row_mapper.dart`, jamais une forme genrée
      // comme "Magicienne" du reste de `_baseDetail`, pure fantaisie
      // narrative de ce fixture partagé) : nécessaire ici pour que l'onglet
      // "Sorts" retombe sur l'état vide générique "AUCUN SORT" attendu par ce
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

    await pumpDetail(tester);
    await tester.pumpAndSettle();

    expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    expect(find.text('FICHE'), findsOneWidget);

    await tester.tap(find.text('APT.'));
    await tester.pumpAndSettle();
    expect(find.text('LES 18 COMPÉTENCES'), findsOneWidget);
    expect(find.text('Halltesse Ambrelune'), findsNothing);
    expect(find.text('APTITUDES'), findsOneWidget);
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
    expect(find.text('AUCUN SORT'), findsOneWidget);
    expect(find.text('LES 18 COMPÉTENCES'), findsNothing);
    expect(find.text('SORTS'), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(WoodBackHeader),
        matching: find.text('SORTS'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('SAC'));
    await tester.pumpAndSettle();
    // Rangée de stat boxes toujours affichée, même sans monnaie/inventaire
    // (voir `character_inventory_tab_body_test.dart` pour le détail de ce
    // contenu) : "0" (PO) prouve que l'onglet a bien basculé sur
    // `CharacterInventoryTabBody`, pas sur un autre onglet.
    expect(find.text('PO'), findsOneWidget);
    expect(find.text('Objet'), findsOneWidget);
    expect(find.text('INVENTAIRE'), findsOneWidget);

    await tester.tap(find.text('HIST.'));
    await tester.pumpAndSettle();
    // Preuve que l'onglet a bien basculé sur `CharacterStoryTabBody` (voir
    // `character_story_tab_body_test.dart` pour le détail de ce contenu).
    expect(find.text('APPARENCE PHYSIQUE'), findsOneWidget);
    expect(find.text('Cheveux argentés.'), findsOneWidget);
    expect(find.text('HISTOIRE'), findsOneWidget);

    await tester.tap(find.text('PERSO'));
    await tester.pumpAndSettle();
    expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    expect(find.text('FICHE'), findsOneWidget);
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

    testWidgets('icône recherche de l\'onglet "Sorts" donne le focus au champ '
        '"Rechercher un sort" de cet onglet', (tester) async {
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
      expect(
        tester.widget<TextField>(searchField).focusNode?.hasFocus,
        isFalse,
      );

      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(searchField).focusNode?.hasFocus, isTrue);
    });

    testWidgets(
      'icône filtre de l\'onglet "Inventaire" ne lève aucune exception '
      '(fait défiler la vue vers le bouton de filtre par catégorie)',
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
          ],
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAC'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Filtrer'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'onglet "Personnage" : icône "Modifier"/crayon absente (aucun écran '
      'd\'édition d\'identité n\'existe encore dans ce dépôt — voir le '
      'rapport de la tâche qui a introduit ce recettage)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        // Note : `Icons.edit_outlined` reste présent sur cet onglet (bouton
        // crayon "Ajuster PV" de `CharacterVitalsCard`, sans rapport avec
        // l'édition de l'identité) — seule l'absence du tooltip "Modifier"
        // est vérifiée ici.
        expect(find.byTooltip('Modifier'), findsNothing);
      },
    );
  });

  testWidgets('onglet "Histoire" : aucune icône "Modifier" sur le bandeau bois '
      '(recettage direction-artistique du 13/09) — taper une carte de champ '
      'ouvre directement la sheet d\'édition préremplie, un succès invalide '
      'la fiche et affiche le SnackBar de confirmation', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      appearanceText: 'Cheveux argentés.',
    );

    await pumpDetail(tester);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Modifier'), findsNothing);

    await tester.tap(find.text('HIST.'));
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

    await tester.tap(find.widgetWithText(PrimaryButton, 'ENREGISTRER'));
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

  group('déclenchement de la montée de niveau (increment 1)', () {
    testWidgets(
      'le bouton "+" du bandeau XP ouvre AddXpSheet ; valider appelle '
      'addXp avec le nouveau total et rafraîchit la fiche',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        // `+ XP` : `PrimaryButton` pleine largeur sous la jauge XP
        // (recettage direction-artistique du 13/09, remplace l'ancien
        // `IconButton` "+" de l'en-tête XP).
        await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
        await tester.pumpAndSettle();

        expect(find.text("Ajouter de l'XP"), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), '250');
        await tester.pumpAndSettle();
        await tester.tap(find.text('AJOUTER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.addXpCallCount, 1);
        expect(fakeRepository.lastAddedXpNewXp, 7250);
        expect(fakeRepository.fetchDetailCallCount, greaterThan(1));
      },
    );

    testWidgets(
      'ajouter assez d\'XP pour franchir le seuil pousse immédiatement le '
      'flux de montée de niveau, ciblant totalLevel + 1',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
        await tester.pumpAndSettle();

        // xp actuelle 7000, seuil niveau 6 = 14000 -> 7500 suffit à le
        // franchir.
        await tester.enterText(find.byType(TextFormField), '7500');
        await tester.pumpAndSettle();
        await tester.tap(find.text('AJOUTER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.lastAddedXpNewXp, 14500);
        expect(find.text('Montée de niveau : 6'), findsOneWidget);
      },
    );

    testWidgets(
      'attend la résolution du refetch de la fiche déclenché par l\'ajout '
      'd\'XP avant de pousser le flux de montée de niveau (F05, '
      '`docs/retours-utilisateurs.md`) — sans cette attente, ce refetch '
      'pouvait encore être en vol quand la montée de niveau déclenche à son '
      'tour le sien sur le même provider, et le réafficher ensuite par-'
      'dessus avec des valeurs périmées',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
        await tester.pumpAndSettle();

        // xp actuelle 7000, seuil niveau 6 = 14000 -> 7500 suffit à le
        // franchir.
        await tester.enterText(find.byType(TextFormField), '7500');
        await tester.pumpAndSettle();

        // Simule un refetch de `characterDetailProvider` encore en vol au
        // moment où `AJOUTER` est tapé (réseau lent) : `fetchCharacterDetail`
        // ne résoudra plus qu'au moment choisi ci-dessous.
        fakeRepository.detailCompleter = Completer<CharacterDetail>();

        await tester.tap(find.text('AJOUTER'));
        // `pump()`, pas `pumpAndSettle()` : le refetch est volontairement
        // bloqué sur le `Completer` ci-dessus, `_addXp` reste donc en
        // attente de son `await _refreshCharacterDetail()` — `pumpAndSettle`
        // n'a pas besoin d'attendre cette attente (aucune animation en vol)
        // mais une seule frame suffit à vérifier l'état intermédiaire.
        await tester.pump();

        // Tant que ce refetch n'a pas résolu, le flux de montée de niveau ne
        // doit PAS encore être poussé.
        expect(find.textContaining('Montée de niveau'), findsNothing);

        fakeRepository.detailCompleter!.complete(
          _baseDetail.copyWith(xp: 14500),
        );
        await tester.pumpAndSettle();

        expect(find.text('Montée de niveau : 6'), findsOneWidget);
      },
    );

    testWidgets(
      'lien "Monter de niveau manuellement" (feuille "+ XP") visible tant '
      'que l\'XP n\'a pas franchi le seuil, et ouvre le flux ciblant '
      'totalLevel + 1 (demande utilisateur du 15/09 : relogé depuis le '
      'bandeau PV/XP directement dans la feuille "+ XP")',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        expect(find.text('Monter de niveau manuellement'), findsNothing);
        expect(find.textContaining('DISPONIBLE'), findsNothing);

        await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
        await tester.pumpAndSettle();

        expect(find.text('Monter de niveau manuellement'), findsOneWidget);

        await tester.tap(find.text('Monter de niveau manuellement'));
        await tester.pumpAndSettle();

        expect(find.text('Montée de niveau : 6'), findsOneWidget);
      },
    );

    testWidgets(
      'bandeau "NIVEAU {n} DISPONIBLE" remplace le lien discret quand le '
      'seuil est déjà franchi, et ouvre le même flux',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 14000);

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        expect(find.text('Monter de niveau manuellement'), findsNothing);
        expect(find.text('NIVEAU 6 DISPONIBLE'), findsOneWidget);

        await tester.tap(find.text('NIVEAU 6 DISPONIBLE'));
        await tester.pumpAndSettle();

        expect(find.text('Montée de niveau : 6'), findsOneWidget);
      },
    );

    testWidgets(
      'un échec de addXp affiche un SnackBar, sans pousser le flux de '
      'montée de niveau',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.addXpErrorToThrow = const CharacterFailure(
          "Impossible d'ajouter l'XP. Réessayez.",
        );

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField), '250');
        await tester.pumpAndSettle();
        await tester.tap(find.text('AJOUTER'));
        await tester.pumpAndSettle();

        expect(
          find.text("Impossible d'ajouter l'XP. Réessayez."),
          findsOneWidget,
        );
        expect(find.textContaining('Montée de niveau'), findsNothing);
      },
    );

    testWidgets(
      'addXp mis en file (mode hors-ligne) : affiche le SnackBar hors ligne '
      "et ne déclenche jamais l'ouverture automatique de la montée de "
      'niveau, même si le seuil serait franchi',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.addXpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(PrimaryButton, '+ XP'));
        await tester.pumpAndSettle();

        // xp actuelle 7000, seuil niveau 6 = 14000 -> 7500 suffit à le
        // franchir : si la mise en file déclenchait quand même la montée de
        // niveau, ce test échouerait sur l'assertion `findsNothing`
        // ci-dessous.
        await tester.enterText(find.byType(TextFormField), '7500');
        await tester.pumpAndSettle();
        await tester.tap(find.text('AJOUTER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.addXpCallCount, 1);
        expect(
          find.text(
            'Hors ligne : sera synchronisé dès que la connexion '
            'revient.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Montée de niveau'), findsNothing);
        // Aucun rafraîchissement depuis le serveur pour un résultat mis en
        // file (voir `_addXp` : `ref.invalidate` n'est appelé que pour
        // `WriteOutcome.synced`).
        expect(fakeRepository.fetchDetailCallCount, 1);
      },
    );

    // Régression (registre de dette technique, "PV/XP hors ligne") : un
    // ajout d'XP mis en file ne rafraîchit pas la fiche — sans état local,
    // le second ajout repartait de l'XP d'avant le premier (7000) et le
    // remplaçait dans la file (valeur absolue) : 250 XP perdus sans message.
    testWidgets(
      'deux ajouts d\'XP mis en file sans fermer la fiche se cumulent, et le '
      'bandeau XP affiche le total en attente',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.addXpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        expect(find.text('7000 / 14000'), findsOneWidget);

        await addXpFromSheet(tester, '250');

        expect(fakeRepository.lastAddedXpNewXp, 7250);
        expect(find.text('7250 / 14000'), findsOneWidget);

        await addXpFromSheet(tester, '250');

        expect(fakeRepository.addXpCallCount, 2);
        expect(fakeRepository.lastAddedXpNewXp, 7500);
        expect(find.text('7500 / 14000'), findsOneWidget);
        expect(fakeRepository.fetchDetailCallCount, 1);
      },
    );

    testWidgets(
      'XP mise en file puis synchronisée au retour du réseau : la fiche '
      'relue porte la même valeur, aucun saut visible, et l\'ajout suivant '
      'en repart',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.addXpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await addXpFromSheet(tester, '250');
        expect(find.text('7250 / 14000'), findsOneWidget);

        // Retour du réseau : la synchro a écrit 7250 en base, puis
        // `character_write_sync_coordinator.dart` invalide la fiche.
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 7250);
        fakeRepository.addXpOutcomeToReturn = WriteOutcome.synced;
        invalidateDetail(tester);
        await tester.pump();
        expect(find.text('7250 / 14000'), findsOneWidget);
        expect(find.text('7000 / 14000'), findsNothing);
        await tester.pumpAndSettle();
        expect(find.text('7250 / 14000'), findsOneWidget);

        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 7350);
        await addXpFromSheet(tester, '100');

        expect(fakeRepository.lastAddedXpNewXp, 7350);
        expect(find.text('7350 / 14000'), findsOneWidget);
      },
    );

    testWidgets(
      'XP mise en file puis ajout en ligne avant toute synchro : le nouvel '
      'ajout repart du total en attente, et la fiche rafraîchie fait de '
      'nouveau autorité',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.addXpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await addXpFromSheet(tester, '250');

        fakeRepository.addXpOutcomeToReturn = WriteOutcome.synced;
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 7350);
        await addXpFromSheet(tester, '100');

        expect(fakeRepository.lastAddedXpNewXp, 7350);
        expect(find.text('7350 / 14000'), findsOneWidget);
        expect(find.text('7250 / 14000'), findsNothing);
      },
    );

    // Ajout QA (mutation survivante) : sans le relâchement de `_localXp` par
    // le `ref.listen` de `build()`, l'XP locale masquerait indéfiniment toute
    // valeur relue ensuite.
    testWidgets(
      'XP mise en file puis confirmée par la fiche relue : l\'état local est '
      'relâché, une XP relue différente par la suite est bien affichée',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.addXpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        await addXpFromSheet(tester, '250');
        expect(find.text('7250 / 14000'), findsOneWidget);

        // Synchro réussie : la fiche relue confirme 7250.
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 7250);
        invalidateDetail(tester);
        await tester.pumpAndSettle();
        expect(find.text('7250 / 14000'), findsOneWidget);

        // Plus tard, la fiche relue porte une autre valeur serveur.
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 9000);
        invalidateDetail(tester);
        await tester.pumpAndSettle();
        expect(find.text('9000 / 14000'), findsOneWidget);
        expect(find.text('7250 / 14000'), findsNothing);
      },
    );
  });

  group('PV mis en file hors ligne (registre de dette technique)', () {
    testWidgets(
      'fiche rouverte hors ligne : affiche les PV/l\'XP renvoyés par le '
      'dépôt (file superposée), et l\'ajustement suivant en repart',
      (tester) async {
        // Ce que `SupabaseCharacterRepository.fetchCharacterDetail` renvoie
        // pour une fiche dont 15 PV et 7250 XP sont en file (voir
        // `character_repository_pending_writes_test.dart`).
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          currentHp: 15,
          xp: 7250,
        );
        fakeRepository.updateHpOutcomeToReturn = WriteOutcome.queued;

        await pumpDetail(tester);
        await tester.pumpAndSettle();
        expect(find.text('15 / 30'), findsOneWidget);
        expect(find.text('7250 / 14000'), findsOneWidget);

        await healOneHpFromSheet(tester);

        expect(fakeRepository.lastUpdatedCurrentHp, 16);
        expect(find.text('16 / 30'), findsOneWidget);
      },
    );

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
        expect(find.text('19 / 30'), findsOneWidget);

        fakeRepository.detailToReturn = _baseDetail.copyWith(currentHp: 19);
        fakeRepository.updateHpOutcomeToReturn = WriteOutcome.synced;
        invalidateDetail(tester);
        await tester.pump();
        expect(find.text('19 / 30'), findsOneWidget);
        expect(find.text('18 / 30'), findsNothing);
        await tester.pumpAndSettle();
        expect(find.text('19 / 30'), findsOneWidget);

        fakeRepository.detailToReturn = _baseDetail.copyWith(currentHp: 20);
        await healOneHpFromSheet(tester);

        expect(fakeRepository.lastUpdatedCurrentHp, 20);
        expect(find.text('20 / 30'), findsOneWidget);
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
        expect(find.text('20 / 30'), findsOneWidget);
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

      await tester.tap(find.text('REPOS'));
      await tester.pumpAndSettle();

      expect(find.text('Repos'), findsOneWidget);
      expect(find.text('PV actuels : 18 / 30'), findsOneWidget);
    });

    testWidgets('D187 : un repos refusé car un repos est déjà en attente '
        '(restAlreadyPending) affiche le message dédié, annule l\'affichage '
        'optimiste et ne dit jamais « effectué »', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.applyRestOutcomeToReturn = WriteOutcome.restAlreadyPending;

      await pumpDetail(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('REPOS'));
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
        find.text('30 / 30'),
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

      await tester.tap(find.text('REPOS'));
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
      expect(find.text('30 / 30'), findsOneWidget);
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
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();
      expect(fakeRepository.castSpellCallCount, 1);
      expect(
        find.bySemanticsLabel('Niveau 1 : 1 sur 4 emplacements disponibles'),
        findsNWidgets(2),
      );
      expect(
        find.bySemanticsLabel('Niveau 2 : 0 sur 2 emplacements disponibles'),
        findsNWidgets(2),
      );

      await tester.tap(find.text('PERSO'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REPOS'));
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
        findsNWidgets(2),
      );
      expect(
        find.bySemanticsLabel('Niveau 2 : 2 sur 2 emplacements disponibles'),
        findsNWidgets(2),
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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

      await tester.tap(find.text('REPOS'));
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
      // — son bouton "Lancer" est un `PrimaryButton`, rendu en majuscules.
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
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
    // reste affiché tel quel, avec le même message honnête que PV/XP.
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
          findsNWidgets(2),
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
          findsNWidgets(2),
        );

        invalidateDetail(tester);
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel('Niveau 1 : 2 sur 3 emplacements disponibles'),
          findsNWidgets(2),
        );
      },
    );

    // F18 (campagne « simulation utilisateur » du 09/11/2026) : hors ligne, le
    // compteur d'emplacements doit refléter la consommation en attente, sur
    // les trois surfaces (carte, titre de groupe, pastilles) et pour
    // plusieurs lancers d'affilée.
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
        await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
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

      testWidgets(
        "deux lancers hors ligne d'affilée : 2/2 -> 1/2 -> 0/2 sur la carte, "
        'le titre du groupe et les pastilles, sans retour en arrière',
        (tester) async {
          fakeRepository.castSpellOutcomeToReturn = WriteOutcome.queued;
          fakeRepository.detailToReturn = detailWithSlots(const [
            CharacterSpellSlot(level: 1, total: 2, used: 0),
          ]);
          await openSpellsTab(tester);

          expect(find.text('2/2'), findsOneWidget);

          await castBouclier(tester);
          expect(fakeRepository.lastCastSlotsUsed, 1);
          expect(find.text('1/2'), findsOneWidget);
          expect(
            find.bySemanticsLabel(
              'Niveau 1 : 1 sur 2 emplacements disponibles',
            ),
            findsNWidgets(2),
          );

          await castBouclier(tester);
          expect(
            fakeRepository.lastCastSlotsUsed,
            2,
            reason:
                'Le second lancer part de la valeur affichée (1), pas '
                'de la valeur serveur périmée (0) : pas de double décompte '
                'ni de perte.',
          );
          expect(find.text('0/2'), findsOneWidget);
          expect(
            find.bySemanticsLabel(
              'Niveau 1 : 0 sur 2 emplacements disponibles',
            ),
            findsNWidgets(2),
          );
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
          expect(find.text('1/2'), findsOneWidget);

          // Retour du réseau : le serveur porte désormais la valeur envoyée.
          fakeRepository.detailToReturn = detailWithSlots(const [
            CharacterSpellSlot(level: 1, total: 2, used: 1),
          ]);
          invalidateDetail(tester);
          await tester.pumpAndSettle();

          expect(find.text('1/2'), findsOneWidget);
          expect(find.text('0/2'), findsNothing);

          // Un lancer ultérieur repart bien de la valeur confirmée.
          await castBouclier(tester);
          expect(fakeRepository.lastCastSlotsUsed, 2);
          expect(find.text('0/2'), findsOneWidget);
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
          await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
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
          findsNWidgets(2),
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
      // — son bouton "Lancer" est un `PrimaryButton`, rendu en majuscules.
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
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
    // reste affiché tel quel, avec le même message honnête que PV/XP.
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
        // sera rejoué au retour du réseau.
        expect(find.text('0 / 2 · repos long'), findsOneWidget);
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
        // valeur optimiste jamais confirmée.
        expect(
          find.text('1 / 2 · repos long'),
          findsOneWidget,
          reason:
              "L'état optimiste (0 / 2) ne doit pas rester affiché après "
              "l'échec de l'appel réseau.",
        );
        expect(find.text('0 / 2 · repos long'), findsNothing);
      },
    );
  });

  group('locale anglaise', () {
    // Même rationale que `character_list_screen_test.dart` (chantier
    // "traduction de l'app" Phase B) : vérifie qu'un texte anglais s'affiche
    // réellement, pas seulement que l'écran ne plante pas. Échantillon
    // représentatif (en-tête/tuiles de stats/bandeaux PV-XP/jets de
    // sauvegarde/menu "..."/onglet "Aptitudes"/état d'erreur), pas
    // exhaustif — chaque widget migré a par ailleurs sa propre couverture
    // anglaise dédiée dans son fichier de test quand il en a un.
    testWidgets(
      'en-tête, tuiles de stats, bandeaux PV/XP et jets de sauvegarde en '
      'anglais',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpDetail(tester, locale: const Locale('en'));
        await tester.pumpAndSettle();

        expect(find.text('SHEET'), findsOneWidget);
        expect(find.text('SPD.'), findsOneWidget);
        expect(find.text('AC'), findsOneWidget);
        expect(find.text('INIT.'), findsOneWidget);
        expect(find.text('INSP.'), findsOneWidget);
        expect(find.text('HIT POINTS'), findsOneWidget);
        expect(find.text('EXPERIENCE'), findsOneWidget);
        expect(find.widgetWithText(PrimaryButton, '+ XP'), findsOneWidget);
        expect(find.text('REST'), findsOneWidget);
        expect(find.text('SAVING THROWS'), findsOneWidget);
      },
    );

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
      await tester.tap(find.widgetWithText(PrimaryButton, 'CAST'));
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
