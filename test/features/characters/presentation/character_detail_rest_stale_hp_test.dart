// Tests de non-regression documentant 2 bugs de course entre un ajustement
// PV (_applyHpState, via HpAdjustmentSheet — l'ancien stepper rapide "+"/"-"
// du bandeau PV a ete retire, voir character_vitals_card.dart) et un repos
// long (_applyRest), trouves en revue QA puis en revue de code du chantier
// "Repos court/long" (voir les rapports correspondants). CORRIGES dans
// character_detail_screen.dart (jeton [_restGeneration] +
// [_reassertCurrentHpState] pour le premier sens, verrou
// [_isApplyingRest]/`CharacterVitalsCard.hpActionsDisabled` pour le second).
//
// Les deux bugs partagent la meme cause racine (aucune coordination entre
// les deux flux d'ecriture PV) mais se produisent dans des sens opposes de
// la fenetre de course :
//
// 1. Ajustement PV demarre AVANT le repos, resout APRES lui (voir le 1er
//    test ci-dessous) :
//   a. _applyHpState bascule _localHpState de facon optimiste (avant son
//      await updateHp(...)).
//   b. _applyRest(RestType.long) ecrit current_hp = max_hp en base et
//      rafraichit la fiche pendant que l'appel precedent est encore en vol.
//   c. Quand le updateHp de l'etape (a) finit par resoudre, il ecrit en
//      base la valeur pre-repos qu'il avait calculee avant l'ouverture de
//      la feuille "Repos" - ecrasant silencieusement le current_hp correct
//      que le repos long venait d'etablir, sans aucune erreur visible pour
//      le joueur.
//
// 2. Ajustement PV demarre PENDANT que le repos ecrit encore en base,
//    resout AVANT lui (voir le 2e test ci-dessous) : le jeton
//    [_restGeneration] seul ne suffit pas a fermer ce sens (il a deja ete
//    avance par le repos avant que cet ajustement ne demarre, donc aucun
//    mismatch n'est detecte) - seul un verrou desactivant les steppers/le
//    crayon PV pendant la fenetre ferme cette course-la.

import "dart:async";
import "dart:typed_data";

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:go_router/go_router.dart";
import "package:personnages/features/characters/domain/custom_item_enrichment.dart";
import "package:personnages/l10n/app_localizations.dart";
import "package:personnages/features/characters/data/character_repository.dart";
import "package:personnages/features/characters/domain/character_detail.dart";
import "package:personnages/features/characters/domain/character_detail_class_row.dart";
import "package:personnages/features/characters/domain/character_summary.dart";
import "package:personnages/features/characters/domain/currency_kind.dart";
import "package:personnages/features/characters/domain/inventory_catalog_item.dart";
import "package:personnages/features/characters/domain/level_up_apply_result.dart";
import "package:personnages/features/characters/domain/level_up_choice_selection.dart";
import "package:personnages/features/characters/domain/level_up_feat_option.dart";
import "package:personnages/features/characters/domain/level_up_invocation_option.dart";
import "package:personnages/features/characters/domain/level_up_elemental_discipline_option.dart";
import "package:personnages/features/characters/domain/level_up_arcane_shot_option.dart";
import "package:personnages/features/characters/domain/level_up_infusion_option.dart";
import "package:personnages/features/characters/domain/level_up_infusion_swap.dart";
import "package:personnages/features/characters/domain/level_up_metamagic_option.dart";
import "package:personnages/features/characters/domain/level_up_metamagic_swap.dart";
import "package:personnages/features/characters/domain/level_up_draconic_ancestry_option.dart";
import "package:personnages/features/characters/domain/level_up_maneuver_option.dart";
import "package:personnages/features/characters/domain/level_up_rune_option.dart";
import "package:personnages/features/characters/domain/level_up_level_data.dart";
import "package:personnages/features/characters/domain/rest_type.dart";
import "package:personnages/features/characters/domain/reward_item_draft.dart";
import "package:personnages/features/characters/domain/weapon_slot.dart";
import "package:personnages/features/characters/domain/write_outcome.dart";
import "package:personnages/features/characters/presentation/character_detail_screen.dart";
import "package:personnages/features/characters/presentation/providers/character_providers.dart";

class FakeRepository implements CharacterRepository {
  CharacterDetail current = detail;
  final Completer<void> updateHpGate = Completer<void>();

