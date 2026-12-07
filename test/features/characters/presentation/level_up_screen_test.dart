// Tests de widget du flux "Montée de niveau" (increments 1 et 2).
//
// Même principe que les autres écrans de la fiche personnage : dépôt
// factice injecté via `overrideWithValue`, aucun appel réseau réel.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/data/racial_innate_spell_repository.dart';
import 'package:personnages/features/characters/data/warlock_pact_spell_repository.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_skill_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/custom_item_enrichment.dart';
import 'package:personnages/features/characters/domain/patron_extended_spells.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/inventory_catalog_item.dart';
import 'package:personnages/features/characters/domain/invocation_prerequisites.dart';
import 'package:personnages/features/characters/domain/level_up_apply_result.dart';
import 'package:personnages/features/characters/domain/level_up_arcane_shot_option.dart';
import 'package:personnages/features/characters/domain/level_up_draconic_ancestry_option.dart';
import 'package:personnages/core/widgets/feat_tag_badge.dart';
import 'package:personnages/features/characters/domain/feat_tag.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/characters/domain/level_up_infusion_option.dart';
import 'package:personnages/features/characters/domain/level_up_infusion_swap.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_elemental_discipline_option.dart';
import 'package:personnages/features/characters/domain/level_up_maneuver_option.dart';
import 'package:personnages/features/characters/domain/level_up_metamagic_option.dart';
import 'package:personnages/features/characters/domain/level_up_metamagic_swap.dart';
import 'package:personnages/features/characters/domain/level_up_rune_option.dart';
import 'package:personnages/features/characters/domain/level_up_choice_kind.dart';
import 'package:personnages/features/characters/domain/level_up_choice_selection.dart';
import 'package:personnages/features/characters/domain/level_up_level_data.dart';
import 'package:personnages/features/characters/domain/level_up_subclass_option.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_grant.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/reward_item_draft.dart';
import 'package:personnages/features/characters/domain/warlock_pact.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/level_up_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

class _AppliedLevelUp {
  const _AppliedLevelUp({
    required this.classId,
    required this.className,
    required this.isMulticlassing,
    required this.hpRolled,
    required this.hpMethod,
    required this.hpGain,
    required this.choice,
    required this.initialSpellIds,
    required this.invocationIds,
    required this.elementalDisciplineNames,
    required this.maneuverNames,
    required this.arcaneShotNames,
    required this.runeNames,
    required this.infusionNames,
    required this.infusionSwap,
    required this.metamagicNames,
    required this.metamagicSwap,
    required this.expertiseSkillIds,
    required this.expertiseThievesToolsSubstitution,
    required this.draconicAncestryDamageType,
    required this.racialInnateSpellIds,
  });

  final Object classId;
  final String className;
  final bool isMulticlassing;
  final int hpRolled;
  final String hpMethod;
  final int hpGain;
  final LevelUpChoiceSelection? choice;
  final List<int> initialSpellIds;
  final List<int> invocationIds;
  final List<String> elementalDisciplineNames;
  final List<String> maneuverNames;
  final List<String> arcaneShotNames;
  final List<String> runeNames;
  final List<String> infusionNames;
  final LevelUpInfusionSwap? infusionSwap;
  final List<String> metamagicNames;
  final LevelUpMetamagicSwap? metamagicSwap;
  final List<int> expertiseSkillIds;
  final bool expertiseThievesToolsSubstitution;
  final String? draconicAncestryDamageType;
  final List<int> racialInnateSpellIds;
}

/// Fake minimal de `CharacterCreationRepository` — seul
/// `fetchClassCatalog`/`fetchSpellCatalog` sont réellement exercés par
/// `levelUpStepDataProvider` (calcul des options de multiclassage et de la
/// sélection de sorts de départ, voir `presentation/providers/level_up_provider.dart`).
/// Catalogue de classes vide par défaut : la quasi-totalité des tests de ce
/// fichier ne portent pas sur le multiclassage, et une classe vide garantit
/// qu'aucune classe n'est jamais proposée comme option de multiclassage
/// (l'étape `classDecision` reste alors invisible), quels que soient les
/// scores de caractéristiques du personnage testé.
class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async => const [];

  @override
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) async => const [];

  @override
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog() async =>
      const [];

  ClassCatalog classCatalogToReturn = const ClassCatalog(classes: []);
  Map<int, SpellCatalog> spellCatalogByClassId = {};

  @override
  Future<ClassCatalog> fetchClassCatalog() async => classCatalogToReturn;

  @override
  Future<SpellCatalog> fetchSpellCatalog({required int classId}) async =>
      spellCatalogByClassId[classId] ?? const SpellCatalog(spells: []);

  @override
  Future<RaceCatalog> fetchRaceCatalog() => throw UnimplementedError();

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() =>
      throw UnimplementedError();

  @override
  Future<ToolCatalog> fetchToolCatalog() => throw UnimplementedError();

  @override
  Future<LanguageCatalog> fetchLanguageCatalog() => throw UnimplementedError();

  @override
  Future<ItemCatalog> fetchItemCatalog() => throw UnimplementedError();

  @override
  Future<SkillCatalog> fetchSkillCatalog() => throw UnimplementedError();

  @override
  Future<AlignmentCatalog> fetchAlignmentCatalog() =>
      throw UnimplementedError();

  @override
  Future<SubclassCatalog> fetchSubclassCatalog() => throw UnimplementedError();

  @override
  Future<String> createCharacter({
    required CharacterCreationDraft draft,
    required String characterName,
    required RaceCatalog raceCatalog,
    required ClassOption classOption,
    required BackgroundOption backgroundOption,
    required SkillCatalog skillCatalog,
    required ToolCatalog toolCatalog,
    required LanguageCatalog languageCatalog,
    required SpellCatalog spellCatalog,
    required ItemCatalog itemCatalog,
    ClassCatalog classCatalog = const ClassCatalog(classes: []),
  }) => throw UnimplementedError();
}

/// Lectures de reference de la faveur de pacte : catalogue de sorts mineurs
/// (toutes classes) et identifiant de Appel de familier.
class _FakeWarlockPactSpellRepository implements WarlockPactSpellRepository {
  List<SpellOption> cantrips = const [];
  int? familiarSpellId;

  @override
  Future<List<SpellOption>> fetchAllCantrips() async => cantrips;

  @override
  Future<int?> findFamiliarSpellId() async => familiarSpellId;

  Map<int, List<PatronExtendedSpell>> patronSpells = const {};
  final List<List<int>> patronRequests = [];

  @override
  Future<Map<int, List<PatronExtendedSpell>>> fetchPatronExtendedSpells({
    required List<int> subclassIds,
  }) async {
    patronRequests.add(subclassIds);
    return patronSpells;
  }
}

/// Lecture de référence des sorts innés raciaux — vide par défaut (comportement
/// neutre pour l'immense majorité des tests de ce fichier, qui ne portent pas
/// sur une race ayant un sort inné).
class _FakeRacialInnateSpellRepository implements RacialInnateSpellRepository {
  List<RacialInnateSpellGrant> grantsToReturn = const [];
  final List<
    ({int raceId, int? subraceId, int? lineageId, int maxCharacterLevel})
  >
  requests = [];

  @override
  Future<List<RacialInnateSpellGrant>> fetchApplicableGrants({
    required int raceId,
    int? subraceId,
    int? lineageId,
    required int maxCharacterLevel,
  }) async {
    requests.add((
      raceId: raceId,
      subraceId: subraceId,
      lineageId: lineageId,
      maxCharacterLevel: maxCharacterLevel,
    ));
    return grantsToReturn;
  }
}

class _FakeCharacterRepository implements CharacterRepository {
  CharacterDetail? detailToReturn;
  Object? detailErrorToThrow;
  Completer<CharacterDetail>? detailCompleter;
  int fetchDetailCallCount = 0;

  Map<int, LevelUpLevelData> levelDataByLevel = {};
  Object? levelDataErrorToThrow;
  final List<int> fetchLevelUpLevelDataCalls = [];

  LevelUpApplyResult? applyResultToReturn;
  Object? applyErrorToThrow;
  final List<_AppliedLevelUp> applyLevelUpCalls = [];

  // Vide par défaut (comportement neutre pour l'immense majorité des tests
  // de ce fichier, qui n'exercent ni le sous-mode "don" ni l'étape
  // "Invocations") — overridable par test comme `levelDataByLevel`.
  List<LevelUpFeatOption> featsToReturn = const [];
  List<LevelUpInvocationOption> invocationsToReturn = const [];

  // Vide par défaut, même rationale que [invocationsToReturn] — overridable
  // par test de l'étape "Disciplines élémentaires" (Moine, Voie des quatre
  // éléments).
  List<LevelUpElementalDisciplineOption> elementalDisciplinesToReturn =
      const [];

  // Vide par défaut, même rationale que [elementalDisciplinesToReturn] —
  // overridable par test de l'étape "Manœuvres" (Guerrier, Maître de
  // guerre).
  List<LevelUpManeuverOption> maneuversToReturn = const [];

  // Vide par défaut, même rationale que [maneuversToReturn] — overridable
  // par test de l'étape "Tirs arcaniques" (Guerrier, Archer arcanique).
  List<LevelUpArcaneShotOption> arcaneShotsToReturn = const [];

  // Vide par défaut, même rationale que [arcaneShotsToReturn] — overridable
  // par test de l'étape "Runes" (Guerrier, Chevalier runique).
  List<LevelUpRuneOption> runesToReturn = const [];

  // Vide par défaut, même rationale que [runesToReturn] — overridable par
  // test de l'étape "Infusions" (Artificier).
  List<LevelUpInfusionOption> infusionsToReturn = const [];

  // Vide par défaut — infusions déjà connues du personnage, overridable par
  // test de la sous-section "échange" de l'étape "Infusions".
  List<String> knownInfusionNamesToReturn = const [];

  // Vide par défaut, même rationale que [infusionsToReturn] — overridable
  // par test de l'étape "Métamagie" (Ensorceleur).
  List<LevelUpMetamagicOption> metamagicOptionsToReturn = const [];

  // Vide par défaut, même rationale que [knownInfusionNamesToReturn] —
  // overridable par test de la sous-section "échange" de l'étape
  // "Métamagie".
  List<String> knownMetamagicNamesToReturn = const [];

  // Vide par défaut — overridable par test de l'étape "Ascendance
  // draconique" (Ensorceleur, Lignage draconique).
  List<LevelUpDraconicAncestryOption> draconicAncestryOptionsToReturn =
      const [];

  @override
  Future<List<CharacterSummary>> fetchCharacters() async => const [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    fetchDetailCallCount++;
    if (detailCompleter != null) return detailCompleter!.future;
    if (detailErrorToThrow != null) throw detailErrorToThrow!;
    return detailToReturn!;
  }

  @override
  Future<LevelUpLevelData> fetchLevelUpLevelData({
    required Object classId,
    required int targetLevel,
  }) async {
    fetchLevelUpLevelDataCalls.add(targetLevel);
    if (levelDataErrorToThrow != null) throw levelDataErrorToThrow!;
    return levelDataByLevel[targetLevel] ??
        const LevelUpLevelData(choiceType: null, automaticFeatures: []);
  }

  @override
  Future<List<LevelUpFeatOption>> fetchAvailableFeats({
    required String characterId,
  }) async => featsToReturn;

  @override
  Future<List<LevelUpInvocationOption>> fetchAvailableInvocations({
    required String characterId,
  }) async => invocationsToReturn;

