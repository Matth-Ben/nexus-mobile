// Tests de widget de la sheet "Ajouter une récompense"
// (`presentation/widgets/add_reward_sheet.dart`) — section "MONNAIE" (5
// champs, deltas), section "OBJETS" (liste locale, tuile "+ Ajouter un
// objet" réutilisant le flux du chemin "Objet personnalisé" — le chemin
// "Depuis le catalogue" a besoin de `ProviderScope`, testé séparément dans
// `add_item_flow_test.dart`).

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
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
import 'package:personnages/features/characters/presentation/widgets/add_reward_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/sheet_button_finders.dart';

Map<CurrencyKind, int>? lastCurrencyDeltas;
List<RewardItemDraft>? lastItems;

/// Double minimal — seul `fetchInventoryCatalog` est exercé par le test
/// "Depuis le catalogue" ci-dessous (le reste de la sheet ne fait aucun
/// appel réseau, voir sa documentation de classe) ; copié de
/// `add_item_flow_test.dart::FakeRepository` (même rationale de duplication
/// que le reste de ce dépôt) plutôt que partagé, chaque fichier de test
/// restant lisible seul.
class _FakeInventoryCatalogRepository implements CharacterRepository {
  _FakeInventoryCatalogRepository({this.catalog = const []});

  final List<InventoryCatalogItem> catalog;

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() async => catalog;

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

Future<void> _pumpSheet(
  WidgetTester tester, {
  Locale locale = const Locale('fr'),
}) async {
  lastCurrencyDeltas = null;
  lastItems = null;
  await tester.pumpWidget(
    MaterialApp(
      // `add_reward_sheet.dart` lit `AppLocalizations.of(context)!`
      // (chantier "traduction de l'app" Phase B, lot "Characters — PV/XP/
      // Repos/Montée de niveau") : sans ces delegates, l'appel renverrait
      // `null` et le `!` planterait. `fr` par défaut : les assertions de ce
      // fichier portent sur le texte français, sauf le groupe "locale
      // anglaise" plus bas.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showAddRewardSheet(
                context,
                onApply: (deltas, items) {
                  lastCurrencyDeltas = deltas;
                  lastItems = items;
                },
              ),
              child: const Text('Ouvrir'),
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
  testWidgets('bouton "Ajouter la récompense" désactivé sans monnaie ni '
      'objet', (tester) async {
    await _pumpSheet(tester);

    final button = tester.widget<SheetButton>(
      primarySheetButton('AJOUTER LA RÉCOMPENSE'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('saisir un montant de monnaie active le bouton et produit un '
      'delta pour cette seule monnaie (les autres champs vides sont '
      'omis)', (tester) async {
    await _pumpSheet(tester);

    // Premier TextFormField = PO (`_currencyFieldsOrder`).
    await tester.enterText(find.byType(TextFormField).first, '50');
    await tester.pump();

    await tester.tap(primarySheetButton('AJOUTER LA RÉCOMPENSE'));
    await tester.pumpAndSettle();

    expect(lastCurrencyDeltas, {CurrencyKind.gold: 50});
    expect(lastItems, isEmpty);
  });

  testWidgets(
    '"+ Ajouter un objet" -> "Objet personnalisé" ajoute une ligne à la '
    'liste locale, le bouton close la retire',
    (tester) async {
      await _pumpSheet(tester);

      await tester.tap(find.text('Ajouter un objet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      // Formulaire en deux temps (décision 91) : le type d'objet d'abord.
      final other = find.byKey(const Key('customItemKindOther'));
      await tester.ensureVisible(other);
      await tester.tap(other);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Amulette de famille',
      );
      await tester.pump();
      await tester.tap(primarySheetButton('AJOUTER'));
      await tester.pumpAndSettle();

      expect(find.text('Amulette de famille × 1'), findsOneWidget);

      final button = tester.widget<SheetButton>(
        primarySheetButton('AJOUTER LA RÉCOMPENSE'),
      );
      expect(button.onPressed, isNotNull);

      // Retire la ligne via le bouton close (le premier `Icons.close` est
      // celui de la fenêtre, le dernier celui de la ligne d'objet).
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();

      expect(find.text('Amulette de famille × 1'), findsNothing);
      final buttonAfterRemoval = tester.widget<SheetButton>(
        primarySheetButton('AJOUTER LA RÉCOMPENSE'),
      );
      expect(buttonAfterRemoval.onPressed, isNull);
    },
  );

  testWidgets('validation avec un objet personnalisé : onApply reçoit la liste '
      'complète, un seul appel', (tester) async {
    await _pumpSheet(tester);

    await tester.tap(find.text('Ajouter un objet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Objet personnalisé'));
    await tester.pumpAndSettle();
    final other = find.byKey(const Key('customItemKindOther'));
    await tester.ensureVisible(other);
    await tester.tap(other);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('customItemNameField')),
      'Amulette',
    );
    await tester.pump();
    await tester.tap(primarySheetButton('AJOUTER'));
    await tester.pumpAndSettle();

    await tester.tap(primarySheetButton('AJOUTER LA RÉCOMPENSE'));
    await tester.pumpAndSettle();

    expect(lastCurrencyDeltas, isEmpty);
    expect(lastItems, hasLength(1));
    expect(lastItems!.single.customName, 'Amulette');
    expect(lastItems!.single.quantity, 1);
    expect(lastItems!.single.isCustom, isTrue);
    expect(lastItems!.single.customEnrichment?.kind, CustomItemKinds.other);
  });

  testWidgets('montant saisi puis objet personnalisé : le montant reste dans '
      'son champ, les deux sont renvoyés à la validation', (tester) async {
    await _pumpSheet(tester);
    // Deuxième champ : PA (`_currencyFieldsOrder`).
    final silver = find.byType(TextFormField).at(1);
    await tester.enterText(silver, '12');
    await tester.pump();

    await tester.tap(find.text('Ajouter un objet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Objet personnalisé'));
    await tester.pumpAndSettle();
    final other = find.byKey(const Key('customItemKindOther'));
    await tester.ensureVisible(other);
    await tester.tap(other);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('customItemNameField')),
      'Amulette',
    );
    await tester.pump();
    await tester.tap(primarySheetButton('AJOUTER'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: silver, matching: find.text('12')),
      findsOneWidget,
    );
    expect(find.text('Amulette × 1'), findsOneWidget);

    await tester.tap(primarySheetButton('AJOUTER LA RÉCOMPENSE'));
    await tester.pumpAndSettle();

    expect(lastCurrencyDeltas, {CurrencyKind.silver: 12});
    expect(lastItems!.single.customName, 'Amulette');
    expect(lastItems!.single.quantity, 1);
  });

  testWidgets(
    'validation avec un objet personnalisé "Arme" (formulaire en deux '
    'temps, décision 91) : onApply reçoit la description/le dé de dégâts/le '
    'type de dégâts/les propriétés et les colonnes enrichies saisis (mode '
    '"collecte locale")',
    (tester) async {
      await _pumpSheet(tester);

      await tester.tap(find.text('Ajouter un objet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customItemKindWeapon')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Zanbato ancestral',
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const Key('customItemDamageTypeField')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customItemDamageTypeField')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Contondant').last);
      await tester.pumpAndSettle();
      // Description et propriétés d'une arme : options avancées.
      await tester.ensureVisible(
        find.byKey(const Key('advancedSectionHeader')),
      );
      await tester.tap(find.byKey(const Key('advancedSectionHeader')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('customItemPropertiesField')),
      );
      await tester.enterText(
        find.byKey(const Key('customItemPropertiesField')),
        'lourde',
      );
      await tester.ensureVisible(
        find.byKey(const Key('customItemDescriptionField')),
      );
      await tester.enterText(
        find.byKey(const Key('customItemDescriptionField')),
        'Une relique familiale.',
      );
      await tester.pump();
      await tester.tap(primarySheetButton('AJOUTER'));
      await tester.pumpAndSettle();

      await tester.tap(primarySheetButton('AJOUTER LA RÉCOMPENSE'));
      await tester.pumpAndSettle();

      expect(lastItems, hasLength(1));
      final item = lastItems!.single;
      expect(item.isCustom, isTrue);
      expect(item.customDescription, 'Une relique familiale.');
      expect(item.customDamageDice, '1d6');
      expect(item.customDamageType, 'contondant');
      expect(item.customProperties, ['lourde']);
      expect(item.customEnrichment?.kind, CustomItemKinds.weapon);
    },
  );

  testWidgets(
    '"+ Ajouter un objet" -> "Depuis le catalogue" ajoute une ligne à la '
    'liste locale avec `itemId` (jamais `customName`), un seul appel à la '
    'validation',
    (tester) async {
      lastCurrencyDeltas = null;
      lastItems = null;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            characterRepositoryProvider.overrideWithValue(
              _FakeInventoryCatalogRepository(catalog: const [_dagger]),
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
                    onPressed: () => showAddRewardSheet(
                      context,
                      onApply: (deltas, items) {
                        lastCurrencyDeltas = deltas;
                        lastItems = items;
                      },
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

      await tester.tap(find.text('Ajouter un objet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depuis le catalogue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('AJOUTER'));
      await tester.pumpAndSettle();

      expect(find.text('Dague × 1'), findsOneWidget);

      await tester.tap(primarySheetButton('AJOUTER LA RÉCOMPENSE'));
      await tester.pumpAndSettle();

      expect(lastCurrencyDeltas, isEmpty);
      expect(lastItems, hasLength(1));
      expect(lastItems!.single.itemId, 1);
      expect(lastItems!.single.customName, isNull);
      expect(lastItems!.single.quantity, 1);
      expect(lastItems!.single.isCustom, isFalse);
    },
  );

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement pour le
    // titre et les sections.
    testWidgets('titre et sections en anglais', (tester) async {
      await _pumpSheet(tester, locale: const Locale('en'));

      expect(find.text('ADD A REWARD'), findsOneWidget);
      expect(find.text('CURRENCY'), findsOneWidget);
      expect(find.text('ITEMS'), findsOneWidget);
      expect(find.text('Add an item'), findsOneWidget);
    });
  });

  // Ticket Project #7 (« Bug clavier global », 11/12/2026) : le dernier champ de monnaie (PE),
  // le plus exposé, reste au-dessus du clavier.
  testWidgets(
    'clavier ouvert (dernier champ de monnaie, PE) : reste entièrement '
    'visible au-dessus du clavier simulé',
    (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpSheet(tester);

      final lastField = find.byType(TextFormField).last;
      await tester.ensureVisible(lastField);
      await tester.tap(lastField);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      const keyboardTop = 600 - 400;
      expect(
        tester.getBottomRight(lastField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    },
  );
}
