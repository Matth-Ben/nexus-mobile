// Test de non-régression (revue QA/code) : `CharacterRepository.castSpell`/
// `useClassFeature` écrivent une valeur *absolue* (`slots_used`/
// `uses_remaining`), pas un incrément atomique côté serveur — sans verrou,
// deux taps rapprochés sur la même action (avant résolution réseau du
// premier) pouvaient résoudre dans le désordre et laisser l'un écraser
// silencieusement l'autre, perdant une consommation d'emplacement de sort ou
// d'usage d'aptitude sans aucune erreur visible. CORRIGÉ dans
// `character_detail_screen.dart` (verrous [_isCastingSpell]/[_isUsingFeature],
// même mécanique que [_isApplyingRest] pour le repos) : ce fichier prouve
// qu'un second tap pendant que le premier est encore en vol ne déclenche
// aucun second appel réseau.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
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
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';

class FakeRepository implements CharacterRepository {
  final Completer<void> castSpellGate = Completer<void>();
  final Completer<void> useFeatureGate = Completer<void>();

  int castSpellCallCount = 0;
  int useClassFeatureCallCount = 0;
  int? lastCastSlotsUsed;
  int? lastUsedFeatureRemaining;

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async =>
      detail;

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) async {
    castSpellCallCount++;
    await castSpellGate.future;
    lastCastSlotsUsed = slotsUsed;
    return WriteOutcome.synced;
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
    await useFeatureGate.future;
    lastUsedFeatureRemaining = usesRemaining;
    return WriteOutcome.synced;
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
}

const detail = CharacterDetail(
  id: '1',
  name: 'Test',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Magicien',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 18,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {},
  spells: [
    CharacterSpellEntry(
      id: 1,
      name: 'Bouclier',
      level: 1,
      school: 'Abjuration',
      // 'préparé' : ce test porte sur le verrou anti-double-tap du flux de
      // lancer, qui exige désormais `SpellStatusFormatter.canCast`.
      status: SpellStatus.prepared,
    ),
  ],
  spellSlots: [CharacterSpellSlot(level: 1, total: 3, used: 0)],
  classFeatures: [
    CharacterClassFeature(
      id: 7,
      name: 'Rage',
      level: 1,
      usesMax: 2,
      usesRemaining: 2,
      restType: 'repos_long',
    ),
  ],
);

Future<FakeRepository> pumpDetail(WidgetTester tester) async {
  final repository = FakeRepository();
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

void main() {
  testWidgets(
    'un second tap sur le même sort pendant que le premier lancer est '
    'encore en vol ne déclenche aucun second appel réseau (CORRIGÉ)',
    (tester) async {
      final repository = await pumpDetail(tester);

      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bouclier'));
      // Le tap sur la ligne de sort ouvre directement le panneau "Infos"
      // (plus de sheet intermédiaire "Infos"/"Lancer") : "Lancer" y est un
      // `PrimaryButton`, rendu en majuscules.
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      // `pumpAndSettle()` ici ne dépend pas de la résolution de
      // `castSpellGate` (jamais tiré par une animation) : elle règle la
      // fermeture du panneau, laissant le temps au verrou de se poser côté
      // écran pendant que l'appel réseau reste en vol en arrière-plan.
      await tester.pumpAndSettle();

      expect(repository.castSpellCallCount, 1);

      // Le tap sur la ligne de sort (verrouillée) ouvre toujours le panneau
      // "Infos", mais en lecture seule (`readOnly`, voir
      // `spell_info_panel.dart`) : aucun bouton "Lancer" n'y est rendu tant
      // que l'appel reste en vol, donc aucun second appel réseau possible
      // depuis ce panneau (risque d'écrasement silencieux, écriture à
      // valeur absolue).
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();

      expect(find.text('BOUCLIER'), findsOneWidget);
      expect(find.widgetWithText(PrimaryButton, 'LANCER'), findsNothing);
      expect(
        repository.castSpellCallCount,
        1,
        reason:
            'Un second tap pendant que le premier est en vol ne doit '
            'jamais déclencher un second appel réseau (risque '
            'd\'écrasement silencieux, écriture à valeur absolue).',
      );

      // Referme ce panneau en lecture seule avant de laisser le premier
      // appel se résoudre (sans quoi "BOUCLIER" resterait affiché deux fois
      // selon le chemin pris plus bas).
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      repository.castSpellGate.complete();
      await tester.pumpAndSettle();

      expect(repository.castSpellCallCount, 1);
      expect(repository.lastCastSlotsUsed, 1);
    },
  );

  testWidgets(
    'un second tap sur la même aptitude pendant que la première utilisation '
    'est encore en vol ne déclenche aucun second appel réseau (CORRIGÉ)',
    (tester) async {
      final repository = await pumpDetail(tester);

      await tester.tap(find.text('APT.'));
      await tester.pumpAndSettle();
      // Segment "Aptitudes" du `SegmentedToggle` en tête de cet onglet
      // (ticket Project #7 #371, "Fiche V3") : "Compétences" est sélectionné
      // par défaut, les aptitudes de classe (dont "Rage") vivent désormais
      // dans "Aptitudes". `widgetWithText(InkWell, ...)` : le titre
      // `WoodBackHeader` de cet onglet est LUI AUSSI littéralement
      // "APTITUDES" (`characterDetailTabSkillsTitle`), `find.text` seul y
      // serait ambigu — seul le segment lui-même est enrobé d'un `InkWell`.
      await tester.tap(find.widgetWithText(InkWell, 'APTITUDES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();

      expect(repository.useClassFeatureCallCount, 1);

      // Le tap ouvre toujours le panneau de description (lecture), mais son
      // bouton "Utiliser" reste désactivé tant que l'appel est en vol.
      await tester.tap(find.text('Rage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();

      expect(
        repository.useClassFeatureCallCount,
        1,
        reason:
            'Un second tap pendant que le premier est en vol ne doit '
            'jamais déclencher un second appel réseau.',
      );
      repository.useFeatureGate.complete();
      await tester.pumpAndSettle();

      expect(repository.useClassFeatureCallCount, 1);
      expect(repository.lastUsedFeatureRemaining, 1);
    },
  );
}
