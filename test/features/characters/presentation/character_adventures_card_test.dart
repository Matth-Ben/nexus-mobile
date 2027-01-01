// Tests de widget de la carte "Aventures" de l'onglet "Personnage" — voir
// `docs/cahier-des-charges/04-fonctionnalites-app-mobile.md` section 7.2.
//
// `CharacterAdventuresCard` porte elle-même l'action "Quitter l'histoire"
// (voir sa documentation de classe) : le dépôt de test
// (`_FakeCharacterRepository`) est injecté via `overrideWithValue`, même
// principe que `character_detail_screen_test.dart`.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_dialog.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_adventure.dart';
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
import 'package:personnages/features/characters/presentation/widgets/character_adventures_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/sheet_glyph_finders.dart';
import '../../../support/tap_zone.dart';

class _FakeCharacterRepository implements CharacterRepository {
  String? lastLeftCharacterCampaignId;
  int leaveStoryCallCount = 0;
  Object? leaveStoryErrorToThrow;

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
}

CharacterDetail _detail({List<CharacterAdventure> adventures = const []}) {
  return CharacterDetail(
    id: '1',
    name: 'Test',
    classes: const [],
    currentHp: 10,
    maxHp: 10,
    temporaryHp: 0,
    abilityScores: const {},
    adventures: adventures,
  );
}

Future<void> _pump(
  WidgetTester tester,
  CharacterDetail detail,
  _FakeCharacterRepository repository, {
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [characterRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(body: CharacterAdventuresCard(detail: detail)),
      ),
    ),
  );
}