  /// `null` (défaut) : `applyRest` résout immédiatement, comme un vrai
  /// repos long dans le cas nominal — utilisé par le 1er test. Un test peut
  /// remplacer ce champ par un `Completer` non résolu avant de taper
  /// "Appliquer" pour garder le repos "en vol" le temps de vérifier que les
  /// actions PV sont bien verrouillées pendant cette fenêtre (2e test).
  Completer<void>? applyRestGate;

  int? lastPersistedCurrentHp;
  int updateHpCallCount = 0;
  int applyRestCallCount = 0;

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async =>
      current;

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
  }) async {
    updateHpCallCount++;
    await updateHpGate.future;
    lastPersistedCurrentHp = currentHp;
    current = current.copyWith(currentHp: currentHp, temporaryHp: temporaryHp);
    return WriteOutcome.synced;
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
    final gate = applyRestGate;
    if (gate != null) await gate.future;
    if (type == RestType.long) {
      current = current.copyWith(currentHp: current.maxHp, temporaryHp: 0);
    } else if (appliedGain > 0) {
      // Même principe que `SupabaseCharacterRepository.applyRest` : ajoute
      // le delta à la valeur *serveur* (`current`), jamais un `UPDATE` en
      // valeur absolue, reclampé à `maxHp` par sécurité.
      final newCurrentHp = (current.currentHp + appliedGain).clamp(
        0,
        current.maxHp,
      );
      current = current.copyWith(currentHp: newCurrentHp);
    }
    return WriteOutcome.synced;
  }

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
  Future<void> leaveStory({required String characterCampaignId}) {
    throw UnimplementedError();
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
}

