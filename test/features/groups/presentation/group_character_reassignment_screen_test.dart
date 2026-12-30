// Tests de widget de l'écran "CHOISIR UN NOUVEAU PERSONNAGE" (route
// `/groups/:id/reassign-character`) — rattachement d'un nouveau personnage
// par un membre ORPHELIN (voir `GroupMember.isAwaitingCharacter`), voir la
// doc de classe de `GroupCharacterReassignmentScreen`.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/widgets/destructive_button.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/features/characters/domain/inventory_catalog_item.dart';
import 'package:personnages/features/characters/domain/level_up_apply_result.dart';
import 'package:personnages/features/characters/domain/level_up_choice_selection.dart';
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
import 'package:personnages/features/characters/domain/level_up_level_data.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/reward_item_draft.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/combat/presentation/providers/combat_providers.dart';
import 'package:personnages/features/combat/presentation/providers/grimoire_combat_providers.dart';
import 'package:personnages/features/groups/data/group_error_mapper.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/created_group.dart';
import 'package:personnages/features/groups/domain/group_character_reassignment_failure.dart';
import 'package:personnages/features/groups/domain/group_detail.dart';
import 'package:personnages/features/groups/domain/group_note_entry.dart';
import 'package:personnages/features/groups/domain/group_preview.dart';
import 'package:personnages/features/groups/domain/group_summary.dart';
import 'package:personnages/features/groups/domain/group_treasure.dart';
import 'package:personnages/features/groups/domain/group_treasure_item.dart';
import 'package:personnages/features/groups/domain/joined_group.dart';
import 'package:personnages/features/groups/presentation/group_character_reassignment_screen.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../../support/combat_fixtures.dart';
import '../../../support/fake_combat_repository.dart';
import '../../../support/fake_connectivity_checker.dart';
import '../../../support/fake_current_user.dart';
import '../../../support/fake_grimoire_combat_gateway.dart';
import '../../../support/sheet_button_finders.dart';

class _FakeCharacterRepository implements CharacterRepository {
  List<CharacterSummary>? charactersToReturn;
  Object? charactersErrorToThrow;

