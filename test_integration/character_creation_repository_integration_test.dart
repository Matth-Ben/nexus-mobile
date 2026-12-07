import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/core/utils/french_text_normalizer.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/asi_card_selection.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/character_creation_failure.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/class_spell_selection.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_class_build.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_hit_points_calculator.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_level_hp_planner.dart';
import 'package:personnages/features/character_creation/domain/equipment_choice_tab.dart';
import 'package:personnages/features/character_creation/domain/final_ability_scores_resolver.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/spellcasting_rules.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/characters/domain/spell_slot_progression.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/test_environment.dart';

void main() {
  group('SupabaseCharacterCreationRepository (intégration)', () {
    late SupabaseClient client;
    late ReferenceContent reference;
    // Base drift en mémoire : ces tests d'intégration exercent le vrai
    // réseau Supabase pour chaque appel (jamais le chemin de secours "cache"
    // introduit par `ReferenceDataCache`, couvert par les tests unitaires de
    // `character_creation_repository_test.dart`) — un fichier disque réel
    // n'apporterait rien ici, voir `test_environment.dart` pour le même
    // principe côté `SupabaseClient` (pas de `Supabase.initialize`).
    late AppDatabase cacheDb;
    late ReferenceDataCache cache;

    setUpAll(() async {
      client = createTestSupabaseClient();
      await signUpTestUser(client);
      reference = await fetchReferenceContent(client);
      cacheDb = AppDatabase(NativeDatabase.memory());
      cache = ReferenceDataCache(cacheDb);
    });

    tearDownAll(() async {
      await cacheDb.close();
    });

    test(
      'fetchRaceCatalog résout les noms de race/sous-race via translations',
      () async {
        final repository = SupabaseCharacterCreationRepository(client, cache);

        final catalog = await repository.fetchRaceCatalog();

        final race = catalog.races.singleWhere((r) => r.id == reference.raceId);
        expect(race.name, reference.raceName);
      },
    );

    // Ancienne attente : races et sous-races triées par id croissant. Périmée
    // depuis le 03/10/2026 (6c229fa puis f279900, retour utilisateur) :
    // `_mapRaceCatalogPayload` retrie le résultat de la requête, races de
    // base (Manuel des Joueurs) d'abord puis alphabétique français au sein de
    // chaque groupe, sous-races par race puis alphabétique. L'ordre `id` de
    // la requête ne sert plus qu'au déterminisme du cache, il n'est plus
    // observable ici.
    test('fetchRaceCatalog retourne les races de base avant les races '
        'd\'extension, puis par ordre alphabétique français dans chaque '
        'groupe, et les sous-races par race puis par nom', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchRaceCatalog();

      expect(catalog.races, isNotEmpty);
      for (var i = 1; i < catalog.races.length; i++) {
        final previous = catalog.races[i - 1];
        final current = catalog.races[i];
        final byGroup = (previous.isCoreSource ? 0 : 1).compareTo(
          current.isCoreSource ? 0 : 1,
        );
        expect(
          byGroup < 0 ||
              (byGroup == 0 &&
                  FrenchTextNormalizer.compare(previous.name, current.name) <=
                      0),
          isTrue,
          reason: '« ${previous.name} » placée avant « ${current.name} »',
        );
      }
      for (var i = 1; i < catalog.subraces.length; i++) {
        final previous = catalog.subraces[i - 1];
        final current = catalog.subraces[i];
        expect(
          previous.raceId < current.raceId ||
              (previous.raceId == current.raceId &&
                  FrenchTextNormalizer.compare(previous.name, current.name) <=
                      0),
          isTrue,
          reason: '« ${previous.name} » placée avant « ${current.name} »',
        );
      }
    });

    test('fetchClassCatalog résout le nom et la description de classe via '
        'translations', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchClassCatalog();

      final characterClass = catalog.classes.singleWhere(
        (c) => c.id == reference.classId,
      );
      expect(characterClass.name, reference.className);
      expect(characterClass.description, isNotEmpty);
      expect(characterClass.hitDie, greaterThan(0));
    });

    test('fetchBackgroundCatalog résout le nom, l\'aptitude et les '
        'compétences d\'historique via translations', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchBackgroundCatalog();

      final background = catalog.backgrounds.singleWhere(
        (b) => b.id == reference.backgroundId,
      );
      expect(background.name, reference.backgroundName);
      expect(background.featureName, isNotEmpty);
      expect(background.featureDescription, isNotEmpty);
      expect(background.skillProficiencies, isNotEmpty);
    });

    test(
      'fetchBackgroundCatalog expose `equipment` (étape 7/9 "Équipement de '
      'départ") avec une ligne "Bourse (N po)" pour chaque historique peuplé',
      () async {
        final repository = SupabaseCharacterCreationRepository(client, cache);

        final catalog = await repository.fetchBackgroundCatalog();

        final background = catalog.backgrounds.singleWhere(
          (b) => b.id == reference.backgroundId,
        );
        expect(background.equipment, isNotEmpty);
        expect(
          background.equipment.any(
            (line) => RegExp(r'^Bourse \(\d+ po\)$').hasMatch(line),
          ),
          isTrue,
          reason:
              'Chaque historique peuplé porte une ligne "Bourse (N po)" '
              '(voir la consigne de la tâche qui a produit ce test).',
        );
      },
    );

    test('fetchToolCatalog résout le nom d\'outil/instrument via translations '
        '(entity_type=\'tool\') — étape 5/9 "Compétences et outils"', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchToolCatalog();

      final tool = catalog.tools.singleWhere((t) => t.id == reference.toolId);
      expect(tool.name, reference.toolName);
      expect(tool.category, isNotEmpty);
    });

    test(
      'fetchLanguageCatalog résout le nom de langue via translations '
      '(entity_type=\'language\') — étape 5/9 "Compétences et outils"',
      () async {
        final repository = SupabaseCharacterCreationRepository(client, cache);

        final catalog = await repository.fetchLanguageCatalog();

        final language = catalog.languages.singleWhere(
          (l) => l.id == reference.languageId,
        );
        expect(language.name, reference.languageName);
        expect(language.type, isNotEmpty);
      },
    );

    test('fetchSpellCatalog résout le nom de sort via translations '
        '(entity_type=\'spell\') pour une classe lanceuse de sorts — étape '
        '6/9 "Sorts"', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchSpellCatalog(
        classId: reference.spellcastingClassId as int,
      );

      final spell = catalog.spells.singleWhere(
        (s) => s.id == reference.spellId,
      );
      expect(spell.name, reference.spellName);
      expect(spell.level, inInclusiveRange(0, 9));
      expect(spell.school, isNotEmpty);
      expect(spell.castingTime, isNotEmpty);
    });

    test('fetchSpellCatalog retourne un catalogue vide pour une classe sans '
        'aucune ligne spell_classes (non lanceuse de sorts) plutôt que '
        'd\'échouer', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      // Un identifiant très au-delà de la plage peuplée par les seeds :
      // aucune ligne `spell_classes` ne peut exister pour lui, même
      // rationale qu'un id de classe non lanceuse (Barbare/Guerrier/
      // Moine/Roublard) sans dépendre de savoir lequel des 12 ids réels
      // correspond à l'une de ces 4 classes.
      final catalog = await repository.fetchSpellCatalog(classId: 999999);

      expect(catalog.spells, isEmpty);
    });

    test('fetchItemCatalog résout le nom et la catégorie d\'objet via '
        'translations (entity_type=\'item\') — étape 7/9 "Équipement de '
        'départ"', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchItemCatalog();

      final item = catalog.items.singleWhere((i) => i.id == reference.itemId);
      expect(item.name, reference.itemName);
      expect(item.category, reference.itemCategory);
      expect(item.costAmount, greaterThanOrEqualTo(0));
    });

    test('fetchSkillCatalog résout le nom de compétence via translations '
        '(entity_type=\'skill\') — étape 9/9 "Récapitulatif"', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchSkillCatalog();

      expect(catalog.skills, isNotEmpty);
      final skill = catalog.skills.first;
      expect(skill.name, isNotEmpty);
      expect(skill.abilityId, isNotEmpty);
    });

    // Ancienne attente : les six catalogues triés par id croissant. Périmée
    // pour les classes, historiques, outils et langues depuis le 03/10/2026
    // (6c229fa, « tri alphabétique français normalisé des catalogues ») :
    // leur `_map…Payload` retrie par `FrenchTextNormalizer.compare` sur le
    // nom. Objets et compétences ne sont pas retriés : ils gardent l'ordre de
    // la requête, donc le garde-fou d'origine (`ascending: true` explicite,
    // le défaut du package postgrest étant décroissant) reste vérifié pour
    // eux.
    test('fetchClassCatalog/fetchBackgroundCatalog/fetchToolCatalog/'
        'fetchLanguageCatalog retournent leurs lignes par ordre alphabétique '
        'français, fetchItemCatalog/fetchSkillCatalog par id croissant (défaut '
        '`ascending: false` du package postgrest)', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      Iterable<int> sortedCopy(Iterable<int> ids) =>
          List<int>.from(ids)..sort();
      // Paire par paire plutôt qu'une copie triée : `List.sort` n'est pas
      // stable, deux noms égaux une fois normalisés pourraient y être
      // permutés sans que l'ordre renvoyé soit faux.
      void expectAlphabetical(String catalog, List<String> names) {
        expect(names, isNotEmpty, reason: '$catalog vide');
        for (var i = 1; i < names.length; i++) {
          expect(
            FrenchTextNormalizer.compare(names[i - 1], names[i]),
            lessThanOrEqualTo(0),
            reason: '$catalog : « ${names[i - 1]} » avant « ${names[i]} »',
          );
        }
      }

      expectAlphabetical('classes', [
        for (final c in (await repository.fetchClassCatalog()).classes) c.name,
      ]);
      expectAlphabetical('historiques', [
        for (final b in (await repository.fetchBackgroundCatalog()).backgrounds)
          b.name,
      ]);
      expectAlphabetical('outils', [
        for (final t in (await repository.fetchToolCatalog()).tools) t.name,
      ]);
      expectAlphabetical('langues', [
        for (final l in (await repository.fetchLanguageCatalog()).languages)
          l.name,
      ]);

      final itemIds = (await repository.fetchItemCatalog()).items
          .map((i) => i.id)
          .toList();
      expect(itemIds, sortedCopy(itemIds));

      final skillIds = (await repository.fetchSkillCatalog()).skills
          .map((s) => s.id)
          .toList();
      expect(skillIds, sortedCopy(skillIds));
    });

    test('createCharacter crée un personnage lanceur de sorts complet (choix '
        'd\'équipement d\'historique) et peuple toutes les tables enfants '
        'attendues', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final raceCatalog = await repository.fetchRaceCatalog();
      final classCatalog = await repository.fetchClassCatalog();
      final backgroundCatalog = await repository.fetchBackgroundCatalog();
      final skillCatalog = await repository.fetchSkillCatalog();
      final toolCatalog = await repository.fetchToolCatalog();
      final languageCatalog = await repository.fetchLanguageCatalog();
      final itemCatalog = await repository.fetchItemCatalog();

      final classOption = classCatalog.classes.singleWhere(
        (c) => c.id == reference.spellcastingClassId,
      );
      final spellCatalog = await repository.fetchSpellCatalog(
        classId: classOption.id,
      );
      final backgroundOption = backgroundCatalog.backgrounds.singleWhere(
        (b) => b.id == reference.backgroundId,
      );

      final classSkillName = classOption.skillChoices.choices.isNotEmpty
          ? classOption.skillChoices.choices.first
          : null;
      final languageName =
          backgroundOption.languageChoiceCount != null &&
              languageCatalog.languages.isNotEmpty
          ? languageCatalog.languages.first.name
          : null;
      final hasCantripQuota =
          SpellcastingRules.cantripQuotaFor(classOption.name) > 0;
      final cantripName =
          hasCantripQuota && spellCatalog.spells.any((s) => s.level == 0)
          ? spellCatalog.spells.firstWhere((s) => s.level == 0).name
          : null;
      final levelOneSpellName = spellCatalog.spells.any((s) => s.level == 1)
          ? spellCatalog.spells.firstWhere((s) => s.level == 1).name
          : null;

      final draft = CharacterCreationDraft(
        raceId: reference.raceId as int,
        classId: classOption.id,
        backgroundId: backgroundOption.id,
        abilityScores: const {
          'str': 15,
          'dex': 14,
          'con': 13,
          'int': 12,
          'wis': 10,
          'cha': 8,
        },
        classSkillChoices: classSkillName != null ? [classSkillName] : const [],
        backgroundLanguageChoices: languageName != null
            ? [languageName]
            : const [],
        classCantripChoices: cantripName != null ? [cantripName] : const [],
        classLevelOneSpellChoices: levelOneSpellName != null
            ? [levelOneSpellName]
            : const [],
        equipmentChoiceTab: EquipmentChoiceTab.background,
      );

      final characterId = await repository.createCharacter(
        draft: draft,
        characterName: 'Test Intégration Récapitulatif',
        raceCatalog: raceCatalog,
        classOption: classOption,
        backgroundOption: backgroundOption,
        skillCatalog: skillCatalog,
        toolCatalog: toolCatalog,
        languageCatalog: languageCatalog,
        spellCatalog: spellCatalog,
        itemCatalog: itemCatalog,
      );
      addTearDown(() async {
        await client.from('characters').delete().eq('id', characterId);
      });

      final characterRow = await client
          .from('characters')
          .select()
          .eq('id', characterId)
          .single();
      expect(characterRow['name'], 'Test Intégration Récapitulatif');
      expect(characterRow['race_id'], reference.raceId);
      expect(characterRow['background_id'], backgroundOption.id);
      expect((characterRow['max_hp'] as num).toInt(), greaterThan(0));
      expect(characterRow['current_hp'], characterRow['max_hp']);
      expect(characterRow['temporary_hp'], 0);
      expect(
        (characterRow['currency_gp'] as num).toInt(),
        greaterThanOrEqualTo(0),
      );

      final classRows = await client
          .from('character_classes')
          .select()
          .eq('character_id', characterId);
      expect(classRows, hasLength(1));
      expect(classRows.single['class_id'], classOption.id);
      expect(classRows.single['is_primary'], isTrue);
      expect(classRows.single['level'], 1);

      final levelHpRows = await client
          .from('character_level_hp')
          .select()
          .eq('character_id', characterId);
      expect(levelHpRows, hasLength(1));
      expect(levelHpRows.single['hp_rolled'], classOption.hitDie);
      expect(levelHpRows.single['method'], 'moyenne');

      final abilityScoreRows = await client
          .from('character_ability_scores')
          .select()
          .eq('character_id', characterId);
      expect(abilityScoreRows, hasLength(6));

      final skillRows = await client
          .from('character_skill_proficiencies')
          .select()
          .eq('character_id', characterId);
      expect(
        skillRows,
        isNotEmpty,
        reason:
            'au moins la compétence de classe et/ou les compétences '
            "d'historique doivent avoir résolu vers un skill_id réel",
      );

      final inventoryRows = await client
          .from('character_inventory')
          .select()
          .eq('character_id', characterId);
      expect(
        inventoryRows,
        isNotEmpty,
        reason:
            "l'onglet Historique doit produire au moins une ligne "
            'character_inventory (voir domain/background_equipment_parser.dart)',
      );

      if (cantripName != null || levelOneSpellName != null) {
        final spellRows = await client
            .from('character_spells')
            .select()
            .eq('character_id', characterId);
        expect(spellRows, isNotEmpty);
        expect(
          spellRows.every((row) => row['source_class_id'] == classOption.id),
          isTrue,
          reason: 'classe ${classOption.name}, lignes : $spellRows',
        );
        // `.value` : depuis 1384520 (10/10/2026, D04/D41), `statusFor`
        // renvoie l'enum `SpellStatus`, plus la chaîne stockée en base
        // ('préparé'/'connu') ; comparer la ligne à l'enum lui-même était
        // toujours faux (`row['status']` est `dynamic`, aucun avertissement
        // de l'analyseur).
        expect(
          spellRows.every(
            (row) =>
                row['status'] ==
                SpellcastingRules.statusFor(classOption.name).value,
          ),
          isTrue,
          reason: 'classe ${classOption.name}, lignes : $spellRows',
        );
      }

      // D14 (`docs/dette-technique.md`) : `character_spell_slots` doit être
      // peuplé dès la création, au niveau 1, pour cette classe lanceuse de
      // sorts (`reference.spellcastingClassId`) — comparé au calcul
      // autoritaire `SpellSlotProgression.nonZeroSlotTotals`, jamais à des
      // valeurs recopiées à la main ici.
      final expectedSlots = SpellSlotProgression.nonZeroSlotTotals([
        (className: classOption.name, level: 1),
      ]);
      final spellSlotRows = await client
          .from('character_spell_slots')
          .select()
          .eq('character_id', characterId)
          .order('slot_level', ascending: true);
      expect(spellSlotRows, hasLength(expectedSlots.length));
      for (var i = 0; i < expectedSlots.length; i++) {
        expect(spellSlotRows[i]['slot_level'], expectedSlots[i].slotLevel);
        expect(
          (spellSlotRows[i]['slots_total'] as num).toInt(),
          expectedSlots[i].total,
        );
        expect((spellSlotRows[i]['slots_used'] as num).toInt(), 0);
      }
    });

    test('createCharacter n\'écrit aucune ligne character_spell_slots ni '
        'character_pact_slots pour une classe non lanceuse de sorts (D14/D71 : '
        'ne pas créer de ligne à 0, même convention que la lecture existante '
        '— absence de ligne == 0)', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final raceCatalog = await repository.fetchRaceCatalog();
      final classCatalog = await repository.fetchClassCatalog();
      final backgroundCatalog = await repository.fetchBackgroundCatalog();
      final skillCatalog = await repository.fetchSkillCatalog();
      final toolCatalog = await repository.fetchToolCatalog();
      final languageCatalog = await repository.fetchLanguageCatalog();
      final itemCatalog = await repository.fetchItemCatalog();

      // `reference.classId` est explicitement documenté comme "pas
      // nécessairement lanceuse de sorts" (voir
      // `ReferenceContent.spellcastingClassId`, contenu peuplé actuel :
      // `classes.id = 1` est Barbare) — utilisé ici précisément pour ça.
      final classOption = classCatalog.classes.singleWhere(
        (c) => c.id == reference.classId,
      );
      // Précondition : sans elle, une classe de référence devenue lanceuse
      // (ordre des lignes, contenu) ferait échouer ce test comme un faux bug
      // de création, ce qui est arrivé le 26/11/2026 (Clerc au lieu du
      // Barbare, voir `fetchReferenceContent`).
      expect(
        SpellcastingRules.isSpellcastingClass(classOption.name),
        isFalse,
        reason:
            'la classe de référence « ${classOption.name} » doit être non '
            'lanceuse de sorts',
      );
      final backgroundOption = backgroundCatalog.backgrounds.singleWhere(
        (b) => b.id == reference.backgroundId,
      );

      final draft = CharacterCreationDraft(
        raceId: reference.raceId as int,
        classId: classOption.id,
        backgroundId: backgroundOption.id,
        abilityScores: const {
          'str': 10,
          'dex': 10,
          'con': 10,
          'int': 10,
          'wis': 10,
          'cha': 10,
        },
        equipmentChoiceTab: EquipmentChoiceTab.background,
      );

      final characterId = await repository.createCharacter(
        draft: draft,
        characterName: 'Test Intégration Sans Sorts',
        raceCatalog: raceCatalog,
        classOption: classOption,
        backgroundOption: backgroundOption,
        skillCatalog: skillCatalog,
        toolCatalog: toolCatalog,
        languageCatalog: languageCatalog,
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: itemCatalog,
      );
      addTearDown(() async {
        await client.from('characters').delete().eq('id', characterId);
      });

      final spellSlotRows = await client
          .from('character_spell_slots')
          .select()
          .eq('character_id', characterId);
      expect(spellSlotRows, isEmpty);

      final pactSlotRows = await client
          .from('character_pact_slots')
          .select()
          .eq('character_id', characterId);
      expect(pactSlotRows, isEmpty);
    });

    test('createCharacter crée character_pact_slots au niveau 1 pour un '
        'Occultiste (D71 : avant ce correctif, cette table n\'était jamais '
        'écrite à la création, empêchant tout lancer de sort avant le premier '
        'repos court)', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final raceCatalog = await repository.fetchRaceCatalog();
      final classCatalog = await repository.fetchClassCatalog();
      final backgroundCatalog = await repository.fetchBackgroundCatalog();
      final skillCatalog = await repository.fetchSkillCatalog();
      final toolCatalog = await repository.fetchToolCatalog();
      final languageCatalog = await repository.fetchLanguageCatalog();
      final itemCatalog = await repository.fetchItemCatalog();

      final classOption = classCatalog.classes.singleWhere(
        (c) => c.name == 'Occultiste',
      );
      final backgroundOption = backgroundCatalog.backgrounds.singleWhere(
        (b) => b.id == reference.backgroundId,
      );

      final draft = CharacterCreationDraft(
        raceId: reference.raceId as int,
        classId: classOption.id,
        backgroundId: backgroundOption.id,
        abilityScores: const {
          'str': 10,
          'dex': 10,
          'con': 10,
          'int': 10,
          'wis': 10,
          'cha': 15,
        },
        equipmentChoiceTab: EquipmentChoiceTab.background,
      );

      final characterId = await repository.createCharacter(
        draft: draft,
        characterName: 'Test Intégration Pacte Niveau 1',
        raceCatalog: raceCatalog,
        classOption: classOption,
        backgroundOption: backgroundOption,
        skillCatalog: skillCatalog,
        toolCatalog: toolCatalog,
        languageCatalog: languageCatalog,
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: itemCatalog,
      );
      addTearDown(() async {
        await client.from('characters').delete().eq('id', characterId);
      });

      // D71 : comparé au calcul autoritaire
      // `SpellSlotProgression.pactMagicFor`, jamais à des valeurs recopiées
      // à la main ici — au niveau 1, une Occultiste a toujours 1 charge de
      // pacte de niveau 1 (voir `_pactMagicSlots`).
      final expectedPact = SpellSlotProgression.pactMagicFor(1);
      expect(expectedPact, isNotNull);

      final pactSlotRows = await client
          .from('character_pact_slots')
          .select()
          .eq('character_id', characterId);
      expect(pactSlotRows, hasLength(1));
      expect(pactSlotRows.single['slot_level'], expectedPact!.slotLevel);
      expect(
        (pactSlotRows.single['slots_total'] as num).toInt(),
        expectedPact.charges,
      );
      expect((pactSlotRows.single['slots_used'] as num).toInt(), 0);

      // Aucune ligne `character_spell_slots` : l'Occultiste n'est jamais
      // un lanceur "non-pacte" (voir [SpellSlotProgression.slotsForLevel]).
      final spellSlotRows = await client
          .from('character_spell_slots')
          .select()
          .eq('character_id', characterId);
      expect(spellSlotRows, isEmpty);
    });

    test('createCharacter peuple aussi character_tool_proficiencies pour un '
        'choix interactif d\'outil de classe (gap de couverture identifié en '
        'revue QA : le test "personnage complet" ci-dessus ne force jamais '
        'classToolChoices, donc n\'exerce jamais cette table enfant contre le '
        'vrai schéma — cette table a une colonne tool_id nullable + '
        'custom_text, jamais vérifiée en intégration avant ce test)', () async {
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final raceCatalog = await repository.fetchRaceCatalog();
      final classCatalog = await repository.fetchClassCatalog();
      final backgroundCatalog = await repository.fetchBackgroundCatalog();
      final skillCatalog = await repository.fetchSkillCatalog();
      final toolCatalog = await repository.fetchToolCatalog();
      final languageCatalog = await repository.fetchLanguageCatalog();
      final itemCatalog = await repository.fetchItemCatalog();

      final classOption = classCatalog.classes.singleWhere(
        (c) => c.id == reference.classId,
      );
      final backgroundOption = backgroundCatalog.backgrounds.singleWhere(
        (b) => b.id == reference.backgroundId,
      );
      final toolOption = toolCatalog.tools.singleWhere(
        (t) => t.id == reference.toolId,
      );

      final draft = CharacterCreationDraft(
        raceId: reference.raceId as int,
        classId: classOption.id,
        backgroundId: backgroundOption.id,
        abilityScores: const {
          'str': 10,
          'dex': 10,
          'con': 10,
          'int': 10,
          'wis': 10,
          'cha': 10,
        },
        // Force un choix interactif d'outil de classe résolvable vers un
        // vrai tool_id, indépendamment de ce que classOption.toolChoice
        // propose réellement (voir le rationale du test) — un nom d'outil
        // réel de toolCatalog suffit à exercer le chemin d'écriture,
        // ToolProficiencyResolver ne validant pas que ce nom appartient
        // effectivement au choix de la classe (cette validation, si elle
        // doit exister, vit à l'étape 5/9, pas dans le resolver de
        // l'étape 9/9).
        classToolChoices: [toolOption.name],
        equipmentChoiceTab: EquipmentChoiceTab.background,
      );

      final characterId = await repository.createCharacter(
        draft: draft,
        characterName: 'Test Intégration Outils',
        raceCatalog: raceCatalog,
        classOption: classOption,
        backgroundOption: backgroundOption,
        skillCatalog: skillCatalog,
        toolCatalog: toolCatalog,
        languageCatalog: languageCatalog,
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: itemCatalog,
      );
      addTearDown(() async {
        await client.from('characters').delete().eq('id', characterId);
      });

      final toolRows = await client
          .from('character_tool_proficiencies')
          .select()
          .eq('character_id', characterId);
      expect(toolRows, hasLength(1));
      expect(toolRows.single['tool_id'], toolOption.id);
      expect(toolRows.single['custom_text'], isNull);
    });

    test(
      'createCharacter nettoie la ligne characters (best-effort) si un '
      'insert de table enfant échoue après coup — simulé avec un class_id '
      'inexistant (violation de contrainte FK sur character_classes)',
      () async {
        final repository = SupabaseCharacterCreationRepository(client, cache);

        final raceCatalog = await repository.fetchRaceCatalog();
        final backgroundCatalog = await repository.fetchBackgroundCatalog();
        final backgroundOption = backgroundCatalog.backgrounds.singleWhere(
          (b) => b.id == reference.backgroundId,
        );

        const bogusClassOption = ClassOption(
          id: 999999999,
          name: 'Classe inexistante',
          description: '',
          hitDie: 6,
        );
        const uniqueCharacterName = 'Test Intégration Nettoyage Échec';

        final draft = CharacterCreationDraft(
          raceId: reference.raceId as int,
          classId: bogusClassOption.id,
          backgroundId: backgroundOption.id,
          abilityScores: const {'con': 10},
          equipmentChoiceTab: EquipmentChoiceTab.background,
        );

        await expectLater(
          repository.createCharacter(
            draft: draft,
            characterName: uniqueCharacterName,
            raceCatalog: raceCatalog,
            classOption: bogusClassOption,
            backgroundOption: backgroundOption,
            skillCatalog: const SkillCatalog(skills: []),
            toolCatalog: const ToolCatalog(tools: []),
            languageCatalog: const LanguageCatalog(languages: []),
            spellCatalog: const SpellCatalog(spells: []),
            itemCatalog: const ItemCatalog(items: []),
          ),
          throwsA(isA<CharacterCreationFailure>()),
        );

        final leftoverRows = await client
            .from('characters')
            .select('id')
            .eq('name', uniqueCharacterName);
        expect(
          leftoverRows,
          isEmpty,
          reason:
              'la ligne characters créée avant l\'échec de l\'insert '
              'character_classes (class_id inexistant) doit avoir été '
              'supprimée par le nettoyage best-effort de createCharacter',
        );
      },
    );

    // Ticket Project #7 PR 4/6 — test le plus important de cette PR : crée
    // un personnage MULTICLASSE complet (Guerrier 4 / Rôdeur 3, niveau
    // total 7) avec sous-classes, choix nommés, un don/augmentation ASI et
    // des sorts pour la classe lanceuse, puis vérifie l'état final en base
    // table par table, en comparant chaque fois aux calculateurs
    // AUTORITAIRES (jamais une valeur recopiée à la main) — même principe
    // que les tests ci-dessus (`SpellSlotProgression.nonZeroSlotTotals`).
    test(
      'createCharacter — build multiclasse complet (Guerrier 4 / Rôdeur 3) : '
      'classes, sous-classes, choix nommés, ASI et sorts par classe sont '
      'tous persistés correctement',
      () async {
        final repository = SupabaseCharacterCreationRepository(client, cache);

        final raceCatalog = await repository.fetchRaceCatalog();
        final classCatalog = await repository.fetchClassCatalog();
        final backgroundCatalog = await repository.fetchBackgroundCatalog();
        final skillCatalog = await repository.fetchSkillCatalog();
        final toolCatalog = await repository.fetchToolCatalog();
        final languageCatalog = await repository.fetchLanguageCatalog();
        final itemCatalog = await repository.fetchItemCatalog();
        final subclassCatalog = await repository.fetchSubclassCatalog();

        final guerrier = classCatalog.classes.singleWhere(
          (c) => c.name == 'Guerrier',
        );
        final rodeur = classCatalog.classes.singleWhere(
          (c) => c.name == 'Rôdeur',
        );
        final backgroundOption = backgroundCatalog.backgrounds.singleWhere(
          (b) => b.id == reference.backgroundId,
        );

        final guerrierSubclass = subclassCatalog.subclasses.singleWhere(
          (s) => s.classId == guerrier.id && s.name == 'Champion',
        );
        final rodeurSubclass = subclassCatalog.subclasses.singleWhere(
          (s) => s.classId == rodeur.id && s.name == 'Chasseur',
        );

        final rodeurSpellCatalog = await repository.fetchSpellCatalog(
          classId: rodeur.id,
        );
        final rodeurLevelOneSpellName = rodeurSpellCatalog.spells
            .firstWhere((s) => s.level == 1)
            .name;

        // Scores choisis pour satisfaire les DEUX prérequis de
        // multiclassage (RAW doc section 8.1) même après un éventuel bonus
        // racial (toujours positif) : Guerrier (Force OU Dextérité 13),
        // Rôdeur (Dextérité ET Sagesse 13).
        const baseAbilityScores = {
          'str': 12,
          'dex': 15,
          'con': 13,
          'int': 10,
          'wis': 13,
          'cha': 8,
        };
        const asiCardKey = '4'; // seuil ASI atteint par le Guerrier niveau 4.

        final draft = CharacterCreationDraft(
          raceId: reference.raceId as int,
          classId: guerrier.id,
          subclassId: guerrierSubclass.id,
          backgroundId: backgroundOption.id,
          abilityScores: baseAbilityScores,
          classFeatureChoiceValue: 'Duel',
          totalLevel: 7,
          primaryClassLevel: 4,
          additionalClasses: [
            ClassLevelEntry(
              classId: rodeur.id,
              level: 3,
              subclassId: rodeurSubclass.id,
              classFeatureChoiceValue: 'Dragons',
            ),
          ],
          multiclassSpellSelections: {
            rodeur.id: ClassSpellSelection(spells: [rodeurLevelOneSpellName]),
          },
          asiCardSelections: {
            '${guerrier.id}:$asiCardKey': const AsiCardSelection(
              method: AsiCardMethod.allocate,
              abilityAllocations: {'con': 2},
            ),
          },
          equipmentChoiceTab: EquipmentChoiceTab.background,
        );

        final characterId = await repository.createCharacter(
          draft: draft,
          characterName: 'Test Intégration Multiclasse',
          raceCatalog: raceCatalog,
          classOption: guerrier,
          backgroundOption: backgroundOption,
          skillCatalog: skillCatalog,
          toolCatalog: toolCatalog,
          languageCatalog: languageCatalog,
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: itemCatalog,
          classCatalog: classCatalog,
        );
        addTearDown(() async {
          await client.from('characters').delete().eq('id', characterId);
        });

        // --- character_classes : une ligne PAR classe, is_primary correct,
        // sous-classe de CHAQUE classe, niveau DANS chaque classe (pas le
        // niveau total).
        final classRows = await client
            .from('character_classes')
            .select()
            .eq('character_id', characterId)
            .order('is_primary', ascending: false);
        expect(classRows, hasLength(2));
        expect(classRows[0]['class_id'], guerrier.id);
        expect(classRows[0]['is_primary'], isTrue);
        expect(classRows[0]['level'], 4);
        expect(classRows[0]['subclass_id'], guerrierSubclass.id);
        expect(classRows[1]['class_id'], rodeur.id);
        expect(classRows[1]['is_primary'], isFalse);
        expect(classRows[1]['level'], 3);
        expect(classRows[1]['subclass_id'], rodeurSubclass.id);

        // --- character_ability_scores / character_ability_increases :
        // Constitution augmentée de +2 par la carte ASI, par rapport au
        // score FINAL (bonus racial inclus) calculé par l'oracle
        // `FinalAbilityScoresResolver` — jamais une valeur recopiée à la
        // main (un bonus racial de Constitution déplacerait silencieusement
        // l'attente autrement).
        final baseFinalScores = FinalAbilityScoresResolver.resolve(
          baseScores: baseAbilityScores,
          raceCatalog: raceCatalog,
          raceId: draft.raceId,
          subraceId: draft.subraceId,
          edition: draft.edition,
          racialBonusChoices: draft.racialBonusChoices,
        );
        final expectedFinalCon = baseFinalScores['con']! + 2;
        final abilityScoreRows = await client
            .from('character_ability_scores')
            .select()
            .eq('character_id', characterId);
        expect(abilityScoreRows, hasLength(6));
        final conRow = abilityScoreRows.singleWhere(
          (row) => row['ability_id'] == 'con',
        );
        expect((conRow['score'] as num).toInt(), expectedFinalCon);

        final abilityIncreaseRows = await client
            .from('character_ability_increases')
            .select()
            .eq('character_id', characterId);
        expect(abilityIncreaseRows, hasLength(1));
        expect(abilityIncreaseRows.single['ability_id'], 'con');
        expect((abilityIncreaseRows.single['increase'] as num).toInt(), 2);
        expect(abilityIncreaseRows.single['source'], 'asi');
        // Niveau DANS la classe concernée par ce seuil ASI (4), pas le
        // niveau total du personnage (7).
        expect((abilityIncreaseRows.single['level'] as num).toInt(), 4);

        // --- character_class_options : les deux choix nommés de niveau 1
        // (Style de combat du Guerrier "classe de départ", Ennemi juré du
        // Rôdeur "classe additionnelle") — AUCUNE autre ligne (pas de
        // second choix de sous-classe pour Champion/Chasseur, pas de faveur
        // de pacte sans Occultiste dans le build).
        final classOptionRows = await client
            .from('character_class_options')
            .select()
            .eq('character_id', characterId);
        expect(classOptionRows, hasLength(2));
        expect(
          classOptionRows.map((r) => r['chosen_value']),
          containsAll(['Duel', 'Dragons']),
        );

        // --- character_spells : le sort choisi pour le Rôdeur (classe
        // "connue", jamais préparée) est bien écrit avec le bon
        // `source_class_id`.
        final spellRows = await client
            .from('character_spells')
            .select()
            .eq('character_id', characterId);
        expect(spellRows, hasLength(1));
        expect(spellRows.single['source_class_id'], rodeur.id);
        expect(spellRows.single['status'], 'connu');

        // --- character_spell_slots : une seule classe lanceuse "non-pacte"
        // dans le build (Guerrier n'est pas lanceur) -> table STANDALONE du
        // Rôdeur à son PROPRE niveau (RAW doc section 5.1), jamais la
        // formule combinée.
        final expectedSlots = SpellSlotProgression.nonZeroSlotTotals([
          (className: 'Rôdeur', level: 3),
        ]);
        final spellSlotRows = await client
            .from('character_spell_slots')
            .select()
            .eq('character_id', characterId)
            .order('slot_level', ascending: true);
        expect(spellSlotRows, hasLength(expectedSlots.length));
        for (var i = 0; i < expectedSlots.length; i++) {
          expect(spellSlotRows[i]['slot_level'], expectedSlots[i].slotLevel);
          expect(
            (spellSlotRows[i]['slots_total'] as num).toInt(),
            expectedSlots[i].total,
          );
        }

        // --- character_pact_slots : jamais écrit, aucun Occultiste dans ce
        // build.
        final pactSlotRows = await client
            .from('character_pact_slots')
            .select()
            .eq('character_id', characterId);
        expect(pactSlotRows, isEmpty);

        // --- characters.max_hp/current_hp : comparé à l'oracle
        // `DirectCreationHitPointsCalculator`, jamais une valeur recopiée à
        // la main — modificateur de Constitution FINAL (ASI incluse)
        // appliqué UNIFORMÉMENT aux 7 niveaux (RAW doc section 2.2 : une
        // construction directe n'a pas de logique rétroactive à part).
        final expectedConstitutionModifier = ((expectedFinalCon - 10) / 2)
            .floor();
        final classBuilds = <DirectCreationClassBuild>[
          (
            className: 'Guerrier',
            hitDie: guerrier.hitDie,
            subclassName: null,
            level: 4,
            isPrimary: true,
          ),
          (
            className: 'Rôdeur',
            hitDie: rodeur.hitDie,
            subclassName: null,
            level: 3,
            isPrimary: false,
          ),
        ];
        final expectedMaxHp = DirectCreationHitPointsCalculator.maxHp(
          classes: classBuilds,
          constitutionModifier: expectedConstitutionModifier,
          subraceName: null,
          hasToughFeat: false,
        );
        final characterRow = await client
            .from('characters')
            .select()
            .eq('id', characterId)
            .single();
        expect((characterRow['max_hp'] as num).toInt(), expectedMaxHp);
        expect(characterRow['current_hp'], characterRow['max_hp']);

        // --- character_level_hp : une ligne PAR NIVEAU du personnage (1 à
        // 7, sans trou), comparée à l'oracle `DirectCreationLevelHpPlanner`.
        final expectedLevelHpRows = DirectCreationLevelHpPlanner.rows(
          classBuilds,
        );
        final levelHpRows = await client
            .from('character_level_hp')
            .select()
            .eq('character_id', characterId)
            .order('level', ascending: true);
        expect(levelHpRows, hasLength(expectedLevelHpRows.length));
        for (var i = 0; i < expectedLevelHpRows.length; i++) {
          expect(levelHpRows[i]['level'], expectedLevelHpRows[i].level);
          expect(
            (levelHpRows[i]['hp_rolled'] as num).toInt(),
            expectedLevelHpRows[i].hpRolled,
          );
          expect(levelHpRows[i]['method'], 'moyenne');
        }
      },
    );
  });
}