const detail = CharacterDetail(
  id: "1",
  name: "Test",
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: "Guerrier",
      level: 1,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 18,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {},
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
        locale: const Locale("fr"),
        routerConfig: GoRouter(
          initialLocation: "/characters/1",
          routes: [
            GoRoute(
              path: "/characters/:id",
              builder: (context, state) => CharacterDetailScreen(
                characterId: state.pathParameters["id"]!,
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
    "un ajustement PV encore en vol au moment d un repos long n ecrase "
    "plus le resultat du repos une fois qu il resout (CORRIGE)",
    (tester) async {
      final repository = await pumpDetail(tester);

      // Ouvre la feuille d'ajustement PV (tap sur l'ensemble du bandeau PV,
      // voir `character_vitals_card.dart::_HpSection` — remplace l'ancien
      // stepper rapide "+" retiré de la carte) et applique +1 PV (mode
      // "Soins"), qui reste en vol (gate).
      await tester.tap(find.byKey(const Key("characterHpPill")));
      await tester.pumpAndSettle();
      await tester.tap(find.text("SOINS"));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel("Augmenter"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("SOIGNER"));
      await tester.pump();

      await tester.tap(find.text("Repos"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("APPLIQUER"));
      await tester.pumpAndSettle();

      expect(repository.current.currentHp, 30);

      repository.updateHpGate.complete();
      await tester.pumpAndSettle();

      expect(
        repository.current.currentHp,
        30,
        reason:
            "L ajustement PV reste en vol ne doit plus ecraser le repos "
            "long : current_hp = ${repository.current.currentHp} en base "
            "au lieu de 30.",
      );
      expect(
        find.text("30 / 30 PV"),
        findsWidgets,
        reason:
            "L ecran doit afficher 30/30 (resultat du repos long), pas la "
            "valeur pre-repos.",
      );
    },
  );

  testWidgets(
    "un ajustement PV encore en vol au moment d un repos court avec gain de "
    "PV (dépense de dés de vie) ne l écrase plus une fois qu il résout, "
    "même principe que le repos long ci-dessus (couvre le nouveau cas "
    "repos-court-avec-gain-PV)",
    (tester) async {
      final repository = await pumpDetail(tester);

      // Ouvre la feuille d'ajustement PV (tap sur l'ensemble du bandeau PV,
      // voir `character_vitals_card.dart::_HpSection` — remplace l'ancien
      // stepper rapide "+" retiré de la carte) et applique +1 PV (mode
      // "Soins"), qui reste en vol (gate). La feuille se ferme au tap
      // "Appliquer" (fire-and-forget, même patron que les autres sheets) :
      // plus aucune ambiguïté avec le stepper "Dés à dépenser" de RestSheet
      // ci-dessous une fois celle-ci ouverte.
      await tester.tap(find.byKey(const Key("characterHpPill")));
      await tester.pumpAndSettle();
      await tester.tap(find.text("SOINS"));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel("Augmenter"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("SOIGNER"));
      await tester.pump();

      // Bouton "Repos" unique du bandeau PV : ouvre RestSheet (présélection
      // par défaut "Repos long"), puis bascule vers le segment "Repos court".
      await tester.tap(find.text("Repos"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("REPOS COURT"));
      await tester.pumpAndSettle();

      // Dé de vie de la classe primaire de [detail] : d8, niveau 1, 0 dé
      // déjà dépensé -> 1 dé disponible.
      await tester.tap(find.bySemanticsLabel("Augmenter"));
      await tester.pumpAndSettle();
      // "Valeur moyenne" (déterministe) plutôt que "Lancer les dés" (défaut) :
      // d8 -> moyenne 5, +0 modificateur de Constitution (non renseigné,
      // valeur par défaut 10) -> +5 PV.
      await tester.tap(find.text("VALEUR MOYENNE"));
      await tester.pumpAndSettle();

      await tester.tap(find.text("APPLIQUER"));
      await tester.pumpAndSettle();

      // Valeur *serveur* (FakeRepository.current, jamais l'état optimiste
      // client) : 18 (PV d'origine, l'ajustement PV +1 est toujours en vol
      // côté serveur) + 5 (dé de vie moyen) = 23.
      expect(repository.current.currentHp, 23);

      repository.updateHpGate.complete();
      await tester.pumpAndSettle();

      // Une fois la réassertion jouée (`_reassertCurrentHpState`), l'état
      // réellement affiché/voulu par le joueur reprend le dessus : 18 + 1
      // (soin rapide, resté en vol) + 5 (dé de vie) = 24 — jamais 23 (qui
      // aurait perdu le soin rapide) ni 19 (qui aurait perdu le repos).
      expect(
        repository.current.currentHp,
        24,
        reason:
            "L ajustement PV reste en vol doit être réaffirmé une fois le "
            "repos court résolu, sans perdre ni l un ni l autre : "
            "current_hp = ${repository.current.currentHp} en base au lieu "
            "de 24.",
      );
      expect(
        find.text("24 / 30 PV"),
        findsWidgets,
        reason:
            "L ecran doit afficher 24/30 (soin rapide + repos court "
            "combinés), pas une valeur qui en perd un des deux.",
      );
    },
  );

  testWidgets(
    "le bandeau PV (tap pour ajuster) est desactive pendant qu un repos "
    "long est encore en vol, et reactive une fois resolu (CORRIGE : ferme "
    "le sens de course inverse du test precedent)",
    (tester) async {
      final repository = await pumpDetail(tester);
      repository.applyRestGate = Completer<void>();

      await tester.tap(find.text("Repos"));
      await tester.pumpAndSettle();
      // "Repos long" est le segment sélectionné par défaut (spec DA).
      await tester.tap(find.text("APPLIQUER"));
      // `pump()`, pas `pumpAndSettle()` : `applyRest` est gaté, en attente
      // indéfinie tant que `applyRestGate` n'est pas complété — laisse le
      // temps à `_applyRest` de démarrer (verrou posé) sans jamais résoudre.
      await tester.pump();

      // Bandeau PV entièrement tappable (voir
      // `character_vitals_card.dart::_HpSection`, remplace l'ancien stepper
      // +/- et le bouton crayon séparés) : un seul `InkWell` à vérifier.
      final hpSectionInkWell = tester.widget<InkWell>(
        find.ancestor(
          of: find.byKey(const Key("characterHpPill")),
          matching: find.byType(InkWell),
        ),
      );
      expect(
        hpSectionInkWell.onTap,
        isNull,
        reason:
            "Le bandeau PV doit être désactivé tant que le repos long est "
            "en vol.",
      );

      // Un tap sur un bandeau désactivé (`onTap` nul) ne déclenche aucun
      // appel réseau — vérifie explicitement qu'aucune écriture PV n'a pu
      // démarrer pendant la fenêtre, pas seulement que le widget est
      // visuellement désactivé.
      await tester.tap(
        find.byKey(const Key("characterHpPill")),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(repository.updateHpCallCount, 0);

      repository.applyRestGate!.complete();
      await tester.pumpAndSettle();

      expect(repository.current.currentHp, 30);
      expect(find.text("30 / 30 PV"), findsWidgets);

      final hpSectionInkWellAfter = tester.widget<InkWell>(
        find.ancestor(
          of: find.byKey(const Key("characterHpPill")),
          matching: find.byType(InkWell),
        ),
      );
      expect(
        hpSectionInkWellAfter.onTap,
        isNotNull,
        reason: "Le bandeau PV doit être réactivé une fois le repos résolu.",
      );
    },
  );
}