  @override
  Future<List<LevelUpElementalDisciplineOption>>
  fetchAvailableElementalDisciplines({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => elementalDisciplinesToReturn;

  @override
  Future<List<LevelUpManeuverOption>> fetchAvailableManeuvers({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => maneuversToReturn;

  @override
  Future<List<LevelUpArcaneShotOption>> fetchAvailableArcaneShots({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => arcaneShotsToReturn;

  @override
  Future<List<LevelUpRuneOption>> fetchAvailableRunes({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async => runesToReturn;

  @override
  Future<List<LevelUpInfusionOption>> fetchAvailableInfusions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  }) async => infusionsToReturn;

  @override
  Future<List<String>> fetchKnownInfusionNames({
    required String characterId,
  }) async => knownInfusionNamesToReturn;

  @override
  Future<List<LevelUpMetamagicOption>> fetchAvailableMetamagicOptions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  }) async => metamagicOptionsToReturn;

  @override
  Future<List<String>> fetchKnownMetamagicNames({
    required String characterId,
    required Object classId,
  }) async => knownMetamagicNamesToReturn;

  @override
  Future<List<LevelUpDraconicAncestryOption>>
  fetchAvailableDraconicAncestryOptions({required Object subclassId}) async =>
      draconicAncestryOptionsToReturn;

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
    applyLevelUpCalls.add(
      _AppliedLevelUp(
        classId: classId,
        className: className,
        isMulticlassing: isMulticlassing,
        hpRolled: hpRolled,
        hpMethod: hpMethod,
        hpGain: hpGain,
        choice: choice,
        initialSpellIds: initialSpellIds,
        invocationIds: invocationIds,
        elementalDisciplineNames: elementalDisciplineNames,
        maneuverNames: maneuverNames,
        arcaneShotNames: arcaneShotNames,
        runeNames: runeNames,
        infusionNames: infusionNames,
        infusionSwap: infusionSwap,
        metamagicNames: metamagicNames,
        metamagicSwap: metamagicSwap,
        expertiseSkillIds: expertiseSkillIds,
        expertiseThievesToolsSubstitution: expertiseThievesToolsSubstitution,
        draconicAncestryDamageType: draconicAncestryDamageType,
        racialInnateSpellIds: racialInnateSpellIds,
      ),
    );
    if (applyErrorToThrow != null) throw applyErrorToThrow!;
    // Simule la persistance réelle (`character_repository.dart::applyLevelUp`
    // écrit la nouvelle valeur de `character_classes.level` en base) : le
    // véritable `CharacterRepository` renverrait cette valeur mise à jour au
    // prochain `fetchCharacterDetail`, ce que l'écran déclenche bien via
    // `ref.invalidate(characterDetailProvider(...))` juste après cet appel
    // (voir `level_up_screen.dart::_continueFromSummary`). Nécessaire depuis
    // que `levelUpStepDataProvider` calcule le niveau interne de la classe
    // continuée depuis `primaryClass.level` plutôt que depuis `targetLevel`
    // (le niveau TOTAL) — sans cette mise à jour, un chaînage de plusieurs
    // niveaux dans les tests interrogerait indéfiniment le même niveau.
    final detail = detailToReturn;
    if (detail != null) {
      final targetClassId = (classId as num).toInt();
      final matched = detail.classes.any(
        (row) => (row.classId as num).toInt() == targetClassId,
      );
      // Reconstruit explicitement (pas de `copyWith` sur une classe simple) :
      // incrémente la classe continuée, ou ajoute la nouvelle classe de
      // multiclassage à son niveau 1.
      // Pour un personnage à une seule classe, `applyResultToReturn.newLevel`
      // (niveau TOTAL, voir sa doc de classe) est aussi le niveau de CETTE
      // classe (total == niveau de l'unique classe) : réutiliser cette
      // valeur plutôt qu'un simple `+ 1` permet aux quelques tests de ce
      // fichier qui forcent volontairement un grand saut de niveau via
      // `applyResultToReturn` (chaînage "forcé", XP très en avance) de rester
      // cohérents avec la classe primaire refetchée. Pour un personnage
      // multiclassé qui continue sa primaire, `newLevel` (TOTAL) ne
      // correspond plus au niveau de la seule classe primaire : `+ 1` reste
      // le seul calcul correct dans ce cas (une montée de niveau n'incrémente
      // jamais une classe de plus d'un niveau à la fois).
      final singleClassContinue =
          !isMulticlassing && detail.classes.length == 1;
      final newClasses = [
        for (final row in detail.classes)
          if ((row.classId as num).toInt() == targetClassId)
            CharacterDetailClassRow(
              classId: row.classId,
              className: row.className,
              level: isMulticlassing
                  ? 1
                  : singleClassContinue
                  ? applyResultToReturn!.newLevel
                  : row.level + 1,
              isPrimary: row.isPrimary,
              savingThrowProficiencies: row.savingThrowProficiencies,
              hitDie: row.hitDie,
              hitDiceSpent: row.hitDiceSpent,
            )
          else
            row,
        if (!matched)
          CharacterDetailClassRow(
            classId: classId,
            className: className,
            level: 1,
            isPrimary: false,
            savingThrowProficiencies: const [],
            hitDie: null,
          ),
      ];
      detailToReturn = detail.copyWith(classes: newClasses);
    }
    return applyResultToReturn!;
  }

  @override
  Future<WriteOutcome> addXp({
    required String characterId,
    required int newXp,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WriteOutcome> setDead({
    required String characterId,
    required bool isDead,
  }) {
    throw UnimplementedError();
  }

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
}

const _baseDetail = CharacterDetail(
  id: 'char-1',
  name: 'Halltesse',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 10,
      className: 'Guerrier',
      level: 4,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  xp: 2700,
  currentHp: 24,
  maxHp: 28,
  temporaryHp: 0,
  abilityScores: {'con': 14},
);

/// [_baseDetail] avec sa classe primaire (Guerrier) au niveau [level] plutôt
/// que 4 — nécessaire depuis que `levelUpStepDataProvider` calcule le niveau
/// interne de la classe continuée depuis `primaryClass.level` (voir la
/// correction de la branche "continuer" de `level_up_provider.dart`) : un
/// test qui pousse directement `targetLevel: N` (sans simuler les N-5
/// montées de niveau intermédiaires depuis le niveau 4 par défaut) doit
/// désormais fournir une fiche dont la classe primaire est déjà à `N - 1`,
/// sans quoi `fetchLevelUpLevelData`/`LevelUpBlockRules.evaluate` seraient
/// appelés avec un niveau différent de celui réellement testé.
CharacterDetail _baseDetailAtLevel(int level) => _baseDetail.copyWith(
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 10,
      className: 'Guerrier',
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
    ),
  ],
);

void main() {
  late _FakeCharacterRepository fakeRepository;
  late _FakeCharacterCreationRepository fakeCreationRepository;
  late _FakeWarlockPactSpellRepository fakePactRepository;
  late _FakeRacialInnateSpellRepository fakeRacialInnateSpellRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterRepository();
    fakeCreationRepository = _FakeCharacterCreationRepository();
    fakePactRepository = _FakeWarlockPactSpellRepository();
    fakeRacialInnateSpellRepository = _FakeRacialInnateSpellRepository();
    container = ProviderContainer(
      overrides: [
        characterRepositoryProvider.overrideWithValue(fakeRepository),
        warlockPactSpellRepositoryProvider.overrideWithValue(
          fakePactRepository,
        ),
        racialInnateSpellRepositoryProvider.overrideWithValue(
          fakeRacialInnateSpellRepository,
        ),
        characterCreationRepositoryProvider.overrideWithValue(
          fakeCreationRepository,
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/char-1',
      routes: [
        GoRoute(
          path: '/characters/:id',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Fiche personnage'))),
        ),
        GoRoute(
          path: '/characters/:id/level-up',
          builder: (context, state) => LevelUpScreen(
            characterId: state.pathParameters['id']!,
            initialTargetLevel: int.parse(state.uri.queryParameters['level']!),
          ),
        ),
      ],
    );
    return router;
  }

  Widget buildTestWidget({Locale locale = const Locale('fr')}) {
    return UncontrolledProviderScope(
      container: container,
      // `level_up_screen.dart` lit `AppLocalizations.of(context)!` (chantier
      // "traduction de l'app" Phase B, lot "Characters — PV/XP/Repos/Montée
      // de niveau") : sans ces delegates, l'appel renverrait `null` et le
      // `!` planterait. `fr` par défaut : les assertions de ce fichier
      // portent sur le texte français, sauf le groupe "locale anglaise"
      // plus bas.
      child: MaterialApp.router(
        routerConfig: buildTestRouter(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
      ),
    );
  }

  /// Instruction de l'étape `classDecision` (multiclassage) — voir
  /// [_LevelUpScreenState._buildClassDecision] côté écran.
  const classDecisionInstruction = "Choisissez comment ce niveau s'applique.";

  Future<void> pushLevelUp(
    WidgetTester tester,
    int level, {
    Locale locale = const Locale('fr'),
  }) async {
    await tester.pumpWidget(buildTestWidget(locale: locale));
    await tester.pumpAndSettle();
    router.push('/characters/char-1/level-up?level=$level');
    await tester.pumpAndSettle();
    // Auto-saute l'étape `classDecision` si elle s'affiche (sélection par
    // défaut "Continuer", voir `_continueCurrentClassSentinel`) : la quasi-
    // totalité des tests de ce fichier ne portent pas sur le multiclassage
    // (catalogue de classes vide par défaut, voir
    // `_FakeCharacterCreationRepository`), mais quelques-uns exercent des
    // scores de caractéristiques élevés pour une autre raison (ex. le
    // plafond ASI à 20) qui peuvent accessoirement satisfaire un prérequis
    // de multiclassage réel — ce garde-fou les laisse inchangés plutôt que de
    // les faire échouer sur une étape non liée à ce qu'ils exercent.
    if (find.text(classDecisionInstruction).evaluate().isNotEmpty) {
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
    }
  }

  /// Navigue jusqu'au flux, puis franchit l'annonce de niveau (increment 4)
  /// via son unique bouton "Continuer" — pour tous les tests qui exercent
  /// les étapes de saisie (points de vie/aptitudes/choix/sorts/récapitulatif)
  /// ou l'écran de blocage, sans porter sur l'annonce elle-même (voir le
  /// groupe "annonce de niveau" ci-dessous pour ces derniers).
  Future<void> pushPastAnnouncement(WidgetTester tester, int level) async {
    await pushLevelUp(tester, level);
    await tester.tap(find.text('CONTINUER'));
    await tester.pumpAndSettle();
  }

  testWidgets('affiche un indicateur de chargement pendant la récupération', (
    tester,
  ) async {
    fakeRepository.detailCompleter = Completer<CharacterDetail>();

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/char-1/level-up?level=5');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('MONTÉE DE NIVEAU'), findsOneWidget);
  });

  testWidgets(
    'affiche un état d\'erreur avec un bouton "Réessayer" qui relance la '
    'requête',
    (tester) async {
      fakeRepository.detailErrorToThrow = const CharacterFailure(
        'Personnage introuvable.',
      );

      await pushLevelUp(tester, 5);

      expect(find.text('Personnage introuvable.'), findsOneWidget);
      expect(fakeRepository.fetchDetailCallCount, 1);

      fakeRepository.detailErrorToThrow = null;
      fakeRepository.detailToReturn = _baseDetail;

      await tester.tap(find.text('RÉESSAYER'));
      await tester.pumpAndSettle();

      expect(find.text('NIVEAU 5'), findsOneWidget);
    },
  );

  group('niveau bloqué (choix requis)', () {
    testWidgets(
      'un choice_type de class_features non résolu (ex. sort_domaine) '
      'bloque avec le libellé résolu — increment 2 : contrairement à '
      "sous_classe/style_combat/ennemi_jure, désormais gérés par l'étape "
      '"Choix à faire" (voir le groupe ci-dessous), les autres valeurs '
      'restent hors périmètre et continuent de bloquer',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(
            choiceType: 'sort_domaine',
            automaticFeatures: [],
          ),
        };

        await pushPastAnnouncement(tester, 5);

        expect(find.text('Niveau 5 : choix requis'), findsOneWidget);
        expect(
          find.text('Guerrier niveau 5 : Sort de domaine'),
          findsOneWidget,
        );
      },
    );
  });

  group('flux complet, niveau non bloqué', () {
    setUp(() {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.levelDataByLevel = {
        5: const LevelUpLevelData(
          choiceType: null,
          automaticFeatures: [
            CharacterClassFeature(
              id: 10,
              name: 'Attaque supplémentaire',
              level: 5,
            ),
          ],
        ),
      };
    });

    testWidgets(
      'étape "Points de vie" : titre "Points de vie maximum" avec son delta '
      'affiché sous le titre (en plus du `GainRow` de bas de carte), '
      'libellés du sélecteur interpolés avec le dé de la classe, bascule '
      'sur "Valeur moyenne" affiche la valeur déterministe',
      (tester) async {
        await pushPastAnnouncement(tester, 5);

        expect(find.text('NIVEAU 5'), findsOneWidget);
        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);
        expect(find.text('Dé de vie de la classe : d10'), findsOneWidget);
        // Mode "Lancer le dé" par défaut : lien "Relancer le dé" visible.
        expect(find.text('Relancer le dé'), findsOneWidget);
        // Libellés du sélecteur interpolés avec le dé de vie de la classe
        // (d10) et sa valeur moyenne ((10 / 2).ceil() + 1 = 6) — recettage
        // direction-artistique du 13/09, point 2.
        expect(find.text('LANCER LE DÉ (D10)'), findsOneWidget);
        expect(find.text('VALEUR MOYENNE (6)'), findsOneWidget);
        // Titre de carte renommé "Points de vie maximum" (point 1), avec son
        // delta affiché juste en dessous en plus du `GainRow` existant de
        // bas de carte (pas déplacé) : le titre apparaît donc deux fois,
        // quel que soit le jet (aléatoire) affiché à ce stade.
        expect(find.text('Points de vie maximum'), findsNWidgets(2));

        await tester.tap(find.textContaining('VALEUR MOYENNE'));
        await tester.pumpAndSettle();

        // d10 -> moyenne 6, +2 (modificateur Con 14) -> gain 8.
        expect(find.text('6'), findsOneWidget);
        expect(find.text('+2 modificateur de Constitution'), findsOneWidget);
        expect(
          find.text('(moitié du dé arrondie au supérieur, +1)'),
          findsOneWidget,
        );
        expect(find.text('Relancer le dé'), findsNothing);
        expect(find.text('Points de vie maximum'), findsNWidgets(2));
        // Le delta apparaît lui aussi deux fois : sous le titre et dans le
        // `GainRow` de bas de carte, avec la même valeur.
        expect(find.text('28 → 36 (+8)'), findsNWidgets(2));
      },
    );

    testWidgets(
      'étape "Points de vie" : lien "Voir l\'historique des niveaux" sous '
      '"Continuer", pas encore câblé sur un écran réel (aucun écran '
      'd\'historique des niveaux dans ce dépôt) : affiche un SnackBar '
      '"Bientôt disponible", même patron que les autres fonctionnalités '
      'pas encore prêtes de ce dépôt',
      (tester) async {
        await pushPastAnnouncement(tester, 5);

        final link = find.text("Voir l'historique des niveaux");
        expect(link, findsOneWidget);

        await tester.tap(link);
        await tester.pump();

        expect(find.text('Bientôt disponible'), findsOneWidget);
        // Aucune navigation : toujours sur l'étape "Points de vie".
        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);
      },
    );

    testWidgets(
      'étape "Aptitudes de classe automatiques" affiche les aptitudes '
      'résolues, l\'état vide sinon',
      (tester) async {
        await pushPastAnnouncement(tester, 5);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 2 sur 3 · Aptitudes de classe'),
          findsOneWidget,
        );
        expect(find.text('Vous obtenez automatiquement :'), findsOneWidget);
        expect(find.text('Nouvelle aptitude'), findsOneWidget);
        expect(find.text('Attaque supplémentaire'), findsOneWidget);
      },
    );

    testWidgets(
      'état vide de l\'étape "Aptitudes" quand aucune aptitude automatique',
      (tester) async {
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 5);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Aucune nouvelle aptitude de classe à ce niveau.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '"Retour" de l\'étape "Aptitudes" ramène à l\'étape "Points de vie" '
      '(même écran, pas de navigation)',
      (tester) async {
        await pushPastAnnouncement(tester, 5);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('RETOUR'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);
      },
    );

    testWidgets(
      '"Retour" de l\'étape "Points de vie" (première étape) revient à la '
      'fiche personnage',
      (tester) async {
        await pushPastAnnouncement(tester, 5);

        await tester.tap(find.text('RETOUR'));
        await tester.pumpAndSettle();

        expect(find.text('Fiche personnage'), findsOneWidget);
      },
    );

    testWidgets(
      'récapitulatif : affiche les gains (PV + aptitude), pas de bouton '
      '"Retour", "Continuer" appelle applyLevelUp avec les bons paramètres '
      'puis revient à la fiche (aucun seuil supplémentaire déjà franchi)',
      (tester) async {
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 36,
          newCurrentHp: 32,
        );

        await pushPastAnnouncement(tester, 5);
        await tester.tap(find.textContaining('VALEUR MOYENNE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('NIVEAU 5'), findsOneWidget);
        expect(find.text('Étape 1 sur 3'), findsNothing);
        expect(find.text('Points de vie maximum'), findsOneWidget);
        expect(find.text('28 → 36 (+8)'), findsOneWidget);
        expect(find.text('Nouvelle aptitude'), findsOneWidget);
        expect(find.textContaining('Retour'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls, hasLength(1));
        expect(fakeRepository.applyLevelUpCalls.single.hpRolled, 6);
        expect(fakeRepository.applyLevelUpCalls.single.hpMethod, 'moyenne');
        expect(fakeRepository.applyLevelUpCalls.single.hpGain, 8);
        // Aucun choix à ce niveau (5, hors ASI, sans choice_type) : `null`,
        // comportement de l'increment 1 inchangé.
        expect(fakeRepository.applyLevelUpCalls.single.choice, isNull);

        // xp (2700) ne franchit pas le seuil du niveau 6 (14000) : retour à
        // la fiche, pas de chaînage.
        expect(find.text('Fiche personnage'), findsOneWidget);
      },
    );

    testWidgets('chaînage : un seuil XP supplémentaire déjà franchi enchaîne '
        'directement sur l\'étape "Points de vie" du niveau suivant, sans '
        'navigation', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 14000);
      fakeRepository.applyResultToReturn = const LevelUpApplyResult(
        newLevel: 5,
        newMaxHp: 36,
        newCurrentHp: 32,
      );
      fakeRepository.levelDataByLevel = {
        5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };

      await pushLevelUp(tester, 5);
      // Annonce du niveau 5 : remainingLevelsLabel déjà visible dessus.
      expect(find.text('Encore 1 niveau à valider ensuite'), findsOneWidget);

      await tester.tap(find.text('CONTINUER')); // annonce 5 -> Points de vie
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // Aptitudes -> Récapitulatif
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // applique, enchaîne niveau 6
      await tester.pumpAndSettle();

      expect(fakeRepository.applyLevelUpCalls, hasLength(1));
      // Toujours sur le flux, jamais revenu à la fiche.
      expect(find.text('Fiche personnage'), findsNothing);
      // Le chaînage réaffiche une nouvelle annonce pour le niveau 6, pas
      // directement l'étape "Points de vie" (voir le groupe "annonce de
      // niveau" pour le détail de son contenu).
      expect(find.text('NIVEAU 6'), findsOneWidget);
      expect(find.text('Étape 1 sur 3 · Points de vie'), findsNothing);

      await tester.tap(find.text('CONTINUER')); // annonce 6 -> Points de vie
      await tester.pumpAndSettle();

      expect(find.text('NIVEAU 6'), findsOneWidget);
      expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);
    });

    testWidgets(
      'pluriel du remainingLevelsLabel : au moins 2 niveaux supplementaires '
      'deja deverrouilles affiche "Encore N niveaux..." (pas "niveau"), '
      'visible sur l\'annonce du niveau en cours',
      (tester) async {
        // Seuil du niveau 7 (23000 XP) déjà franchi depuis le niveau cible
        // 5 : 2 niveaux (6 et 7) restent à valider ensuite, voir
        // `LevelUpChainResolver.remainingLevelsAfter`.
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 23000);

        await pushLevelUp(tester, 5);

        expect(find.text('Encore 2 niveaux à valider ensuite'), findsOneWidget);
      },
    );

    testWidgets(
      'chaînage : si le niveau suivant déjà déverrouillé reste bloqué (ex. '
      'choice_type non résolu), le flux s\'arrête proprement dessus SANS '
      'perdre le niveau déjà validé juste avant',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(6)
            .copyWith(xp: 34000);
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 7,
          newMaxHp: 44,
          newCurrentHp: 40,
        );
        // Niveau 7 : ni choice_type, ni niveau ASI -> pas de blocage.
        // Niveau 8 : choice_type non résolu (`sort_domaine`, valeur fictive
        // représentant tout `choice_type` futur non encore géré — `invocation`
        // ne peut plus servir cet exemple depuis que ce chantier l'a ajouté à
        // `resolvedChoiceTypes`) -> reste bloqué, indépendamment du fait que 8
        // soit aussi un niveau ASI (la condition 1 est évaluée en premier,
        // voir `LevelUpBlockRules.evaluate`).
        fakeRepository.levelDataByLevel = {
          7: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
          8: const LevelUpLevelData(
            choiceType: 'sort_domaine',
            automaticFeatures: [],
          ),
        };

        await pushPastAnnouncement(tester, 7);
        // Annonce déjà franchie, mais son `remainingLevelsLabel` reste
        // affiché sur l'étape "Points de vie" (voir `LevelUpHeader`).
        expect(find.text('Encore 1 niveau à valider ensuite'), findsOneWidget);

        await tester.tap(find.textContaining('VALEUR MOYENNE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Aptitudes -> Récapitulatif
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // applique, enchaîne niveau 8
        await tester.pumpAndSettle();

        // Le niveau 7 a bien été appliqué (écrit une seule fois) avant que
        // le chaînage ne bute sur le niveau 8 bloqué.
        expect(fakeRepository.applyLevelUpCalls, hasLength(1));

        // Le chaînage réaffiche d'abord l'annonce du niveau 8 (avant même de
        // savoir qu'il est bloqué, voir `_buildData`) : le joueur a atteint
        // ce niveau, indépendamment de la capacité de l'app à l'accompagner
        // sur son étape "Choix à faire".
        expect(find.text('Fiche personnage'), findsNothing);
        expect(find.text('MONTÉE DE NIVEAU'), findsOneWidget);
        expect(find.text('NIVEAU 8'), findsOneWidget);
        expect(find.text('Niveau 8 : choix requis'), findsNothing);

        await tester.tap(find.text('CONTINUER')); // annonce 8 -> blocage
        await tester.pumpAndSettle();

        // Jamais revenu à la fiche : le flux reste affiché sur l'écran de
        // blocage du niveau 8, pas de perte silencieuse du niveau validé.
        expect(find.text('Fiche personnage'), findsNothing);
        expect(find.text('NIVEAU ATTEINT'), findsOneWidget);
        expect(find.text('MONTÉE DE NIVEAU'), findsNothing);
        // `_targetLevel - 1` : le dernier niveau réellement validé (7), pas
        // le niveau bloqué (8).
        expect(find.text('NIVEAU 7'), findsOneWidget);
        expect(find.text('Niveau 8 : choix requis'), findsOneWidget);
        expect(
          find.text('Guerrier niveau 8 : Sort de domaine'),
          findsOneWidget,
        );

        await tester.tap(find.text('RETOUR À LA FICHE'));
        await tester.pumpAndSettle();
        expect(find.text('Fiche personnage'), findsOneWidget);
      },
    );