  @override
  Future<List<CharacterSummary>> fetchCharacters() async {
    if (charactersErrorToThrow != null) throw charactersErrorToThrow!;
    return charactersToReturn ?? const [];
  }

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) =>
      throw UnimplementedError();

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
  }) => throw UnimplementedError();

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
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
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
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> setInventoryItemEquipped({
    required String characterId,
    required String inventoryId,
    required bool equipped,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> equipWeaponToSlot({
    required String characterId,
    required String inventoryId,
    required WeaponSlot slot,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> adjustCurrency({
    required String characterId,
    required CurrencyKind currency,
    required int newAmount,
  }) => throw UnimplementedError();

  @override
  Future<WriteOutcome> addInventoryItem({
    required String characterId,
    required int itemId,
    required int quantity,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() =>
      throw UnimplementedError();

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
}

class _FakeGroupRepository implements GroupRepository {
  @override
  Future<List<String>> fetchGroupIdsForCharacter(String characterId) async =>
      const [];

  Object? setGroupCharacterError;
  Completer<void>? setGroupCharacterCompleter;
  String? lastSetGroupId;
  String? lastSetCharacterId;
  int setGroupCharacterCallCount = 0;

  bool leaveGroupCalled = false;
  Object? leaveGroupError;

  @override
  Future<void> setGroupCharacter({
    required String groupId,
    required String characterId,
  }) async {
    setGroupCharacterCallCount++;
    lastSetGroupId = groupId;
    lastSetCharacterId = characterId;
    if (setGroupCharacterCompleter != null) {
      return setGroupCharacterCompleter!.future;
    }
    if (setGroupCharacterError != null) throw setGroupCharacterError!;
  }

  @override
  Future<void> leaveGroup(String groupId) async {
    leaveGroupCalled = true;
    if (leaveGroupError != null) throw leaveGroupError!;
  }

  @override
  Future<List<GroupSummary>> fetchMyGroups() => throw UnimplementedError();

  @override
  Future<Map<String, int>> fetchGroupMemberCounts() =>
      throw UnimplementedError();

  @override
  Future<CreatedGroup> createGroup({
    required String name,
    String? characterId,
  }) => throw UnimplementedError();

  @override
  Future<GroupPreview> previewGroupInvite(String code) =>
      throw UnimplementedError();

  @override
  Future<JoinedGroup> joinGroup({required String code, String? characterId}) =>
      throw UnimplementedError();

  @override
  Future<GroupDetail> fetchGroupDetail(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> renameGroup({required String groupId, required String name}) =>
      throw UnimplementedError();

  @override
  Future<String> regenerateInviteCode(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> dissolveGroup(String groupId) => throw UnimplementedError();

  @override
  Future<void> becomeGroupGameMaster(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> removeMember({
    required String groupId,
    required String userId,
  }) => throw UnimplementedError();

  @override
  Future<GroupTreasure> fetchGroupTreasure(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> addTreasureItems({
    required String groupId,
    required List<GroupTreasureItem> items,
  }) => throw UnimplementedError();

  @override
  Future<void> updateTreasureItem({
    required String groupId,
    required GroupTreasureItem expected,
    required GroupTreasureItem updated,
  }) => throw UnimplementedError();

  @override
  Future<void> removeTreasureItem({
    required String groupId,
    required GroupTreasureItem expected,
  }) => throw UnimplementedError();

  @override
  Future<void> setTreasureCurrency({
    required String groupId,
    required Map<CurrencyKind, int> expected,
    required Map<CurrencyKind, int> newTotals,
  }) => throw UnimplementedError();

  @override
  Future<CharacterInventoryItem> fetchTreasureItemDetails(
    GroupTreasureItem item,
  ) => throw UnimplementedError();

  @override
  Future<bool> claimTreasureCurrency({
    required String groupId,
    required String characterId,
    required CurrencyKind currency,
    required int amount,
  }) => throw UnimplementedError();

  @override
  Future<void> claimTreasureItem({
    required String groupId,
    required String characterId,
    required GroupTreasureItem item,
    required int quantity,
  }) => throw UnimplementedError();

  @override
  GroupRealtimeSubscription subscribeToMemberUpdates({
    required String groupId,
    required List<String> characterIds,
    required bool Function(String membershipId) isKnownMembershipId,
    required void Function() onChanged,
  }) => throw UnimplementedError();

  @override
  Future<List<GroupNoteEntry>> fetchGroupNoteEntries(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> addGroupNoteEntry({
    required String groupId,
    String? title,
    required String body,
  }) => throw UnimplementedError();

  @override
  Future<void> updateGroupNoteEntry({
    required String entryId,
    String? title,
    required String body,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteGroupNoteEntry(String entryId) =>
      throw UnimplementedError();

  @override
  Future<void> reorderGroupNoteEntry({
    required String entryId,
    required int newSortOrder,
  }) => throw UnimplementedError();
}

GoRouter _buildTestRouter() {
  return GoRouter(
    initialLocation: '/groups/group-1/reassign-character',
    routes: [
      GoRoute(
        // `/` (nouvel écran racine "Groupes"), pas `/groups` : depuis
        // l'inversion accueil Groupes/Personnages (ticket Project #7 du
        // 08/12/2026), `GroupCharacterReassignmentScreen._goBack` navigue
        // vers `context.go('/')` — voir `core/router/app_router.dart`.
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Écran Groupes'))),
      ),
      GoRoute(
        path: '/groups/:id/reassign-character',
        builder: (context, state) => GroupCharacterReassignmentScreen(
          groupId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/groups/:id',
        builder: (context, state) => Scaffold(
          body: Center(
            child: Text('Écran Groupe ${state.pathParameters['id']}'),
          ),
        ),
      ),
      GoRoute(
        path: '/characters/new/edition',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text("Assistant de création"))),
      ),
      GoRoute(
        path: '/characters/new',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text("Assistant de création"))),
      ),
    ],
  );
}

Widget _buildTestWidget({
  required _FakeCharacterRepository characterRepository,
  required _FakeGroupRepository groupRepository,
  List<Override> extraOverrides = const [],
}) {
  return ProviderScope(
    overrides: [
      characterRepositoryProvider.overrideWithValue(characterRepository),
      groupRepositoryProvider.overrideWithValue(groupRepository),
      ...extraOverrides,
    ],
    child: MaterialApp.router(
      routerConfig: _buildTestRouter(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
    ),
  );
}

const _sylvi = CharacterSummary(id: 'char-sylvi', name: 'Sylvi', level: 3);
const _bob = CharacterSummary(id: 'char-bob', name: 'Bob', level: 1);

void main() {
  late _FakeCharacterRepository fakeCharacterRepository;
  late _FakeGroupRepository fakeGroupRepository;

  setUp(() {
    fakeCharacterRepository = _FakeCharacterRepository();
    fakeGroupRepository = _FakeGroupRepository();
  });

  Widget buildWidget() => _buildTestWidget(
    characterRepository: fakeCharacterRepository,
    groupRepository: fakeGroupRepository,
  );

  testWidgets('affiche le titre et le texte d\'intro', (tester) async {
    fakeCharacterRepository.charactersToReturn = const [];

    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    expect(find.text('CHOISIR UN NOUVEAU PERSONNAGE'), findsOneWidget);
    expect(
      find.textContaining('Ton précédent personnage a été supprimé'),
      findsOneWidget,
    );
  });

  testWidgets(
    '"Confirmer" désactivé tant qu\'aucun personnage n\'est sélectionné, '
    'puis activé après sélection',
    (tester) async {
      fakeCharacterRepository.charactersToReturn = const [_sylvi, _bob];

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      PrimaryButton confirmButton() =>
          tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(confirmButton().onPressed, isNull);

      await tester.tap(find.text('Sylvi'));
      await tester.pumpAndSettle();

      expect(confirmButton().onPressed, isNotNull);
    },
  );

  testWidgets(
    'confirmer appelle setGroupCharacter puis navigue vers l\'écran Groupe',
    (tester) async {
      fakeCharacterRepository.charactersToReturn = const [_sylvi, _bob];

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bob'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      expect(fakeGroupRepository.setGroupCharacterCallCount, 1);
      expect(fakeGroupRepository.lastSetGroupId, 'group-1');
      expect(fakeGroupRepository.lastSetCharacterId, 'char-bob');
      expect(find.text('Écran Groupe group-1'), findsOneWidget);
    },
  );

  testWidgets('overlay de sauvegarde affiché pendant l\'appel réseau', (
    tester,
  ) async {
    fakeCharacterRepository.charactersToReturn = const [_sylvi];
    final completer = Completer<void>();
    fakeGroupRepository.setGroupCharacterCompleter = completer;

    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sylvi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRMER'));
    await tester.pump();

    expect(find.text('Mise à jour du groupe...'), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();
  });

  group('erreurs de setGroupCharacter', () {
    testWidgets('character_not_owned -> bandeau dédié', (tester) async {
      fakeCharacterRepository.charactersToReturn = const [_sylvi];
      fakeGroupRepository.setGroupCharacterError =
          const GroupCharacterReassignmentFailure(
            GroupCharacterReassignmentFailureKind.characterNotOwned,
          );

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sylvi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      expect(find.textContaining("ne t'appartient pas"), findsOneWidget);
      // Reste sur l'écran, n'a pas navigué.
      expect(find.text('CHOISIR UN NOUVEAU PERSONNAGE'), findsOneWidget);
    });

    testWidgets('already_in_group -> bandeau dédié', (tester) async {
      fakeCharacterRepository.charactersToReturn = const [_sylvi];
      fakeGroupRepository.setGroupCharacterError =
          const GroupCharacterReassignmentFailure(
            GroupCharacterReassignmentFailureKind.alreadyInGroup,
          );

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sylvi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      expect(find.textContaining('déjà membre de ce groupe'), findsOneWidget);
    });

    testWidgets(
      'erreur générique (exception inattendue) -> message générique',
      (tester) async {
        fakeCharacterRepository.charactersToReturn = const [_sylvi];
        fakeGroupRepository.setGroupCharacterError = Exception('boom');

        await tester.pumpWidget(buildWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sylvi'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONFIRMER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Impossible de mettre à jour le groupe. Réessayez.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('not_member -> bandeau dédié', (tester) async {
      fakeCharacterRepository.charactersToReturn = const [_sylvi];
      fakeGroupRepository.setGroupCharacterError =
          const GroupCharacterReassignmentFailure(
            GroupCharacterReassignmentFailureKind.notMember,
          );

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sylvi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      expect(find.textContaining("Tu n'es plus membre"), findsOneWidget);
    });

    testWidgets('not_eligible -> bandeau dédié', (tester) async {
      fakeCharacterRepository.charactersToReturn = const [_sylvi];
      fakeGroupRepository.setGroupCharacterError =
          const GroupCharacterReassignmentFailure(
            GroupCharacterReassignmentFailureKind.notEligible,
          );

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sylvi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();

      expect(find.text('Cette action ne te concerne plus.'), findsOneWidget);
    });
  });

  group('état vide (aucun personnage)', () {
    testWidgets(
      'affiche la note dédiée et les deux actions "Créer un personnage"/'
      '"Quitter le groupe"',
      (tester) async {
        fakeCharacterRepository.charactersToReturn = const [];

        await tester.pumpWidget(buildWidget());
        await tester.pumpAndSettle();

        expect(
          find.text("Tu n'as pas encore de personnage à rattacher."),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(SecondaryButton, 'CRÉER UN PERSONNAGE'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(DestructiveButton, 'Quitter le groupe'),
          findsOneWidget,
        );
      },
    );

    testWidgets('"Créer un personnage" pousse l\'assistant de création', (
      tester,
    ) async {
      fakeCharacterRepository.charactersToReturn = const [];

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('CRÉER UN PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(find.text('Assistant de création'), findsOneWidget);
    });

    testWidgets(
      'retour depuis l\'assistant de création rafraîchit charactersProvider '
      '-- le personnage tout juste créé apparaît sans action supplémentaire',
      (tester) async {
        fakeCharacterRepository.charactersToReturn = const [];

        await tester.pumpWidget(buildWidget());
        await tester.pumpAndSettle();

        expect(find.text('Sylvi'), findsNothing);

        await tester.tap(find.text('CRÉER UN PERSONNAGE'));
        await tester.pumpAndSettle();
        expect(find.text('Assistant de création'), findsOneWidget);

        // Simule le retour de l'assistant (pousse via context.push) avec un
        // nouveau personnage deja cree cote depot -- le stub de route n'a
        // pas d'AppBar/back button, on ferme donc directement via le
        // Navigator plutot que tester.pageBack().
        fakeCharacterRepository.charactersToReturn = const [_sylvi];
        Navigator.of(tester.element(find.text('Assistant de création'))).pop();
        await tester.pumpAndSettle();

        expect(find.text('CHOISIR UN NOUVEAU PERSONNAGE'), findsOneWidget);
        expect(find.text('Sylvi'), findsOneWidget);
      },
    );

    testWidgets('"Quitter le groupe" : confirmation puis leaveGroup', (
      tester,
    ) async {
      fakeCharacterRepository.charactersToReturn = const [];

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quitter le groupe'));
      await tester.pumpAndSettle();

      // Dialogue de confirmation.
      expect(find.text('Quitter ce groupe ?'), findsOneWidget);
      await tester.tap(destructiveSheetButton('QUITTER'));
      await tester.pumpAndSettle();

      expect(fakeGroupRepository.leaveGroupCalled, isTrue);
      expect(find.text('Écran Groupes'), findsOneWidget);
    });
  });

  group('garde du propriétaire pendant un combat actif', () {
    GroupDetail detail({required bool owner}) => GroupDetail(
      id: 'group-1',
      name: 'Les Lames',
      ownerId: 'user-1',
      inviteCode: 'ABC',
      currentUserId: owner ? 'user-1' : 'user-2',
      members: const [],
    );

    Widget build({
      required bool owner,
      required bool combatActive,
      FakeCombatRepository? combatRepository,
    }) {
      final combatRepo = combatRepository ?? FakeCombatRepository();
      if (combatActive) combatRepo.snapshot = fakeSnapshot();
      return _buildTestWidget(
        characterRepository: fakeCharacterRepository,
        groupRepository: fakeGroupRepository,
        extraOverrides: [
          currentUserFromTestOverride,
          combatRepositoryProvider.overrideWithValue(combatRepo),
          grimoireCombatGatewayProvider.overrideWithValue(
            FakeGrimoireCombatGateway(),
          ),
          connectivityCheckerProvider.overrideWithValue(
            FakeConnectivityChecker(),
          ),
          groupDetailProvider('group-1')
              .overrideWith((ref) async => detail(owner: owner)),
        ],
      );
    }

    testWidgets('propriétaire + combat actif : départ bloqué avec message', (
      tester,
    ) async {
      fakeCharacterRepository.charactersToReturn = const [];
      await tester.pumpWidget(build(owner: true, combatActive: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter le groupe'));
      await tester.pumpAndSettle();
      expect(find.text('Quitter ce groupe ?'), findsNothing);
      expect(
        find.text(
          "Tu ne peux pas quitter le groupe pendant un combat en cours. "
          "Termine d'abord le combat.",
        ),
        findsOneWidget,
      );
      expect(fakeGroupRepository.leaveGroupCalled, isFalse);
    });

    testWidgets('double appui : un seul dialogue de confirmation', (
      tester,
    ) async {
      fakeCharacterRepository.charactersToReturn = const [];
      final gate = Completer<GroupDetail>();
      await tester.pumpWidget(
        _buildTestWidget(
          characterRepository: fakeCharacterRepository,
          groupRepository: fakeGroupRepository,
          extraOverrides: [
            currentUserFromTestOverride,
            combatRepositoryProvider.overrideWithValue(FakeCombatRepository()),
            grimoireCombatGatewayProvider.overrideWithValue(
              FakeGrimoireCombatGateway(),
            ),
            connectivityCheckerProvider.overrideWithValue(
              FakeConnectivityChecker(),
            ),
            groupDetailProvider('group-1').overrideWith((ref) => gate.future),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter le groupe'));
      await tester.pump();
      await tester.tap(find.text('Quitter le groupe'));
      await tester.pump();
      gate.complete(detail(owner: false));
      await tester.pumpAndSettle();
      expect(find.text('Quitter ce groupe ?'), findsOneWidget);
    });

    testWidgets('propriétaire sans combat : confirmation habituelle', (
      tester,
    ) async {
      fakeCharacterRepository.charactersToReturn = const [];
      await tester.pumpWidget(build(owner: true, combatActive: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter le groupe'));
      await tester.pumpAndSettle();
      expect(find.text('Quitter ce groupe ?'), findsOneWidget);
    });

    testWidgets('membre non propriétaire + combat actif : peut quitter', (
      tester,
    ) async {
      fakeCharacterRepository.charactersToReturn = const [];
      await tester.pumpWidget(build(owner: false, combatActive: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter le groupe'));
      await tester.pumpAndSettle();
      expect(find.text('Quitter ce groupe ?'), findsOneWidget);
    });

    // D224 : le serveur est l'autorité (trigger DeepCore, `combat_active`).
    testWidgets('propriétaire, refus serveur combat_active (état local '
        'périmé) : même message clair, pas de navigation', (tester) async {
      fakeCharacterRepository.charactersToReturn = const [];
      fakeGroupRepository.leaveGroupError = mapGroupError(
        const PostgrestException(message: 'combat_active', code: 'P0001'),
      );
      final combatRepository = FakeCombatRepository();
      await tester.pumpWidget(
        build(
          owner: true,
          combatActive: false,
          combatRepository: combatRepository,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter le groupe'));
      await tester.pumpAndSettle();
      // Garde cliente passée (aucun combat connu) : nombre de relectures
      // avant le refus serveur.
      final fetchesBefore = combatRepository.fetchCount;
      await tester.tap(destructiveSheetButton('QUITTER'));
      await tester.pumpAndSettle();

      // Le refus relance la lecture du combat (état local périmé).
      expect(combatRepository.fetchCount, greaterThan(fetchesBefore));

      expect(fakeGroupRepository.leaveGroupCalled, isTrue);
      expect(
        find.text(
          "Tu ne peux pas quitter le groupe pendant un combat en cours. "
          "Termine d'abord le combat.",
        ),
        findsOneWidget,
      );
      expect(find.text('Écran Groupes'), findsNothing);
    });
  });

  group('état d\'erreur de charactersProvider', () {
    testWidgets('affiche un message avec un bouton Réessayer', (tester) async {
      fakeCharacterRepository.charactersErrorToThrow = const CharacterFailure(
        'Erreur réseau.',
      );

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('Erreur réseau.'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });
}
