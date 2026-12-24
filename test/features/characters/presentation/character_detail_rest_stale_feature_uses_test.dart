// Test de non-régression (revue QA — trouvé par un test de mutation) : même
// classe de course que `character_detail_rest_stale_spell_slot_test.dart`
// (voir sa documentation de tête pour le rationale détaillé), appliquée à
// `character_feature_uses.uses_remaining` — une utilisation d'aptitude
// restée en vol au moment d'un repos peut voir son écriture (déjà résolue
// avec une valeur devenue obsolète) écraser silencieusement le résultat du
// repos une fois celui-ci déjà appliqué en base.
//
// Utilise volontairement un REPOS COURT (pas long) : `character_feature_uses`
// est réinitialisée par les deux types de repos
// (`CharacterRepository.applyRest`/`_resetFeatureUses`), contrairement aux PV
// et aux emplacements de sorts (repos long seulement) — avant correctif,
// [_restGeneration] n'avançait que pour un repos long, laissant passer cette
// course précise pour un repos court. CORRIGÉ dans `character_detail_screen
// .dart` ([_restGeneration] avancé pour tout repos + [_reassertFeatureUsesState]).

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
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
  CharacterDetail current = detail;
  final Completer<void> useFeatureGate = Completer<void>();

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async =>
      current;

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
    await useFeatureGate.future;
    current = current.copyWith(
      classFeatures: [
        CharacterClassFeature(
          id: classFeatureId,
          name: 'Rage',
          level: 1,
          usesMax: 2,
          usesRemaining: usesRemaining,
          restType: 'repos_court',
        ),
      ],
    );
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
  }) async {
    // `_resetFeatureUses` (dépôt réel) réinitialise les aptitudes dont le
    // `rest_type` correspond, pour un repos COURT comme pour un repos long —
    // reproduit ici pour le seul champ pertinent à ce test.
    current = current.copyWith(
      classFeatures: [
        const CharacterClassFeature(
          id: 7,
          name: 'Rage',
          level: 1,
          usesMax: 2,
          usesRemaining: 2,
          restType: 'repos_court',
        ),
      ],
    );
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

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) => throw UnimplementedError();
}

const detail = CharacterDetail(
  id: '1',
  name: 'Test',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 10,
      className: 'Barbare',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 30,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {},
  classFeatures: [
    CharacterClassFeature(
      id: 7,
      name: 'Rage',
      level: 1,
      usesMax: 2,
      usesRemaining: 1,
      restType: 'repos_court',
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
    'une utilisation d\'aptitude restée en vol au moment d\'un repos court '
    'ne doit plus écraser le résultat du repos une fois qu\'elle résout '
    '(CORRIGÉ)',
    (tester) async {
      final repository = await pumpDetail(tester);

      // Utilise "Rage" (1 restant) : appel réseau gaté, reste en vol.
      await tester.tap(find.text('APT.'));
      await tester.pumpAndSettle();
      // Segment "Aptitudes" du `SegmentedToggle` en tête de cet onglet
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

      // Un repos court démarre et résout pendant que l'utilisation
      // précédente est toujours en vol. Bouton "Repos" unique du bandeau PV :
      // ouvre RestSheet, puis bascule vers le segment "Repos court".
      await tester.tap(find.text('PERSO'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(repository.current.classFeatures.single.usesRemaining, 2);

      // L'utilisation restée en vol résout enfin (avec la valeur pré-repos,
      // désormais obsolète : 0).
      repository.useFeatureGate.complete();
      await tester.pumpAndSettle();

      expect(
        repository.current.classFeatures.single.usesRemaining,
        2,
        reason:
            "L'utilisation restée en vol ne doit plus écraser le repos "
            'court : uses_remaining = '
            '${repository.current.classFeatures.single.usesRemaining} en '
            'base au lieu de 2.',
      );
    },
  );
}
