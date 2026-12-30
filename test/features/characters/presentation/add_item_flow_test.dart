// Tests de widget des sheets "+ Ajouter un objet"
// (`presentation/widgets/add_item_flow.dart`) — entrée à 2 choix, sheet
// "Depuis le catalogue" (recherche + regroupement par catégorie + sheet de
// quantité), sheet "Objet personnalisé".

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/primary_button.dart';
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
import 'package:personnages/features/characters/presentation/widgets/add_item_flow.dart';
import 'package:personnages/l10n/app_localizations.dart';

class FakeRepository implements CharacterRepository {
  FakeRepository({this.catalog = const [], this.throwOnFetch = false});

  final List<InventoryCatalogItem> catalog;
  final bool throwOnFetch;

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() async {
    if (throwOnFetch) {
      throw Exception('boom');
    }
    return catalog;
  }

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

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
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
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

const _dagger = InventoryCatalogItem(
  id: 1,
  name: 'Dague',
  category: 'arme',
  costAmount: 2,
  weight: 0.5,
);

const _kit = InventoryCatalogItem(
  id: 2,
  name: 'Kit de crochetage',
  category: 'outil',
  costAmount: 25,
);

const _epee = InventoryCatalogItem(
  id: 3,
  name: 'Épée longue',
  category: 'arme',
  costAmount: 10,
);

const _zanbato = InventoryCatalogItem(
  id: 4,
  name: 'Zanbato',
  category: 'arme',
  costAmount: 20,
);

/// Homonyme 2024 (ticket Project #7 « Nexus : objets filtrés par édition et
/// armes classées par donnée ») — édition différente de [_dagger], doit
/// être exclue du catalogue d'un personnage 2014 par `inventoryCatalogProvider`
/// ([ItemEditionFilter]).
const _dagger2024 = InventoryCatalogItem(
  id: 5,
  name: 'Dague 2024',
  category: 'arme',
  costAmount: 2,
  edition: '2024',
);

/// Monte un bouton "Ouvrir" qui déclenche [pickInventoryAddition] — utilisé
/// par les tests qui n'ont pas besoin d'inspecter le résultat final (états
/// intermédiaires des sheets), voir les tests dédiés plus bas pour ceux qui
/// vérifient le résultat retourné.
///
/// Forme simple (`enriched: false`, celle de la récompense et du butin de
/// groupe) : le formulaire enrichi en deux temps est couvert par
/// `custom_item_form_sheet_test.dart`.
Future<void> _pumpAndPick(
  WidgetTester tester, {
  required FakeRepository repository,
  Locale locale = const Locale('fr'),
  String edition = '2014',
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [characterRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => pickInventoryAddition(
                  context,
                  enriched: false,
                  edition: edition,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sheet d\'entrée : 2 choix "Depuis le catalogue"/"Objet '
      'personnalisé"', (tester) async {
    await _pumpAndPick(tester, repository: FakeRepository());

    expect(find.text('Depuis le catalogue'), findsOneWidget);
    expect(find.text('Objet personnalisé'), findsOneWidget);
    // Entrée réservée au « + » de l'onglet Sac (ticket #416).
    expect(find.text('Récompense'), findsNothing);
  });

  group('sheet "Depuis le catalogue"', () {
    testWidgets('groupe les objets par catégorie, tri alpha à l\'intérieur, '
        'sous-titre coût/poids', (tester) async {
      await _pumpAndPick(
        tester,
        repository: FakeRepository(catalog: const [_dagger, _kit]),
      );
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      expect(find.text('AJOUTER UN OBJET'), findsOneWidget);
      expect(find.text('ARME'), findsOneWidget);
      expect(find.text('OUTIL'), findsOneWidget);
      expect(find.text('Dague'), findsOneWidget);
      expect(find.text('2 po · 0,5 kg'), findsOneWidget);
      expect(find.text('Kit de crochetage'), findsOneWidget);
      // Pas de poids connu -> pas de "· X kg" dans le sous-titre.
      expect(find.text('25 po'), findsOneWidget);
    });

    testWidgets(
      "filtre par édition (ticket Project #7) : un personnage '2014' ne "
      "voit que l'arme 2014 du catalogue, jamais son homonyme 2024",
      (tester) async {
        await _pumpAndPick(
          tester,
          repository: FakeRepository(catalog: const [_dagger, _dagger2024]),
          edition: '2014',
        );
        await tester.tap(find.text('Depuis le catalogue'));
        await tester.pumpAndSettle();

        expect(find.text('Dague'), findsOneWidget);
        expect(find.text('Dague 2024'), findsNothing);
      },
    );

    testWidgets(
      "filtre par édition (ticket Project #7) : un personnage '2024' ne "
      "voit que l'arme 2024 du catalogue, jamais l'arme 2014",
      (tester) async {
        await _pumpAndPick(
          tester,
          repository: FakeRepository(catalog: const [_dagger, _dagger2024]),
          edition: '2024',
        );
        await tester.tap(find.text('Depuis le catalogue'));
        await tester.pumpAndSettle();

        expect(find.text('Dague 2024'), findsOneWidget);
        expect(find.text('Dague'), findsNothing);
      },
    );

    testWidgets(
      "régression D… (relevée par regles-dnd) : un personnage '2024' voit "
      "le catalogue 2014 (repli) quand AUCUNE arme 2024 n'existe encore — "
      'jamais une catégorie "ARME" vide',
      (tester) async {
        await _pumpAndPick(
          tester,
          repository: FakeRepository(catalog: const [_dagger]),
          edition: '2024',
        );
        await tester.tap(find.text('Depuis le catalogue'));
        await tester.pumpAndSettle();

        expect(find.text('Dague'), findsOneWidget);
      },
    );

    testWidgets('tri alphabétique normalisé (accents ignorés) à l\'intérieur '
        'd\'une catégorie, pas un compareTo brut', (tester) async {
      // Sous `String.compareTo` brut, "Épée longue" se classerait APRÈS
      // "Zanbato" (« É » a un point de code UTF-16 supérieur à « Z ») —
      // `FrenchTextNormalizer` corrige ce travers.
      await _pumpAndPick(
        tester,
        repository: FakeRepository(catalog: const [_zanbato, _epee]),
      );
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      final epeeCenter = tester.getCenter(find.text('Épée longue'));
      final zanbatoCenter = tester.getCenter(find.text('Zanbato'));
      expect(
        epeeCenter.dy,
        lessThan(zanbatoCenter.dy),
        reason: '"Épée longue" doit être affichée avant "Zanbato"',
      );
    });

    testWidgets('le champ de recherche filtre la liste', (tester) async {
      await _pumpAndPick(
        tester,
        repository: FakeRepository(catalog: const [_dagger, _kit]),
      );
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'crochet');
      await tester.pump();

      expect(find.text('Dague'), findsNothing);
      expect(find.text('Kit de crochetage'), findsOneWidget);
    });

    testWidgets('tap sur une ligne ouvre la sheet de quantité, "Ajouter" '
        'ferme les 2 sheets et retourne le résultat', (tester) async {
      PickedInventoryAddition? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            characterRepositoryProvider.overrideWithValue(
              FakeRepository(catalog: const [_dagger]),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await pickInventoryAddition(context);
                    },
                    child: const Text('Ouvrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();

      expect(find.text('Ajouter Dague'), findsOneWidget);

      final incrementButton = find.byWidgetPredicate(
        (widget) => widget is Icon && widget.semanticLabel == 'Augmenter',
      );
      await tester.tap(incrementButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'AJOUTER'));
      await tester.pumpAndSettle();

      // Les 2 sheets sont fermées.
      expect(find.text('Ajouter Dague'), findsNothing);
      expect(find.text('AJOUTER UN OBJET'), findsNothing);

      expect(result, isNotNull);
      expect(result!.isCustom, isFalse);
      expect(result!.item, _dagger);
      expect(result!.quantity, 2);
      expect(result!.displayName, 'Dague');
    });

    testWidgets('un catalogue vide affiche un état vide, pas une erreur', (
      tester,
    ) async {
      await _pumpAndPick(tester, repository: FakeRepository());
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      expect(find.text('Aucun objet trouvé.'), findsOneWidget);
    });

    testWidgets('une erreur de chargement affiche un état d\'erreur avec '
        'bouton "Réessayer"', (tester) async {
      await _pumpAndPick(
        tester,
        repository: FakeRepository(throwOnFetch: true),
      );
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      expect(find.text('RÉESSAYER'), findsOneWidget);
    });
  });

  group('sheet "Objet personnalisé"', () {
    testWidgets('bouton "Ajouter" désactivé tant que le nom est vide', (
      tester,
    ) async {
      await _pumpAndPick(tester, repository: FakeRepository());
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();

      final button = tester.widget<PrimaryButton>(
        find.widgetWithText(PrimaryButton, 'AJOUTER'),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('retourne le nom saisi et la quantité (défaut 1)', (
      tester,
    ) async {
      PickedInventoryAddition? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            characterRepositoryProvider.overrideWithValue(FakeRepository()),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await pickInventoryAddition(
                        context,
                        enriched: false,
                      );
                    },
                    child: const Text('Ouvrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Amulette de famille',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(PrimaryButton, 'AJOUTER'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.isCustom, isTrue);
      expect(result!.customName, 'Amulette de famille');
      expect(result!.quantity, 1);
      expect(result!.displayName, 'Amulette de famille');
      // "Objet simple" (défaut) -> aucun champ d'arme/description renseigné.
      expect(result!.customDescription, isNull);
      expect(result!.customDamageDice, isNull);
      expect(result!.customDamageType, isNull);
      expect(result!.customProperties, isEmpty);
    });

    testWidgets(
      'bouton "Ajouter" désactivé pour une "Arme" sans type de dégâts '
      'choisi, même avec un nom saisi',
      (tester) async {
        await _pumpAndPick(tester, repository: FakeRepository());
        await tester.tap(find.text('Objet personnalisé'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('customItemNameField')),
          'Zanbato ancestral',
        );
        await tester.pump();
        await tester.tap(find.text('ARME'));
        await tester.pumpAndSettle();

        final button = tester.widget<PrimaryButton>(
          find.widgetWithText(PrimaryButton, 'AJOUTER'),
        );
        expect(button.onPressed, isNull);
      },
    );

    testWidgets(
      'une "Arme" renvoie la description, le dé de dégâts au format "NdM", '
      'le type de dégâts et les propriétés (séparées par une virgule, '
      'segments vides filtrés)',
      (tester) async {
        PickedInventoryAddition? result;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              characterRepositoryProvider.overrideWithValue(FakeRepository()),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('fr'),
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        result = await pickInventoryAddition(
                          context,
                          enriched: false,
                        );
                      },
                      child: const Text('Ouvrir'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Ouvrir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Objet personnalisé'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('customItemNameField')),
          'Zanbato ancestral',
        );
        await tester.enterText(
          find.byKey(const Key('customItemDescriptionField')),
          'Une lame transmise de génération en génération.',
        );
        await tester.pump();
        await tester.tap(find.text('ARME'));
        await tester.pumpAndSettle();

        // Augmente le nombre de dés (1 -> 2) — `.first` : la sheet affiche
        // aussi le `StepperCounter` "QUANTITÉ" plus bas, même icône
        // "Augmenter", mais celui du dé de dégâts est rendu en premier.
        final diceCountIncrement = find
            .byWidgetPredicate(
              (widget) => widget is Icon && widget.semanticLabel == 'Augmenter',
            )
            .first;
        await tester.ensureVisible(diceCountIncrement);
        await tester.tap(diceCountIncrement);
        await tester.pumpAndSettle();

        // Faces du dé : 6 -> 8.
        await tester.ensureVisible(
          find.byKey(const Key('customItemDiceSidesField')),
        );
        await tester.tap(find.byKey(const Key('customItemDiceSidesField')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('8').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('customItemDamageTypeField')),
        );
        await tester.tap(find.byKey(const Key('customItemDamageTypeField')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Perforant').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('customItemPropertiesField')),
        );
        await tester.enterText(
          find.byKey(const Key('customItemPropertiesField')),
          'légère, finesse,  , ',
        );
        await tester.pump();

        await tester.tap(find.widgetWithText(PrimaryButton, 'AJOUTER'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.isCustom, isTrue);
        expect(
          result!.customDescription,
          'Une lame transmise de génération en génération.',
        );
        expect(result!.customDamageDice, '2d8');
        expect(result!.customDamageType, 'perforant');
        expect(result!.customProperties, ['légère', 'finesse']);
      },
    );
  });

  group('sélection multiple (pickInventoryAdditions)', () {
    Future<List<PickedInventoryAddition>> Function() pumpMulti(
      WidgetTester tester,
    ) {
      List<PickedInventoryAddition>? result;
      return () async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              characterRepositoryProvider.overrideWithValue(
                FakeRepository(catalog: const [_dagger, _kit]),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('fr'),
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        result = await pickInventoryAdditions(context);
                      },
                      child: const Text('Ouvrir'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Ouvrir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Depuis le catalogue'));
        await tester.pumpAndSettle();
        return result ?? const [];
      };
    }

    testWidgets('coche plusieurs objets, ajuste une quantité, "Ajouter (2)" '
        'renvoie toute la sélection dans l\'ordre', (tester) async {
      List<PickedInventoryAddition>? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            characterRepositoryProvider.overrideWithValue(
              FakeRepository(catalog: const [_dagger, _kit]),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await pickInventoryAdditions(context);
                    },
                    child: const Text('Ouvrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      expect(find.text('AJOUTER DES OBJETS'), findsOneWidget);
      final addButton = tester.widget<PrimaryButton>(
        find.byType(PrimaryButton),
      );
      expect(addButton.onPressed, isNull);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kit de crochetage'));
      await tester.pumpAndSettle();
      // Quantité de la dague : 1 -> 3.
      final increment = find.byWidgetPredicate(
        (widget) => widget is Icon && widget.semanticLabel == 'Augmenter',
      );
      await tester.tap(increment.first);
      await tester.pumpAndSettle();
      await tester.tap(increment.first);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(PrimaryButton, 'AJOUTER (2)'));
      await tester.pumpAndSettle();

      expect(find.text('AJOUTER DES OBJETS'), findsNothing);
      expect(result, isNotNull);
      expect(result!.map((pick) => pick.item), [_dagger, _kit]);
      expect(result!.map((pick) => pick.quantity), [3, 1]);
    });

    testWidgets('« − » à la quantité 1 retire l\'objet de la sélection', (
      tester,
    ) async {
      await pumpMulti(tester)();

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(PrimaryButton, 'AJOUTER (1)'), findsOneWidget);

      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is Icon && widget.semanticLabel == 'Diminuer',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(PrimaryButton, 'AJOUTER'), findsOneWidget);
    });

    testWidgets('fermer la sheet sans valider renvoie une liste vide', (
      tester,
    ) async {
      List<PickedInventoryAddition>? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            characterRepositoryProvider.overrideWithValue(
              FakeRepository(catalog: const [_dagger]),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await pickInventoryAdditions(context);
                    },
                    child: const Text('Ouvrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(result, isEmpty);
    });
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('sheet d\'entrée en anglais', (tester) async {
      await _pumpAndPick(
        tester,
        repository: FakeRepository(),
        locale: const Locale('en'),
      );

      expect(find.text('From the catalog'), findsOneWidget);
      expect(find.text('Custom item'), findsOneWidget);
    });

    testWidgets(
      'sheet "Depuis le catalogue" : titre, sous-titre et état vide en '
      'anglais',
      (tester) async {
        await _pumpAndPick(
          tester,
          repository: FakeRepository(catalog: const [_dagger]),
          locale: const Locale('en'),
        );
        await tester.tap(find.text('From the catalog'));
        await tester.pumpAndSettle();

        expect(find.text('ADD AN ITEM'), findsOneWidget);
        expect(find.text('2 po · 0,5 kg'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), 'zzz');
        await tester.pump();

        expect(find.text('No item found.'), findsOneWidget);
      },
    );

    testWidgets('sheet de quantité en anglais', (tester) async {
      await _pumpAndPick(
        tester,
        repository: FakeRepository(catalog: const [_dagger]),
        locale: const Locale('en'),
      );
      await tester.tap(find.text('From the catalog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();

      expect(find.text('Add Dague'), findsOneWidget);
      await tester.tap(find.widgetWithText(PrimaryButton, 'ADD'));
      await tester.pumpAndSettle();
    });

    testWidgets(
      'sheet "Objet personnalisé" : titre, sections, options et types de '
      'dégâts en anglais',
      (tester) async {
        await _pumpAndPick(
          tester,
          repository: FakeRepository(),
          locale: const Locale('en'),
        );
        await tester.tap(find.text('Custom item'));
        await tester.pumpAndSettle();

        expect(find.text('CUSTOM ITEM'), findsOneWidget);
        expect(find.text('ITEM NAME'), findsOneWidget);
        expect(find.text('DESCRIPTION'), findsOneWidget);
        expect(find.text("ITEM TYPE"), findsOneWidget);
        // `SegmentedToggle` met ses libellés en majuscules.
        expect(find.text('SIMPLE ITEM'), findsOneWidget);
        expect(find.text('WEAPON'), findsOneWidget);

        await tester.tap(find.text('WEAPON'));
        await tester.pumpAndSettle();

        expect(find.text('DAMAGE DIE'), findsOneWidget);
        expect(find.text('d'), findsOneWidget);
        expect(find.text('DAMAGE TYPE'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('customItemDamageTypeField')),
        );
        await tester.tap(find.byKey(const Key('customItemDamageTypeField')));
        await tester.pumpAndSettle();

        expect(find.text('Slashing').last, findsOneWidget);
        expect(find.text('Piercing').last, findsOneWidget);
        expect(find.text('Bludgeoning').last, findsOneWidget);
        await tester.tap(find.text('Piercing').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('customItemPropertiesField')),
        );
        expect(
          find.text('Separate multiple properties with a comma.'),
          findsOneWidget,
        );
        expect(find.text('QUANTITY'), findsOneWidget);

        // `SecondaryButton`/`PrimaryButton` mettent leurs libellés en
        // majuscules.
        await tester.ensureVisible(find.text('CANCEL'));
        expect(find.text('CANCEL'), findsOneWidget);
        expect(find.widgetWithText(PrimaryButton, 'ADD'), findsOneWidget);
      },
    );

    testWidgets('sélection multiple : libellé "Add (N)" du bouton en anglais', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            characterRepositoryProvider.overrideWithValue(
              FakeRepository(catalog: const [_dagger, _kit]),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => pickInventoryAdditions(context),
                    child: const Text('Ouvrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('From the catalog'));
      await tester.pumpAndSettle();

      expect(find.text('ADD ITEMS'), findsOneWidget);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(PrimaryButton, 'ADD (1)'), findsOneWidget);
    });
  });

  // Ticket GitHub Project #7 ("Bug clavier global : recouvre le champ de
  // texte en bas d'écran", 11/12/2026) : avant `KeyboardSafeSheetHeight`,
  // `FractionallySizedBox(heightFactor: 0.85)` gardait sa hauteur calculée
  // contre l'écran entier à l'ouverture du clavier. `customItemPropertiesField`
  // (type "Arme") est le dernier champ de texte du formulaire, le plus
  // exposé. Rejoué contre l'ancien `FractionallySizedBox` : échoue bien
  // (champ à 577, au-delà des 500 autorisés), confirmant que ce test
  // détecte la régression corrigée ici.
  testWidgets(
    'sheet "Objet personnalisé", clavier ouvert (champ Propriétés, type '
    'Arme) : reste entièrement visible au-dessus du clavier simulé',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpAndPick(tester, repository: FakeRepository());
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ARME'));
      await tester.pumpAndSettle();

      final propertiesField = find.byKey(
        const Key('customItemPropertiesField'),
      );
      await tester.ensureVisible(propertiesField);
      await tester.tap(propertiesField);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      const keyboardTop = 800 - 300;
      expect(
        tester.getBottomRight(propertiesField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    },
  );

  // Ticket GitHub Project #7 ("Bug clavier global : recouvre le champ de
  // texte en bas d'écran", 11/12/2026) : `KeyboardSafeSheetHeight` protège
  // aussi le champ de recherche de la sheet "Depuis le catalogue" par
  // cohérence avec le reste du gabarit B, même si en pratique ce champ,
  // juste sous `SheetHeaderBar`, n'a jamais été menacé par le clavier (il
  // reste visible bien avant que la sheet ne se réduise) — ce test
  // documente l'absence de régression plutôt qu'une vraie discrimination
  // (contrairement au test ci-dessus, sur la sheet "Objet personnalisé").
  testWidgets(
    'sheet "Depuis le catalogue", clavier ouvert (champ de recherche) : '
    'reste entièrement visible, aucune exception',
    (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpAndPick(
        tester,
        repository: FakeRepository(catalog: const [_dagger]),
      );
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();

      final searchField = find.byType(TextFormField);
      await tester.tap(searchField);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      const keyboardTop = 600 - 400;
      expect(
        tester.getBottomRight(searchField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    },
  );
}