    testWidgets('un échec de applyLevelUp affiche un bandeau d\'erreur sur le '
        'récapitulatif, sans naviguer', (tester) async {
      fakeRepository.applyErrorToThrow = const CharacterFailure(
        'Impossible de sauvegarder. Réessayez.',
      );

      await pushPastAnnouncement(tester, 5);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(
        find.text('Impossible de sauvegarder. Réessayez.'),
        findsOneWidget,
      );
      expect(find.text('Fiche personnage'), findsNothing);
    });
  });

  group('annonce de niveau (increment 4)', () {
    testWidgets(
      "s'affiche en premier, avant l'étape \"Points de vie\" : détail des "
      'aptitudes automatiques, aucun contenu des étapes suivantes',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [
              CharacterClassFeature(
                id: 10,
                name: 'Attaque supplémentaire',
                level: 5,
              ),
            ],
          ),
        };

        await pushLevelUp(tester, 5);

        expect(find.text('MONTÉE DE NIVEAU'), findsOneWidget);
        expect(find.text('NIVEAU 5'), findsOneWidget);
        // Aucun `stepLabel` sur l'annonce (précède l'étape 1) et header
        // suivi directement de la carte de gains, sans sous-titre
        // intermédiaire.
        expect(find.textContaining('Étape'), findsNothing);
        expect(find.text('Nouvelle aptitude'), findsOneWidget);
        expect(find.text('Attaque supplémentaire'), findsOneWidget);
        // Rien de l'étape "Points de vie" (pas encore atteinte) : le gain
        // de PV dépend d'un choix jet/moyenne pas encore fait.
        expect(find.text('Dé de vie de la classe : d10'), findsNothing);
        expect(find.text('Points de vie maximum'), findsNothing);
      },
    );

    testWidgets('état vide du bloc "aptitudes automatiques" : réutilise '
        '_EmptyFeaturesState tel quel', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.levelDataByLevel = {
        5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };

      await pushLevelUp(tester, 5);

      expect(
        find.text('Aucune nouvelle aptitude de classe à ce niveau.'),
        findsOneWidget,
      );
    });

    testWidgets(
      '"Continuer" transitionne vers l\'étape "Points de vie" quand le '
      'niveau n\'est pas bloqué',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushLevelUp(tester, 5);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);
      },
    );

    testWidgets(
      '"Continuer" transitionne vers l\'écran de blocage quand le niveau '
      "l'est — l'annonce reste affichée en premier malgré le blocage "
      '(le joueur a atteint ce niveau, indépendamment du blocage)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(
            choiceType: 'sort_domaine',
            automaticFeatures: [],
          ),
        };

        await pushLevelUp(tester, 5);

        // L'annonce s'affiche d'abord, avant toute mention du blocage.
        expect(find.text('MONTÉE DE NIVEAU'), findsOneWidget);
        expect(find.text('Niveau 5 : choix requis'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Niveau 5 : choix requis'), findsOneWidget);
        expect(
          find.text('Guerrier niveau 5 : Sort de domaine'),
          findsOneWidget,
        );
      },
    );

    group('teasers "à venir dans les prochaines étapes"', () {
      testWidgets(
        'absents quand ni choix ni changement d\'emplacements de sorts à ce '
        'niveau',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetail;
          fakeRepository.levelDataByLevel = {
            5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
          };

          await pushLevelUp(tester, 5);

          expect(find.text('À venir dans les prochaines étapes'), findsNothing);
        },
      );

      testWidgets(
        'teaser "choix" seul (niveau ASI, classe non lanceuse) : libellé '
        'générique, jamais la valeur choisie (pas encore choisie), teaser '
        '"sorts" absent',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetailAtLevel(7);
          fakeRepository.levelDataByLevel = {
            8: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
          };

          await pushLevelUp(tester, 8);

          expect(
            find.text('À venir dans les prochaines étapes'),
            findsOneWidget,
          );
          expect(
            find.text('Un choix de Amélioration ou don vous attendra'),
            findsOneWidget,
          );
          expect(
            find.text('Vos emplacements de sorts vont évoluer'),
            findsNothing,
          );
        },
      );

      testWidgets(
        'teaser "sorts" seul (classe lanceuse, palier débloqué, pas de '
        'niveau ASI) : libellé générique, jamais les deltas exacts, teaser '
        '"choix" absent',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetail.copyWith(
            classes: [
              const CharacterDetailClassRow(
                classId: 3,
                hitDie: 8,
                className: 'Clerc',
                level: 4,
                isPrimary: true,
                savingThrowProficiencies: [],
              ),
            ],
            xp: 0,
          );
          fakeRepository.levelDataByLevel = {
            5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
          };

          await pushLevelUp(tester, 5);

          expect(
            find.text('À venir dans les prochaines étapes'),
            findsOneWidget,
          );
          expect(
            find.text('Vos emplacements de sorts vont évoluer'),
            findsOneWidget,
          );
          expect(find.textContaining('Un choix de'), findsNothing);
          // Jamais les deltas exacts (redondant avec l'étape "Sorts" qui
          // suit immédiatement) : ni "Niveau 3 débloqué" ni les wordings
          // spécifiques de `_spellSlotGainRow`.
          expect(find.text('Niveau 3 débloqué'), findsNothing);
        },
      );

      testWidgets('les deux teasers ensemble (niveau ASI ET changement '
          "d'emplacements de sorts au même niveau, classe lanceuse)", (
        tester,
      ) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 3,
              hitDie: 8,
              className: 'Clerc',
              level: 3,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          4: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushLevelUp(tester, 4);

        expect(
          find.text('Un choix de Amélioration ou don vous attendra'),
          findsOneWidget,
        );
        expect(
          find.text('Vos emplacements de sorts vont évoluer'),
          findsOneWidget,
        );
      });

      testWidgets('aucun teaser quand le niveau va en fait bloquer, même si '
          'spellSlotChanges est non vide (Clerc niveau 3, `choice_type` '
          'fictif non résolu — `sort_domaine`, valeur qui n\'existe pas '
          'vraiment en base, remplace l\'ancien exemple "Barde niveau 2" '
          'devenu obsolète depuis que ce chantier a levé le blocage des 4 '
          'classes "à sorts connus" — `spellSlotChanges` est calculé '
          'indépendamment du blocage, voir `level_up_provider.dart` : '
          "l'étape \"Sorts\" ne sera jamais atteinte cette session, l'annonce "
          'ne doit donc promettre aucune étape à venir)', (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 3,
              hitDie: 8,
              className: 'Clerc',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sort_domaine',
            automaticFeatures: [],
          ),
        };

        await pushLevelUp(tester, 3);

        // L'annonce s'affiche (le joueur a bien atteint ce niveau), mais
        // sans aucun teaser d'étape à venir : le niveau 3 va bloquer juste
        // après (`choice_type` non résolu), l'étape "Sorts" ne sera jamais
        // atteinte cette session malgré `spellSlotChanges.isNotEmpty` (Clerc
        // niveau 2 -> 3 débloque bien le palier de sorts de niveau 2).
        expect(find.text('MONTÉE DE NIVEAU'), findsOneWidget);
        expect(find.text('NIVEAU 3'), findsOneWidget);
        expect(find.text('À venir dans les prochaines étapes'), findsNothing);
        expect(
          find.text('Vos emplacements de sorts vont évoluer'),
          findsNothing,
        );
        expect(find.textContaining('Un choix de'), findsNothing);
      });
    });

    testWidgets(
      'chaînage multi-niveaux : une nouvelle annonce, avec son propre '
      'contenu, est réaffichée pour chaque niveau (pas seulement au '
      'premier)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 14000);
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 36,
          newCurrentHp: 32,
        );
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [
              CharacterClassFeature(
                id: 10,
                name: 'Attaque supplémentaire',
                level: 5,
              ),
            ],
          ),
          6: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [
              CharacterClassFeature(
                id: 11,
                name: 'Aptitude niveau 6',
                level: 6,
              ),
            ],
          ),
        };

        await pushLevelUp(tester, 5);
        // Annonce du niveau 5 : son propre contenu.
        expect(find.text('NIVEAU 5'), findsOneWidget);
        expect(find.text('Attaque supplémentaire'), findsOneWidget);

        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Aptitudes -> Récapitulatif
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // applique, enchaîne
        await tester.pumpAndSettle();

        // Nouvelle annonce pour le niveau 6, avec son propre contenu — pas
        // un résidu de celle du niveau 5.
        expect(find.text('NIVEAU 6'), findsOneWidget);
        expect(find.text('Aptitude niveau 6'), findsOneWidget);
        expect(find.text('Attaque supplémentaire'), findsNothing);
      },
    );
  });

  group('étape "Choix à faire" (increment 2)', () {
    /// Navigue jusqu'à l'étape "Choix à faire" en franchissant les étapes
    /// "Points de vie"/"Aptitudes" avec leurs valeurs par défaut.
    Future<void> pushToChoiceStep(WidgetTester tester, int level) async {
      await pushPastAnnouncement(tester, level);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
    }

    group('variante amélioration de caractéristique (ASI)', () {
      setUp(() {
        fakeRepository.detailToReturn = _baseDetailAtLevel(7);
        fakeRepository.levelDataByLevel = {
          8: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
      });

      testWidgets('totalSteps passe à 4, étape affichée avec instruction et '
          'compteur de points restants', (tester) async {
        await pushPastAnnouncement(tester, 8);
        expect(find.text('Étape 1 sur 4 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 2 sur 4 · Aptitudes de classe'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 3 sur 4 · Amélioration ou don'),
          findsOneWidget,
        );
        expect(
          find.text('Répartissez 2 points entre vos caractéristiques.'),
          findsOneWidget,
        );
        expect(find.text('Points restants : 2/2'), findsOneWidget);
      });

      testWidgets(
        '"Continuer" désactivé tant que le budget n\'est pas entièrement '
        'dépensé, activé une fois les 2 points répartis sur une seule '
        'caractéristique (+2)',
        (tester) async {
          await pushToChoiceStep(tester, 8);

          // "Continuer" désactivé initialement (0/2 dépensé) : tap sans
          // effet, toujours sur l'étape "Choix à faire".
          await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(
            find.text('Étape 3 sur 4 · Amélioration ou don'),
            findsOneWidget,
          );

          // Icônes "+" dans l'ordre canonique For/Dex/Con/Int/Sag/Cha : la
          // 1ʳᵉ est celle de Force.
          await tester.tap(find.byIcon(Icons.add).first);
          await tester.pumpAndSettle();
          expect(find.text('Points restants : 1/2'), findsOneWidget);

          await tester.tap(find.byIcon(Icons.add).first);
          await tester.pumpAndSettle();
          expect(find.text('Tous les points sont répartis.'), findsOneWidget);
          expect(find.textContaining('Points restants :'), findsNothing);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          // Récapitulatif : une seule caractéristique augmentée de 2.
          expect(find.text('Amélioration de caractéristique'), findsOneWidget);
          expect(find.text('Force +2'), findsOneWidget);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          final choice = fakeRepository.applyLevelUpCalls.single.choice!;
          expect(choice.kind, LevelUpChoiceKind.abilityScoreImprovement);
          expect(choice.abilityAllocations, {'str': 2});
        },
      );

      testWidgets(
        'répartition +1/+1 sur deux caractéristiques : le récapitulatif '
        'respecte l\'ordre canonique For/Dex/Con/Int/Sag/Cha, pas l\'ordre '
        'de saisie (ici Dextérité tapée avant Force)',
        (tester) async {
          await pushToChoiceStep(tester, 8);

          // Dextérité (2ᵉ icône "+") avant Force (1ʳᵉ icône "+").
          await tester.tap(find.byIcon(Icons.add).at(1));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.add).first);
          await tester.pumpAndSettle();

          expect(find.text('Tous les points sont répartis.'), findsOneWidget);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          expect(find.text('Force +1, Dextérité +1'), findsOneWidget);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          final choice = fakeRepository.applyLevelUpCalls.single.choice!;
          expect(choice.abilityAllocations, {'str': 1, 'dex': 1});
        },
      );

      testWidgets('"Retour" de l\'étape "Choix à faire" ramène à l\'étape '
          '"Aptitudes"', (tester) async {
        await pushToChoiceStep(tester, 8);

        await tester.tap(find.text('RETOUR'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 2 sur 4 · Aptitudes de classe'),
          findsOneWidget,
        );
      });

      testWidgets(
        'plafond de score à 20 : une caractéristique à 19 permet +1 mais ne '
        'permet pas un second +1 sur la même caractéristique une fois à 20, '
        'même s\'il reste du budget — docs/cahier-des-charges '
        '04-fonctionnalites-app-mobile.md section 6 point 3.',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetailAtLevel(7)
              .copyWith(abilityScores: {'str': 19, 'con': 14});

          await pushToChoiceStep(tester, 8);

          // 1er "+" sur Force (19 -> 20) : autorisé, budget 1/2 restant.
          await tester.tap(find.byIcon(Icons.add).first);
          await tester.pumpAndSettle();
          expect(find.text('19 → 20 (+1)'), findsOneWidget);
          expect(find.text('Points restants : 1/2'), findsOneWidget);

          // 2e "+" sur Force (déjà à 20) : doit être refusé malgré le
          // budget restant — ne doit PAS afficher "19 → 21 (+2)".
          await tester.tap(find.byIcon(Icons.add).first, warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(find.text('19 → 21 (+2)'), findsNothing);
          expect(find.text('19 → 20 (+1)'), findsOneWidget);
          expect(find.text('Points restants : 1/2'), findsOneWidget);
        },
      );

      testWidgets(
        'plafond de score à 20 : une caractéristique déjà à 20 ne peut plus '
        'être incrémentée du tout, même si le budget est entièrement '
        'disponible.',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetailAtLevel(7)
              .copyWith(abilityScores: {'wis': 20, 'con': 14});

          await pushToChoiceStep(tester, 8);

          // Sagesse (4e "+" dans l'ordre canonique For/Dex/Con/Int/Sag/Cha)
          // est déjà à 20 : le tap ne doit rien changer. `ensureVisible`
          // d'abord : cette ligne est sous le fold de la
          // SingleChildScrollView, un tap direct serait silencieusement
          // ignoré (hors zone de hit-test) et ne prouverait rien.
          final wisIncrement = find.byIcon(Icons.add).at(4);
          await tester.ensureVisible(wisIncrement);
          await tester.pumpAndSettle();
          await tester.tap(wisIncrement, warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(find.text('20 → 21 (+1)'), findsNothing);
          expect(find.text('Points restants : 2/2'), findsOneWidget);
        },
      );
    });

    group('variante sous-classe', () {
      setUp(() {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2);
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
            availableSubclasses: [
              LevelUpSubclassOption(
                id: 5,
                name: 'Champion',
                description: 'Un archétype simple et redoutable.',
              ),
              LevelUpSubclassOption(id: 8, name: 'Chevalier occulte'),
            ],
          ),
        };
      });

      testWidgets('liste les sous-classes avec description en sous-titre quand '
          'renseignée, sélection exclusive, récapitulatif et applyLevelUp '
          'corrects', (tester) async {
        await pushToChoiceStep(tester, 3);

        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
        expect(find.text('Choisissez une sous-classe.'), findsOneWidget);
        expect(find.text('Champion'), findsOneWidget);
        expect(find.text('Un archétype simple et redoutable.'), findsOneWidget);
        expect(find.text('Chevalier occulte'), findsOneWidget);

        // "Continuer" désactivé tant qu'aucune sous-classe n'est choisie.
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);

        await tester.tap(find.text('Champion'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Sous-classe'), findsOneWidget);
        expect(find.text('Champion'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final choice = fakeRepository.applyLevelUpCalls.single.choice!;
        expect(choice.kind, LevelUpChoiceKind.subclass);
        expect(choice.subclassId, 5);
      });
    });

    group('variante style de combat', () {
      setUp(() {
        fakeRepository.detailToReturn = _baseDetailAtLevel(1);
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(
            choiceType: 'style_combat',
            choiceClassFeatureId: 42,
            automaticFeatures: [],
          ),
        };
      });

      testWidgets(
        'liste les 6 options standard, sans sous-titre, récapitulatif et '
        'applyLevelUp corrects (character_class_options)',
        (tester) async {
          await pushToChoiceStep(tester, 2);

          expect(find.text('Étape 3 sur 4 · Style de combat'), findsOneWidget);
          expect(find.text('Choisissez un style de combat.'), findsOneWidget);
          for (final style in [
            'Archerie',
            'Défense',
            'Duel',
            'Combat à deux armes',
            'Combat à deux mains',
            'Protection',
          ]) {
            expect(find.text(style), findsOneWidget);
          }

          // "Duel" (tri alphabétique : 5ᵉ des 6 options) peut être hors du
          // viewport initial du `SingleChildScrollView` sur la taille
          // d'écran de test — `ensureVisible` le fait défiler avant le tap,
          // même pattern que "Dragons" ci-dessous.
          await tester.ensureVisible(find.text('Duel'));
          await tester.tap(find.text('Duel'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          expect(find.text('Style de combat'), findsOneWidget);
          expect(find.text('Duel'), findsOneWidget);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          final choice = fakeRepository.applyLevelUpCalls.single.choice!;
          expect(choice.kind, LevelUpChoiceKind.fightingStyle);
          expect(choice.classFeatureId, 42);
          expect(choice.chosenValue, 'Duel');
        },
      );
    });

    group('variante ennemi juré', () {
      setUp(() {
        fakeRepository.detailToReturn = _baseDetailAtLevel(5);
        fakeRepository.levelDataByLevel = {
          6: const LevelUpLevelData(
            choiceType: 'ennemi_jure',
            choiceClassFeatureId: 77,
            automaticFeatures: [],
          ),
        };
      });

      testWidgets(
        'liste les 12 types de créatures, récapitulatif et applyLevelUp '
        'corrects',
        (tester) async {
          await pushToChoiceStep(tester, 6);

          expect(find.text('Étape 3 sur 4 · Ennemi juré'), findsOneWidget);
          expect(find.text('Choisissez un ennemi juré.'), findsOneWidget);
          expect(find.text('Morts-vivants'), findsOneWidget);

          // 12 options : "Dragons" (5ᵉ) peut être hors du viewport initial
          // du `SingleChildScrollView` sur la taille d'écran de test —
          // `ensureVisible` le fait défiler avant le tap.
          await tester.ensureVisible(find.text('Dragons'));
          await tester.tap(find.text('Dragons'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          expect(find.text('Ennemi juré'), findsOneWidget);
          expect(find.text('Dragons'), findsOneWidget);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          final choice = fakeRepository.applyLevelUpCalls.single.choice!;
          expect(choice.kind, LevelUpChoiceKind.favoredEnemy);
          expect(choice.classFeatureId, 77);
          expect(choice.chosenValue, 'Dragons');
        },
      );
    });

    testWidgets(
      'état vide (cas défensif, 0 sous-classe disponible) : message dédié, '
      '"Continuer" durablement désactivé',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2);
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
          ),
        };

        await pushToChoiceStep(tester, 3);

        expect(
          find.text('Aucune option disponible pour ce choix.'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
      },
    );

    testWidgets(
      'chaînage : deux étapes "Choix à faire" de variante liste consécutives '
      '(style de combat niveau 5 puis ennemi juré niveau 6) — la sélection '
      "de la 1ère étape ne fuite pas dans la 2e (_resetChoiceState)",
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(xp: 14000);
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(
            choiceType: 'style_combat',
            choiceClassFeatureId: 50,
            automaticFeatures: [],
          ),
          6: const LevelUpLevelData(
            choiceType: 'ennemi_jure',
            choiceClassFeatureId: 60,
            automaticFeatures: [],
          ),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 36,
          newCurrentHp: 32,
        );

        await pushToChoiceStep(tester, 5);
        // "Duel" peut être hors du viewport initial (tri alphabétique),
        // même rationale que le test ci-dessus.
        await tester.ensureVisible(find.text('Duel'));
        await tester.tap(find.text('Duel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Duel'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Chaînage direct vers le niveau 6 : une nouvelle annonce d'abord
        // (increment 4), puis repasse par "Points de vie"/"Aptitudes" avant
        // de ré-atteindre l'étape "Choix à faire", cette fois pour
        // "ennemi_jure".
        expect(find.text('NIVEAU 6'), findsOneWidget);
        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Ennemi juré'), findsOneWidget);
        // Aucune tuile "Duel" sur cette étape (liste d'ennemis jurés) : si
        // `_selectedListOptionId` n'avait pas été remis à `null`, il
        // contiendrait toujours la chaîne 'Duel' — sans effet visible ici
        // faute de tuile correspondante, d'où la vérification directe du
        // bouton "Continuer" ci-dessous, qui doit rester désactivé tant
        // qu'aucun ennemi juré n'a été sélectionné pour CE niveau.
        expect(find.text('Duel'), findsNothing);
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4 · Ennemi juré'), findsOneWidget);

        await tester.ensureVisible(find.text('Dragons'));
        await tester.tap(find.text('Dragons'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Récapitulatif du niveau 6 : "Dragons" (ennemi juré fraîchement
        // choisi), jamais "Duel" (résidu du style de combat du niveau 5).
        expect(find.text('Ennemi juré'), findsOneWidget);
        expect(find.text('Dragons'), findsOneWidget);
        expect(find.text('Duel'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls, hasLength(2));
        final secondChoice = fakeRepository.applyLevelUpCalls[1].choice!;
        expect(secondChoice.kind, LevelUpChoiceKind.favoredEnemy);
        expect(secondChoice.chosenValue, 'Dragons');
      },
    );

    testWidgets(
      'chaînage : deux étapes ASI consécutives (niveau 4 puis niveau 8, '
      "chaînage forcé via applyResultToReturn) — l'allocation repart de "
      "zéro pour le 2e niveau (_resetChoiceState)",
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(3)
            .copyWith(xp: 34000);
        fakeRepository.levelDataByLevel = {
          4: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
          8: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 7,
          newMaxHp: 40,
          newCurrentHp: 36,
        );

        await pushToChoiceStep(tester, 4);
        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pumpAndSettle();
        expect(find.text('Tous les points sont répartis.'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Force +2'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Chaînage forcé vers le niveau 8 (résultat truqué newLevel: 7,
        // xp 34000 déverrouille déjà le niveau 8) : une nouvelle annonce
        // d'abord (increment 4), avant de repasser par "Points de
        // vie"/"Aptitudes".
        expect(find.text('NIVEAU 8'), findsOneWidget);
        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Budget repart à 2/2, aucune caractéristique déjà augmentée : si
        // `_abilityAllocations` n'avait pas été remis à `null`, le budget
        // du niveau 4 (déjà entièrement dépensé) resterait épuisé ici.
        expect(
          find.text('Étape 3 sur 4 · Amélioration ou don'),
          findsOneWidget,
        );
        expect(find.text('Points restants : 2/2'), findsOneWidget);
        expect(find.text('10 → 12 (+2)'), findsNothing);

        await tester.tap(find.byIcon(Icons.add).at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.add).at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Récapitulatif du niveau 8 : "Dextérité +2" uniquement, jamais de
        // "Force +2" résiduel du niveau 4.
        expect(find.text('Dextérité +2'), findsOneWidget);
        expect(find.text('Force +2'), findsNothing);
      },
    );
  });

  group('étape "Sorts" (increment 3)', () {
    /// Classe primaire "Clerc" (lanceur complet "préparé", jamais bloqué par
    /// `LevelUpBlockRules` quel que soit le niveau — voir
    /// `domain/level_up_block_reason.dart`) au niveau [level].
    CharacterDetailClassRow clercClass({required int level}) =>
        CharacterDetailClassRow(
          classId: 3,
          hitDie: 8,
          className: 'Clerc',
          level: level,
          isPrimary: true,
          savingThrowProficiencies: [],
        );

    testWidgets(
      '1 ligne (niveau 5, palier 3 débloqué) : étape numérotée 3 sur 4 '
      "(pas d'étape \"Choix à faire\" à ce niveau), wording \"Nouveaux "
      'emplacements de sorts", "Retour" ramène à "Aptitudes"',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [clercClass(level: 4)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 30,
          newCurrentHp: 26,
        );

        await pushPastAnnouncement(tester, 5);
        expect(find.text('Étape 1 sur 4 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 2 sur 4 · Aptitudes de classe'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 3 sur 4 · Emplacements de sorts'),
          findsOneWidget,
        );
        expect(
          find.text('Vos emplacements de sorts sont recalculés :'),
          findsOneWidget,
        );
        expect(find.text('Nouveaux emplacements de sorts'), findsOneWidget);
        expect(find.text('Niveau 3 débloqué'), findsOneWidget);

        // "Retour" : aucune étape "Choix à faire" à ce niveau -> "Aptitudes".
        await tester.tap(find.text('RETOUR'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 2 sur 4 · Aptitudes de classe'),
          findsOneWidget,
        );
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // "Continuer" toujours actif (pur recalcul automatique) -> mène au
        // récapitulatif, qui reprend le même bloc "Sorts".
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4'), findsNothing);
        expect(find.text('Nouveaux emplacements de sorts'), findsOneWidget);
        expect(find.text('Niveau 3 débloqué'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls, hasLength(1));
        expect(fakeRepository.applyLevelUpCalls.single.className, 'Clerc');
      },
    );

    testWidgets(
      '2 lignes (niveau 3) : palier 1 renforcé ET palier 2 débloqué dans la '
      'même étape, triées par niveau de sort croissant',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [clercClass(level: 2)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 3 sur 4 · Emplacements de sorts'),
          findsOneWidget,
        );
        expect(find.text('Emplacements de sorts renforcés'), findsOneWidget);
        expect(find.text('Niveau 1 : 3 → 4 (+1)'), findsOneWidget);
        expect(find.text('Nouveaux emplacements de sorts'), findsOneWidget);
        expect(find.text('Niveau 2 débloqué'), findsOneWidget);
      },
    );

    testWidgets(
      'étape absente pour une classe non lanceuse (Guerrier, scénario par '
      'défaut de ce fichier) : totalSteps reste 3',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 5);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Directement le récapitulatif (pas d'étape "Sorts" ni "Choix à
        // faire" à ce niveau) : aucun bloc "Sorts" affiché.
        expect(find.textContaining('Étape'), findsNothing);
        expect(find.text('Nouveaux emplacements de sorts'), findsNothing);
        expect(find.text('Emplacements de sorts renforcés'), findsNothing);
      },
    );

    testWidgets(
      'étape absente quand le recalcul ne change rien à ce niveau (niveau '
      '14, palier identique au niveau 13) même pour une classe lanceuse : '
      'saut direct au récapitulatif, cas défensif de la spec visuelle',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [clercClass(level: 13)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          14: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 14);
        // Niveau 14 : ni ASI (4/8/12/16/19), ni choice_type -> pas d'étape
        // "Choix à faire" non plus. totalSteps == 3 confirme qu'aucune étape
        // "Sorts" n'est comptée (sinon 4).
        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Directement le récapitulatif.
        expect(find.text('Étape 1 sur 3'), findsNothing);
        expect(find.text('Nouveaux emplacements de sorts'), findsNothing);
        expect(find.text('Emplacements de sorts renforcés'), findsNothing);
      },
    );

    testWidgets(
      'totalSteps == 5 quand "Choix à faire" (ASI) ET "Sorts" sont toutes '
      'les deux déclenchées au même niveau (niveau 8, Clerc — le niveau 4 ajoute désormais un sort mineur) : numérotation '
      '3/5 puis 4/5, "Retour" de "Sorts" ramène à "Choix à faire", '
      'récapitulatif dans l\'ordre PV -> Aptitudes -> Choix -> Sorts',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [clercClass(level: 7)],
          xp: 0,
        );
        // Niveau 8 : niveau ASI standard, sans choice_type déclaré ici — le
        // choix ASI est résolu indépendamment de `class_features`, voir
        // `LevelUpBlockRules.abilityScoreImprovementLevels`.
        fakeRepository.levelDataByLevel = {
          8: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 8,
          newMaxHp: 30,
          newCurrentHp: 26,
        );

        await pushPastAnnouncement(tester, 8);
        expect(find.text('Étape 1 sur 5 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 2 sur 5 · Aptitudes de classe'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 3 sur 5 · Amélioration ou don'),
          findsOneWidget,
        );

        // Répartit le budget ASI (+1 Force, 1ʳᵉ icône "+") pour activer
        // "Continuer".
        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pumpAndSettle();

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 4 sur 5 · Emplacements de sorts'),
          findsOneWidget,
        );
        expect(find.text('Emplacements de sorts renforcés'), findsOneWidget);
        expect(find.text('Niveau 4 : 1 → 2 (+1)'), findsOneWidget);

        // "Retour" de l'étape "Sorts" : ramène à "Choix à faire" (présente à
        // ce niveau), jamais directement à "Aptitudes".
        await tester.tap(find.text('RETOUR'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 3 sur 5 · Amélioration ou don'),
          findsOneWidget,
        );
        expect(find.text('Tous les points sont répartis.'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Récapitulatif : ordre PV -> Aptitudes -> Choix -> Sorts.
        expect(find.text('Points de vie maximum'), findsOneWidget);
        expect(find.text('Amélioration de caractéristique'), findsOneWidget);
        expect(find.text('Force +2'), findsOneWidget);
        expect(find.text('Emplacements de sorts renforcés'), findsOneWidget);
        expect(find.text('Niveau 4 : 1 → 2 (+1)'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Clerc');
        expect(applied.choice!.kind, LevelUpChoiceKind.abilityScoreImprovement);
      },
    );
  });

  group('étape "Sorts" — Artificier niveau 10 (3e cantrip RAW, D41 : '
      'régression du manque fonctionnel comblé par eb3ed8a)', () {
    CharacterDetailClassRow artificierClass({required int level}) =>
        CharacterDetailClassRow(
          classId: 13,
          hitDie: 8,
          className: 'Artificier',
          level: level,
          isPrimary: true,
          savingThrowProficiencies: const [],
        );

    const newArtificerCantrip = SpellOption(
      id: 900,
      name: 'Réparation',
      level: 0,
      school: 'Transmutation',
      castingTime: '1 action',
    );

    testWidgets("l'étape \"Sorts\" se déclenche (requiresSpellSelection) : avant "
        'eb3ed8a, SpellsKnownProgression.newCantripsAt(\'Artificier\', 10) '
        'retombait toujours sur 0 et cette étape était invisible — ce test '
        "aurait échoué sur l'ancien code (totalSteps 3, saut direct au "
        'récapitulatif)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [artificierClass(level: 9)],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        10: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.applyResultToReturn = const LevelUpApplyResult(
        newLevel: 10,
        newMaxHp: 50,
        newCurrentHp: 46,
      );
      fakeCreationRepository.spellCatalogByClassId = {
        13: const SpellCatalog(spells: [newArtificerCantrip]),
      };

      await pushPastAnnouncement(tester, 10);
      expect(find.text('Étape 1 sur 4 · Points de vie'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      expect(find.text('Étape 2 sur 4 · Aptitudes de classe'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      // Niveau 9 -> 10 : table d'emplacements de sorts identique (voir
      // `SpellSlotProgression._halfCasterSlots`), donc seul le 3e cantrip
      // RAW (`SpellsKnownProgression.cantripsKnownByLevel['Artificier']`)
      // déclenche cette étape — preuve que `requiresSpellSelection` ne
      // dépend pas des emplacements de sorts.
      expect(find.text('Étape 3 sur 4 · Sorts'), findsOneWidget);
      expect(find.text('SORTS MINEURS CONNUS'), findsOneWidget);
      // Un seul onglet visible (quota de sorts de niveau 1 nul : l'Artificier
      // prépare depuis toute sa liste, il ne "connaît" pas de sorts de
      // niveau 1 — voir `SpellsKnownProgression`) : pas de sélecteur d'onglet.
      expect(find.text('Mineurs'), findsNothing);

      // "Continuer" désactivé tant que le cantrip n'est pas choisi (quota 1).
      await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Étape 3 sur 4 · Sorts'), findsOneWidget);

      await tester.tap(find.text('Réparation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      // Récapitulatif : bloc "Nouveaux sorts mineurs" présent.
      expect(find.text('Nouveaux sorts mineurs'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.className, 'Artificier');
      expect(applied.initialSpellIds, [900]);
    });
  });

  group('étape "Sorts" — grimoire du Magicien niveau 2 -> 3 (F12 : sorts '
      'déjà connus jamais proposés comme « nouveaux »)', () {
    CharacterDetailClassRow magicienClass() => const CharacterDetailClassRow(
      classId: 4,
      hitDie: 6,
      className: 'Magicien',
      level: 2,
      isPrimary: true,
      savingThrowProficiencies: [],
    );

    CharacterSpellEntry known(int id, String name, int level) =>
        CharacterSpellEntry(
          id: id,
          name: name,
          level: level,
          school: 'Evocation',
          status: SpellStatus.prepared,
        );

    SpellOption option(int id, String name, int level) => SpellOption(
      id: id,
      name: name,
      level: level,
      school: 'Evocation',
      castingTime: '1 action',
    );

    Future<void> goToSpellsStep(WidgetTester tester) async {
      await pushPastAnnouncement(tester, 3);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
    }

    void arrange({
      required List<CharacterSpellEntry> spells,
      required List<SpellOption> catalog,
    }) {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [magicienClass()],
        spells: spells,
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.applyResultToReturn = const LevelUpApplyResult(
        newLevel: 3,
        newMaxHp: 30,
        newCurrentHp: 26,
      );
      fakeCreationRepository.spellCatalogByClassId = {
        4: SpellCatalog(spells: catalog),
      };
    }

    testWidgets('les sorts déjà au grimoire ne sont pas proposés ; choisir 2 '
        'vrais nouveaux sorts envoie exactement ces 2 identifiants à '
        "l'écriture", (tester) async {
      arrange(
        spells: [known(1, 'Absorption des elements', 1), known(2, 'Alarme', 1)],
        catalog: [
          option(1, 'Absorption des elements', 1),
          option(2, 'Alarme', 1),
          option(3, 'Bouclier', 1),
          option(4, 'Armure de mage', 1),
          option(5, 'Foulee brumeuse', 2),
        ],
      );

      await goToSpellsStep(tester);

      expect(find.text('NOUVEAUX SORTS CONNUS'), findsOneWidget);
      expect(find.text('0 / 2'), findsOneWidget);
      // Déjà au grimoire : jamais proposés.
      expect(find.text('Absorption des elements'), findsNothing);
      expect(find.text('Alarme'), findsNothing);
      expect(find.text('Bouclier'), findsOneWidget);
      expect(find.text('Armure de mage'), findsOneWidget);
      expect(find.text('Foulee brumeuse'), findsOneWidget);

      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Foulee brumeuse'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bouclier, Foulee brumeuse'),
        findsOneWidget,
        reason: 'le récapitulatif ne liste que de vrais ajouts',
      );

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.className, 'Magicien');
      expect(applied.initialSpellIds.toSet(), {3, 5});
    });

    testWidgets("quota plafonné quand il ne reste qu'un seul sort nouveau : "
        'badge « 0 / 1 », étape franchissable, un seul ajout écrit', (
      tester,
    ) async {
      arrange(
        spells: [known(1, 'Absorption des elements', 1), known(2, 'Alarme', 1)],
        catalog: [
          option(1, 'Absorption des elements', 1),
          option(2, 'Alarme', 1),
          option(3, 'Bouclier', 1),
        ],
      );

      await goToSpellsStep(tester);
      expect(find.text('0 / 1'), findsOneWidget);
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyLevelUpCalls.single.initialSpellIds, [3]);
    });

    testWidgets('seulement des sorts déjà connus disponibles : aucune tuile, '
        'étape franchissable, aucun sort annoncé ni écrit', (tester) async {
      arrange(
        spells: [known(1, 'Absorption des elements', 1), known(2, 'Alarme', 1)],
        catalog: [
          option(1, 'Absorption des elements', 1),
          option(2, 'Alarme', 1),
        ],
      );

      await goToSpellsStep(tester);
      expect(find.text('Absorption des elements'), findsNothing);
      expect(find.text('Alarme'), findsNothing);
      expect(find.text('0 / 0'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      expect(find.text('Nouveaux sorts appris'), findsNothing);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      expect(fakeRepository.applyLevelUpCalls.single.initialSpellIds, isEmpty);
    });
  });

  group('étape classDecision (multiclassage)', () {
    testWidgets(
      'invisible (saut direct à l\'annonce) quand aucune classe n\'est '
      'éligible au multiclassage (catalogue vide, comportement par défaut '
      'de tous les autres tests de ce fichier)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 18, 'con': 14},
        );
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        // Catalogue vide (défaut de `_FakeCharacterCreationRepository`) :
        // même avec Force 18 (Guerrier remplit son propre prérequis), aucune
        // classe candidate ne peut jamais être proposée.

        await pushLevelUp(tester, 5);

        expect(
          find.text(classDecisionInstruction),
          findsNothing,
          reason:
              'pushLevelUp aurait déjà tapé "Continuer" si cette étape '
              "s'était affichée, mais on vérifie explicitement qu'elle "
              "n'apparaît jamais.",
        );
        expect(find.text('MONTÉE DE NIVEAU'), findsOneWidget);
      },
    );

    testWidgets(
      'une classe éligible : tuiles "Continuer"/"Se multiclasser" affichées, '
      '"Continuer" présélectionné par défaut',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 2, name: 'Barbare', description: '', hitDie: 12),
          ],
        );
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
          1: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        expect(find.text(classDecisionInstruction), findsOneWidget);
        expect(find.text('Continuer en Guerrier'), findsOneWidget);
        expect(
          find.text('Vous progressez dans votre voie actuelle (niveau 4 → 5).'),
          findsOneWidget,
        );
        expect(find.text('Se multiclasser en Barbare'), findsOneWidget);
        expect(
          find.text(
            'Vous débutez au niveau 1 dans cette classe. Prérequis rempli : '
            'Force.',
          ),
          findsOneWidget,
        );
        // Pas de `stepLabel` ("Étape X sur N") sur cette phase.
        expect(find.textContaining('Étape'), findsNothing);

        // "Continuer" présélectionné : valider directement mène à l'annonce
        // (comportement historique, classe primaire).
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('NIVEAU 5'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Dé de vie de la classe : d10'), findsOneWidget);
      },
    );

    testWidgets(
      'plusieurs classes éligibles : une tuile par classe candidate',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'dex': 15, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 2, name: 'Barbare', description: '', hitDie: 12),
            ClassOption(id: 6, name: 'Roublard', description: '', hitDie: 8),
          ],
        );
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        expect(find.text('Se multiclasser en Barbare'), findsOneWidget);
        expect(find.text('Se multiclasser en Roublard'), findsOneWidget);
      },
    );

    testWidgets(
      'sélectionner "Se multiclasser" adapte les étapes PV/Aptitudes à la '
      'nouvelle classe (dé de vie, bandeau de contexte, maîtrises de '
      'multiclassage) et applyLevelUp reçoit classId/isMulticlassing '
      'corrects',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 2, name: 'Barbare', description: '', hitDie: 12),
          ],
        );
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 34,
          newCurrentHp: 30,
        );

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Barbare'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();

        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();

        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);
        expect(
          find.text('Dé de vie de Barbare (niveau 1) : d12'),
          findsOneWidget,
        );
        expect(
          find.text('Nouvelle classe : Barbare (niveau 1)'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 2 sur 3 · Aptitudes & maîtrises'),
          findsOneWidget,
        );
        expect(find.text('Maîtrises de multiclassage :'), findsOneWidget);
        expect(find.text('Nouvelle maîtrise'), findsWidgets);
        expect(find.text('Maîtrise des boucliers'), findsOneWidget);
        expect(
          find.text('Maîtrise des armes courantes et de guerre'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER')); // Aptitudes -> Récapitulatif
        await tester.pumpAndSettle();
        expect(
          find.text('Nouvelle classe : Barbare (niveau 1)'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER')); // applique
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.classId, 2);
        expect(applied.className, 'Barbare');
        expect(applied.isMulticlassing, isTrue);
      },
    );

    testWidgets(
      'écran de blocage en branche multiclasse : le niveau interpolé est '
      'celui DANS la nouvelle classe (1), jamais le niveau total du '
      'personnage',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'wis': 15, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 3, name: 'Clerc', description: '', hitDie: 8),
          ],
        );
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(
            choiceType: 'sort_domaine',
            automaticFeatures: [],
          ),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Clerc'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // annonce -> blocage
        await tester.pumpAndSettle();

        expect(find.text('Niveau 1 : choix requis'), findsOneWidget);
        expect(find.text('Clerc niveau 1 : Sort de domaine'), findsOneWidget);
      },
    );

    testWidgets(
      'sélection de sorts de départ (multiclassage dans une classe "à sorts '
      'connus") : "Continuer" désactivé tant que les quotas ne sont pas '
      'atteints, applyLevelUp reçoit les identifiants de sorts choisis',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'cha': 15, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 5, name: 'Barde', description: '', hitDie: 8),
          ],
        );
        fakeCreationRepository.spellCatalogByClassId = {
          5: const SpellCatalog(
            spells: [
              SpellOption(
                id: 100,
                name: 'Lumières dansantes',
                level: 0,
                school: 'Évocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 101,
                name: 'Prestidigitation',
                level: 0,
                school: 'Transmutation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 200,
                name: 'Charme-personne',
                level: 1,
                school: 'Enchantement',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 201,
                name: 'Détection de la magie',
                level: 1,
                school: 'Divination',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 202,
                name: 'Sommeil',
                level: 1,
                school: 'Enchantement',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 203,
                name: 'Vague tonnante',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 30,
          newCurrentHp: 26,
        );

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Barde'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Aptitudes -> Sorts
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Sorts'), findsOneWidget);
        expect(find.text('SORTS MINEURS CONNUS'), findsOneWidget);
        expect(find.text('0 / 2'), findsOneWidget);

        // "Continuer" désactivé initialement (aucun sort choisi).
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4 · Sorts'), findsOneWidget);

        await tester.tap(find.text('Lumières dansantes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Prestidigitation'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        // Quota cantrips atteint, mais pas encore le quota niveau 1 : le
        // bouton reste désactivé.
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4 · Sorts'), findsOneWidget);

        await tester.tap(find.text('Sorts'));
        await tester.pumpAndSettle();
        for (final spell in [
          'Charme-personne',
          'Détection de la magie',
          'Sommeil',
          'Vague tonnante',
        ]) {
          await tester.ensureVisible(find.text(spell));
          await tester.pumpAndSettle();
          await tester.tap(find.text(spell));
          await tester.pumpAndSettle();
        }
        expect(find.text('4 / 4'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // applique
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Barde');
        expect(applied.initialSpellIds.toSet(), {100, 101, 200, 201, 202, 203});
      },
    );

    testWidgets(
      'multiclassage en Rôdeur niveau 1 : PAS de sélection de sorts de '
      'départ (contrairement à Barde/Ensorceleur/Occultiste) — RAW 5e, le '
      'Rôdeur n\'a aucun sort/emplacement au niveau 1 (sa magie démarre au '
      'niveau 2), le quota de 2 de `SpellcastingRules.levelOneSpellQuotaFor` '
      "est une simplification propre à l'assistant de création qui ne "
      "s'applique pas ici : étape \"Sorts\" absente, totalSteps cohérent "
      'sans elle (3, comme pour une classe "préparée")',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'dex': 15, 'wis': 15, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 7, name: 'Rôdeur', description: '', hitDie: 10),
          ],
        );
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.applyResultToReturn = const LevelUpApplyResult(
          newLevel: 5,
          newMaxHp: 30,
          newCurrentHp: 26,
        );

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Rôdeur'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();

        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 2 sur 3 · Aptitudes & maîtrises'),
          findsOneWidget,
        );

        await tester.tap(
          find.text('CONTINUER'),
        ); // Aptitudes -> Récapitulatif (jamais "Sorts")
        await tester.pumpAndSettle();

        expect(find.textContaining('Sorts'), findsNothing);
        expect(
          find.text('Nouvelle classe : Rôdeur (niveau 1)'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER')); // applique
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Rôdeur');
        expect(applied.initialSpellIds, isEmpty);
      },
    );
  });

  group('étape classDecision : continuer une classe SECONDAIRE (personnage déjà '
      'multiclassé) — lève la limite "toujours la primaire, jamais la '
      'secondaire"', () {
    testWidgets(
      'personnage multiclassé (2 classes), catalogue de multiclassage vide '
      ': une tuile "Continuer" par classe possédée (primaire incluse), la '
      'primaire reste présélectionnée par défaut',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 4,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 6,
              hitDie: 8,
              className: 'Roublard',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
          ],
        );
        // Catalogue de classes vide (défaut de
        // `_FakeCharacterCreationRepository`) : aucune option de
        // multiclassage supplémentaire, seules les 2 tuiles "Continuer"
        // (une par classe déjà possédée) sont attendues.

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=7');
        await tester.pumpAndSettle();

        expect(find.text(classDecisionInstruction), findsOneWidget);
        expect(find.text('Continuer en Guerrier'), findsOneWidget);
        expect(
          find.text('Vous progressez dans votre voie actuelle (niveau 4 → 5).'),
          findsOneWidget,
        );
        expect(find.text('Continuer en Roublard'), findsOneWidget);
        expect(
          find.text('Vous progressez dans votre voie actuelle (niveau 2 → 3).'),
          findsOneWidget,
        );
        expect(find.textContaining('Se multiclasser'), findsNothing);

        // Aucune tuile secondaire tapée : "Continuer" reste présélectionné
        // sur la primaire (comportement historique, voir
        // `_ensureClassDecisionSelected` côté écran).
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
        await tester.pumpAndSettle();

        expect(find.text('Dé de vie de la classe : d10'), findsOneWidget);
      },
    );

    testWidgets('choisir de continuer la classe secondaire fait progresser SON '
        'niveau (pas celui de la primaire) : dé de vie de la bonne classe à '
        "l'étape Points de vie, applyLevelUp reçoit le classId de la classe "
        'secondaire ET isMulticlassing=false (continuer n\'est pas '
        'multiclasser)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 10,
            className: 'Guerrier',
            level: 4,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
          CharacterDetailClassRow(
            classId: 6,
            hitDie: 8,
            className: 'Roublard',
            level: 2,
            isPrimary: false,
            savingThrowProficiencies: [],
          ),
        ],
      );
      fakeRepository.applyResultToReturn = const LevelUpApplyResult(
        newLevel: 7,
        newMaxHp: 40,
        newCurrentHp: 36,
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      router.push('/characters/char-1/level-up?level=7');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continuer en Roublard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // annonce -> Points de vie
      await tester.pumpAndSettle();

      // Dé de vie du Roublard (d8), jamais celui du Guerrier (d10) : la
      // classe réellement ciblée par `data` est bien la secondaire.
      expect(find.text('Dé de vie de la classe : d8'), findsOneWidget);
      // Pas de bandeau "Nouvelle classe" : continuer une classe déjà
      // possédée n'est pas un multiclassage (`isMulticlassing` reste
      // faux), contrairement à "Se multiclasser".
      expect(find.textContaining('Nouvelle classe'), findsNothing);

      await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // Aptitudes -> Récapitulatif
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // applique
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.classId, 6);
      expect(applied.className, 'Roublard');
      expect(applied.isMulticlassing, isFalse);
    });

    testWidgets(
      '3 classes possédées : les 3 apparaissent comme options "Continuer"',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 3,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 6,
              hitDie: 8,
              className: 'Roublard',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 4,
              hitDie: 6,
              className: 'Magicien',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
          ],
        );

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=7');
        await tester.pumpAndSettle();

        expect(find.text('Continuer en Guerrier'), findsOneWidget);
        expect(find.text('Continuer en Roublard'), findsOneWidget);
        expect(find.text('Continuer en Magicien'), findsOneWidget);
      },
    );

    testWidgets(
      'classe secondaire choisie bloquée à SON niveau suivant : le message '
      'de blocage cite le niveau et le nom de la classe secondaire, jamais '
      'ceux de la primaire (même logique déjà établie pour la primaire, '
      'généralisée ici — voir `domain/level_up_block_reason.dart`)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 4,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 6,
              hitDie: 8,
              className: 'Roublard',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
          ],
        );
        // Niveau 3 = niveau interne SUIVANT du Roublard (2 + 1) : un
        // `choice_type` non résolu à ce niveau doit bloquer en citant le
        // Roublard, jamais le Guerrier (qui resterait à son niveau 4 ce
        // tour-ci, la primaire n'étant pas la classe choisie).
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sort_domaine',
            automaticFeatures: [],
          ),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=7');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continuer en Roublard'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // annonce -> blocage
        await tester.pumpAndSettle();

        expect(
          fakeRepository.fetchLevelUpLevelDataCalls,
          [5, 3],
          reason:
              "premier appel (5) : previsualisation par defaut de la primaire "
              "(Guerrier niveau 4 + 1) avant tout commit, pour le sous-titre "
              "'bloque' eventuel de sa tuile -- voir '_continueOptionTile' "
              "cote ecran. Second appel (3), apres avoir commis le Roublard : "
              "le niveau interne interroge doit alors etre celui DANS le "
              "Roublard (2 + 1 = 3), jamais un niveau du Guerrier.",
        );
        expect(find.text('Niveau 3 : choix requis'), findsOneWidget);
        expect(
          find.text('Roublard niveau 3 : Sort de domaine'),
          findsOneWidget,
        );
        expect(find.textContaining('Guerrier niveau'), findsNothing);
      },
    );
  });

  group('régression : continuer la classe primaire après un multiclassage', () {
    testWidgets(
      '"Continuer" sur la classe primaire interroge le vrai niveau interne '
      'suivant de la primaire (niveau actuel + 1), jamais le niveau TOTAL + 1 '
      'du personnage, dès qu\'une classe secondaire existe déjà — chemin de '
      'jeu normal après tout multiclassage, pas un cas limite',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 4,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 6,
              hitDie: 8,
              className: 'Roublard',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        // Niveau TOTAL du personnage = 4 (Guerrier) + 1 (Roublard) = 5 :
        // l'appelant réel (liste des personnages) passerait donc
        // `initialTargetLevel: 6` (total + 1) pour la prochaine montée de
        // niveau — alors que le vrai niveau suivant DANS la classe primaire
        // (Guerrier) est 5 (4 + 1), pas 6. Seul le niveau 5 doit être
        // interrogé/affiché pour la classe qui progresse réellement.
        fakeRepository.levelDataByLevel = {
          5: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [
              CharacterClassFeature(
                id: 20,
                name: 'Vrai niveau 5 (Guerrier)',
                level: 5,
              ),
            ],
          ),
          6: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [
              CharacterClassFeature(
                id: 21,
                name: 'Faux niveau 6 (bug)',
                level: 6,
              ),
            ],
          ),
        };

        await pushLevelUp(tester, 6);

        // Catalogue de classes vide (défaut) : aucune option de
        // multiclassage n'est proposée, "Continuer" est le seul chemin —
        // exactement le cas décrit par la régression.
        expect(find.text(classDecisionInstruction), findsNothing);

        expect(
          fakeRepository.fetchLevelUpLevelDataCalls,
          [5],
          reason:
              'le niveau interrogé doit être celui DANS la classe primaire '
              '(4 + 1 = 5), jamais le niveau TOTAL + 1 du personnage (6).',
        );
        expect(find.text('NIVEAU 6'), findsOneWidget); // niveau TOTAL, inchangé
        expect(find.text('Vrai niveau 5 (Guerrier)'), findsOneWidget);
        expect(find.text('Faux niveau 6 (bug)'), findsNothing);
      },
    );
  });

  group('sous-mode "don" (alternative a l\'ASI)', () {
    const featOption = LevelUpFeatOption(
      id: 55,
      name: 'Robuste',
      description:
          'Votre total de points de vie maximum augmente de 2, et '
          'augmente de 2 supplementaires a chaque fois que vous gagnez un '
          'niveau dans cette classe.',
    );

    Future<void> pushToChoiceStep(WidgetTester tester, int level) async {
      await pushPastAnnouncement(tester, level);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      fakeRepository.detailToReturn = _baseDetailAtLevel(7);
      fakeRepository.levelDataByLevel = {
        8: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.featsToReturn = const [featOption];
    });
    testWidgets(
      'toggle "Choisir un don" : Continuer desactive tant qu aucun don '
      'n est selectionne, puis ecrit LevelUpChoiceSelection.feat (jamais '
      'une repartition de caracteristiques) ; recapitulatif titre "Don"',
      (tester) async {
        await pushToChoiceStep(tester, 8);

        expect(find.text('Etape 3 sur 4 . Amelioration ou don'), findsNothing);
        expect(
          find.text('Étape 3 sur 4 · Amélioration ou don'),
          findsOneWidget,
        );
        expect(
          find.text('Répartissez 2 points entre vos caractéristiques.'),
          findsOneWidget,
        );

        await tester.tap(find.text('CHOISIR UN DON'));
        await tester.pumpAndSettle();

        expect(find.text('Choisissez un don.'), findsOneWidget);
        expect(find.text('Robuste'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Choisissez un don.'), findsOneWidget);

        await tester.tap(find.text('Robuste'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Don'), findsOneWidget);
        expect(find.text('Robuste'), findsOneWidget);
        expect(find.text('Amélioration de caractéristique'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final choice = fakeRepository.applyLevelUpCalls.single.choice!;
        expect(choice.kind, LevelUpChoiceKind.abilityScoreImprovement);
        expect(choice.featId, 55);
        expect(choice.abilityAllocations, isNull);
      },
    );
    testWidgets(
      'basculer entre Repartir +2 et Choisir un don preserve la selection '
      'de chacun (les deux sous-choix restent en memoire simultanement, '
      'jamais effaces par la bascule)',
      (tester) async {
        await pushToChoiceStep(tester, 8);

        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pumpAndSettle();
        expect(find.text('Points restants : 1/2'), findsOneWidget);

        await tester.tap(find.text('CHOISIR UN DON'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Robuste'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('RÉPARTIR +2'));
        await tester.pumpAndSettle();
        expect(find.text('Points restants : 1/2'), findsOneWidget);

        await tester.tap(find.text('CHOISIR UN DON'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Amélioration ou don'), findsNothing);
        expect(find.text('Don'), findsOneWidget);
        expect(find.text('Robuste'), findsOneWidget);
      },
    );
    testWidgets(
      'etiquettes P13 : pastille Epopee/Campagne seulement sur ces dons, '
      'aucun don masque ni grise, tous choisissables',
      (tester) async {
        fakeRepository.featsToReturn = const [
          LevelUpFeatOption(
            id: 1,
            name: 'Faveur du destin',
            description: 'd',
            tag: FeatTag.epic,
          ),
          LevelUpFeatOption(
            id: 2,
            name: 'Frappe des geants',
            description: 'd',
            tag: FeatTag.campaign,
          ),
          LevelUpFeatOption(id: 3, name: 'Vigilant', description: 'd'),
        ];

        await pushToChoiceStep(tester, 8);
        await tester.tap(find.text('CHOISIR UN DON'));
        await tester.pumpAndSettle();

        expect(find.byType(FeatTagBadge), findsNWidgets(2));
        expect(find.text('Épopée'), findsOneWidget);
        expect(find.text('Campagne'), findsOneWidget);
        expect(find.text('Faveur du destin'), findsOneWidget);
        expect(find.text('Frappe des geants'), findsOneWidget);
        expect(find.text('Vigilant'), findsOneWidget);

        await tester.tap(find.text('Faveur du destin'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check), findsOneWidget);
      },
    );
    testWidgets(
      'bouton info ouvre le panneau Infos du don (description complete, '
      'prerequis) ; sa fermeture ne modifie pas la selection en cours',
      (tester) async {
        fakeRepository.featsToReturn = const [
          LevelUpFeatOption(
            id: 60,
            name: 'Vigilant',
            description:
                'Vous ne pouvez jamais etre surpris tant que vous etes '
                'conscient.',
            prerequisiteText: 'Sagesse 13 ou plus',
          ),
        ];

        await pushToChoiceStep(tester, 8);
        await tester.tap(find.text('CHOISIR UN DON'));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('VIGILANT'), findsOneWidget);
        expect(
          find.text(
            'Vous ne pouvez jamais etre surpris tant que vous etes '
            'conscient.',
          ),
          findsOneWidget,
        );
        expect(find.text('Prérequis : Sagesse 13 ou plus'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(find.text('Choisissez un don.'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Choisissez un don.'), findsOneWidget);
      },
    );
  });
  group('etape "Invocations" (Occultiste)', () {
    CharacterDetailClassRow occultisteClass({required int level}) =>
        CharacterDetailClassRow(
          classId: 9,
          hitDie: 8,
          className: 'Occultiste',
          level: level,
          isPrimary: true,
          savingThrowProficiencies: const [],
        );

    testWidgets(
      'niveau 2 (choice_type invocation en base, jamais bloquant, jamais '
      'une etape Choix a faire) : enchaine Sorts (delta positif) puis '
      'Invocations, quota effectif 2, pluriel au recapitulatif, '
      'applyLevelUp recoit les 2 invocationIds ET le sort choisi',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 1)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(
            choiceType: 'invocation',
            automaticFeatures: [],
          ),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          9: const SpellCatalog(
            spells: [
              SpellOption(
                id: 300,
                name: 'Armure de mage',
                level: 1,
                school: 'Abjuration',
                castingTime: '1 action',
              ),
            ],
          ),
        };
        fakeRepository.invocationsToReturn = const [
          LevelUpInvocationOption(
            id: 401,
            name: 'Agile esquive',
            description: '',
          ),
          LevelUpInvocationOption(
            id: 402,
            name: 'Bete familiere',
            description: '',
          ),
          LevelUpInvocationOption(
            id: 403,
            name: 'Vue dans les tenebres',
            description: '',
          ),
        ];

        await pushPastAnnouncement(tester, 2);
        expect(find.text('Étape 1 sur 5 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 5 · Sorts'), findsOneWidget);
        await tester.tap(find.text('Armure de mage'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Invocations'), findsOneWidget);
        expect(find.text('0 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 4 sur 5 · Invocations'), findsOneWidget);

        await tester.tap(find.text('Agile esquive'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Vue dans les tenebres'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouveaux sorts appris'), findsOneWidget);
        expect(find.text('Armure de mage'), findsOneWidget);
        expect(find.text('Nouvelles invocations occultistes'), findsOneWidget);
        expect(
          find.text('Agile esquive, Vue dans les tenebres'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Occultiste');
        expect(applied.initialSpellIds, [300]);
        expect(applied.invocationIds.toSet(), {401, 403});
      },
    );
    testWidgets(
      'bouton info ouvre le panneau d\'information du sort candidat de '
      'l\'etape Sorts (description complete) ; sa fermeture ne modifie '
      'pas la selection en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 1)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(
            choiceType: 'invocation',
            automaticFeatures: [],
          ),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          9: const SpellCatalog(
            spells: [
              SpellOption(
                id: 300,
                name: 'Armure de mage',
                level: 1,
                school: 'Abjuration',
                castingTime: '1 action',
                description:
                    'Vous touchez une creature consentante qui ne porte '
                    "pas d'armure.",
              ),
            ],
          ),
        };
        fakeRepository.invocationsToReturn = const [
          LevelUpInvocationOption(
            id: 401,
            name: 'Agile esquive',
            description: '',
          ),
        ];

        await pushPastAnnouncement(tester, 2);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 5 · Sorts'), findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('ARMURE DE MAGE'), findsOneWidget);
        expect(
          find.text(
            "Vous touchez une creature consentante qui ne porte pas "
            "d'armure.",
          ),
          findsOneWidget,
        );

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        // Fermer le panneau ne modifie pas la sélection en cours (toujours
        // "0 / 1") ; le sort reste sélectionnable normalement ensuite.
        expect(find.text('Étape 3 sur 5 · Sorts'), findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Armure de mage'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
    testWidgets(
      'niveau 18 (delta 1, pas etape Sorts a ce niveau) : quota effectif '
      '1, Continuer desactive puis active, singulier au recapitulatif',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 17)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.invocationsToReturn = const [
          LevelUpInvocationOption(
            id: 501,
            name: 'Ailes du diable',
            description: '',
          ),
          LevelUpInvocationOption(
            id: 502,
            name: 'Vision dans les tenebres',
            description: '',
          ),
        ];

        await pushPastAnnouncement(tester, 18);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Invocations'), findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 4 · Invocations'), findsOneWidget);

        await tester.tap(find.text('Ailes du diable'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouvelle invocation occultiste'), findsOneWidget);
        expect(find.text('Ailes du diable'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.invocationIds, [501]);
      },
    );

    testWidgets(
      'quota effectif 0 (personnage ayant epuise toutes les invocations en '
      'base) : etat vide affiche, Continuer actif immediatement, aucune '
      'invocation ecrite',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 17)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.invocationsToReturn = const [];

        await pushPastAnnouncement(tester, 18);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('0 / 0'), findsOneWidget);
        expect(
          find.text(
            'Vous connaissez déjà toutes les invocations occultistes '
            'disponibles.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.textContaining('invocation occultiste'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.invocationIds, isEmpty);
      },
    );
    testWidgets(
      'bouton info ouvre le panneau Infos de l\'invocation (description '
      'complete, prerequis textuel) ; sa fermeture ne modifie pas la '
      'selection en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 17)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.invocationsToReturn = const [
          LevelUpInvocationOption(
            id: 501,
            name: 'Ailes du diable',
            description:
                'Vous faites apparaitre des ailes membraneuses dans votre '
                'dos.',
            prerequisiteText: 'Niveau 15',
          ),
        ];

        await pushPastAnnouncement(tester, 18);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Invocations'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('AILES DU DIABLE'), findsOneWidget);
        expect(
          find.text(
            'Vous faites apparaitre des ailes membraneuses dans votre dos.',
          ),
          findsOneWidget,
        );
        expect(find.text('Prérequis : Niveau 15'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Ailes du diable'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
  });

  group('Occultiste : sorts etendus du patron (extends_list)', () {
    CharacterDetailClassRow occultisteClass({int? subclassId}) =>
        CharacterDetailClassRow(
          classId: 9,
          hitDie: 8,
          className: 'Occultiste',
          level: 5,
          isPrimary: true,
          savingThrowProficiencies: const [],
          subclassId: subclassId,
        );

    PatronExtendedSpell patron(
      int id,
      String name,
      int level,
      int classLevel,
    ) => PatronExtendedSpell(
      spell: SpellOption(
        id: id,
        name: name,
        level: level,
        school: 'Ecole',
        castingTime: '1 action',
      ),
      classLevel: classLevel,
    );

    setUp(() {
      fakeRepository.levelDataByLevel = {
        6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeCreationRepository.spellCatalogByClassId = {
        9: const SpellCatalog(
          spells: [
            SpellOption(
              id: 300,
              name: 'Armure de mage',
              level: 1,
              school: 'Abjuration',
              castingTime: '1 action',
            ),
          ],
        ),
      };
      fakePactRepository.patronSpells = {
        40: [
          patron(350, 'Mains brulantes', 1, 1),
          patron(351, 'Fracasser', 2, 3),
          patron(352, 'Boule de feu', 3, 5),
          // Pas encore atteint : niveau d'Occultiste 7 requis.
          patron(353, 'Mur de feu', 4, 7),
        ],
      };
    });

    Future<void> goToSpellsStep(WidgetTester tester) async {
      await pushPastAnnouncement(tester, 6);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'patron connu : les sorts accessibles au niveau cible sont ajoutes aux '
      'candidats (marques "Patron"), choisir un sort du patron l ecrit comme '
      'sort connu ordinaire',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(subclassId: 40)],
          xp: 0,
        );

        await goToSpellsStep(tester);

        expect(fakePactRepository.patronRequests.single, [40]);
        expect(find.text('Armure de mage'), findsOneWidget);
        expect(find.text('Mains brulantes'), findsOneWidget);
        expect(find.text('Fracasser'), findsOneWidget);
        expect(find.text('Boule de feu'), findsOneWidget);
        expect(find.text('Mur de feu'), findsNothing);
        expect(find.textContaining('· Patron'), findsNWidgets(3));

        await tester.tap(find.text('Fracasser'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.initialSpellIds, [351]);
      },
    );

    testWidgets('sans patron : candidats de la liste de classe inchanges', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [occultisteClass()],
        xp: 0,
      );

      await goToSpellsStep(tester);

      expect(fakePactRepository.patronRequests.single, isEmpty);
      expect(find.text('Armure de mage'), findsOneWidget);
      expect(find.text('Mains brulantes'), findsNothing);
      expect(find.textContaining('· Patron'), findsNothing);
    });
  });

  group('etape "Disciplines elementaires" (Moine, Voie des quatre elements) — '
      'correctif bug bloquant', () {
    testWidgets(
      'niveau 3 (bug original : choix de sous-classe ET 1er palier de '
      'disciplines dans la meme montee de niveau) : le niveau 3 ne '
      'bloque plus, enchaine Sous-classe puis Disciplines elementaires '
      'une fois "Voie des quatre elements" choisie, quota effectif 2, '
      'pluriel au recapitulatif, applyLevelUp recoit les 2 noms',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 20,
              hitDie: 8,
              className: 'Moine',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
            availableSubclasses: [
              LevelUpSubclassOption(id: 66, name: 'Voie des quatre éléments'),
              LevelUpSubclassOption(id: 67, name: 'Voie de la main ouverte'),
            ],
          ),
        };
        fakeRepository.elementalDisciplinesToReturn = const [
          LevelUpElementalDisciplineOption(
            id: 701,
            name: 'Souffle du dragon',
            description: '',
          ),
          LevelUpElementalDisciplineOption(
            id: 702,
            name: 'Patience de la montagne',
            description: '',
          ),
          LevelUpElementalDisciplineOption(
            id: 703,
            name: 'Fureur de la tempête',
            description: '',
          ),
        ];

        // Avant le correctif, ce niveau restait bloqué indéfiniment
        // ('discipline_elementaire' absent de resolvedChoiceTypes) : la
        // seule assertion "l'écran de blocage n'apparaît jamais" suffit à
        // couvrir la régression, le reste du test couvre le flux complet.
        //
        // "Étape 1 sur 4" (pas 5) à ce stade : la sous-classe n'est pas
        // encore choisie, donc l'étape "Disciplines élémentaires" ne compte
        // pas encore dans le total (voir la régression corrigée en revue de
        // code — `_hasElementalDisciplinesStep` dépend désormais de la
        // sous-classe EFFECTIVEMENT choisie, jamais d'une supposition
        // optimiste avant le choix) ; le total passe à 5 une fois "Voie des
        // quatre éléments" choisie, voir plus bas.
        await pushPastAnnouncement(tester, 3);
        expect(find.textContaining('bloqu'), findsNothing);
        expect(find.text('Étape 1 sur 4 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // "sur 4" ici aussi (pas encore 5) : la sous-classe n'est pas
        // encore choisie à ce point, voir le commentaire plus haut.
        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
        await tester.tap(find.text('Voie des quatre éléments'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 4 sur 5 · Disciplines élémentaires'),
          findsOneWidget,
        );
        expect(find.text('0 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 4 sur 5 · Disciplines élémentaires'),
          findsOneWidget,
        );

        await tester.tap(find.text('Souffle du dragon'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fureur de la tempête'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouvelles disciplines élémentaires'), findsOneWidget);
        expect(
          find.text('Souffle du dragon, Fureur de la tempête'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Moine');
        expect(applied.elementalDisciplineNames.toSet(), {
          'Souffle du dragon',
          'Fureur de la tempête',
        });
      },
    );

    testWidgets('niveau 6 (sous-classe deja connue, pas de choix simultane) : '
        'delta 1, quota effectif 1, singulier au recapitulatif', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [
          const CharacterDetailClassRow(
            classId: 20,
            hitDie: 8,
            className: 'Moine',
            level: 5,
            isPrimary: true,
            savingThrowProficiencies: [],
            subclassId: 66,
            subclassName: 'Voie des quatre éléments',
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.elementalDisciplinesToReturn = const [
        LevelUpElementalDisciplineOption(
          id: 704,
          name: 'Pas du vent',
          description: '',
        ),
      ];

      await pushPastAnnouncement(tester, 6);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(
        find.text('Étape 3 sur 4 · Disciplines élémentaires'),
        findsOneWidget,
      );
      expect(find.text('0 / 1'), findsOneWidget);

      await tester.tap(find.text('Pas du vent'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Nouvelle discipline élémentaire'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyLevelUpCalls.single.elementalDisciplineNames, [
        'Pas du vent',
      ]);
    });
    testWidgets(
      'bouton info ouvre le panneau Infos de la discipline elementaire '
      '(description complete) ; sa fermeture ne modifie pas la selection '
      'en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 20,
              hitDie: 8,
              className: 'Moine',
              level: 5,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 66,
              subclassName: 'Voie des quatre éléments',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.elementalDisciplinesToReturn = const [
          LevelUpElementalDisciplineOption(
            id: 704,
            name: 'Pas du vent',
            description:
                'Vous pouvez utiliser votre action pour vous deplacer a '
                'une vitesse egale au double de votre vitesse.',
          ),
        ];

        await pushPastAnnouncement(tester, 6);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          find.text('Étape 3 sur 4 · Disciplines élémentaires'),
          findsOneWidget,
        );
        // La description complète est déjà affichée en subtitle de la
        // tuile (`CheckableOptionTile` ne tronque pas le subtitle) — une
        // seule occurrence tant que le panneau n'est pas ouvert.
        final descriptionFinder = find.text(
          'Vous pouvez utiliser votre action pour vous deplacer a une '
          'vitesse egale au double de votre vitesse.',
        );
        expect(descriptionFinder, findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('PAS DU VENT'), findsOneWidget);
        expect(descriptionFinder, findsNWidgets(2));

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(descriptionFinder, findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Pas du vent'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
  });

  group('etape "Disciplines elementaires" — regression : un Moine d\'une AUTRE '
      'sous-classe (Voie de la main ouverte) ne doit JAMAIS la declencher '
      '(bug corrige en revue de code : seul className == \'Moine\' etait '
      'teste, jamais la sous-classe)', () {
    void expectNoElementalDisciplinesMention() {
      expect(find.textContaining('Disciplines élémentaires'), findsNothing);
      expect(find.textContaining('discipline élémentaire'), findsNothing);
      expect(
        find.textContaining(
          'Vous connaissez déjà toutes les disciplines élémentaires',
        ),
        findsNothing,
      );
    }

    testWidgets('niveau 3 (choix de sous-classe dans la meme montee de niveau, '
        '"Voie des quatre elements" candidate au meme choix) : en '
        'choisissant "Voie de la main ouverte", le chainage se recalcule '
        'APRES le choix et sabsente de letape', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [
          const CharacterDetailClassRow(
            classId: 20,
            hitDie: 8,
            className: 'Moine',
            level: 2,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        3: const LevelUpLevelData(
          choiceType: 'sous_classe',
          automaticFeatures: [],
          availableSubclasses: [
            LevelUpSubclassOption(id: 66, name: 'Voie des quatre éléments'),
            LevelUpSubclassOption(id: 67, name: 'Voie de la main ouverte'),
          ],
        ),
      };

      await pushPastAnnouncement(tester, 3);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
      await tester.tap(find.text('Voie de la main ouverte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      // Directement au récapitulatif, jamais à "Disciplines élémentaires".
      expectNoElementalDisciplinesMention();

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.className, 'Moine');
      expect(applied.elementalDisciplineNames, isEmpty);
    });

    for (final level in [6, 11, 17]) {
      testWidgets('niveau $level (sous-classe "Voie de la main ouverte" deja '
          'connue, pas de choix simultane) : aucune etape, aucun message, '
          'meme si le delta RAW de disciplines connues est strictement '
          'positif a ce niveau', (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            CharacterDetailClassRow(
              classId: 20,
              hitDie: 8,
              className: 'Moine',
              level: level - 1,
              isPrimary: true,
              savingThrowProficiencies: const [],
              subclassId: 67,
              subclassName: 'Voie de la main ouverte',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          level: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [],
          ),
        };

        await pushPastAnnouncement(tester, level);
        expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(
          find.text('Étape 2 sur 3 · Aptitudes de classe'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Directement au récapitulatif, jamais à "Disciplines élémentaires".
        expectNoElementalDisciplinesMention();

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Moine');
        expect(applied.elementalDisciplineNames, isEmpty);
      });
    }
  });

  group('etape "Manoeuvres" (Guerrier, Maitre de guerre)', () {
    testWidgets(
      'niveau 3 (choix de sous-classe ET 1er palier de manoeuvres dans la '
      'meme montee de niveau) : enchaine Sous-classe puis Manoeuvres une '
      'fois "Maître de guerre" choisie, quota effectif 3, pluriel au '
      'recapitulatif, applyLevelUp recoit les 3 noms',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
            availableSubclasses: [
              LevelUpSubclassOption(id: 80, name: 'Maître de guerre'),
              LevelUpSubclassOption(id: 81, name: 'Champion'),
            ],
          ),
        };
        fakeRepository.maneuversToReturn = const [
          LevelUpManeuverOption(id: 901, name: 'Feinte', description: ''),
          LevelUpManeuverOption(
            id: 902,
            name: 'Attaque déconcertante',
            description: '',
          ),
          LevelUpManeuverOption(id: 903, name: 'Parade', description: ''),
          LevelUpManeuverOption(
            id: 904,
            name: 'Repli précipité',
            description: '',
          ),
        ];

        // "Étape 1 sur 4" (pas 5) à ce stade : la sous-classe n'est pas
        // encore choisie, donc l'étape "Manœuvres" ne compte pas encore
        // dans le total — même rationale que le correctif Moine (voir
        // `_hasManeuversStep`).
        await pushPastAnnouncement(tester, 3);
        expect(find.textContaining('bloqu'), findsNothing);
        expect(find.text('Étape 1 sur 4 · Points de vie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
        await tester.tap(find.text('Maître de guerre'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Manœuvres'), findsOneWidget);
        expect(find.text('0 / 3'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 4 sur 5 · Manœuvres'), findsOneWidget);

        await tester.tap(find.text('Feinte'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Parade'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Repli précipité'));
        await tester.pumpAndSettle();
        expect(find.text('3 / 3'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouvelles manœuvres'), findsOneWidget);
        expect(find.text('Feinte, Parade, Repli précipité'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Guerrier');
        expect(applied.maneuverNames.toSet(), {
          'Feinte',
          'Parade',
          'Repli précipité',
        });
      },
    );

    testWidgets(
      'niveau 7 (sous-classe deja connue, pas de choix simultane, delta RAW '
      '2) mais catalogue epuise a 1 candidate restante : quota effectif 1 '
      '(jamais le delta RAW brut), singulier au recapitulatif',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 6,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 80,
              subclassName: 'Maître de guerre',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          7: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.maneuversToReturn = const [
          LevelUpManeuverOption(id: 905, name: 'Harcèlement', description: ''),
        ];

        await pushPastAnnouncement(tester, 7);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Manœuvres'), findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);

        await tester.tap(find.text('Harcèlement'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouvelle manœuvre'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.maneuverNames, [
          'Harcèlement',
        ]);
      },
    );
    testWidgets(
      'bouton info ouvre le panneau Infos de la manoeuvre (description '
      'complete) ; sa fermeture ne modifie pas la selection en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 6,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 80,
              subclassName: 'Maître de guerre',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          7: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.maneuversToReturn = const [
          LevelUpManeuverOption(
            id: 905,
            name: 'Harcèlement',
            description:
                'Quand vous touchez une creature avec une attaque d\'arme, '
                'vous pouvez depenser un dé de supériorité pour la harceler.',
          ),
        ];

        await pushPastAnnouncement(tester, 7);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Manœuvres'), findsOneWidget);
        // La description complète est déjà affichée en subtitle de la
        // tuile (`CheckableOptionTile` ne tronque pas le subtitle,
        // contrairement à `SelectableOptionTile`) — une seule occurrence
        // tant que le panneau n'est pas ouvert.
        final descriptionFinder = find.text(
          'Quand vous touchez une creature avec une attaque d\'arme, '
          'vous pouvez depenser un dé de supériorité pour la harceler.',
        );
        expect(descriptionFinder, findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('HARCÈLEMENT'), findsOneWidget);
        // 2 occurrences désormais : celle du subtitle de la tuile (toujours
        // affichée derrière le panneau) + celle du panneau "Infos".
        expect(descriptionFinder, findsNWidgets(2));

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(descriptionFinder, findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Harcèlement'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
  });

  group('etape "Manoeuvres" — regression : un Guerrier d\'un AUTRE '
      'archetype (Champion) ne doit JAMAIS la declencher (meme bug deja '
      'trouve et corrige pour le Moine : seul className == \'Guerrier\' ne '
      'doit jamais suffire, la sous-classe effective doit aussi etre '
      'testee)', () {
    void expectNoManeuversMention() {
      expect(find.textContaining('Manœuvres'), findsNothing);
      expect(find.textContaining('manœuvre'), findsNothing);
      expect(
        find.textContaining('Vous connaissez déjà toutes les manœuvres'),
        findsNothing,
      );
    }

    testWidgets('niveau 3 (choix de sous-classe dans la meme montee de niveau, '
        '"Maître de guerre" candidate au meme choix) : en choisissant '
        '"Champion", le chainage se recalcule APRES le choix et s\'absente '
        'de l\'etape', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [
          const CharacterDetailClassRow(
            classId: 1,
            hitDie: 10,
            className: 'Guerrier',
            level: 2,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        3: const LevelUpLevelData(
          choiceType: 'sous_classe',
          automaticFeatures: [],
          availableSubclasses: [
            LevelUpSubclassOption(id: 80, name: 'Maître de guerre'),
            LevelUpSubclassOption(id: 81, name: 'Champion'),
          ],
        ),
      };

      await pushPastAnnouncement(tester, 3);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
      await tester.tap(find.text('Champion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      // Directement au récapitulatif, jamais à "Manœuvres".
      expectNoManeuversMention();

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.className, 'Guerrier');
      expect(applied.maneuverNames, isEmpty);
    });

    for (final level in [7, 10, 15]) {
      testWidgets(
        'niveau $level (sous-classe "Champion" deja connue, pas de choix '
        'simultane) : aucune etape, aucun message, meme si le delta RAW de '
        'manoeuvres connues est strictement positif a ce niveau',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetail.copyWith(
            classes: [
              CharacterDetailClassRow(
                classId: 1,
                hitDie: 10,
                className: 'Guerrier',
                level: level - 1,
                isPrimary: true,
                savingThrowProficiencies: const [],
                subclassId: 81,
                subclassName: 'Champion',
              ),
            ],
            xp: 0,
          );
          fakeRepository.levelDataByLevel = {
            level: const LevelUpLevelData(
              choiceType: null,
              automaticFeatures: [],
            ),
          };

          await pushPastAnnouncement(tester, level);
          expect(find.text('Étape 1 sur 3 · Points de vie'), findsOneWidget);

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();
          expect(
            find.text('Étape 2 sur 3 · Aptitudes de classe'),
            findsOneWidget,
          );

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          // Directement au récapitulatif, jamais à "Manœuvres".
          expectNoManeuversMention();

          await tester.tap(find.text('CONTINUER'));
          await tester.pumpAndSettle();

          final applied = fakeRepository.applyLevelUpCalls.single;
          expect(applied.className, 'Guerrier');
          expect(applied.maneuverNames, isEmpty);
        },
      );
    }
  });

  group('etape "Tirs arcaniques" (Guerrier, Archer arcanique)', () {
    testWidgets(
      'niveau 3 (choix de sous-classe ET 1er palier de tirs arcaniques dans '
      'la meme montee de niveau) : enchaine Sous-classe puis Tirs '
      'arcaniques une fois "Archer arcanique" choisie, quota effectif 2, '
      'applyLevelUp recoit les 2 noms',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
            availableSubclasses: [
              LevelUpSubclassOption(id: 50, name: 'Archer arcanique'),
              LevelUpSubclassOption(id: 81, name: 'Champion'),
            ],
          ),
        };
        fakeRepository.arcaneShotsToReturn = const [
          LevelUpArcaneShotOption(id: 1, name: 'Tir explosif', description: ''),
          LevelUpArcaneShotOption(
            id: 2,
            name: 'Décharge foudroyante',
            description: '',
          ),
          LevelUpArcaneShotOption(id: 3, name: 'Tir perçant', description: ''),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
        await tester.tap(find.text('Archer arcanique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Tirs arcaniques'), findsOneWidget);
        expect(find.text('0 / 2'), findsOneWidget);

        await tester.tap(find.text('Décharge foudroyante'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tir perçant'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Décharge foudroyante, Tir perçant'), findsOneWidget);
        expect(find.text('Nouveaux tirs arcaniques'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Guerrier');
        expect(applied.arcaneShotNames.toSet(), {
          'Décharge foudroyante',
          'Tir perçant',
        });
      },
    );
    testWidgets(
      'niveau 7 (sous-classe deja connue, pas de choix simultane) mais '
      'catalogue epuise a 1 tir arcanique restant : quota effectif 1, '
      'singulier au recapitulatif',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 6,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 50,
              subclassName: 'Archer arcanique',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          7: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.arcaneShotsToReturn = const [
          LevelUpArcaneShotOption(
            id: 2,
            name: 'Décharge foudroyante',
            description: '',
          ),
        ];

        await pushPastAnnouncement(tester, 7);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Tirs arcaniques'), findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Décharge foudroyante'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouveau tir arcanique'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.arcaneShotNames, [
          'Décharge foudroyante',
        ]);
      },
    );
    testWidgets(
      'bouton info ouvre le panneau Infos du tir arcanique (description '
      'complete) ; sa fermeture ne modifie pas la selection en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 6,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 50,
              subclassName: 'Archer arcanique',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          7: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.arcaneShotsToReturn = const [
          LevelUpArcaneShotOption(
            id: 2,
            name: 'Décharge foudroyante',
            description:
                'La cible et chaque creature a 3 metres d\'elle doivent '
                'reussir un jet de sauvegarde de Constitution.',
          ),
        ];

        await pushPastAnnouncement(tester, 7);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Tirs arcaniques'), findsOneWidget);
        final descriptionFinder = find.text(
          'La cible et chaque creature a 3 metres d\'elle doivent reussir '
          'un jet de sauvegarde de Constitution.',
        );
        expect(descriptionFinder, findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('DÉCHARGE FOUDROYANTE'), findsOneWidget);
        expect(descriptionFinder, findsNWidgets(2));

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(descriptionFinder, findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Décharge foudroyante'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
  });

  group('etape "Tirs arcaniques" — regression : un Guerrier d\'un AUTRE '
      'archetype (Champion) ne doit JAMAIS la declencher (meme bug deja '
      'trouve et corrige pour le Moine/Maitre de guerre)', () {
    for (final level in [3, 7, 10, 15, 18]) {
      testWidgets('niveau $level (sous-classe "Champion" deja connue) : aucune '
          'etape, aucun message, meme si le delta RAW de tirs arcaniques '
          'connus est strictement positif a ce niveau', (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: level - 1,
              isPrimary: true,
              savingThrowProficiencies: const [],
              subclassId: 81,
              subclassName: 'Champion',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          level: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [],
          ),
        };

        await pushPastAnnouncement(tester, level);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Tirs arcaniques'), findsNothing);
        expect(find.textContaining('tir arcanique'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.arcaneShotNames, isEmpty);
      });
    }
  });

  group('etape "Runes" (Guerrier, Chevalier runique)', () {
    testWidgets(
      'niveau 3 (choix de sous-classe ET 1er palier de runes dans la meme '
      'montee de niveau) : seules les runes min_level=3 sont candidates, '
      'quota effectif 2',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
            availableSubclasses: [
              LevelUpSubclassOption(id: 52, name: 'Chevalier runique'),
              LevelUpSubclassOption(id: 81, name: 'Champion'),
            ],
          ),
        };
        // Simule la résolution déjà faite côté repository (min_level
        // <= targetLevel) : au niveau 3, seules les 2 runes min_level=3
        // sont renvoyées par `fetchAvailableRunes`.
        fakeRepository.runesToReturn = const [
          LevelUpRuneOption(id: 1, name: 'Rune de Cloué', description: ''),
          LevelUpRuneOption(id: 2, name: 'Rune de Feu', description: ''),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Sous-classe'), findsOneWidget);
        await tester.tap(find.text('Chevalier runique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Runes'), findsOneWidget);
        expect(find.text('0 / 2'), findsOneWidget);

        await tester.tap(find.text('Rune de Cloué'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rune de Feu'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Nouvelles runes'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.runeNames.toSet(), {'Rune de Cloué', 'Rune de Feu'});
      },
    );

    testWidgets(
      'niveau 18 ("Maître des runes", capstone) : le delta RAW (3) force la '
      'selection de TOUTES les runes restantes, sans octroi automatique '
      'silencieux',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 17,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 52,
              subclassName: 'Chevalier runique',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.runesToReturn = const [
          LevelUpRuneOption(id: 3, name: 'Rune de Géant', description: ''),
          LevelUpRuneOption(id: 4, name: 'Rune de Protection', description: ''),
          LevelUpRuneOption(id: 5, name: 'Rune de Terreur', description: ''),
        ];

        await pushPastAnnouncement(tester, 18);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('0 / 3'), findsOneWidget);
        await tester.tap(find.text('Rune de Géant'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rune de Protection'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rune de Terreur'));
        await tester.pumpAndSettle();
        expect(find.text('3 / 3'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.runeNames.toSet(), {
          'Rune de Géant',
          'Rune de Protection',
          'Rune de Terreur',
        });
      },
    );
    testWidgets(
      'bouton info ouvre le panneau Infos de la rune (description complete) '
      '; sa fermeture ne modifie pas la selection en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 17,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 52,
              subclassName: 'Chevalier runique',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        // Catalogue épuisé à 1 candidate restante (même procédé que
        // [_effectiveRuneQuota] : quota effectif = min(deltaRAW, 1) = 1).
        fakeRepository.runesToReturn = const [
          LevelUpRuneOption(
            id: 3,
            name: 'Rune de Géant',
            description:
                'Vous pouvez activer cette rune pour devenir Agrandi, '
                'comme sous l\'effet du sort Agrandissement/Réduction.',
          ),
        ];

        await pushPastAnnouncement(tester, 18);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('0 / 1'), findsOneWidget);
        final descriptionFinder = find.text(
          'Vous pouvez activer cette rune pour devenir Agrandi, comme '
          'sous l\'effet du sort Agrandissement/Réduction.',
        );
        expect(descriptionFinder, findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('RUNE DE GÉANT'), findsOneWidget);
        expect(descriptionFinder, findsNWidgets(2));

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(descriptionFinder, findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Rune de Géant'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
    testWidgets('niveau 18 ("Maître des runes") mais catalogue epuise a 1 rune '
        'restante : quota effectif 1, singulier au recapitulatif', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [
          const CharacterDetailClassRow(
            classId: 1,
            hitDie: 10,
            className: 'Guerrier',
            level: 17,
            isPrimary: true,
            savingThrowProficiencies: [],
            subclassId: 52,
            subclassName: 'Chevalier runique',
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.runesToReturn = const [
        LevelUpRuneOption(id: 3, name: 'Rune de Géant', description: ''),
      ];

      await pushPastAnnouncement(tester, 18);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('0 / 1'), findsOneWidget);
      await tester.tap(find.text('Rune de Géant'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Nouvelle rune'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyLevelUpCalls.single.runeNames, [
        'Rune de Géant',
      ]);
    });
  });

  group('etape "Runes" — regression : un Guerrier d\'un AUTRE archetype '
      '(Champion) ne doit JAMAIS la declencher', () {
    for (final level in [3, 10, 18]) {
      testWidgets('niveau $level (sous-classe "Champion" deja connue) : aucune '
          'etape, aucun message', (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: level - 1,
              isPrimary: true,
              savingThrowProficiencies: const [],
              subclassId: 81,
              subclassName: 'Champion',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          level: const LevelUpLevelData(
            choiceType: null,
            automaticFeatures: [],
          ),
        };

        await pushPastAnnouncement(tester, level);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Runes'), findsNothing);
        expect(find.textContaining('rune'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.runeNames, isEmpty);
      });
    }
  });

  group('etape "Infusions" (Artificier)', () {
    testWidgets(
      'niveau 2 (premier palier, rien de connu encore) : quota 4, aucune '
      'section d\'echange (rien a echanger)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 13,
              hitDie: 8,
              className: 'Artificier',
              level: 1,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownInfusionNamesToReturn = const [];
        fakeRepository.infusionsToReturn = const [
          LevelUpInfusionOption(
            id: 1,
            name: 'Armure renforcée',
            description: '',
          ),
          LevelUpInfusionOption(id: 2, name: 'Lame enchantée', description: ''),
          LevelUpInfusionOption(
            id: 3,
            name: 'Anneau de protection +1',
            description: '',
          ),
          LevelUpInfusionOption(
            id: 4,
            name: 'Baguette du magicien guerrier',
            description: '',
          ),
        ];

        await pushPastAnnouncement(tester, 2);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        // Étape "Sorts" intercalée : l'Artificier est traité comme un
        // demi-lanceur (même table que Paladin/Rôdeur, D41) qui débloque son
        // premier emplacement de sort au niveau 2 — aucune sélection requise
        // ici (aucun cantrip/sort connu en jeu pour l'Artificier), un simple
        // "Continuer" suffit.
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Infusions'), findsOneWidget);
        expect(find.text('0 / 4'), findsOneWidget);
        expect(find.textContaining('REMPLACER UNE INFUSION'), findsNothing);

        for (final name in [
          'Armure renforcée',
          'Lame enchantée',
          'Anneau de protection +1',
          'Baguette du magicien guerrier',
        ]) {
          await tester.tap(find.text(name));
          await tester.pumpAndSettle();
        }
        expect(find.text('4 / 4'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Nouvelles infusions'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Artificier');
        expect(applied.infusionNames.toSet(), {
          'Armure renforcée',
          'Lame enchantée',
          'Anneau de protection +1',
          'Baguette du magicien guerrier',
        });
        expect(applied.infusionSwap, isNull);
      },
    );

    testWidgets(
      'niveau 3 (delta nul, mais au moins une infusion deja connue) : '
      'etape "Infusions" affichee UNIQUEMENT pour la section "echange" '
      '(RAW-exact, divergence assumee D93) — remplacer une infusion connue '
      'par une autre',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 13,
              hitDie: 8,
              className: 'Artificier',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownInfusionNamesToReturn = const ['Armure renforcée'];
        fakeRepository.infusionsToReturn = const [
          LevelUpInfusionOption(id: 2, name: 'Lame enchantée', description: ''),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        // Étape "Sorts" intercalée (même rationale que le test niveau 2 :
        // l'Artificier débloque aussi un nouveau palier d'emplacements au
        // niveau 3, table demi-lanceur Paladin/Rôdeur).
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Infusions'), findsOneWidget);
        // Aucun quota de nouvelles infusions à ce niveau (delta nul).
        expect(find.textContaining('NOUVELLES INFUSIONS'), findsNothing);
        expect(find.textContaining('REMPLACER UNE INFUSION'), findsOneWidget);

        await tester.tap(find.text('Armure renforcée'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lame enchantée'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.infusionNames, isEmpty);
        expect(applied.infusionSwap?.removedName, 'Armure renforcée');
        expect(applied.infusionSwap?.addedName, 'Lame enchantée');
      },
    );
    testWidgets(
      'bouton info ouvre le panneau Infos de l\'infusion (description '
      'complete, prerequis de support d\'objet) ; sa fermeture ne modifie '
      'pas la selection en cours',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 13,
              hitDie: 8,
              className: 'Artificier',
              level: 1,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownInfusionNamesToReturn = const [];
        fakeRepository.infusionsToReturn = const [
          LevelUpInfusionOption(
            id: 1,
            name: 'Armure renforcée',
            description:
                'Vous infusez un objet qu\'une creature peut porter ou '
                'tenir dans une main.',
            prerequisiteText: 'Armure (sans armure lourde)',
          ),
        ];

        await pushPastAnnouncement(tester, 2);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        // Étape "Sorts" intercalée (même rationale que les tests
        // précédents de ce groupe).
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Infusions'), findsOneWidget);
        // La description complète est déjà affichée en subtitle de la
        // tuile, suivie du prérequis de support d'objet.
        final descriptionFinder = find.text(
          'Vous infusez un objet qu\'une creature peut porter ou tenir '
          'dans une main.\nArmure (sans armure lourde)',
        );
        expect(descriptionFinder, findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('ARMURE RENFORCÉE'), findsOneWidget);
        expect(
          find.text(
            'Vous infusez un objet qu\'une creature peut porter ou tenir '
            'dans une main.',
          ),
          findsOneWidget,
        );
        expect(
          find.text('Prérequis : Armure (sans armure lourde)'),
          findsOneWidget,
        );

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(descriptionFinder, findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Armure renforcée'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
    testWidgets('niveau 2 (premier palier) mais catalogue epuise a 1 infusion '
        'restante : quota effectif 1, singulier au recapitulatif', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [
          const CharacterDetailClassRow(
            classId: 13,
            hitDie: 8,
            className: 'Artificier',
            level: 1,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        2: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.knownInfusionNamesToReturn = const [];
      fakeRepository.infusionsToReturn = const [
        LevelUpInfusionOption(id: 1, name: 'Armure renforcée', description: ''),
      ];

      await pushPastAnnouncement(tester, 2);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      // Étape "Sorts" intercalée (même rationale que les autres tests de
      // ce groupe).
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Étape 4 sur 5 · Infusions'), findsOneWidget);
      expect(find.text('0 / 1'), findsOneWidget);
      await tester.tap(find.text('Armure renforcée'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Nouvelle infusion'), findsOneWidget);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyLevelUpCalls.single.infusionNames, [
        'Armure renforcée',
      ]);
    });
  });

  group('etape "Metamagie" (Ensorceleur)', () {
    testWidgets(
      'niveau 3 (premier palier) : quota 2, pas de section d\'echange '
      '(rien a echanger)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 12,
              hitDie: 6,
              className: 'Ensorceleur',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownMetamagicNamesToReturn = const [];
        fakeRepository.metamagicOptionsToReturn = const [
          LevelUpMetamagicOption(id: 1, name: 'Sort discret', description: ''),
          LevelUpMetamagicOption(id: 2, name: 'Sort prolongé', description: ''),
        ];
        fakeCreationRepository.spellCatalogByClassId = {
          12: const SpellCatalog(
            spells: [
              SpellOption(
                id: 500,
                name: 'Projectile magique',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Étape "Sorts" intercalée (1 nouveau sort connu à ce niveau,
        // delta de cantrips nul — voir `spells_known_progression.dart`).
        await tester.tap(find.text('Projectile magique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Métamagie'), findsOneWidget);
        expect(find.text('0 / 2'), findsOneWidget);
        expect(find.textContaining('REMPLACER UNE OPTION'), findsNothing);

        await tester.tap(find.text('Sort discret'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sort prolongé'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Nouvelles options de Métamagie'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Ensorceleur');
        expect(applied.metamagicNames.toSet(), {
          'Sort discret',
          'Sort prolongé',
        });
        expect(applied.metamagicSwap, isNull);
      },
    );

    testWidgets(
      'niveau 2 (premier palier EDITION 2024, avance d\'un niveau par '
      'rapport a 2014) : quota 2, pas de section d\'echange (rien a '
      'echanger) — chantier "choix d\'edition 2014/2024 par personnage", '
      '`MetamagicKnownProgression.metamagicKnownByLevel2024`',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          edition: '2024',
          classes: [
            const CharacterDetailClassRow(
              classId: 12,
              hitDie: 6,
              className: 'Ensorceleur',
              level: 1,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownMetamagicNamesToReturn = const [];
        fakeRepository.metamagicOptionsToReturn = const [
          LevelUpMetamagicOption(id: 1, name: 'Sort discret', description: ''),
          LevelUpMetamagicOption(id: 2, name: 'Sort prolongé', description: ''),
        ];
        fakeCreationRepository.spellCatalogByClassId = {
          12: const SpellCatalog(
            spells: [
              SpellOption(
                id: 500,
                name: 'Projectile magique',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 2);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Étape "Sorts" intercalée — même rationale que le test niveau 3
        // (2014) ci-dessus.
        await tester.tap(find.text('Projectile magique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Métamagie'), findsOneWidget);
        expect(find.text('0 / 2'), findsOneWidget);
        expect(find.textContaining('REMPLACER UNE OPTION'), findsNothing);

        await tester.tap(find.text('Sort discret'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sort prolongé'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Ensorceleur');
        expect(applied.metamagicNames.toSet(), {
          'Sort discret',
          'Sort prolongé',
        });
        expect(applied.metamagicSwap, isNull);
      },
    );

    testWidgets(
      'niveau 2 EDITION 2014 (defaut) : aucune etape "Metamagie" (le premier '
      'palier 2014 est au niveau 3, pas 2 — non-regression du correctif '
      'edition)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 12,
              hitDie: 6,
              className: 'Ensorceleur',
              level: 1,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          2: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownMetamagicNamesToReturn = const [];
        fakeCreationRepository.spellCatalogByClassId = {
          12: const SpellCatalog(
            spells: [
              SpellOption(
                id: 500,
                name: 'Projectile magique',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 2);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Projectile magique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.textContaining('· Métamagie'), findsNothing);
      },
    );

    testWidgets('niveau 14 (delta nul, mais au moins une option deja connue), '
        'personnage EDITION 2024 : etape "Metamagie" affichee UNIQUEMENT '
        'pour l\'echange (D93) — remplacer une option connue par une autre '
        '(chantier "choix d\'edition 2014/2024 par personnage" : l\'echange '
        'n\'existe RAW qu\'en edition 2024, texte 2014 PHB verifie sans '
        'clause d\'echange)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        edition: '2024',
        classes: [
          const CharacterDetailClassRow(
            classId: 12,
            hitDie: 6,
            className: 'Ensorceleur',
            level: 13,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        14: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      fakeRepository.knownMetamagicNamesToReturn = const ['Sort discret'];
      fakeRepository.metamagicOptionsToReturn = const [
        LevelUpMetamagicOption(id: 2, name: 'Sort prolongé', description: ''),
      ];

      await pushPastAnnouncement(tester, 14);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Étape 3 sur 4 · Métamagie'), findsOneWidget);
      expect(find.textContaining('NOUVELLES OPTIONS'), findsNothing);
      expect(find.textContaining('REMPLACER UNE OPTION'), findsOneWidget);

      await tester.tap(find.text('Sort discret'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sort prolongé'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.metamagicNames, isEmpty);
      expect(applied.metamagicSwap?.removedName, 'Sort discret');
      expect(applied.metamagicSwap?.addedName, 'Sort prolongé');
    });

    testWidgets(
      'niveau 14 (delta nul, au moins une option deja connue), personnage '
      'EDITION 2014 (defaut de CharacterDetail) : l\'etape "Metamagie" '
      'n\'est JAMAIS affichee (ni nouvelles options, ni echange) — le '
      'texte 2014 PHB n\'a aucune clause d\'echange, contrairement a 2024',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 12,
              hitDie: 6,
              className: 'Ensorceleur',
              level: 13,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          14: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownMetamagicNamesToReturn = const ['Sort discret'];
        fakeRepository.metamagicOptionsToReturn = const [
          LevelUpMetamagicOption(id: 2, name: 'Sort prolongé', description: ''),
        ];

        await pushPastAnnouncement(tester, 14);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.textContaining('· Métamagie'), findsNothing);
        expect(find.textContaining('REMPLACER UNE OPTION'), findsNothing);
        expect(find.textContaining('NOUVELLES OPTIONS'), findsNothing);
      },
    );
    testWidgets(
      'niveau 3 (premier palier) mais catalogue epuise a 1 option restante : '
      'quota effectif 1, singulier au recapitulatif',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 12,
              hitDie: 6,
              className: 'Ensorceleur',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.knownMetamagicNamesToReturn = const [];
        fakeRepository.metamagicOptionsToReturn = const [
          LevelUpMetamagicOption(id: 1, name: 'Sort discret', description: ''),
        ];
        fakeCreationRepository.spellCatalogByClassId = {
          12: const SpellCatalog(
            spells: [
              SpellOption(
                id: 500,
                name: 'Projectile magique',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Étape "Sorts" intercalée (même rationale que les autres tests de
        // ce groupe).
        await tester.tap(find.text('Projectile magique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Métamagie'), findsOneWidget);
        expect(find.text('0 / 1'), findsOneWidget);
        await tester.tap(find.text('Sort discret'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Nouvelle option de Métamagie'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.metamagicNames, [
          'Sort discret',
        ]);
      },
    );
  });

  group('etape "Expertise" (Barde/Roublard)', () {
    testWidgets(
      'Barde niveau 3 : quota 2 parmi les competences deja maitrisees, '
      'pas de substitution outils (Barde uniquement)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 7,
              hitDie: 8,
              className: 'Barde',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Discrétion',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
            CharacterSkillRow(
              id: 2,
              name: 'Persuasion',
              abilityId: 'cha',
              proficiency: 'competente',
            ),
            CharacterSkillRow(
              id: 3,
              name: 'Arcanes',
              abilityId: 'int',
              proficiency: 'aucune',
            ),
          ],
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          7: const SpellCatalog(
            spells: [
              SpellOption(
                id: 700,
                name: 'Vague tonnante',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        // Étape "Sorts" intercalée (1 nouveau sort connu à ce niveau,
        // delta de cantrips nul).
        await tester.tap(find.text('Vague tonnante'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Expertise'), findsOneWidget);
        expect(find.text('Arcanes'), findsNothing);
        expect(find.textContaining('Outils de voleur'), findsNothing);

        await tester.tap(find.text('Discrétion'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Persuasion'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Expertises'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.expertiseSkillIds.toSet(), {1, 2});
        expect(applied.expertiseThievesToolsSubstitution, isFalse);
      },
    );

    testWidgets(
      'Barde niveau 3 : une seule competence "competente" disponible (quota '
      'RAW 2 jamais atteignable) — le bouton CONTINUER doit rester grise '
      'tant que cette unique selection n\'est pas faite, puis devenir '
      'actionnable sans attendre un second choix impossible (regression du '
      'quota plafonne au catalogue disponible, voir '
      '[_effectiveExpertiseSkillQuota])',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 7,
              hitDie: 8,
              className: 'Barde',
              level: 2,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Discrétion',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
            CharacterSkillRow(
              id: 3,
              name: 'Arcanes',
              abilityId: 'int',
              proficiency: 'aucune',
            ),
          ],
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          7: const SpellCatalog(
            spells: [
              SpellOption(
                id: 700,
                name: 'Vague tonnante',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Vague tonnante'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.textContaining('· Expertise'), findsOneWidget);
        expect(find.text('Arcanes'), findsNothing);
        // 1 seule competence "competente" eligible : le badge affiche le
        // quota EFFECTIF plafonne au catalogue (1), pas le quota RAW (2).
        expect(find.text('0 / 1'), findsOneWidget);

        // Avant le correctif, `canContinue` comparait le total selectionne
        // au quota RAW (`data.expertiseQuota` = 2), jamais atteignable ici
        // (1 seule competence disponible) : tapoter CONTINUER ne devait
        // rien declencher, l'ecran reste sur "Expertise".
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.textContaining('· Expertise'), findsOneWidget);

        await tester.tap(find.text('Discrétion'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        expect(find.text('Expertise'), findsOneWidget);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.expertiseSkillIds, [1]);
        expect(applied.expertiseThievesToolsSubstitution, isFalse);
      },
    );

    testWidgets(
      'Roublard niveau 6 : substitution "Outils de voleur" prend une des '
      '2 places, quota de competences reduit a 1',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 9,
              hitDie: 8,
              className: 'Roublard',
              level: 5,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Discrétion',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
            CharacterSkillRow(
              id: 2,
              name: 'Escamotage',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
          ],
        );
        fakeRepository.levelDataByLevel = {
          6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 6);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Outils de voleur'), findsOneWidget);
        await tester.tap(find.text('Outils de voleur'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Discrétion'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);
        // Le quota de compétences est désormais réduit à 1 (substitution
        // comprise) : "Escamotage" ne peut plus être cochée.
        await tester.tap(find.text('Escamotage'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.expertiseSkillIds, [1]);
        expect(applied.expertiseThievesToolsSubstitution, isTrue);
      },
    );

    testWidgets(
      'Roublard niveau 6 : vivier de competences "competente" vide — seule '
      'la substitution "Outils de voleur" est disponible, le flux doit '
      'pouvoir aller jusqu\'au bout une fois celle-ci selectionnee '
      '(regression du quota plafonne au catalogue disponible : avant le '
      'correctif, le maximum atteignable ici — 1, via la seule '
      'substitution — n\'egalait jamais le quota RAW de 2, bouton CONTINUER '
      'bloque indefiniment)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 9,
              hitDie: 8,
              className: 'Roublard',
              level: 5,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
          skills: const [],
        );
        fakeRepository.levelDataByLevel = {
          6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 6);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Outils de voleur'), findsOneWidget);
        // Aucune competence eligible : le quota effectif est deja a 0 sans
        // la substitution (badge plafonne au catalogue, pas le quota RAW).
        expect(find.text('0 / 0'), findsOneWidget);

        await tester.tap(find.text('Outils de voleur'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.expertiseSkillIds, isEmpty);
        expect(applied.expertiseThievesToolsSubstitution, isTrue);
      },
    );

    testWidgets(
      'Roublard niveau 1 pris en MULTICLASSAGE TARDIF (pas la création) '
      'declenche aussi l\'etape Expertise — meme chemin que la montee de '
      'niveau classique, [effectiveTargetLevel] vaut 1',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'dex': 15, 'con': 14},
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Discrétion',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
            CharacterSkillRow(
              id: 2,
              name: 'Perception',
              abilityId: 'wis',
              proficiency: 'competente',
            ),
          ],
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 9, name: 'Roublard', description: '', hitDie: 8),
          ],
        );
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Roublard'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // annonce -> PV
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // PV -> Aptitudes
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Aptitudes -> Expertise
        await tester.pumpAndSettle();

        expect(find.textContaining('· Expertise'), findsOneWidget);
        expect(find.text('Outils de voleur'), findsOneWidget);

        await tester.tap(find.text('Discrétion'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Perception'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Roublard');
        expect(applied.isMulticlassing, isTrue);
        expect(applied.expertiseSkillIds.toSet(), {1, 2});
      },
    );

    testWidgets(
      'Roublard niveau 6, personnage EDITION 2024 : JAMAIS de substitution '
      '"Outils de voleur" (le texte 2024 l\'a supprimée entièrement) — '
      'quota RAW de 2 compétences, les deux "competente" sont '
      'sélectionnables, chantier "choix d\'édition 2014/2024 par '
      'personnage"',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          edition: '2024',
          classes: [
            const CharacterDetailClassRow(
              classId: 9,
              hitDie: 8,
              className: 'Roublard',
              level: 5,
              isPrimary: true,
              savingThrowProficiencies: [],
            ),
          ],
          xp: 0,
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Discrétion',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
            CharacterSkillRow(
              id: 2,
              name: 'Escamotage',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
          ],
        );
        fakeRepository.levelDataByLevel = {
          6: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };

        await pushPastAnnouncement(tester, 6);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Outils de voleur'), findsNothing);

        await tester.tap(find.text('Discrétion'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Escamotage'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.expertiseSkillIds.toSet(), {1, 2});
        expect(applied.expertiseThievesToolsSubstitution, isFalse);
      },
    );
  });

  group('etape "Ascendance draconique" (Ensorceleur, Lignage draconique, '
      'multiclassage niveau 1)', () {
    testWidgets('choix de sous-classe ET type de degats dans la meme montee de '
        'niveau : enchaine Sous-classe -> Sorts -> Ascendance draconique', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        abilityScores: {'str': 15, 'cha': 14, 'con': 14},
      );
      fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
        classes: [
          ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
          ClassOption(id: 12, name: 'Ensorceleur', description: '', hitDie: 6),
        ],
      );
      fakeRepository.levelDataByLevel = {
        1: const LevelUpLevelData(
          choiceType: 'sous_classe',
          automaticFeatures: [],
          availableSubclasses: [
            LevelUpSubclassOption(id: 30, name: 'Lignage draconique'),
          ],
        ),
      };
      fakeRepository.draconicAncestryOptionsToReturn = const [
        LevelUpDraconicAncestryOption(
          id: 1,
          name: 'Dragon rouge',
          description: '',
          damageType: 'feu',
        ),
        LevelUpDraconicAncestryOption(
          id: 2,
          name: 'Dragon blanc',
          description: '',
          damageType: 'froid',
        ),
      ];
      fakeCreationRepository.spellCatalogByClassId = {
        12: const SpellCatalog(
          spells: [
            SpellOption(
              id: 600,
              name: 'Trait de feu',
              level: 0,
              school: 'Évocation',
              castingTime: '1 action',
            ),
            SpellOption(
              id: 601,
              name: 'Lumière',
              level: 0,
              school: 'Évocation',
              castingTime: '1 action',
            ),
            SpellOption(
              id: 602,
              name: 'Lame de feu',
              level: 0,
              school: 'Évocation',
              castingTime: '1 action',
            ),
            SpellOption(
              id: 603,
              name: 'Mains brûlantes',
              level: 0,
              school: 'Évocation',
              castingTime: '1 action',
            ),
            SpellOption(
              id: 604,
              name: 'Projectile magique',
              level: 1,
              school: 'Évocation',
              castingTime: '1 action',
            ),
            SpellOption(
              id: 605,
              name: 'Toile d\'araignée',
              level: 1,
              school: 'Invocation',
              castingTime: '1 action',
            ),
          ],
        ),
      };

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      router.push('/characters/char-1/level-up?level=5');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Se multiclasser en Ensorceleur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // classDecision -> annonce
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // annonce -> PV
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // PV -> Aptitudes
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // Aptitudes -> Sous-classe
      await tester.pumpAndSettle();

      expect(find.text('Lignage draconique'), findsOneWidget);
      await tester.tap(find.text('Lignage draconique'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // Sous-classe -> Sorts
      await tester.pumpAndSettle();

      for (final name in [
        'Trait de feu',
        'Lumière',
        'Lame de feu',
        'Mains brûlantes',
      ]) {
        await tester.ensureVisible(find.text(name));
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Sorts'));
      await tester.tap(find.text('Sorts'));
      await tester.pumpAndSettle();
      for (final name in ['Projectile magique', 'Toile d\'araignée']) {
        await tester.ensureVisible(find.text(name));
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('CONTINUER')); // Sorts -> Ascendance
      await tester.pumpAndSettle();

      expect(find.textContaining('Ascendance draconique'), findsWidgets);
      await tester.tap(find.text('Dragon rouge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER')); // -> récapitulatif
      await tester.pumpAndSettle();

      expect(find.text('Ascendance draconique'), findsOneWidget);
      expect(find.text('feu'), findsOneWidget);

      await tester.tap(find.text('CONTINUER')); // applique
      await tester.pumpAndSettle();

      final applied = fakeRepository.applyLevelUpCalls.single;
      expect(applied.className, 'Ensorceleur');
      expect(applied.isMulticlassing, isTrue);
      expect(applied.draconicAncestryDamageType, 'feu');
    });

    testWidgets(
      'contenu pas encore peuple (aucune option) : etape absente, pas de '
      'blocage',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'cha': 14, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(
              id: 12,
              name: 'Ensorceleur',
              description: '',
              hitDie: 6,
            ),
          ],
        );
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(
            choiceType: 'sous_classe',
            automaticFeatures: [],
            availableSubclasses: [
              LevelUpSubclassOption(id: 30, name: 'Lignage draconique'),
            ],
          ),
        };
        fakeRepository.draconicAncestryOptionsToReturn = const [];
        fakeCreationRepository.spellCatalogByClassId = {
          12: const SpellCatalog(
            spells: [
              SpellOption(
                id: 600,
                name: 'Trait de feu',
                level: 0,
                school: 'Évocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 601,
                name: 'Lumière',
                level: 0,
                school: 'Évocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 602,
                name: 'Lame de feu',
                level: 0,
                school: 'Évocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 603,
                name: 'Mains brûlantes',
                level: 0,
                school: 'Évocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 604,
                name: 'Projectile magique',
                level: 1,
                school: 'Évocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 605,
                name: 'Toile d\'araignée',
                level: 1,
                school: 'Invocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Ensorceleur'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Lignage draconique'), findsOneWidget);
        await tester.tap(find.text('Lignage draconique'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        for (final name in [
          'Trait de feu',
          'Lumière',
          'Lame de feu',
          'Mains brûlantes',
        ]) {
          await tester.ensureVisible(find.text(name));
          await tester.tap(find.text(name));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(find.text('Sorts'));
        await tester.tap(find.text('Sorts'));
        await tester.pumpAndSettle();
        for (final name in ['Projectile magique', 'Toile d\'araignée']) {
          await tester.ensureVisible(find.text(name));
          await tester.tap(find.text(name));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('CONTINUER')); // Sorts -> récapitulatif
        await tester.pumpAndSettle();

        // Directement au récapitulatif (aucune exception, aucun blocage) :
        // l'étape "Ascendance draconique" est absente, le contenu
        // (`class_options`) n'étant pas encore peuplé.
        expect(find.textContaining('Ascendance draconique'), findsNothing);
        expect(find.text('CONTINUER'), findsOneWidget);
      },
    );
  });

  group('etape "Infusions" — regression : une AUTRE classe (Rodeur) ne doit '
      'JAMAIS la declencher', () {
    testWidgets('Rôdeur niveau 2 : aucune étape "Infusions", aucun message', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [
          const CharacterDetailClassRow(
            classId: 5,
            hitDie: 10,
            className: 'Rôdeur',
            level: 1,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
        ],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        2: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };

      await pushPastAnnouncement(tester, 2);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Infusions'), findsNothing);
      expect(find.textContaining('infusion'), findsNothing);
    });
  });

  group('Faveur de pacte (Occultiste niveau 3, choice_type pacte)', () {
    CharacterDetailClassRow occultisteClass({required int level}) =>
        CharacterDetailClassRow(
          classId: 9,
          hitDie: 8,
          className: 'Occultiste',
          level: level,
          isPrimary: true,
          savingThrowProficiencies: const [],
        );

    setUp(() {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: [occultisteClass(level: 2)],
        xp: 0,
      );
      fakeRepository.levelDataByLevel = {
        3: const LevelUpLevelData(
          choiceType: 'pacte',
          choiceClassFeatureId: 261,
          automaticFeatures: [],
        ),
      };
      fakeCreationRepository.spellCatalogByClassId = {
        9: const SpellCatalog(
          spells: [
            SpellOption(
              id: 310,
              name: 'Fleche acide de Melf',
              level: 2,
              school: 'Evocation',
              castingTime: '1 action',
            ),
          ],
        ),
      };
    });

    testWidgets(
      'le niveau 3 ne bloque plus : etape "Faveur de pacte" avec les 3 '
      'pactes et leur description, choix ecrit (chosen_value = cle) et '
      'affiche au recapitulatif',
      (tester) async {
        await pushPastAnnouncement(tester, 3);
        expect(find.text('Étape 1 sur 5 · Points de vie'), findsOneWidget);
        expect(find.textContaining('Il reste un choix'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 5 · Faveur de pacte'), findsOneWidget);
        expect(find.text('Choisissez votre Faveur de pacte.'), findsOneWidget);
        for (final pact in WarlockPact.values) {
          expect(find.text(pact.label), findsOneWidget);
          expect(find.text(pact.description), findsOneWidget);
        }

        // Continuer désactivé tant qu'aucun pacte n'est choisi.
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 3 sur 5 · Faveur de pacte'), findsOneWidget);

        await tester.tap(find.text('Pacte de la lame'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 4 sur 5 · Sorts'), findsOneWidget);
        await tester.tap(find.text('Fleche acide de Melf'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Faveur de pacte'), findsOneWidget);
        expect(find.text('Pacte de la lame'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final choice = fakeRepository.applyLevelUpCalls.single.choice!;
        expect(choice.kind, LevelUpChoiceKind.pact);
        expect(choice.classFeatureId, 261);
        expect(choice.chosenValue, 'lame');
        // Pacte de la lame : aucun sort supplementaire (seul le sort de
        // classe choisi a l'etape Sorts est ecrit).
        expect(fakeRepository.applyLevelUpCalls.single.initialSpellIds, [310]);
      },
    );

    const knownLight = SpellOption(
      id: 500,
      name: 'Lumiere',
      level: 0,
      school: 'Evocation',
      castingTime: '1 action',
    );
    const grimoireCantrips = [
      knownLight,
      SpellOption(
        id: 501,
        name: 'Aide-mage',
        level: 0,
        school: 'Invocation',
        castingTime: '1 action',
      ),
      SpellOption(
        id: 502,
        name: 'Flamme sacree',
        level: 0,
        school: 'Evocation',
        castingTime: '1 action',
      ),
      SpellOption(
        id: 503,
        name: 'Epargne des mourants',
        level: 0,
        school: 'Necromancie',
        castingTime: '1 action',
      ),
      SpellOption(
        id: 504,
        name: 'Druidisme',
        level: 0,
        school: 'Transmutation',
        castingTime: '1 action',
      ),
    ];

    const lightSpell = CharacterSpellEntry(
      id: 500,
      name: 'Lumiere',
      level: 0,
      school: 'Evocation',
      status: SpellStatus.known,
    );

    /// Franchit Points de vie/Aptitudes puis choisit [pactLabel] et arrive a
    /// l'etape Sorts.
    Future<void> chooseThePact(WidgetTester tester, String pactLabel) async {
      await pushPastAnnouncement(tester, 3);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(pactLabel));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      expect(find.text('Étape 4 sur 5 · Sorts'), findsOneWidget);
    }

    testWidgets(
      'Pacte du grimoire : onglet "Grimoire" avec les sorts mineurs de toutes '
      'les classes (deja connus exclus), 3 requis, ecrits avec le sort de '
      'classe et listes au recapitulatif',
      (tester) async {
        fakePactRepository.cantrips = grimoireCantrips;
        fakeRepository.detailToReturn = fakeRepository.detailToReturn!.copyWith(
          spells: const [lightSpell],
        );

        await chooseThePact(tester, 'Pacte du grimoire');

        // Sort de classe d'abord (onglet "Sorts" par defaut).
        await tester.tap(find.text('Fleche acide de Melf'));
        await tester.pumpAndSettle();
        // Continuer reste desactive tant que le grimoire n'a pas 3 sorts.
        await tester.tap(find.text('CONTINUER'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Étape 4 sur 5 · Sorts'), findsOneWidget);

        await tester.tap(find.text('Grimoire'));
        await tester.pumpAndSettle();
        expect(find.text('LIVRE DES OMBRES'), findsOneWidget);
        expect(find.text('0 / 3'), findsOneWidget);
        // Sort mineur deja connu : exclu.
        expect(find.text('Lumiere'), findsNothing);

        await tester.tap(find.text('Aide-mage'));
        await tester.tap(find.text('Flamme sacree'));
        await tester.tap(find.text('Epargne des mourants'));
        await tester.pumpAndSettle();
        expect(find.text('3 / 3'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Livre des ombres'), findsOneWidget);
        expect(
          find.text('Aide-mage, Flamme sacree, Epargne des mourants'),
          findsOneWidget,
        );

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.choice!.chosenValue, 'grimoire');
        expect(applied.initialSpellIds, [310, 501, 502, 503]);
      },
    );

    testWidgets(
      'Pacte de la chaine : Appel de familier ajoutee au recapitulatif '
      'et aux sorts ecrits',
      (tester) async {
        fakePactRepository.familiarSpellId = 777;

        await chooseThePact(tester, 'Pacte de la chaîne');
        // Aucun onglet Grimoire pour la chaine.
        expect(find.text('Grimoire'), findsNothing);
        await tester.tap(find.text('Fleche acide de Melf'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Appel de familier ajouté'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.initialSpellIds, [
          310,
          777,
        ]);
      },
    );

    testWidgets('Pacte de la chaine : pas de doublon si Appel de familier est '
        'deja connue (ni ligne de recapitulatif, ni ecriture)', (tester) async {
      fakePactRepository.familiarSpellId = 777;
      fakeRepository.detailToReturn = fakeRepository.detailToReturn!.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 777,
            name: 'Appel de familier',
            level: 1,
            school: 'Invocation',
            status: SpellStatus.known,
          ),
        ],
      );

      await chooseThePact(tester, 'Pacte de la chaîne');
      await tester.tap(find.text('Fleche acide de Melf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(find.text('Appel de familier ajouté'), findsNothing);

      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();

      expect(fakeRepository.applyLevelUpCalls.single.initialSpellIds, [310]);
    });
  });

  group('prerequis des invocations (etape Invocations)', () {
    CharacterDetailClassRow occultisteClass({required int level}) =>
        CharacterDetailClassRow(
          classId: 9,
          hitDie: 8,
          className: 'Occultiste',
          level: level,
          isPrimary: true,
          savingThrowProficiencies: const [],
        );

    const free = LevelUpInvocationOption(
      id: 601,
      name: 'Agile esquive',
      description: '',
    );
    const bladeOnly = LevelUpInvocationOption(
      id: 602,
      name: 'Frappe assoiffee',
      description: '',
      prerequisites: InvocationPrerequisites(pact: WarlockPact.blade),
    );
    const level20 = LevelUpInvocationOption(
      id: 603,
      name: 'Maitre des mille formes',
      description: '',
      prerequisites: InvocationPrerequisites(level: 20),
    );
    const blastOnly = LevelUpInvocationOption(
      id: 604,
      name: 'Decharge agonisante',
      description: '',
      prerequisites: InvocationPrerequisites(cantripSpellId: 42),
      cantripName: 'Decharge occulte',
    );

    Future<void> goToInvocationsStep(WidgetTester tester) async {
      fakeRepository.levelDataByLevel = {
        18: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
      };
      await pushPastAnnouncement(tester, 18);
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUER'));
      await tester.pumpAndSettle();
      expect(find.text('Étape 3 sur 4 · Invocations'), findsOneWidget);
    }

    testWidgets(
      'sans pacte ni sort mineur connu : les inéligibles affichent leur '
      'raison, ne sont pas sélectionnables et le quota effectif ne compte '
      'que les éligibles',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 17)],
          xp: 0,
        );
        fakeRepository.invocationsToReturn = const [
          free,
          bladeOnly,
          level20,
          blastOnly,
        ];

        await goToInvocationsStep(tester);

        expect(find.text('0 / 1'), findsOneWidget);
        expect(find.text('Pacte de la lame requis'), findsOneWidget);
        expect(find.text('Niveau 20 requis'), findsOneWidget);
        expect(
          find.text('Sort mineur Decharge occulte requis'),
          findsOneWidget,
        );

        await tester.tap(find.text('Frappe assoiffee'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('0 / 1'), findsOneWidget);

        await tester.tap(find.text('Agile esquive'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.invocationIds, [601]);
      },
    );

    testWidgets(
      'pacte et sort mineur déjà connus : les invocations correspondantes '
      'deviennent sélectionnables (niveau 20 requis reste bloqué au 18)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 17)],
          xp: 0,
          classChoices: const [
            CharacterClassChoice(
              featureName: 'Faveur de pacte',
              chosenValue: 'lame',
            ),
          ],
          spells: const [
            CharacterSpellEntry(
              id: 42,
              name: 'Decharge occulte',
              level: 0,
              school: 'Evocation',
              status: SpellStatus.known,
            ),
          ],
        );
        fakeRepository.invocationsToReturn = const [
          free,
          bladeOnly,
          level20,
          blastOnly,
        ];

        await goToInvocationsStep(tester);

        expect(find.text('Pacte de la lame requis'), findsNothing);
        expect(find.text('Sort mineur Decharge occulte requis'), findsNothing);
        expect(find.text('Niveau 20 requis'), findsOneWidget);

        await tester.tap(find.text('Frappe assoiffee'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.invocationIds, [602]);
      },
    );

    testWidgets(
      'aucune invocation éligible : quota effectif 0, Continuer actif, '
      'aucune invocation écrite',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 17)],
          xp: 0,
        );
        fakeRepository.invocationsToReturn = const [bladeOnly, level20];

        await goToInvocationsStep(tester);

        expect(find.text('0 / 0'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.invocationIds, isEmpty);
      },
    );
  });

  group('magie de pacte (Occultiste) - etape Sorts', () {
    CharacterDetailClassRow occultisteClass({required int level}) =>
        CharacterDetailClassRow(
          classId: 9,
          hitDie: 8,
          className: 'Occultiste',
          level: level,
          isPrimary: true,
          savingThrowProficiencies: const [],
        );

    testWidgets(
      'niveau 2 -> 3 : "Charges de pacte ameliorees" (niveau de charge '
      'ameliore, charges inchangees), ligne de pacte affichee dans l etape '
      'Sorts ET dans le recapitulatif',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 2)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          3: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          9: const SpellCatalog(
            spells: [
              SpellOption(
                id: 310,
                name: 'Fleche acide de Melf',
                level: 2,
                school: 'Evocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Étape 3 sur 4 · Sorts'), findsOneWidget);
        expect(find.text('Charges de pacte améliorées'), findsOneWidget);
        expect(find.text('Niveau 1 → 2 (2 charges)'), findsOneWidget);

        await tester.tap(find.text('Fleche acide de Melf'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Charges de pacte améliorées'), findsOneWidget);
        expect(find.text('Niveau 1 → 2 (2 charges)'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.className, 'Occultiste');
      },
    );

    testWidgets(
      'niveau 10 -> 11 : "Charges de pacte renforcees" (charges augmentees, '
      'niveau de charge inchange)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [occultisteClass(level: 10)],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          11: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          9: const SpellCatalog(
            spells: [
              SpellOption(
                id: 311,
                name: 'Contresort',
                level: 3,
                school: 'Abjuration',
                castingTime: '1 reaction',
              ),
            ],
          ),
        };

        await pushPastAnnouncement(tester, 11);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Charges de pacte renforcées'), findsOneWidget);
        expect(find.text('2 → 3 charges (niveau 5)'), findsOneWidget);
      },
    );

    testWidgets(
      'dip Occultiste (multiclassage niveau 1) : "Magie de pacte debloquee", '
      '1 charge de niveau 1',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          abilityScores: {'str': 15, 'cha': 14, 'con': 14},
        );
        fakeCreationRepository.classCatalogToReturn = const ClassCatalog(
          classes: [
            ClassOption(id: 1, name: 'Guerrier', description: '', hitDie: 10),
            ClassOption(id: 9, name: 'Occultiste', description: '', hitDie: 8),
          ],
        );
        fakeRepository.levelDataByLevel = {
          1: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeCreationRepository.spellCatalogByClassId = {
          9: const SpellCatalog(
            spells: [
              SpellOption(
                id: 320,
                name: 'Rayon de fleau',
                level: 1,
                school: 'Necromancie',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 321,
                name: 'Blessures cruelles',
                level: 1,
                school: 'Necromancie',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 322,
                name: 'Trait de feu',
                level: 0,
                school: 'Evocation',
                castingTime: '1 action',
              ),
              SpellOption(
                id: 323,
                name: 'Lumiere',
                level: 0,
                school: 'Evocation',
                castingTime: '1 action',
              ),
            ],
          ),
        };

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/char-1/level-up?level=5');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Se multiclasser en Occultiste'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Trait de feu'), findsOneWidget);
        await tester.tap(find.text('Trait de feu'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lumiere'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sorts'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rayon de fleau'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Blessures cruelles'));
        await tester.pumpAndSettle();

        expect(find.text('Magie de pacte débloquée'), findsOneWidget);
        expect(find.text('Niveau 1 · 1 charge(s)'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Magie de pacte débloquée'), findsOneWidget);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        final applied = fakeRepository.applyLevelUpCalls.single;
        expect(applied.className, 'Occultiste');
        expect(applied.isMulticlassing, isTrue);
      },
    );
  });

  group('sorts innés raciaux (racial_innate_spells)', () {
    testWidgets(
      'un sort inné racial devenu accessible est ajouté au récapitulatif '
      'et aux sorts écrits',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2)
            .copyWith(raceId: 9);
        fakeRacialInnateSpellRepository.grantsToReturn = const [
          RacialInnateSpellGrant(
            spellId: 403,
            spellName: 'Représailles infernales',
            characterLevel: 3,
          ),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER')); // Points de vie -> Aptitudes
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER')); // Aptitudes -> Récapitulatif
        await tester.pumpAndSettle();

        expect(find.text('Sort inné racial'), findsOneWidget);
        expect(find.text('Représailles infernales'), findsOneWidget);

        // Requête faite avec la race/sous-race du personnage et le niveau
        // TOTAL après ce niveau (3), pas le niveau de la classe Guerrier
        // seule (identique ici, un personnage mono-classe).
        expect(fakeRacialInnateSpellRepository.requests.single, (
          raceId: 9,
          subraceId: null,
          lineageId: null,
          maxCharacterLevel: 3,
        ));

        await tester.tap(find.text('CONTINUER')); // applique
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.racialInnateSpellIds, [
          403,
        ]);
      },
    );

    testWidgets(
      'pas de doublon si le sort inné racial est déjà connu (ni ligne de '
      'récapitulatif, ni écriture)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2).copyWith(
          raceId: 9,
          spells: const [
            CharacterSpellEntry(
              id: 403,
              name: 'Représailles infernales',
              level: 1,
              school: 'Évocation',
              status: SpellStatus.innate,
            ),
          ],
        );
        fakeRacialInnateSpellRepository.grantsToReturn = const [
          RacialInnateSpellGrant(
            spellId: 403,
            spellName: 'Représailles infernales',
            characterLevel: 3,
          ),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Sort inné racial'), findsNothing);

        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(
          fakeRepository.applyLevelUpCalls.single.racialInnateSpellIds,
          isEmpty,
        );
      },
    );

    // D43 du registre de dette technique (`docs/dette-technique.md`),
    // décision de Matthias du 10/10/2026 : contrairement au test précédent
    // (sort déjà INNÉ, un vrai doublon de ligne 'inné' à éviter), un sort
    // racial devenu accessible qui coïncide avec un sort déjà connu
    // UNIQUEMENT via sa route ORDINAIRE (classe) doit malgré tout être
    // accordé — les deux routes RAW sont indépendantes, aucune des deux
    // n'empêche l'autre.
    testWidgets(
      'sort inné racial coïncidant avec un sort déjà connu via la route '
      'ORDINAIRE (classe) seulement : accordé malgré tout (D43), pas '
      'considéré comme un doublon',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2).copyWith(
          raceId: 9,
          spells: const [
            CharacterSpellEntry(
              id: 403,
              name: 'Représailles infernales',
              level: 1,
              school: 'Évocation',
              status: SpellStatus.prepared,
            ),
          ],
        );
        fakeRacialInnateSpellRepository.grantsToReturn = const [
          RacialInnateSpellGrant(
            spellId: 403,
            spellName: 'Représailles infernales',
            characterLevel: 3,
          ),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Sort inné racial'), findsOneWidget);
        expect(find.text('Représailles infernales'), findsOneWidget);

        await tester.tap(find.text('CONTINUER')); // applique
        await tester.pumpAndSettle();

        expect(fakeRepository.applyLevelUpCalls.single.racialInnateSpellIds, [
          403,
        ]);
      },
    );

    testWidgets(
      'race personnalisée (raceId nul) : aucune lecture, aucune ligne de '
      'récapitulatif',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2);
        // Quand bien même le double renverrait un sort (ce qui ne devrait
        // jamais arriver sans raceId), l'écran ne doit même pas l'interroger.
        fakeRacialInnateSpellRepository.grantsToReturn = const [
          RacialInnateSpellGrant(
            spellId: 403,
            spellName: 'Représailles infernales',
            characterLevel: 3,
          ),
        ];

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(find.text('Sort inné racial'), findsNothing);
        expect(fakeRacialInnateSpellRepository.requests, isEmpty);
      },
    );

    testWidgets(
      'la lignée du personnage (characters.lineage_id, ex. Tieffelin) est '
      'transmise au dépôt pour résoudre les sorts innés de CETTE lignée '
      'précisément',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetailAtLevel(2)
            .copyWith(raceId: 9, lineageId: 32);

        await pushPastAnnouncement(tester, 3);
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUER'));
        await tester.pumpAndSettle();

        expect(fakeRacialInnateSpellRepository.requests.single, (
          raceId: 9,
          subraceId: null,
          lineageId: 32,
          maxCharacterLevel: 3,
        ));
      },
    );
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement pour
    // l'eyebrow, l'annonce et l'étape "Points de vie" — pas une reprise
    // intégrale des assertions françaises ci-dessus.
    setUp(() {
      fakeRepository.detailToReturn = _baseDetail;
      fakeRepository.levelDataByLevel = {
        5: const LevelUpLevelData(
          choiceType: null,
          automaticFeatures: [
            CharacterClassFeature(
              id: 10,
              name: 'Attaque supplémentaire',
              level: 5,
            ),
          ],
        ),
      };
    });

    testWidgets('eyebrow, annonce et étape "Points de vie" en anglais', (
      tester,
    ) async {
      await pushLevelUp(tester, 5, locale: const Locale('en'));

      expect(find.text('LEVEL UP'), findsOneWidget);
      expect(find.text('LEVEL 5'), findsOneWidget);
      expect(find.text('New feature'), findsOneWidget);

      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 3 · Hit points'), findsOneWidget);
      expect(find.text('Maximum hit points'), findsNWidgets(2));
      expect(find.text('Hit die of the class: d10'), findsOneWidget);

      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 3 · Class features'), findsOneWidget);
      expect(find.text('You automatically gain:'), findsOneWidget);
      expect(find.text('Attaque supplémentaire'), findsOneWidget);
    });

    testWidgets(
      'étape "Tirs arcaniques" et son récapitulatif en anglais (renfort '
      'traduction au-delà de l\'annonce et de l\'étape "Points de vie")',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: [
            const CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 6,
              isPrimary: true,
              savingThrowProficiencies: [],
              subclassId: 50,
              subclassName: 'Archer arcanique',
            ),
          ],
          xp: 0,
        );
        fakeRepository.levelDataByLevel = {
          7: const LevelUpLevelData(choiceType: null, automaticFeatures: []),
        };
        fakeRepository.arcaneShotsToReturn = const [
          LevelUpArcaneShotOption(
            id: 2,
            name: 'Décharge foudroyante',
            description: '',
          ),
        ];

        await pushLevelUp(tester, 7, locale: const Locale('en'));
        await tester.tap(find.text('CONTINUE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CONTINUE'));
        await tester.pumpAndSettle();

        expect(find.text('Step 2 of 4 · Class features'), findsOneWidget);

        await tester.tap(find.text('CONTINUE'));
        await tester.pumpAndSettle();

        expect(find.text('Step 3 of 4 · Arcane shots'), findsOneWidget);
        await tester.tap(find.text('Décharge foudroyante'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('CONTINUE'));
        await tester.pumpAndSettle();

        expect(find.text('New arcane shot'), findsOneWidget);
      },
    );
  });
}
