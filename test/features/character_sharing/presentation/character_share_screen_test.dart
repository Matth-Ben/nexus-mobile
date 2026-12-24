// Tests de widget de l'écran "Partager le personnage" (gérer le lien).
//
// Deux dépôts de test injectés via `overrideWithValue` — même principe que
// `character_detail_screen_test.dart` : `_FakeCharacterRepository` pour
// `characterDetailProvider` (l'écran lit `detail.shareToken` depuis lui),
// `_FakeCharacterSharingRepository` pour `characterSharingRepositoryProvider`
// (les 3 opérations d'écriture du partage).

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/features/character_sharing/data/character_sharing_repository.dart';
import 'package:personnages/features/character_sharing/presentation/character_share_screen.dart';
import 'package:personnages/features/character_sharing/presentation/providers/character_sharing_providers.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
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
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/reward_item_draft.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../core/widgets/display_scale_helpers.dart';

class _FakeCharacterRepository implements CharacterRepository {
  CharacterDetail? detailToReturn;

  /// Si non `null`, [fetchCharacterDetail] attend ce `Completer` (réseau
  /// lent) au lieu de répondre tout de suite.
  Completer<CharacterDetail>? detailCompleter;

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    final completer = detailCompleter;
    if (completer != null) return completer.future;
    return detailToReturn ?? _baseDetail;
  }

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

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
  }) => throw UnimplementedError();

  @override
  Future<List<LevelUpInvocationOption>> fetchAvailableInvocations({
    required String characterId,
  }) => throw UnimplementedError();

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

class _FakeCharacterSharingRepository implements CharacterSharingRepository {
  @override
  Future<CharacterDetail?> fetchGroupMemberCharacter({
    required String groupId,
    required String characterId,
  }) async => null;
  String? tokenToReturn;
  Object? regenerateErrorToThrow;
  Object? disableErrorToThrow;
  int regenerateCallCount = 0;
  int disableCallCount = 0;

  @override
  Future<String> regenerateShareToken(String characterId) async {
    regenerateCallCount++;
    if (regenerateErrorToThrow != null) throw regenerateErrorToThrow!;
    return tokenToReturn ?? 'new-token-abc';
  }

  @override
  Future<void> disableShareToken(String characterId) async {
    disableCallCount++;
    if (disableErrorToThrow != null) throw disableErrorToThrow!;
  }

  @override
  Future<CharacterDetail?> fetchSharedCharacter(String token) =>
      throw UnimplementedError();
}

const _baseDetail = CharacterDetail(
  id: 'char-1',
  name: 'Halltesse Ambrelune',
  raceName: 'Elfe',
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
  abilityScores: {},
);