void main() {
  late _FakeCharacterRepository fakeRepository;

  setUp(() {
    fakeRepository = _FakeCharacterRepository();
  });

  testWidgets(
    'affiche une ligne par histoire (titre + tuile au livre), un filet entre '
    'les deux',
    (tester) async {
      const adventures = [
        CharacterAdventure(
          characterCampaignId: 'cc-1',
          storyId: 'story-1',
          storyTitle: 'La Malédiction du Nord',
        ),
        CharacterAdventure(
          characterCampaignId: 'cc-2',
          storyId: 'story-2',
          storyTitle: 'Les Ombres de Faerûn',
        ),
      ];

      await _pump(tester, _detail(adventures: adventures), fakeRepository);

      expect(find.text('AVENTURES'), findsOneWidget);
      expect(find.text('La Malédiction du Nord'), findsOneWidget);
      expect(find.text('Les Ombres de Faerûn'), findsOneWidget);
      final rows = tester
          .widgetList<SheetListRow>(find.byType(SheetListRow))
          .toList();
      expect([for (final row in rows) row.showDivider], [true, false]);
      expect(findSheetGlyph(SheetGlyph.story), findsNWidgets(2));
      // Vignette de 30 (`FicheV2Multi.dc.html:250`).
      expect(
        tester.getSize(find.byType(SheetRowIconTile).first),
        const Size.square(30),
      );
    },
  );

  testWidgets('couverture : 30 et rognée, tuile au livre si elle ne se charge '
      'pas', (tester) async {
    await _pump(
      tester,
      _detail(
        adventures: const [
          CharacterAdventure(
            characterCampaignId: 'cc-1',
            storyId: 'story-1',
            storyTitle: 'La Malédiction du Nord',
            storyCoverUrl: 'https://exemple.test/couverture.png',
          ),
        ],
      ),
      fakeRepository,
    );
    final cover = tester.widget<Image>(find.byType(Image));
    expect((cover.width, cover.height, cover.fit), (30, 30, BoxFit.cover));

    // Le client HTTP des tests répond toujours 400.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(findSheetGlyph(SheetGlyph.story), findsOneWidget);
  });

  testWidgets('titre long à 320 dp : entier sur plusieurs lignes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const title = 'Les mines perdues de la montagne de Phandelver';
    await _pump(
      tester,
      _detail(
        adventures: const [
          CharacterAdventure(
            characterCampaignId: 'cc-1',
            storyId: 'story-1',
            storyTitle: title,
          ),
        ],
      ),
      fakeRepository,
    );
    await tester.pumpAndSettle();
    expect(
      tester.renderObject<RenderParagraph>(find.text(title)).didExceedMaxLines,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('« Quitter » : dessin de 18 calé à droite, zone de tap de '
      '44', (tester) async {
    await _pump(
      tester,
      _detail(
        adventures: const [
          CharacterAdventure(
            characterCampaignId: 'cc-1',
            storyId: 'story-1',
            storyTitle: 'La Malédiction du Nord',
          ),
        ],
      ),
      fakeRepository,
    );
    final icon = tester.getRect(find.byIcon(Icons.logout));
    expect(icon.size, const Size.square(18));
    expect(
      icon.right,
      closeTo(tester.getRect(find.byType(SheetListRow)).right, 0.01),
    );
    final zone = find.ancestor(
      of: find.byIcon(Icons.logout),
      matching: find.byType(InkWell),
    );
    expect(tapZone(tester, zone).height, 44);
    // 22 à gauche du centre ; à droite, la zone s'arrête au bord de la carte.
    expect(tapZoneAcross(tester, zone).left, closeTo(icon.center.dx - 22, 0.3));
    for (final offset in const [
      Offset(0, 21),
      Offset(0, -21),
      Offset(-21, 0),
    ]) {
      await tester.tapAt(icon.center + offset);
      await tester.pumpAndSettle();
      expect(find.byType(SheetDialog), findsOneWidget, reason: '$offset');
      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
    'affiche "MJ : {nom}" sous le titre quand gmDisplayName est renseigné, '
    'absent sinon',
    (tester) async {
      const adventures = [
        CharacterAdventure(
          characterCampaignId: 'cc-1',
          storyId: 'story-1',
          storyTitle: 'La Malédiction du Nord',
          gmDisplayName: 'Alarik',
        ),
        CharacterAdventure(
          characterCampaignId: 'cc-2',
          storyId: 'story-2',
          storyTitle: 'Les Ombres de Faerûn',
        ),
      ];

      await _pump(tester, _detail(adventures: adventures), fakeRepository);

      expect(find.text('MJ : Alarik'), findsOneWidget);
      expect(find.textContaining('MJ :'), findsOneWidget);
    },
  );

  testWidgets('se réduit à SizedBox.shrink (filet de sécurité) quand aucune '
      'aventure n\'est rattachée', (tester) async {
    await _pump(tester, _detail(), fakeRepository);

    expect(find.text('AVENTURES'), findsNothing);
    expect(find.byType(CharacterAdventuresCard), findsOneWidget);
  });

  testWidgets(
    'tap sur "Quitter" ouvre la confirmation ; "Annuler" ne fait rien',
    (tester) async {
      const adventures = [
        CharacterAdventure(
          characterCampaignId: 'cc-1',
          storyId: 'story-1',
          storyTitle: 'La Malédiction du Nord',
        ),
      ];
      await _pump(tester, _detail(adventures: adventures), fakeRepository);

      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();

      expect(find.text('Quitter « La Malédiction du Nord » ?'), findsOneWidget);
      expect(
        find.text(
          'Ton personnage garde toutes ses données. Seul le lien avec '
          'cette histoire disparaît.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.leaveStoryCallCount, 0);
      expect(find.text('La Malédiction du Nord'), findsOneWidget);
    },
  );

  testWidgets(
    'confirmer "Quitter" appelle leaveStory et affiche un SnackBar de '
    'succès',
    (tester) async {
      const adventures = [
        CharacterAdventure(
          characterCampaignId: 'cc-1',
          storyId: 'story-1',
          storyTitle: 'La Malédiction du Nord',
        ),
      ];
      await _pump(tester, _detail(adventures: adventures), fakeRepository);

      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();
      await tester.tap(find.text('QUITTER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.leaveStoryCallCount, 1);
      expect(fakeRepository.lastLeftCharacterCampaignId, 'cc-1');
      expect(find.text('Tu as quitté La Malédiction du Nord.'), findsOneWidget);
    },
  );

  testWidgets('un échec de leaveStory affiche un SnackBar d\'erreur', (
    tester,
  ) async {
    fakeRepository.leaveStoryErrorToThrow = Exception('boom');
    const adventures = [
      CharacterAdventure(
        characterCampaignId: 'cc-1',
        storyId: 'story-1',
        storyTitle: 'La Malédiction du Nord',
      ),
    ];
    await _pump(tester, _detail(adventures: adventures), fakeRepository);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.text('QUITTER'));
    await tester.pumpAndSettle();

    expect(
      find.text('Impossible de quitter cette histoire. Réessayez.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'titre, libellé MJ, tooltip, confirmation et SnackBar en anglais',
    (tester) async {
      const adventures = [
        CharacterAdventure(
          characterCampaignId: 'cc-1',
          storyId: 'story-1',
          storyTitle: 'The Curse of the North',
          gmDisplayName: 'Alarik',
        ),
      ];
      await _pump(
        tester,
        _detail(adventures: adventures),
        fakeRepository,
        locale: const Locale('en'),
      );

      expect(find.text('ADVENTURES'), findsOneWidget);
      expect(find.text('GM: Alarik'), findsOneWidget);
      expect(
        tester.widget<IconButton>(find.byType(IconButton)).tooltip,
        'Leave the story',
      );

      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();

      expect(find.text('Leave “The Curse of the North”?'), findsOneWidget);
      expect(
        find.text(
          'Your character keeps all its data. Only the link with this '
          'story disappears.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('LEAVE'));
      await tester.pumpAndSettle();

      expect(fakeRepository.leaveStoryCallCount, 1);
      expect(find.text('You left The Curse of the North.'), findsOneWidget);
    },
  );

  group('CharacterAdventuresCard.hasContent', () {
    test('true si au moins une aventure est rattachée', () {
      expect(
        CharacterAdventuresCard.hasContent(
          _detail(
            adventures: const [
              CharacterAdventure(
                characterCampaignId: 'cc-1',
                storyId: 'story-1',
                storyTitle: 'Test',
              ),
            ],
          ),
        ),
        isTrue,
      );
    });

    test('false sans aucune aventure', () {
      expect(CharacterAdventuresCard.hasContent(_detail()), isFalse);
    });
  });

  testWidgets(
    'aucune ombre portée sur la carte (ticket Project #7 #348, point 6 — '
    'contre `shadow.element-pop` avant ce correctif)',
    (tester) async {
      await _pump(
        tester,
        _detail(
          adventures: const [
            CharacterAdventure(
              characterCampaignId: 'cc-1',
              storyId: 'story-1',
              storyTitle: 'Test',
            ),
          ],
        ),
        fakeRepository,
      );

      final decoration =
          tester
                  .widget<Container>(
                    find
                        .ancestor(
                          of: find.text('AVENTURES'),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.boxShadow, isNull);
    },
  );
}