void main() {
  late _FakeCharacterRepository fakeCharacterRepository;
  late _FakeCharacterSharingRepository fakeSharingRepository;

  setUp(() {
    fakeCharacterRepository = _FakeCharacterRepository();
    fakeSharingRepository = _FakeCharacterSharingRepository();
  });

  Widget buildTestWidget({
    ThemeData? theme,
    Locale locale = const Locale('fr'),
  }) {
    return ProviderScope(
      overrides: [
        characterRepositoryProvider.overrideWithValue(fakeCharacterRepository),
        characterSharingRepositoryProvider.overrideWithValue(
          fakeSharingRepository,
        ),
      ],
      child: MaterialApp.router(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        routerConfig: GoRouter(
          initialLocation: '/characters/char-1/share',
          routes: [
            GoRoute(
              path: '/characters/:id/share',
              builder: (context, state) => CharacterShareScreen(
                characterId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Surface de test agrandie : "Désactiver le partage"/le dialogue de
  // confirmation sont autrement hors du viewport 800×600 par défaut — même
  // ajustement que `character_detail_screen_test.dart`.
  Future<void> pumpShareScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestWidget());
  }

  testWidgets(
    'partage inactif (shareToken null) : affiche "Activer le partage", pas '
    'de lien ni de zone dangereuse',
    (tester) async {
      fakeCharacterRepository.detailToReturn = _baseDetail;

      await pumpShareScreen(tester);
      await tester.pumpAndSettle();

      expect(find.text('ACTIVER LE PARTAGE'), findsOneWidget);
      expect(find.text('Partage actif'), findsNothing);
      expect(find.text('ZONE DANGEREUSE'), findsNothing);
    },
  );

  testWidgets(
    'tap "Activer le partage" appelle regenerateShareToken puis affiche le '
    'lien une fois la fiche rafraîchie',
    (tester) async {
      fakeCharacterRepository.detailToReturn = _baseDetail;
      fakeSharingRepository.tokenToReturn = 'tok-xyz';

      await pumpShareScreen(tester);
      await tester.pumpAndSettle();

      // Préparé avant le tap : `_regenerate` invalide `characterDetailProvider`
      // juste après le succès de la régénération, ce qui déclenche
      // immédiatement une nouvelle lecture de ce dépôt — la valeur doit donc
      // déjà refléter le partage actif à ce moment-là, pas après coup.
      fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
        shareToken: 'tok-xyz',
      );

      await tester.tap(find.text('ACTIVER LE PARTAGE'));
      await tester.pumpAndSettle();

      expect(fakeSharingRepository.regenerateCallCount, 1);
      expect(find.text('Partage actif'), findsOneWidget);
      expect(find.textContaining('nexus-jdr.app/p/tok-xyz'), findsOneWidget);
      // F23 : première activation, pas une régénération.
      expect(find.text('Partage activé.'), findsOneWidget);
      expect(find.text('Lien de partage régénéré.'), findsNothing);
    },
  );

  testWidgets('tap "Régénérer le lien" sur un partage déjà actif : message '
      '« Lien de partage régénéré. »', (tester) async {
    fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
      shareToken: 'existing-token',
    );

    await pumpShareScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Régénérer le lien'));
    await tester.pumpAndSettle();

    expect(fakeSharingRepository.regenerateCallCount, 1);
    expect(find.text('Lien de partage régénéré.'), findsOneWidget);
    expect(find.text('Partage activé.'), findsNothing);
  });

  testWidgets("activation : le bouton n'est pas réactivable tant que la fiche "
      "rafraîchie n'est pas arrivée (pas de second tap sur un état périmé)", (
    tester,
  ) async {
    fakeCharacterRepository.detailToReturn = _baseDetail;
    await pumpShareScreen(tester);
    await tester.pumpAndSettle();

    // Réseau lent pour le refetch qui suit l'activation.
    final completer = Completer<CharacterDetail>();
    fakeCharacterRepository.detailCompleter = completer;

    await tester.tap(find.text('ACTIVER LE PARTAGE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeSharingRepository.regenerateCallCount, 1);
    // Fiche périmée encore affichée, mais le bouton reste en chargement
    // (libellé remplacé par l'indicateur) : aucun second tap possible.
    expect(find.text('ACTIVER LE PARTAGE'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Partage activé.'), findsNothing);

    completer.complete(_baseDetail.copyWith(shareToken: 'tok-xyz'));
    await tester.pumpAndSettle();

    expect(find.text('Partage actif'), findsOneWidget);
    expect(find.text('Partage activé.'), findsOneWidget);
  });

  testWidgets('partage actif : affiche le lien, "Régénérer le lien" et la zone '
      'dangereuse avec "Désactiver le partage"', (tester) async {
    fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
      shareToken: 'existing-token',
    );

    await pumpShareScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('Partage actif'), findsOneWidget);
    expect(
      find.textContaining('nexus-jdr.app/p/existing-token'),
      findsOneWidget,
    );
    expect(find.text('Régénérer le lien'), findsOneWidget);
    expect(find.text('ZONE DANGEREUSE'), findsOneWidget);
    expect(find.text('Désactiver le partage'), findsOneWidget);
  });

  // Garde V2-8 : plus aucune chaîne française en dur dans l'écran. En
  // anglais, aucun des mots-clés français ne doit rester à l'écran, ni sur
  // l'état actif ni dans le dialogue de confirmation.
  testWidgets('locale anglaise : aucun libellé français résiduel (actif + '
      'dialogue)', (tester) async {
    fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
      shareToken: 'existing-token',
    );
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestWidget(locale: const Locale('en')));
    await tester.pumpAndSettle();

    const frenchFragments = [
      'PARTAGER',
      'Partage',
      'partage',
      'Génère',
      'Régénérer',
      'DANGEREUSE',
      'Désactiver',
      'Quiconque',
      'Copier',
      'lien',
      'LIEN',
    ];
    void expectNoFrench() {
      for (final fragment in frenchFragments) {
        expect(
          find.textContaining(fragment),
          findsNothing,
          reason: 'fragment français "$fragment" encore affiché',
        );
      }
    }

    expect(find.text('SHARE CHARACTER'), findsOneWidget);
    expect(find.text('Turn off sharing'), findsOneWidget);
    expectNoFrench();

    await tester.tap(find.text('Turn off sharing'));
    await tester.pumpAndSettle();
    expect(find.text('Turn off sharing?'), findsOneWidget);
    expectNoFrench();
  });

  testWidgets(
    'tap "Désactiver le partage" ouvre une confirmation ; confirmer appelle '
    'disableShareToken',
    (tester) async {
      fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
        shareToken: 'existing-token',
      );

      await pumpShareScreen(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Désactiver le partage'));
      await tester.pumpAndSettle();

      expect(find.text('Désactiver le partage ?'), findsOneWidget);
      expect(fakeSharingRepository.disableCallCount, 0);

      await tester.tap(find.text('Désactiver'));
      await tester.pumpAndSettle();

      expect(fakeSharingRepository.disableCallCount, 1);
    },
  );

  testWidgets(
    'annuler la confirmation de désactivation n\'appelle pas disableShareToken',
    (tester) async {
      fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
        shareToken: 'existing-token',
      );

      await pumpShareScreen(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Désactiver le partage'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();

      expect(fakeSharingRepository.disableCallCount, 0);
      // Toujours affiché : la sheet n'a pas désactivé le partage.
      expect(find.text('Partage actif'), findsOneWidget);
    },
  );

  testWidgets(
    'échec de régénération affiche le message d\'erreur en SnackBar',
    (tester) async {
      fakeCharacterRepository.detailToReturn = _baseDetail;
      fakeSharingRepository.regenerateErrorToThrow = const CharacterFailure(
        'Ce personnage est introuvable ou ne vous appartient plus.',
      );

      await pumpShareScreen(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('ACTIVER LE PARTAGE'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ce personnage est introuvable ou ne vous appartient plus.'),
        findsOneWidget,
      );
    },
  );

  // Plafond de la police pixel (D192, PR 2) : x2,0 et x3,0 sur 320/360 dp,
  // sans débordement, mot coupé ni display sous 11 px (voir
  // `display_scale_helpers.dart`).
  group('grande police : partage actif', () {
    for (final scale in displayScaleFactors) {
      for (final width in displayScaleWidths) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          await useScaledView(tester, scale: scale, width: width, height: 3000);
          fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
            shareToken: 'tok-xyz',
          );
          await tester.pumpWidget(buildTestWidget());
          await tester.pumpAndSettle();
          expect(expectDisplayTextSane(tester), greaterThan(0));
        });
      }
    }
  });

  // D192 PR 3 : titre, contenu et boutons du dialogue de confirmation héritent
  // du thème en police corps (aucun plafond display), grandissent librement et
  // le dialogue défile plutôt que de déborder.
  group('grande police : dialogue de confirmation', () {
    for (final scale in [2.0, 3.0]) {
      for (final width in displayScaleWidths) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          await useScaledView(tester, scale: scale, width: width, height: 640);
          fakeCharacterRepository.detailToReturn = _baseDetail.copyWith(
            shareToken: 'tok-xyz',
          );
          await tester.pumpWidget(buildTestWidget(theme: AppTheme.light));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('Désactiver le partage'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(find.text('Désactiver le partage'));
          await tester.pumpAndSettle();

          expect(find.text('Désactiver le partage ?'), findsOneWidget);
          for (final label in [
            'Désactiver le partage ?',
            'Annuler',
            'Désactiver',
          ]) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(label).last,
                matching: find.byType(RichText),
              ),
            );
            expect(paragraph.text.style?.fontFamily, 'WorkSans', reason: label);
            expect(paragraph.textScaler.scale(10), closeTo(10 * scale, 0.01));
          }
          expect(tester.takeException(), isNull);
          // Les actions restent atteignables en faisant défiler le dialogue.
          await tester.ensureVisible(find.text('Annuler'));
          await tester.tap(find.text('Annuler'));
          await tester.pumpAndSettle();
          expect(find.text('Désactiver le partage ?'), findsNothing);
        });
      }
    }
  });
}
