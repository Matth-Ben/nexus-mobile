import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/character_creation_failure.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/class_skill_choices.dart';
import 'package:personnages/features/character_creation/domain/class_spell_selection.dart';
import 'package:personnages/features/character_creation/domain/class_starting_equipment.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/item_option.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_option.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_option.dart';
import 'package:personnages/features/character_creation/domain/race_tool_choice.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_option.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_option.dart';
import 'package:personnages/features/characters/data/warlock_pact_spell_repository.dart';
import 'package:personnages/features/characters/domain/patron_extended_spells.dart';
import 'package:personnages/features/characters/domain/warlock_pact.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Ces tests couvrent la stratégie "réseau d'abord, cache en secours" du
/// cache local (`ReferenceDataCache`, `lib/core/cache/`) sur
/// `SupabaseCharacterCreationRepository`, pour les 10 catalogues
/// `fetchXCatalog` (voir [_testCatalogCaching], appelé une fois par
/// catalogue dans `main()` — `fetchAlignmentCatalog`/`fetchSubclassCatalog`
/// ajoutés après coup, pour `features/xml_import/`, voir la doc de classe
/// d'`AlignmentOption`/`SubclassCatalog`).
/// Aucun double factice de `SupabaseClient`
/// lui-même n'existait déjà dans ce dépôt avant cette tâche (voir
/// `test_integration/README.md` : les repositories `Supabase*` sont
/// d'ordinaire exercés contre un vrai stack Supabase local dans
/// `test_integration/`, jamais mockés dans `flutter test`) — construire un
/// faux `PostgrestFilterBuilder`/`SupabaseQueryBuilder` compatible aurait été
/// fragile (classes concrètes, pas des interfaces). [_buildFakeSupabaseClient]
/// fake plutôt au niveau du transport HTTP (`http.Client`, déjà injectable
/// dans `SupabaseClient`, voir sa doc) avec `package:http/testing.dart`
/// (`MockClient`) : un vrai `SupabaseClient`/`PostgrestClient` tourne, seule
/// la réponse HTTP est fabriquée.
///
/// Note sur la vitesse de ces tests : `PostgrestClientOptions.retryEnabled`
/// n'a **aucun effet** sur les requêtes émises par `.from(table)` — bug/
/// limitation constatée en écrivant ce fichier : `SupabaseClient.from()`
/// construit un `SupabaseQueryBuilder` sans jamais lui transmettre
/// `retryEnabled`/`retryCount` (voir `package:supabase/src
/// /supabase_query_builder.dart`), contrairement à `SupabaseClient.rest`
/// (jamais utilisé par ce dépôt, qui n'appelle que `.from(...)`). Une requête
/// qui échoue par une exception Dart brute (`throwOnRequest`) subit donc
/// malgré tout les 3 tentatives par défaut de Postgrest (délais 1s/2s/4s,
/// ~7s au total) — accepté volontairement sur les 8 tests "aucun cache"
/// (un par catalogue, pour prouver que n'importe quelle exception, pas
/// seulement `PostgrestException`, déclenche le repli cache), mais évité sur
/// les scénarios "cache déjà présent" via [failureStatusCode] : un code HTTP
/// hors de `PostgrestClient.defaultRetryableStatusCodes` (`503`/`520`)
/// produit une `PostgrestException` **sans aucune retentative**, donc
/// instantanément — le chemin de repli testé (relire le cache, remapper) est
/// rigoureusement le même quel que soit le type d'exception intercepté par
/// le repository (voir `SupabaseCharacterCreationRepository._mappedFromCache`,
/// appelé depuis les deux clauses `catch`).
void main() {
  group('SupabaseCharacterCreationRepository (cache de secours)', () {
    late AppDatabase db;
    late ReferenceDataCache cache;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      cache = ReferenceDataCache(db);
    });

    tearDown(() async {
      await db.close();
    });

    _testCatalogCaching(
      description:
          'fetchRaceCatalog (plusieurs sous-requêtes : races, '
          'subraces, translations x2)',
      cacheKey: 'race_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchRaceCatalog(),
      tableRows: {
        'races': [
          {
            'id': 1,
            'ability_bonuses': {'dex': 2},
            'traits': <Map<String, dynamic>>[],
          },
        ],
        'subraces': [
          {
            'id': 11,
            'race_id': 1,
            'ability_bonuses': {'int': 1},
            'traits': <Map<String, dynamic>>[],
          },
        ],
        // Un seul endpoint `translations` sert les deux requêtes
        // (entity_type='race' ET entity_type='subrace') : notre double ne
        // filtre pas par query string (seulement par table), donc les deux
        // entity_id ci-dessous doivent coexister — sans conséquence sur le
        // mapping puisque chaque catalogue ne va chercher que l'entity_id
        // qui le concerne (voir `RaceRowMapper.toRaceOption`/
        // `toSubraceOption`).
        'translations': [
          {'entity_id': '1', 'value': 'Humain'},
          {'entity_id': '11', 'value': 'Humain des vallées'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.races, hasLength(1));
        expect(catalog.races.single.name, 'Humain');
        expect(catalog.subraces, hasLength(1));
        expect(catalog.subraces.single.name, 'Humain des vallées');
      },
    );

    _testCatalogCaching(
      description: 'fetchClassCatalog',
      cacheKey: 'class_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchClassCatalog(),
      tableRows: {
        'classes': [
          {
            'id': 2,
            'hit_die': 10,
            'skill_choices': {'count': 0, 'choices': <String>[]},
            'tool_proficiencies': <String>[],
          },
        ],
        // Sert à la fois `field_name='name'` et `field_name='description'`
        // (notre double ne filtre pas par query string) — sans conséquence,
        // ce test n'assert que sur `name`, voir la doc de classe.
        'translations': [
          {'entity_id': '2', 'value': 'Guerrier'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.classes, hasLength(1));
        expect(catalog.classes.single.name, 'Guerrier');
        expect(catalog.classes.single.hitDie, 10);
      },
    );

    _testCatalogCaching(
      description: 'fetchBackgroundCatalog',
      cacheKey: 'background_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchBackgroundCatalog(),
      tableRows: {
        'backgrounds': [
          {
            'id': 3,
            'skill_proficiencies': ['Perception'],
            'tool_or_language_choices': <String, dynamic>{},
            'equipment': ['Une arme'],
          },
        ],
        // Sert `name`/`feature_name`/`feature_description` (notre double ne
        // filtre pas par query string) — sans conséquence, ce test n'assert
        // que sur `name`/`skillProficiencies`, voir la doc de classe.
        'translations': [
          {'entity_id': '3', 'value': 'Soldat'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.backgrounds, hasLength(1));
        expect(catalog.backgrounds.single.name, 'Soldat');
        expect(catalog.backgrounds.single.skillProficiencies, ['Perception']);
      },
    );

    _testCatalogCaching(
      description: 'fetchToolCatalog',
      cacheKey: 'tool_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchToolCatalog(),
      tableRows: {
        'tools': [
          {'id': 4, 'category': 'instrument'},
        ],
        'translations': [
          {'entity_id': '4', 'value': 'Luth'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.tools, hasLength(1));
        expect(catalog.tools.single.name, 'Luth');
        expect(catalog.tools.single.category, 'instrument');
      },
    );

    _testCatalogCaching(
      description: 'fetchLanguageCatalog',
      cacheKey: 'language_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchLanguageCatalog(),
      tableRows: {
        'languages': [
          {'id': 5, 'type': 'standard'},
        ],
        'translations': [
          {'entity_id': '5', 'value': 'Elfique'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.languages, hasLength(1));
        expect(catalog.languages.single.name, 'Elfique');
        expect(catalog.languages.single.type, 'standard');
      },
    );

    group('fetchSpellCatalog (clé de cache paramétrée par classId)', () {
      final tableRowsForClass1 = <String, List<Map<String, dynamic>>>{
        'spell_classes': [
          {'spell_id': 5},
        ],
        'spells': [
          {
            'id': 5,
            'level': 1,
            'school': 'évocation',
            'casting_time': '1 action',
          },
        ],
        'translations': [
          {'entity_id': '5', 'value': 'Projectile magique'},
        ],
      };

      _testCatalogCaching(
        description: 'chemin de secours',
        cacheKey: 'spell_catalog_v2:1',
        cache: () => cache,
        fetch: (repository) => repository.fetchSpellCatalog(classId: 1),
        tableRows: tableRowsForClass1,
        verifySuccess: (dynamic catalog) {
          expect(catalog.spells, hasLength(1));
          expect(catalog.spells.single.name, 'Projectile magique');
        },
      );

      test('succès réseau : écrit une entrée de cache dédiée à classId, sans '
          'écraser celle d\'une autre classe', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(tableRows: tableRowsForClass1),
          cache,
        );

        await repository.fetchSpellCatalog(classId: 1);

        expect(await cache.get('spell_catalog_v2:1'), isNotNull);
        expect(
          await cache.get('spell_catalog_v2:2'),
          isNull,
          reason:
              'la clé de cache doit être paramétrée par classId, pas '
              'partagée entre classes',
        );
      });
    });

    _testCatalogCaching(
      description: 'fetchItemCatalog',
      cacheKey: 'item_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchItemCatalog(),
      tableRows: {
        'items': [
          {
            'id': 6,
            'category': 'arme',
            'cost': {'amount': 15, 'currency': 'gp'},
          },
        ],
        'translations': [
          {'entity_id': '6', 'value': 'Épée longue'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.items, hasLength(1));
        expect(catalog.items.single.name, 'Épée longue');
        expect(catalog.items.single.costAmount, 15);
      },
    );

    _testCatalogCaching(
      description: 'fetchSkillCatalog',
      cacheKey: 'skill_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchSkillCatalog(),
      tableRows: {
        'skills': [
          {'id': 7, 'ability_id': 'wis'},
        ],
        'translations': [
          {'entity_id': '7', 'value': 'Perception'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.skills, hasLength(1));
        expect(catalog.skills.single.name, 'Perception');
        expect(catalog.skills.single.abilityId, 'wis');
      },
    );

    _testCatalogCaching(
      description: 'fetchAlignmentCatalog',
      cacheKey: 'alignment_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchAlignmentCatalog(),
      tableRows: {
        'alignments': [
          {'id': 8},
        ],
        'translations': [
          {'entity_id': '8', 'value': 'Loyal bon'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.alignments, hasLength(1));
        expect(catalog.alignments.single.name, 'Loyal bon');
        expect(catalog.alignments.single.id, 8);
      },
    );

    _testCatalogCaching(
      description: 'fetchSubclassCatalog',
      cacheKey: 'subclass_catalog',
      cache: () => cache,
      fetch: (repository) => repository.fetchSubclassCatalog(),
      tableRows: {
        'subclasses': [
          {'id': 9, 'class_id': 3},
        ],
        'translations': [
          {'entity_id': '9', 'value': 'Domaine de la vie'},
        ],
      },
      verifySuccess: (dynamic catalog) {
        expect(catalog.subclasses, hasLength(1));
        expect(catalog.subclasses.single.name, 'Domaine de la vie');
        expect(catalog.subclasses.single.classId, 3);
      },
    );

    group('fetchFeatCatalog (ticket Project #7 PR 3/6, écran "Dons & '
        'augmentations")', () {
      // Pas `_testCatalogCaching` ici (contrairement aux 9 autres '
      // catalogues) : `LevelUpFeatOption` (`features/characters/domain/'
      // level_up_feat_option.dart`) est une classe simple SANS `==` '
      // surchargé (voir sa doc de classe) — `expect(catalog, '
      // expectedCatalog)` comparerait alors par IDENTITÉ d'instance, '
      // jamais égal entre deux appels distincts même à données '
      // identiques. Compare donc explicitement sur les champs plutôt '
      // que l'objet entier.
      const featTableRows = {
        'feats': [
          {'id': 10, 'prerequisites': <String, dynamic>{}},
        ],
        // Sert `name`/`description` (notre double ne filtre pas par
        // query string) — sans conséquence, ce test n'assert que sur
        // `name`.
        'translations': [
          {'entity_id': '10', 'value': 'Robuste physiquement'},
        ],
      };

      test(
        'succès réseau : écrit le cache et retourne le catalogue mappé',
        () async {
          final repository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(tableRows: featTableRows),
            cache,
          );

          final catalog = await repository.fetchFeatCatalog();

          expect(catalog, hasLength(1));
          expect(catalog.single.name, 'Robuste physiquement');
          expect(
            await cache.get('feat_catalog'),
            isNotNull,
            reason: 'le succès réseau doit avoir peuplé le cache',
          );
        },
      );

      test(
        'échec réseau + cache déjà présent : retombe sur le cache et '
        'produit le même catalogue (même id/name) que le mapper direct',
        () async {
          final onlineRepository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(tableRows: featTableRows),
            cache,
          );
          await onlineRepository.fetchFeatCatalog();

          final offlineRepository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(failureStatusCode: 500),
            cache,
          );
          final catalog = await offlineRepository.fetchFeatCatalog();

          expect(catalog, hasLength(1));
          expect(catalog.single.id, 10);
          expect(catalog.single.name, 'Robuste physiquement');
        },
      );

      test(
        'échec réseau + aucun cache : relance l\'erreur d\'origine',
        () async {
          final repository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(throwOnRequest: true),
            cache,
          );

          await expectLater(
            repository.fetchFeatCatalog(),
            throwsA(isA<CharacterCreationFailure>()),
          );
        },
      );
    });

    group('filtrage du contenu marqué is_incomplete', () {
      // Un seul test par catalogue suffit : le filtre vit dans
      // `_mapXxxCatalogPayload`, le même mapper que celui utilisé sur le
      // chemin de lecture depuis le cache (`_mappedFromCache`/
      // `_mappedFromFreshCache`) — voir la doc de classe de
      // `SupabaseCharacterCreationRepository`.
      test('fetchRaceCatalog omet une race is_incomplete: true', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 1,
                  'ability_bonuses': {'dex': 2},
                  'traits': <Map<String, dynamic>>[],
                  'is_incomplete': false,
                },
                {
                  'id': 26,
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                  'is_incomplete': true,
                },
              ],
              'subraces': const <Map<String, dynamic>>[],
              'translations': [
                {'entity_id': '1', 'value': 'Humain'},
                {'entity_id': '26', 'value': 'Conil'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        expect(catalog.races, hasLength(1));
        expect(catalog.races.single.name, 'Humain');
      });

      test(
        'fetchBackgroundCatalog omet un historique is_incomplete: true',
        () async {
          final repository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(
              tableRows: {
                'backgrounds': [
                  {
                    'id': 3,
                    'skill_proficiencies': ['Perception'],
                    'tool_or_language_choices': <String, dynamic>{},
                    'equipment': ['Une arme'],
                    'is_incomplete': false,
                  },
                  {
                    'id': 4,
                    'skill_proficiencies': <String>[],
                    'tool_or_language_choices': <String, dynamic>{},
                    'equipment': <String>[],
                    'is_incomplete': true,
                  },
                ],
                'translations': [
                  {'entity_id': '3', 'value': 'Soldat'},
                  {'entity_id': '4', 'value': 'Incomplet'},
                ],
              },
            ),
            cache,
          );

          final catalog = await repository.fetchBackgroundCatalog();

          expect(catalog.backgrounds, hasLength(1));
          expect(catalog.backgrounds.single.name, 'Soldat');
        },
      );

      test('fetchSpellCatalog omet un sort is_incomplete: true', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'spell_classes': [
                {'spell_id': 5},
                {'spell_id': 6},
              ],
              'spells': [
                {
                  'id': 5,
                  'level': 1,
                  'school': 'évocation',
                  'casting_time': '1 action',
                  'is_incomplete': false,
                },
                {
                  'id': 6,
                  'level': 1,
                  'school': 'évocation',
                  'casting_time': '1 action',
                  'is_incomplete': true,
                },
              ],
              'translations': [
                {'entity_id': '5', 'value': 'Projectile magique'},
                {'entity_id': '6', 'value': 'Sort incomplet'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchSpellCatalog(classId: 1);

        expect(catalog.spells, hasLength(1));
        expect(catalog.spells.single.name, 'Projectile magique');
      });
    });

    group('tri alphabétique normalisé des catalogues (accents ignorés)', () {
      // Sous `String.compareTo` brut, "Élémentaire" se classerait APRÈS
      // "Zénith" ou tout nom commençant par une lettre non accentuée
      // tardive (« É » a un point de code UTF-16 supérieur à la plupart des
      // lettres ASCII) — `FrenchTextNormalizer` corrige ce travers. Chaque
      // test ci-dessous fournit volontairement les lignes dans l'ordre
      // INVERSE de l'ordre alphabétique attendu, pour prouver que le tri est
      // bien appliqué (et pas juste "déjà dans le bon ordre par hasard").

      test(
        'fetchRaceCatalog : races triées, sous-races triées par race',
        () async {
          final repository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(
              tableRows: {
                'races': [
                  {
                    'id': 2,
                    'ability_bonuses': <String, dynamic>{},
                    'traits': <Map<String, dynamic>>[],
                  },
                  {
                    'id': 1,
                    'ability_bonuses': <String, dynamic>{},
                    'traits': <Map<String, dynamic>>[],
                  },
                ],
                'subraces': [
                  {
                    'id': 12,
                    'race_id': 1,
                    'ability_bonuses': <String, dynamic>{},
                    'traits': <Map<String, dynamic>>[],
                  },
                  {
                    'id': 11,
                    'race_id': 1,
                    'ability_bonuses': <String, dynamic>{},
                    'traits': <Map<String, dynamic>>[],
                  },
                ],
                'translations': [
                  {'entity_id': '1', 'value': 'Élémentin'},
                  {'entity_id': '2', 'value': 'Zéphyrien'},
                  {'entity_id': '11', 'value': 'Zéphyrien des sables'},
                  {'entity_id': '12', 'value': 'Élémentin des cavernes'},
                ],
              },
            ),
            cache,
          );

          final catalog = await repository.fetchRaceCatalog();

          expect(catalog.races.map((r) => r.name), ['Élémentin', 'Zéphyrien']);
          expect(catalog.subracesOf(1).map((s) => s.name), [
            'Élémentin des cavernes',
            'Zéphyrien des sables',
          ]);
        },
      );

      test('fetchRaceCatalog : races de base avant races d\'extension, '
          'alphabétique dans chaque groupe (retour utilisateur du '
          '03/10/2026) — lignes volontairement désordonnées (extension triée '
          'avant base alphabétiquement si on ignorait le regroupement, pour '
          'prouver que le groupe prime bien sur le nom)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 1,
                  'source': 'Eberron / Monstres du Multivers',
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                },
                {
                  'id': 2,
                  'source': 'Manuel des Joueurs',
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                },
                {
                  'id': 3,
                  'source': 'Manuel des Joueurs (2024)',
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                },
                {
                  'id': 4,
                  'source': 'Strixhaven : un programme de chaos',
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                },
              ],
              'subraces': <Map<String, dynamic>>[],
              'translations': [
                // "Aasimar" (extension) alphabétiquement avant "Elfe" et
                // "Humain" (base) : si le tri restait purement
                // alphabétique, il apparaîtrait en tête de liste.
                {'entity_id': '1', 'value': 'Aasimar'},
                {'entity_id': '2', 'value': 'Humain'},
                {'entity_id': '3', 'value': 'Elfe'},
                {'entity_id': '4', 'value': 'Zariel'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        expect(catalog.races.map((r) => r.name), [
          'Elfe',
          'Humain',
          'Aasimar',
          'Zariel',
        ]);
        expect(catalog.races.map((r) => r.isCoreSource), [
          true,
          true,
          false,
          false,
        ]);
      });

      test('fetchClassCatalog : classes triées', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'classes': [
                {
                  'id': 2,
                  'hit_die': 8,
                  'skill_choices': {'count': 0, 'choices': <String>[]},
                  'tool_proficiencies': <String>[],
                },
                {
                  'id': 1,
                  'hit_die': 10,
                  'skill_choices': {'count': 0, 'choices': <String>[]},
                  'tool_proficiencies': <String>[],
                },
              ],
              'translations': [
                {'entity_id': '1', 'value': 'Éclaireur'},
                {'entity_id': '2', 'value': 'Zélote'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchClassCatalog();

        expect(catalog.classes.map((c) => c.name), ['Éclaireur', 'Zélote']);
      });

      test('fetchBackgroundCatalog : historiques triés', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'backgrounds': [
                {
                  'id': 2,
                  'skill_proficiencies': <String>[],
                  'tool_or_language_choices': <String, dynamic>{},
                  'equipment': <String>[],
                },
                {
                  'id': 1,
                  'skill_proficiencies': <String>[],
                  'tool_or_language_choices': <String, dynamic>{},
                  'equipment': <String>[],
                },
              ],
              'translations': [
                {'entity_id': '1', 'value': 'Érudit de guerre'},
                {'entity_id': '2', 'value': 'Zingaro'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchBackgroundCatalog();

        expect(catalog.backgrounds.map((b) => b.name), [
          'Érudit de guerre',
          'Zingaro',
        ]);
      });

      test('fetchToolCatalog : outils triés', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'tools': [
                {'id': 2, 'category': 'instrument'},
                {'id': 1, 'category': 'instrument'},
              ],
              'translations': [
                {'entity_id': '1', 'value': 'Épinette'},
                {'entity_id': '2', 'value': 'Zampogna'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchToolCatalog();

        expect(catalog.tools.map((t) => t.name), ['Épinette', 'Zampogna']);
      });

      test('fetchLanguageCatalog : langues triées', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'languages': [
                {'id': 2, 'type': 'standard'},
                {'id': 1, 'type': 'standard'},
              ],
              'translations': [
                {'entity_id': '1', 'value': 'Élfique ancien'},
                {'entity_id': '2', 'value': 'Zahari'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchLanguageCatalog();

        expect(catalog.languages.map((l) => l.name), [
          'Élfique ancien',
          'Zahari',
        ]);
      });

      test('fetchSpellCatalog : sorts triés (harmonisation accents)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'spell_classes': [
                {'spell_id': 2},
                {'spell_id': 1},
              ],
              'spells': [
                {
                  'id': 2,
                  'level': 1,
                  'school': 'évocation',
                  'casting_time': '1 action',
                },
                {
                  'id': 1,
                  'level': 1,
                  'school': 'évocation',
                  'casting_time': '1 action',
                },
              ],
              'translations': [
                {'entity_id': '1', 'value': 'Éclair'},
                {'entity_id': '2', 'value': 'Zone de silence'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchSpellCatalog(classId: 1);

        expect(catalog.spells.map((s) => s.name), [
          'Éclair',
          'Zone de silence',
        ]);
      });
    });

    group('non-régression : catalogues qui doivent garder leur ordre '
        'canonique (pas de tri alphabétique)', () {
      test('fetchSkillCatalog : conserve l\'ordre `id` (ordre du Manuel des '
          'Joueurs, groupé par caractéristique)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'skills': [
                {'id': 1, 'ability_id': 'str'},
                {'id': 2, 'ability_id': 'wis'},
              ],
              'translations': [
                // Volontairement "en désordre alphabétique" : Perception
                // (id 2) devrait rester APRÈS Athlétisme (id 1) même si
                // "Athlétisme" > "Perception" n'est pas le cas ici — on
                // force l'inverse pour être sûr qu'aucun tri alphabétique
                // n'est appliqué.
                {'entity_id': '1', 'value': 'Zoologie (Athlétisme)'},
                {'entity_id': '2', 'value': 'Alchimie (Perception)'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchSkillCatalog();

        expect(catalog.skills.map((s) => s.name), [
          'Zoologie (Athlétisme)',
          'Alchimie (Perception)',
        ]);
      });

      test('fetchAlignmentCatalog : conserve l\'ordre `id` (grille classique '
          'Loyal/Neutre/Chaotique x Bon/Neutre/Mauvais)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'alignments': [
                {'id': 1},
                {'id': 2},
              ],
              'translations': [
                // Même principe que le test skills ci-dessus : "Zélé" (id 1)
                // avant "Altruiste" (id 2) alors que l'ordre alphabétique
                // voudrait l'inverse.
                {'entity_id': '1', 'value': 'Zélé (Loyal bon)'},
                {'entity_id': '2', 'value': 'Altruiste (Loyal neutre)'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchAlignmentCatalog();

        expect(catalog.alignments.map((a) => a.name), [
          'Zélé (Loyal bon)',
          'Altruiste (Loyal neutre)',
        ]);
      });

      test('fetchItemCatalog : conserve l\'ordre `id` (trié ailleurs, à '
          'l\'affichage — equipment_step_screen.dart)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'items': [
                {
                  'id': 1,
                  'category': 'arme',
                  'cost': {'amount': 1, 'currency': 'gp'},
                },
                {
                  'id': 2,
                  'category': 'arme',
                  'cost': {'amount': 1, 'currency': 'gp'},
                },
              ],
              'translations': [
                {'entity_id': '1', 'value': 'Zweihänder'},
                {'entity_id': '2', 'value': 'Arbalète'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchItemCatalog();

        expect(catalog.items.map((i) => i.name), ['Zweihänder', 'Arbalète']);
      });

      test(
        'fetchItemCatalog : omet une arme naturelle de race (jamais '
        'choisissable manuellement par un joueur d\'une autre race)',
        () async {
          final repository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(
              tableRows: {
                'items': [
                  {
                    'id': 1,
                    'category': 'arme',
                    'cost': {'amount': 1, 'currency': 'gp'},
                  },
                  {
                    'id': 120,
                    'category': 'arme',
                    'cost': {'amount': 0, 'currency': 'gp'},
                    'weapon_properties': {
                      'properties': ['à deux mains', 'naturelle'],
                    },
                  },
                ],
                'translations': [
                  {'entity_id': '1', 'value': 'Dague'},
                  {'entity_id': '120', 'value': 'Griffes félines'},
                ],
              },
            ),
            cache,
          );

          final catalog = await repository.fetchItemCatalog();

          expect(catalog.items, hasLength(1));
          expect(catalog.items.single.name, 'Dague');
        },
      );
    });

    test(
      'régression : la requête .select() sur `alignments` ne référence '
      'jamais `name` (colonne inexistante sur cette table — vit dans '
      '`translations`, même principe que les 8 autres catalogues '
      'ci-dessus) — `02-modele-donnees.md` la documente à tort comme une '
      'exception, régression réelle poussée sur `main` faisant échouer '
      'l\'import XML avec `column alignments.name does not exist` (42703)',
      () async {
        String? capturedAlignmentsSelect;
        final client = _buildFakeSupabaseClient(
          tableRows: {
            'alignments': [
              {'id': 8},
            ],
            'translations': [
              {'entity_id': '8', 'value': 'Loyal bon'},
            ],
          },
          onRequest: (request) {
            if (request.url.pathSegments.last == 'alignments') {
              capturedAlignmentsSelect = request.url.queryParameters['select'];
            }
          },
        );
        final repository = SupabaseCharacterCreationRepository(client, cache);

        final catalog = await repository.fetchAlignmentCatalog();

        expect(capturedAlignmentsSelect, isNotNull);
        expect(capturedAlignmentsSelect, isNot(contains('name')));
        expect(catalog.alignments.single.name, 'Loyal bon');
      },
    );

    test("tolerance de schema _selectFeatRows (P13) : si feats.category/"
        "feats.source n'existent pas encore (base anterieure a la "
        "migration 20261112120000_feats_category_source_edition), "
        "fetchFeatCatalog retente sans ces colonnes plutot que d'echouer "
        "entierement, meme principe que "
        "character_repository.dart::_selectFeatsWithTags", () async {
      var featsRequestCount = 0;
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          final table = request.url.pathSegments.last;
          if (table == 'feats') {
            featsRequestCount++;
            final select = request.url.queryParameters['select'] ?? '';
            if (select.contains('category')) {
              return http.Response(
                jsonEncode({
                  'message': 'column feats.category does not exist',
                  'code': '42703',
                }),
                400,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response(
              jsonEncode([
                {'id': 10, 'prerequisites': <String, dynamic>{}},
              ]),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          final rows = table == 'translations'
              ? [
                  {'entity_id': '10', 'value': 'Robuste physiquement'},
                ]
              : const <Map<String, dynamic>>[];
          return http.Response(
            jsonEncode(rows),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      final repository = SupabaseCharacterCreationRepository(client, cache);

      final catalog = await repository.fetchFeatCatalog();

      expect(
        featsRequestCount,
        2,
        reason:
            "premiere requete (avec category/source) en echec, puis "
            "relecture sans ces colonnes, jamais un echec complet de "
            "tout l'ecran Dons & augmentations sur une base anterieure "
            "a P13",
      );
      expect(catalog, hasLength(1));
      expect(catalog.single.name, 'Robuste physiquement');
    });

    group('fetchRaceCatalog : résolution de skill_choice/tool_choice/'
        'skill_proficiencies (choix de compétence(s)/outil(s) de race, carte '
        '"CHOIX DE RACE" de la fiche)', () {
      test(
        'Changelin : skill_choice {count:2, choices:[liste nommée]}',
        () async {
          final repository = SupabaseCharacterCreationRepository(
            _buildFakeSupabaseClient(
              tableRows: {
                'races': [
                  {
                    'id': 31,
                    'ability_bonuses': <String, dynamic>{},
                    'traits': <Map<String, dynamic>>[],
                    'skill_choice': {
                      'count': 2,
                      'choices': [
                        'Intimidation',
                        'Perspicacité',
                        'Persuasion',
                        'Représentation',
                        'Tromperie',
                      ],
                    },
                  },
                ],
                'subraces': const <Map<String, dynamic>>[],
                'translations': [
                  {'entity_id': '31', 'value': 'Changelin'},
                ],
              },
            ),
            cache,
          );

          final catalog = await repository.fetchRaceCatalog();

          final race = catalog.races.single;
          expect(race.skillChoice!.count, 2);
          expect(race.skillChoice!.choices, hasLength(5));
          expect(race.toolChoice, isNull);
          expect(race.skillProficiencies, isEmpty);
        },
      );

      test('Demi-elfe : skill_choice {count:2, choices:null} -> développé en '
          'les 18 compétences (choix libre)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 7,
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                  'skill_choice': {'count': 2, 'choices': null},
                },
              ],
              'subraces': const <Map<String, dynamic>>[],
              'translations': [
                {'entity_id': '7', 'value': 'Demi-elfe'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        expect(catalog.races.single.skillChoice!.count, 2);
        expect(catalog.races.single.skillChoice!.choices, hasLength(18));
      });

      test('Nain : tool_choice {count:1, choices:[liste nommée]} -> reporté '
          'tel quel, sans besoin du catalogue `tools`', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 3,
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                  'tool_choice': {
                    'count': 1,
                    'choices': [
                      'Outils de forgeron',
                      'Outils de brasseur',
                      'Outils de maçon',
                    ],
                  },
                },
              ],
              'subraces': const <Map<String, dynamic>>[],
              'translations': [
                {'entity_id': '3', 'value': 'Nain'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        final race = catalog.races.single;
        expect(race.toolChoice!.count, 1);
        expect(race.toolChoice!.choices, hasLength(3));
        expect(race.skillChoice, isNull);
      });

      test('Satyre : tool_choice {count:1, categories:["instrument"]} '
          'développé contre la table `tools` complète + skill_proficiencies '
          '(octroi automatique, pas un choix)', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 42,
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                  'skill_proficiencies': ['Persuasion', 'Représentation'],
                  'tool_choice': {
                    'count': 1,
                    'categories': ['instrument'],
                  },
                },
              ],
              'subraces': const <Map<String, dynamic>>[],
              'translations': [
                {'entity_id': '42', 'value': 'Satyre'},
                {'entity_id': '100', 'value': 'Luth'},
                {'entity_id': '101', 'value': 'Dés à jouer'},
              ],
              'tools': [
                {'id': 100, 'category': 'instrument'},
                {'id': 101, 'category': 'jeu'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        final race = catalog.races.single;
        expect(race.skillProficiencies, ['Persuasion', 'Représentation']);
        expect(race.skillChoice, isNull);
        expect(
          race.toolChoice!.choices,
          ['Luth'],
          reason:
              'seul "Luth" (catégorie instrument) doit apparaître, '
              '"Dés à jouer" (catégorie jeu) doit être exclu',
        );
      });

      test('Forgelier : ni skill_choice.choices ni tool_choice.choices/'
          'categories -> choix libre, développé respectivement en les 18 '
          'compétences et tout le catalogue `tools`', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 49,
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                  'skill_choice': {'count': 1},
                  'tool_choice': {'count': 1},
                },
              ],
              'subraces': const <Map<String, dynamic>>[],
              'translations': [
                {'entity_id': '49', 'value': 'Forgelier'},
                {'entity_id': '100', 'value': 'Luth'},
              ],
              'tools': [
                {'id': 100, 'category': 'instrument'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        final race = catalog.races.single;
        expect(race.skillChoice!.choices, hasLength(18));
        expect(race.toolChoice!.choices, ['Luth']);
      });

      test('race sans aucune des 3 colonnes (la grande majorité) -> '
          'skillChoice/toolChoice null, skillProficiencies vide', () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(
            tableRows: {
              'races': [
                {
                  'id': 1,
                  'ability_bonuses': <String, dynamic>{},
                  'traits': <Map<String, dynamic>>[],
                },
              ],
              'subraces': const <Map<String, dynamic>>[],
              'translations': [
                {'entity_id': '1', 'value': 'Humain'},
              ],
            },
          ),
          cache,
        );

        final catalog = await repository.fetchRaceCatalog();

        final race = catalog.races.single;
        expect(race.skillChoice, isNull);
        expect(race.toolChoice, isNull);
        expect(race.skillProficiencies, isEmpty);
      });
    });
  });

  group(
    'SupabaseCharacterCreationRepository (TTL cache d\'abord si frais)',
    () {
      late AppDatabase db;
      late ReferenceDataCache cache;

      setUp(() {
        db = AppDatabase(NativeDatabase.memory());
        cache = ReferenceDataCache(db);
      });

      tearDown(() async {
        await db.close();
      });

      // Couvre le mécanisme générique (`_mappedFromFreshCache`, identique
      // pour les 9 catalogues) sur un catalogue représentatif non paramétré
      // (fetchRaceCatalog, le plus complexe : plusieurs sous-requêtes) et sur
      // le catalogue paramétré par classId (fetchSpellCatalog), plutôt que de
      // répéter les 4 scénarios sur les 9 catalogues comme le fait le groupe
      // "cache de secours" ci-dessus (qui, lui, vérifie surtout le mapping
      // spécifique à chaque catalogue — non concerné par ce chantier TTL).
      _testCatalogTtl(
        description: 'fetchRaceCatalog',
        cacheKey: 'race_catalog',
        db: () => db,
        cache: () => cache,
        fetch: (repository) => repository.fetchRaceCatalog(),
        tableRows: {
          'races': [
            {
              'id': 1,
              'ability_bonuses': {'dex': 2},
              'traits': <Map<String, dynamic>>[],
            },
          ],
          'subraces': [
            {
              'id': 11,
              'race_id': 1,
              'ability_bonuses': {'int': 1},
              'traits': <Map<String, dynamic>>[],
            },
          ],
          'translations': [
            {'entity_id': '1', 'value': 'Humain'},
            {'entity_id': '11', 'value': 'Humain des vallées'},
          ],
        },
      );

      _testCatalogTtl(
        description:
            'fetchSpellCatalog (clé de cache paramétrée par classId, même '
            'TTL)',
        cacheKey: 'spell_catalog_v2:1',
        db: () => db,
        cache: () => cache,
        fetch: (repository) => repository.fetchSpellCatalog(classId: 1),
        tableRows: {
          'spell_classes': [
            {'spell_id': 5},
          ],
          'spells': [
            {
              'id': 5,
              'level': 1,
              'school': 'évocation',
              'casting_time': '1 action',
            },
          ],
          'translations': [
            {'entity_id': '5', 'value': 'Projectile magique'},
          ],
        },
      );
    },
  );
}

/// Génère les 3 tests communs à tous les catalogues `fetchXCatalog` (voir la
/// doc de classe en tête de ce fichier) : succès réseau (écrit le cache),
/// échec réseau + cache déjà présent (retombe dessus, même catalogue que le
/// mapper direct), échec réseau + aucun cache (relance l'erreur d'origine).
/// Factorise la répétition entre les 8 catalogues plutôt que de la dupliquer
/// intégralement 8 fois — seuls [tableRows]/[cacheKey]/[fetch]/[verifySuccess]
/// varient d'un catalogue à l'autre.
///
/// [cache] est un accesseur (pas une valeur directe) parce que la variable
/// `cache` de `main()` est réassignée à une base drift en mémoire fraîche
/// avant **chaque** test (`setUp`), pas une seule fois pour tout le fichier —
/// cette fonction ne construit les groupes de tests qu'une fois à la
/// déclaration de `main()`, donc capturer `cache` par valeur figerait
/// l'instance de la toute première exécution.
void _testCatalogCaching({
  required String description,
  required String cacheKey,
  required ReferenceDataCache Function() cache,
  required Future<dynamic> Function(CharacterCreationRepository repository)
  fetch,
  required Map<String, List<Map<String, dynamic>>> tableRows,
  required void Function(dynamic catalog) verifySuccess,
}) {
  group(description, () {
    test(
      'succès réseau : écrit le cache et retourne le catalogue mappé',
      () async {
        final repository = SupabaseCharacterCreationRepository(
          _buildFakeSupabaseClient(tableRows: tableRows),
          cache(),
        );

        final catalog = await fetch(repository);

        verifySuccess(catalog);
        expect(
          await cache().get(cacheKey),
          isNotNull,
          reason: 'le succès réseau doit avoir peuplé le cache',
        );
      },
    );

    test('échec réseau + cache déjà présent : retombe sur le cache et '
        'produit le même catalogue que le mapper direct', () async {
      final onlineRepository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(tableRows: tableRows),
        cache(),
      );
      final expectedCatalog = await fetch(onlineRepository);

      final offlineRepository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(failureStatusCode: 500),
        cache(),
      );
      final catalog = await fetch(offlineRepository);

      expect(catalog, expectedCatalog);
    });

    test('échec réseau + aucun cache : relance l\'erreur d\'origine', () async {
      final repository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(throwOnRequest: true),
        cache(),
      );

      await expectLater(
        fetch(repository),
        throwsA(isA<CharacterCreationFailure>()),
      );
    });
  });
}

/// Génère les 3 tests du groupe "TTL (cache d'abord si frais)" pour un
/// catalogue donné, sur le même principe que [_testCatalogCaching] : cache
/// frais (< 48h) sert directement le cache sans le moindre appel réseau ;
/// cache périmé (>= 48h) déclenche malgré tout une nouvelle tentative
/// réseau (qui réécrit le cache avec un `cachedAt` frais) ; réseau en échec
/// + cache périmé existant retombe quand même dessus plutôt que de ne rien
/// retourner (non-régression explicite du comportement "cache de secours"
/// déjà couvert par [_testCatalogCaching], mais avec un cache volontairement
/// périmé cette fois — voir la consigne de la tâche qui a introduit ce TTL :
/// "le TTL ne doit jamais faire disparaître un cache existant").
void _testCatalogTtl({
  required String description,
  required String cacheKey,
  required AppDatabase Function() db,
  required ReferenceDataCache Function() cache,
  required Future<dynamic> Function(CharacterCreationRepository repository)
  fetch,
  required Map<String, List<Map<String, dynamic>>> tableRows,
}) {
  group(description, () {
    test('cache frais (< 48h) : retourne le cache directement, sans le '
        'moindre appel réseau', () async {
      final onlineRepository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(tableRows: tableRows),
        cache(),
      );
      final expectedCatalog = await fetch(onlineRepository);

      var networkCallCount = 0;
      final repositoryWithFreshCache = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(
          tableRows: tableRows,
          onRequest: (_) => networkCallCount++,
        ),
        cache(),
      );
      final catalog = await fetch(repositoryWithFreshCache);

      expect(catalog, expectedCatalog);
      expect(
        networkCallCount,
        0,
        reason:
            'une entrée de cache fraîche (< 48h) ne doit déclencher '
            'aucune requête réseau',
      );
    });

    test('cache périmé (>= 48h) : retente le réseau, ce qui réécrit une '
        'entrée de cache fraîche', () async {
      final onlineRepository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(tableRows: tableRows),
        cache(),
      );
      await fetch(onlineRepository);
      await _backdateCacheEntry(
        db(),
        cacheKey,
        olderThan: const Duration(hours: 49),
      );
      expect(
        await cache().getFresh(cacheKey, maxAge: const Duration(hours: 48)),
        isNull,
        reason: 'le backdatage de test doit avoir rendu l\'entrée périmée',
      );

      final repositoryWithStaleCache = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(tableRows: tableRows),
        cache(),
      );
      await fetch(repositoryWithStaleCache);

      expect(
        await cache().getFresh(cacheKey, maxAge: const Duration(hours: 48)),
        isNotNull,
        reason:
            'un cache périmé doit avoir déclenché une nouvelle tentative '
            'réseau, qui réécrit le cache avec un cachedAt frais (comme '
            'avant ce chantier TTL, voir _writeCacheBestEffort)',
      );
    });

    test('réseau en échec + cache périmé existant : retombe dessus quand même '
        'plutôt que de ne rien retourner', () async {
      final onlineRepository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(tableRows: tableRows),
        cache(),
      );
      final expectedCatalog = await fetch(onlineRepository);
      await _backdateCacheEntry(
        db(),
        cacheKey,
        olderThan: const Duration(hours: 49),
      );

      final offlineRepository = SupabaseCharacterCreationRepository(
        _buildFakeSupabaseClient(failureStatusCode: 500),
        cache(),
      );
      final catalog = await fetch(offlineRepository);

      expect(
        catalog,
        expectedCatalog,
        reason:
            'le TTL ne doit jamais faire disparaître un cache existant, '
            'seulement décider s\'il faut le rafraîchir en priorité',
      );
    });
  });

  group('SupabaseCharacterCreationRepository.createCharacter — sorts innés '
      'raciaux', () {
    // JWT factice (exp lointain) : `recoverSession` l'accepte sans réseau —
    // même principe que `subclass_choice_repository_test.dart`.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    // Transport HTTP fabriqué dédié (pas [_buildFakeSupabaseClient], qui
    // encode toujours [tableRows] sous forme de tableau JSON) : l'insert
    // `characters` utilise `.select('id').single()`, qui attend un OBJET
    // JSON unique en réponse (jamais un tableau) — même principe que
    // `subclass_choice_repository_test.dart::_client`.
    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    // Brouillon/catalogues minimaux : aucun choix de sorts de classe/
    // compétences/outils/langues/équipement, pour qu'aucune autre table que
    // `characters`/`character_classes`/`character_level_hp`/
    // `character_spells` ne soit jamais écrite — même principe que
    // `subclass_choice_repository_test.dart::classInsertBody`.
    const classOption = ClassOption(
      id: 3,
      name: 'Clerc',
      description: '',
      hitDie: 8,
    );
    const backgroundOption = BackgroundOption(
      id: 1,
      name: 'Acolyte',
      skillProficiencies: [],
      featureName: '',
      featureDescription: '',
    );

    Future<List<Map<String, dynamic>>> createAndCaptureSpellInserts({
      required CharacterCreationDraft draft,
      required Map<String, List<Map<String, dynamic>>> tableRows,
      SpellCatalog spellCatalog = const SpellCatalog(spells: []),
      ClassOption createdClassOption = classOption,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final spellInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: tableRows,
        onRequest: (request) {
          if (request.method == 'POST' &&
              request.url.pathSegments.last == 'character_spells') {
            final body = jsonDecode(request.body);
            spellInserts.addAll(
              (body as List).map(
                (row) => Map<String, dynamic>.from(row as Map),
              ),
            );
          }
        },
      );

      await SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      ).createCharacter(
        draft: draft,
        characterName: 'Test',
        raceCatalog: const RaceCatalog(races: [], subraces: []),
        classOption: createdClassOption,
        backgroundOption: backgroundOption,
        skillCatalog: const SkillCatalog(skills: []),
        toolCatalog: const ToolCatalog(tools: []),
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: spellCatalog,
        itemCatalog: const ItemCatalog(items: []),
      );

      return spellInserts;
    }

    test(
      'Tieffelin : Thaumaturgie accordée dès la création (niveau 1)',
      () async {
        final spellInserts = await createAndCaptureSpellInserts(
          draft: const CharacterCreationDraft(classId: 3, raceId: 9),
          tableRows: {
            'racial_innate_spells': const [
              {'spell_id': 24, 'subrace_id': null, 'character_level': 1},
            ],
            'translations': const [
              {'entity_id': '24', 'value': 'Thaumaturgie'},
            ],
          },
        );

        expect(spellInserts, hasLength(1));
        expect(spellInserts.single['spell_id'], 24);
        expect(spellInserts.single['status'], 'inné');
        expect(spellInserts.single['source_class_id'], isNull);
      },
    );

    group('caractéristique d\'incantation raciale (ticket Nexus #384)', () {
      Future<List<http.Request>> createAndCapture({
        required CharacterCreationDraft draft,
        bool failAbilityUpdate = false,
        String failCode = 'PGRST204',
        int failStatus = 400,
      }) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final requests = <http.Request>[];
        final base = await signedInClient(tableRows: const {});
        final client = SupabaseClient(
          'https://fake.supabase.test',
          'fake-anon-key',
          httpClient: MockClient((request) async {
            requests.add(request);
            final table = request.url.pathSegments.last;
            if (failAbilityUpdate &&
                request.method == 'PATCH' &&
                table == 'characters' &&
                request.body.contains('racial_spellcasting_ability')) {
              return http.Response(
                jsonEncode({'message': 'refus simulé', 'code': failCode}),
                failStatus,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response(
              jsonEncode(
                table == 'characters'
                    ? const {'id': 'char-1'}
                    : const <Map<String, dynamic>>[],
              ),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
          postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
          authOptions: const AuthClientOptions(
            authFlowType: AuthFlowType.implicit,
          ),
        );
        await client.auth.recoverSession(
          jsonEncode(base.auth.currentSession!.toJson()),
        );

        await SupabaseCharacterCreationRepository(
          client,
          ReferenceDataCache(db),
        ).createCharacter(
          draft: draft,
          characterName: 'Test',
          raceCatalog: const RaceCatalog(races: [], subraces: []),
          classOption: classOption,
          backgroundOption: backgroundOption,
          skillCatalog: const SkillCatalog(skills: []),
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: const LanguageCatalog(languages: []),
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: const ItemCatalog(items: []),
        );
        return requests;
      }

      Iterable<http.Request> abilityUpdates(List<http.Request> requests) =>
          requests.where(
            (r) =>
                r.method == 'PATCH' &&
                r.url.pathSegments.last == 'characters' &&
                r.body.contains('racial_spellcasting_ability'),
          );

      test('choisie (Sagesse) : écrite sur le personnage créé, filtrée par '
          'id et owner_id ; jamais dans l\'insert', () async {
        final requests = await createAndCapture(
          draft: const CharacterCreationDraft(
            edition: '2024',
            classId: 3,
            raceId: 9,
            lineageId: 31,
            racialSpellcastingAbility: 'wis',
          ),
        );

        final update = abilityUpdates(requests).single;
        expect(jsonDecode(update.body), {'racial_spellcasting_ability': 'wis'});
        expect(update.url.queryParameters['id'], 'eq.char-1');
        expect(update.url.queryParameters['owner_id'], 'eq.user-1');
        final insert = requests.firstWhere(
          (r) => r.method == 'POST' && r.url.pathSegments.last == 'characters',
        );
        expect(insert.body, isNot(contains('racial_spellcasting_ability')));
        expect(insert.body, contains('"lineage_id":31'));
      });

      test('non choisie : aucune écriture', () async {
        final requests = await createAndCapture(
          draft: const CharacterCreationDraft(classId: 3, raceId: 9),
        );
        expect(abilityUpdates(requests), isEmpty);
      });

      test('colonne absente côté DeepCore (PGRST204) : la création aboutit '
          'quand même', () async {
        final requests = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 3,
            raceId: 9,
            lineageId: 40,
            racialSpellcastingAbility: 'cha',
          ),
          failAbilityUpdate: true,
        );
        expect(abilityUpdates(requests), hasLength(1));
      });

      test(
        'autre erreur (500) : tracée, la création aboutit quand même',
        () async {
          final requests = await createAndCapture(
            draft: const CharacterCreationDraft(
              classId: 3,
              raceId: 9,
              lineageId: 40,
              racialSpellcastingAbility: 'cha',
            ),
            failAbilityUpdate: true,
            failCode: 'XX000',
            failStatus: 500,
          );
          expect(abilityUpdates(requests), hasLength(1));
        },
      );
    });

    test(
      "Drow : Ténèbres (niveau 5) PAS accordée dès la création (niveau 1)",
      () async {
        // Simule la vraie restriction serveur `character_level <= 1` : la
        // ligne Ténèbres (`character_level: 5`) n'est donc jamais renvoyée
        // à ce niveau, ce double de transport HTTP ne filtrant pas
        // lui-même par query string (voir la doc de classe de ce fichier).
        final spellInserts = await createAndCaptureSpellInserts(
          draft: const CharacterCreationDraft(
            classId: 3,
            raceId: 2,
            subraceId: 3,
          ),
          tableRows: const {'racial_innate_spells': [], 'translations': []},
        );

        expect(spellInserts, isEmpty);
      },
    );

    test('Génasi : sort de sa sous-race accordé dès la création', () async {
      final spellInserts = await createAndCaptureSpellInserts(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceId: 23,
          subraceId: 25,
        ),
        tableRows: {
          'racial_innate_spells': const [
            {'spell_id': 77, 'subrace_id': 25, 'character_level': 1},
          ],
          'translations': const [
            {'entity_id': '77', 'value': 'Lévitation'},
          ],
        },
      );

      expect(spellInserts, hasLength(1));
      expect(spellInserts.single['spell_id'], 77);
      expect(spellInserts.single['status'], 'inné');
    });

    test('race personnalisée (raceId nul) : aucune lecture de sorts innés '
        'raciaux', () async {
      final spellInserts = await createAndCaptureSpellInserts(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceCustomText: 'Race maison',
        ),
        tableRows: const {},
      );

      expect(spellInserts, isEmpty);
    });

    // D43 du registre de dette technique (`docs/dette-technique.md`),
    // décision de Matthias du 10/10/2026 : un sort à la fois accordé comme
    // inné racial ET choisi comme sort de classe à la création doit obtenir
    // ses DEUX lignes `character_spells` (une 'inné', une ordinaire), jamais
    // une seule — avant cette décision, un filtre ici (`alreadyPlannedSpellIds`)
    // empêchait silencieusement d'écrire la ligne 'inné' dans ce cas
    // précis, privant le joueur de son lancer gratuit racial.
    test('sort à la fois racial inné ET choisi comme cantrip de classe : les '
        'DEUX lignes sont écrites (D43), sans conflit avec l\'index unique '
        'partiel (statuts différents)', () async {
      final spellInserts = await createAndCaptureSpellInserts(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceId: 9,
          classCantripChoices: ['Thaumaturgie'],
        ),
        tableRows: {
          'racial_innate_spells': const [
            {'spell_id': 24, 'subrace_id': null, 'character_level': 1},
          ],
          'translations': const [
            {'entity_id': '24', 'value': 'Thaumaturgie'},
          ],
        },
        spellCatalog: const SpellCatalog(
          spells: [
            SpellOption(
              id: 24,
              name: 'Thaumaturgie',
              level: 0,
              school: 'Transmutation',
              castingTime: '1 action',
            ),
          ],
        ),
      );

      expect(spellInserts, hasLength(2));
      final innateInsert = spellInserts.singleWhere(
        (row) => row['status'] == 'inné',
      );
      expect(innateInsert['spell_id'], 24);
      expect(innateInsert['source_class_id'], isNull);
      final ordinaryInsert = spellInserts.singleWhere(
        (row) => row['status'] != 'inné',
      );
      expect(ordinaryInsert['spell_id'], 24);
      // Clerc prépare ses sorts : `SpellcastingRules.statusFor('Clerc')`.
      expect(ordinaryInsert['status'], 'préparé');
      expect(ordinaryInsert['source_class_id'], 3);
    });
  });

  group('SupabaseCharacterCreationRepository.createCharacter — plafond des '
      'sorts préparés (D79)', () {
    // Même harnais JWT/transport HTTP que le groupe "sorts innés raciaux"
    // ci-dessus (`signedInClient`), dupliqué ici plutôt que factorisé —
    // même rationale documentée par le groupe "langue Commune" plus bas.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    Future<List<Map<String, dynamic>>> createAndCaptureSpellInserts({
      required CharacterCreationDraft draft,
      required ClassOption classOption,
      required SpellCatalog spellCatalog,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final spellInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) {
          if (request.method == 'POST' &&
              request.url.pathSegments.last == 'character_spells') {
            final body = jsonDecode(request.body);
            spellInserts.addAll(
              (body as List).map(
                (row) => Map<String, dynamic>.from(row as Map),
              ),
            );
          }
        },
      );

      await SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      ).createCharacter(
        draft: draft,
        characterName: 'Test',
        raceCatalog: const RaceCatalog(races: [], subraces: []),
        classOption: classOption,
        backgroundOption: const BackgroundOption(
          id: 1,
          name: 'Acolyte',
          skillProficiencies: [],
          featureName: '',
          featureDescription: '',
        ),
        skillCatalog: const SkillCatalog(skills: []),
        toolCatalog: const ToolCatalog(tools: []),
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: spellCatalog,
        itemCatalog: const ItemCatalog(items: []),
      );

      return spellInserts;
    }

    const magicienSpellCatalog = SpellCatalog(
      spells: [
        SpellOption(
          id: 201,
          name: 'Projectile magique',
          level: 1,
          school: '',
          castingTime: '',
        ),
        SpellOption(
          id: 202,
          name: 'Détection de la magie',
          level: 1,
          school: '',
          castingTime: '',
        ),
        SpellOption(
          id: 203,
          name: 'Image miroir',
          level: 1,
          school: '',
          castingTime: '',
        ),
        SpellOption(
          id: 204,
          name: 'Toile d\'araignée',
          level: 1,
          school: '',
          castingTime: '',
        ),
      ],
    );

    test('Magicien à faible Intelligence : le quota de sélection (6 sorts '
        'de grimoire) reste écrit, mais seul le plafond RAW est '
        "'préparé' — l'excédent devient 'connu'", () async {
      const magicien = ClassOption(
        id: 5,
        name: 'Magicien',
        description: '',
        hitDie: 6,
      );
      final spellInserts = await createAndCaptureSpellInserts(
        draft: const CharacterCreationDraft(
          classId: 5,
          // Intelligence 8 (mod -1) : plafond RAW = niveau 1 + (-1)
          // -> plancher 1 (`PreparedSpellsLimit.limitFor`).
          abilityScores: {'int': 8},
          classLevelOneSpellChoices: [
            'Projectile magique',
            'Détection de la magie',
            'Image miroir',
            'Toile d\'araignée',
          ],
        ),
        classOption: magicien,
        spellCatalog: magicienSpellCatalog,
      );

      // Quota de sélection inchangé : les 4 sorts choisis sont tous
      // écrits (le vrai quota RAW de 6 n'est pas atteint dans ce
      // brouillon de test, sans conséquence sur ce qui est vérifié
      // ici — la règle de plafonnement est indépendante du nombre de
      // sorts sélectionnés).
      expect(spellInserts, hasLength(4));
      final preparedCount = spellInserts
          .where((row) => row['status'] == 'préparé')
          .length;
      final knownCount = spellInserts
          .where((row) => row['status'] == 'connu')
          .length;
      expect(preparedCount, 1);
      expect(knownCount, 3);
      // Le premier sort choisi reste préparé (ordre de sélection, voir
      // `SpellSelectionResolver.capToPreparedLimit`).
      expect(
        spellInserts.firstWhere((row) => row['spell_id'] == 201)['status'],
        'préparé',
      );
      for (final demotedId in [202, 203, 204]) {
        expect(
          spellInserts.firstWhere(
            (row) => row['spell_id'] == demotedId,
          )['status'],
          'connu',
        );
      }
      // `source_class_id` inchangé par la rétrogradation.
      expect(spellInserts.every((row) => row['source_class_id'] == 5), isTrue);
    });

    test('Magicien à Intelligence suffisante : tout le quota sélectionné '
        'reste préparé', () async {
      const magicien = ClassOption(
        id: 5,
        name: 'Magicien',
        description: '',
        hitDie: 6,
      );
      final spellInserts = await createAndCaptureSpellInserts(
        draft: const CharacterCreationDraft(
          classId: 5,
          // Intelligence 16 (mod +3) : plafond RAW = niveau 1 + 3 = 4,
          // exactement le nombre de sorts sélectionnés ci-dessous.
          abilityScores: {'int': 16},
          classLevelOneSpellChoices: [
            'Projectile magique',
            'Détection de la magie',
            'Image miroir',
            'Toile d\'araignée',
          ],
        ),
        classOption: magicien,
        spellCatalog: magicienSpellCatalog,
      );

      expect(spellInserts, hasLength(4));
      expect(spellInserts.every((row) => row['status'] == 'préparé'), isTrue);
    });

    test('modificateur très négatif : le plafond RAW reste à 1, jamais 0 '
        'ni négatif', () async {
      const magicien = ClassOption(
        id: 5,
        name: 'Magicien',
        description: '',
        hitDie: 6,
      );
      final spellInserts = await createAndCaptureSpellInserts(
        draft: const CharacterCreationDraft(
          classId: 5,
          // Intelligence 1 (mod -5) : base niveau 1 + (-5) = -4 ->
          // plancher 1.
          abilityScores: {'int': 1},
          classLevelOneSpellChoices: [
            'Projectile magique',
            'Détection de la magie',
            'Image miroir',
            'Toile d\'araignée',
          ],
        ),
        classOption: magicien,
        spellCatalog: magicienSpellCatalog,
      );

      expect(spellInserts.where((row) => row['status'] == 'préparé').length, 1);
    });
  });

  group(
    'SupabaseCharacterCreationRepository.createCharacter — langue Commune',
    () {
      // Même principe que le harnais JWT/transport HTTP du groupe "sorts
      // innés raciaux" ci-dessus (`signedInClient`), dupliqué ici plutôt que
      // factorisé : ce groupe n'a besoin que de capturer les inserts
      // `character_languages`, pas `character_spells`.
      String jwt() {
        String part(Map<String, Object> json) =>
            base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
        return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
            '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
      }

      Future<SupabaseClient> signedInClient({
        required Map<String, List<Map<String, dynamic>>> tableRows,
        void Function(http.Request request)? onRequest,
      }) async {
        final client = SupabaseClient(
          'https://fake.supabase.test',
          'fake-anon-key',
          httpClient: MockClient((request) async {
            onRequest?.call(request);
            final table = request.url.pathSegments.last;
            final Object body = table == 'characters'
                ? const {'id': 'char-1'}
                : (tableRows[table] ?? const <Map<String, dynamic>>[]);
            return http.Response(
              jsonEncode(body),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
          postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
          authOptions: const AuthClientOptions(
            authFlowType: AuthFlowType.implicit,
          ),
        );
        await client.auth.recoverSession(
          jsonEncode({
            'access_token': jwt(),
            'refresh_token': 'r',
            'token_type': 'bearer',
            'expires_in': 3600,
            'expires_at': 4102444800,
            'user': {
              'id': 'user-1',
              'aud': 'authenticated',
              'app_metadata': <String, dynamic>{},
              'user_metadata': <String, dynamic>{},
              'created_at': '2026-01-01T00:00:00Z',
            },
          }),
        );
        return client;
      }

      const classOption = ClassOption(
        id: 3,
        name: 'Clerc',
        description: '',
        hitDie: 8,
      );
      const languageCatalog = LanguageCatalog(
        languages: [
          LanguageOption(id: 1, name: 'Commun', type: 'standard'),
          LanguageOption(id: 2, name: 'Elfique', type: 'standard'),
        ],
      );

      Future<List<Map<String, dynamic>>> createAndCaptureLanguageInserts({
        required CharacterCreationDraft draft,
        required BackgroundOption backgroundOption,
      }) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final languageInserts = <Map<String, dynamic>>[];
        final client = await signedInClient(
          tableRows: const {},
          onRequest: (request) {
            if (request.method == 'POST' &&
                request.url.pathSegments.last == 'character_languages') {
              final body = jsonDecode(request.body);
              languageInserts.addAll(
                (body as List).map(
                  (row) => Map<String, dynamic>.from(row as Map),
                ),
              );
            }
          },
        );

        await SupabaseCharacterCreationRepository(
          client,
          ReferenceDataCache(db),
        ).createCharacter(
          draft: draft,
          characterName: 'Test',
          raceCatalog: const RaceCatalog(races: [], subraces: []),
          classOption: classOption,
          backgroundOption: backgroundOption,
          skillCatalog: const SkillCatalog(skills: []),
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: languageCatalog,
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: const ItemCatalog(items: []),
        );

        return languageInserts;
      }

      test('historique sans langue bonus (quota nul) : Commun est quand même '
          'insérée', () async {
        final inserts = await createAndCaptureLanguageInserts(
          draft: const CharacterCreationDraft(classId: 3),
          backgroundOption: const BackgroundOption(
            id: 1,
            name: 'Acolyte',
            skillProficiencies: [],
            featureName: '',
            featureDescription: '',
          ),
        );

        expect(inserts, hasLength(1));
        expect(inserts.single['language_id'], 1);
      });

      test('historique avec une langue bonus choisie : Commun ET la langue '
          'bonus sont insérées', () async {
        final inserts = await createAndCaptureLanguageInserts(
          draft: const CharacterCreationDraft(
            classId: 3,
            backgroundLanguageChoices: ['Elfique'],
          ),
          backgroundOption: const BackgroundOption(
            id: 1,
            name: 'Acolyte',
            skillProficiencies: [],
            featureName: '',
            featureDescription: '',
            languageChoiceCount: 1,
          ),
        );

        expect(
          inserts.map((row) => row['language_id']),
          containsAll(<int>[1, 2]),
        );
        expect(inserts, hasLength(2));
      });
    },
  );

  group('SupabaseCharacterCreationRepository.createCharacter — lineage_id', () {
    // Même principe que le harnais JWT/transport HTTP du groupe "sorts
    // innés raciaux" ci-dessus (`signedInClient`), dupliqué ici plutôt que
    // factorisé : ce groupe capture le corps de l'insert `characters`
    // lui-même, pas celui de `character_spells`.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    const classOption = ClassOption(
      id: 3,
      name: 'Clerc',
      description: '',
      hitDie: 8,
    );
    const backgroundOption = BackgroundOption(
      id: 1,
      name: 'Acolyte',
      skillProficiencies: [],
      featureName: '',
      featureDescription: '',
    );

    Future<
      ({Map<String, dynamic> characterInsert, List<String> requestedTables})
    >
    createAndCapture({
      required CharacterCreationDraft draft,
      Map<String, List<Map<String, dynamic>>> tableRows = const {},
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      Map<String, dynamic>? characterInsert;
      final requestedTables = <String>[];
      final client = await signedInClient(
        tableRows: tableRows,
        onRequest: (request) {
          requestedTables.add(request.url.pathSegments.last);
          if (request.method == 'POST' &&
              request.url.pathSegments.last == 'characters') {
            characterInsert = Map<String, dynamic>.from(
              jsonDecode(request.body) as Map,
            );
          }
        },
      );

      await SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      ).createCharacter(
        draft: draft,
        characterName: 'Test',
        raceCatalog: const RaceCatalog(races: [], subraces: []),
        classOption: classOption,
        backgroundOption: backgroundOption,
        skillCatalog: const SkillCatalog(skills: []),
        toolCatalog: const ToolCatalog(tools: []),
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: const ItemCatalog(items: []),
      );

      return (
        characterInsert: characterInsert!,
        requestedTables: requestedTables,
      );
    }

    test('lignée choisie explicitement (Tieffelin) : lineage_id = son id, '
        'aucune requête race_lineages (la dérivation ne sert qu\'aux races '
        'sans choix explicite, voir Gnome/Génasi ci-dessous), quelle que '
        'soit l\'édition', () async {
      final result = await createAndCapture(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceId: 9,
          lineageId: 32,
          edition: '2014',
        ),
      );

      expect(result.characterInsert['lineage_id'], 32);
      expect(result.requestedTables, isNot(contains('race_lineages')));
    });

    test('édition 2024, Gnome des forêts (sous-race correspondant à une ligne '
        'race_lineages) : lineage_id dérivé automatiquement de la sous-race '
        'choisie', () async {
      final result = await createAndCapture(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceId: 6,
          subraceId: 8,
          edition: '2024',
        ),
        tableRows: {
          'race_lineages': const [
            {'id': 23},
          ],
        },
      );

      expect(result.characterInsert['lineage_id'], 23);
    });

    test(
      // Chantier "différenciation 2014/2024 pour les races" (24/10/2026) :
      // la dérivation AUTOMATIQUE depuis la sous-race (Gnome/Génasi) est
      // réservée à l'édition 2024 — en 2014, le personnage garde uniquement
      // `subrace_id`, les sorts raciaux innés revenant au système
      // `subrace_id` déjà existant (comportement d'avant l'introduction du
      // système "Lignée"). Aucune requête `race_lineages` ne doit même être
      // envoyée dans ce cas.
      'édition 2014, Gnome des forêts : AUCUNE dérivation automatique, '
      'lineage_id reste nul malgré la ligne race_lineages correspondante',
      () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 3,
            raceId: 6,
            subraceId: 8,
            edition: '2014',
          ),
          tableRows: {
            'race_lineages': const [
              {'id': 23},
            ],
          },
        );

        expect(result.characterInsert['lineage_id'], isNull);
        expect(result.requestedTables, isNot(contains('race_lineages')));
      },
    );

    test(
      'édition 2024, Gnome des profondeurs (sous-race SANS ligne '
      'race_lineages correspondante) : lineage_id reste absent/nul',
      () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 3,
            raceId: 6,
            subraceId: 99,
            edition: '2024',
          ),
          tableRows: const {'race_lineages': []},
        );

        expect(result.characterInsert['lineage_id'], isNull);
      },
    );

    test(
      'ni lignée explicite ni sous-race (ex. Humain) : aucune requête '
      'race_lineages, lineage_id reste nul, quelle que soit l\'édition',
      () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 3,
            raceId: 2,
            edition: '2024',
          ),
        );

        expect(result.characterInsert['lineage_id'], isNull);
        expect(result.requestedTables, isNot(contains('race_lineages')));
      },
    );

    // Chantier "choix d'édition 2014/2024 par personnage" :
    // `draft.edition` est persisté tel quel dans `characters.edition`,
    // immuable ensuite — voir `EditionStepScreen`/`CharacterCreationDraft
    // .edition`.
    test('draft.edition = \'2014\' (défaut) est persisté tel quel dans '
        'characters.edition', () async {
      final result = await createAndCapture(
        draft: const CharacterCreationDraft(classId: 3, raceId: 2),
      );

      expect(result.characterInsert['edition'], '2014');
    });

    test('draft.edition = \'2024\' est persisté tel quel dans '
        'characters.edition', () async {
      final result = await createAndCapture(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceId: 2,
          edition: '2024',
        ),
      );

      expect(result.characterInsert['edition'], '2024');
    });
  });

  group('SupabaseCharacterCreationRepository.createCharacter — '
      'character_race_choices (carte "CHOIX DE RACE" de la fiche)', () {
    // Même principe que le harnais JWT/transport HTTP des groupes
    // précédents (`signedInClient`), dupliqué ici plutôt que factorisé —
    // voir la doc de classe de ce fichier.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    const classOption = ClassOption(
      id: 3,
      name: 'Clerc',
      description: '',
      hitDie: 8,
    );
    const backgroundOption = BackgroundOption(
      id: 1,
      name: 'Acolyte',
      skillProficiencies: [],
      featureName: '',
      featureDescription: '',
    );
    const skillCatalog = SkillCatalog(
      skills: [
        SkillOption(id: 201, name: 'Persuasion', abilityId: 'cha'),
        SkillOption(id: 202, name: 'Représentation', abilityId: 'cha'),
        SkillOption(id: 203, name: 'Tromperie', abilityId: 'cha'),
      ],
    );
    const toolCatalog = ToolCatalog(
      tools: [ToolOption(id: 301, name: 'Luth', category: 'instrument')],
    );

    Future<
      ({
        List<Map<String, dynamic>> raceChoiceInserts,
        List<Map<String, dynamic>> skillInserts,
        List<Map<String, dynamic>> toolInserts,
      })
    >
    createAndCapture({
      required CharacterCreationDraft draft,
      required RaceCatalog raceCatalog,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final raceChoiceInserts = <Map<String, dynamic>>[];
      final skillInserts = <Map<String, dynamic>>[];
      final toolInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) {
          if (request.method != 'POST') return;
          final table = request.url.pathSegments.last;
          final body = jsonDecode(request.body);
          if (body is! List) return;
          final rows = body.map((row) => Map<String, dynamic>.from(row as Map));
          if (table == 'character_race_choices') {
            raceChoiceInserts.addAll(rows);
          } else if (table == 'character_skill_proficiencies') {
            skillInserts.addAll(rows);
          } else if (table == 'character_tool_proficiencies') {
            toolInserts.addAll(rows);
          }
        },
      );

      await SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      ).createCharacter(
        draft: draft,
        characterName: 'Test',
        raceCatalog: raceCatalog,
        classOption: classOption,
        backgroundOption: backgroundOption,
        skillCatalog: skillCatalog,
        toolCatalog: toolCatalog,
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: const ItemCatalog(items: []),
      );

      return (
        raceChoiceInserts: raceChoiceInserts,
        skillInserts: skillInserts,
        toolInserts: toolInserts,
      );
    }

    test('Changelin (choix interactif de compétences) : chaque compétence '
        'choisie écrit une ligne character_skill_proficiencies ET une ligne '
        'character_race_choices (kind: competence)', () async {
      const changelin = RaceOption(
        id: 31,
        name: 'Changelin',
        abilityBonuses: {},
        traits: [],
        source: '',
        skillChoice: ClassSkillChoices(
          count: 2,
          choices: ['Persuasion', 'Représentation', 'Tromperie'],
        ),
      );
      final result = await createAndCapture(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceId: 31,
          raceSkillChoices: ['Persuasion', 'Tromperie'],
        ),
        raceCatalog: const RaceCatalog(races: [changelin], subraces: []),
      );

      expect(
        result.skillInserts.map((row) => row['skill_id']),
        containsAll(<int>[201, 203]),
      );
      expect(result.raceChoiceInserts, hasLength(2));
      expect(
        result.raceChoiceInserts.every((row) => row['kind'] == 'competence'),
        isTrue,
      );
      expect(
        result.raceChoiceInserts.map((row) => row['skill_id']),
        containsAll(<int>[201, 203]),
      );
      expect(
        result.raceChoiceInserts.every((row) => row['tool_id'] == null),
        isTrue,
      );
    });

    test(
      'Satyre (octroi automatique, pas un choix) : skill_proficiencies '
      'écrit aussi character_skill_proficiencies ET character_race_choices',
      () async {
        const satyre = RaceOption(
          id: 42,
          name: 'Satyre',
          abilityBonuses: {},
          traits: [],
          source: '',
          skillProficiencies: ['Persuasion', 'Représentation'],
          toolChoice: RaceToolChoice(count: 1, choices: ['Luth']),
        );
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 3,
            raceId: 42,
            raceToolChoices: ['Luth'],
          ),
          raceCatalog: const RaceCatalog(races: [satyre], subraces: []),
        );

        expect(
          result.skillInserts.map((row) => row['skill_id']),
          containsAll(<int>[201, 202]),
        );
        final competenceRows = result.raceChoiceInserts
            .where((row) => row['kind'] == 'competence')
            .toList();
        expect(
          competenceRows.map((row) => row['skill_id']),
          containsAll(<int>[201, 202]),
        );
        final outilRows = result.raceChoiceInserts
            .where((row) => row['kind'] == 'outil')
            .toList();
        expect(outilRows, hasLength(1));
        expect(outilRows.single['tool_id'], 301);
        expect(result.toolInserts.map((row) => row['tool_id']), contains(301));
      },
    );

    test('race personnalisée (raceId nul) : aucune ligne '
        'character_race_choices, même si des choix de la même étape sont '
        'présents par erreur dans le brouillon', () async {
      final result = await createAndCapture(
        draft: const CharacterCreationDraft(
          classId: 3,
          raceCustomText: 'Race maison',
        ),
        raceCatalog: const RaceCatalog(races: [], subraces: []),
      );

      expect(result.raceChoiceInserts, isEmpty);
    });
  });

  group('SupabaseCharacterCreationRepository.createCharacter — arme naturelle '
      'de race (RaceOption.naturalWeaponItemId)', () {
    // Même principe que le harnais JWT/transport HTTP des groupes
    // précédents (`signedInClient`), dupliqué ici plutôt que factorisé —
    // voir la doc de classe de ce fichier.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    // `natureWeaponItemId` (120, « Griffes félines ») n'a volontairement
    // aucune entrée dans `itemCatalog` : exclue de tout catalogue d'items
    // (voir `_mapItemCatalogPayload`), son `item_id` suffit à
    // `createCharacter` pour construire sa ligne d'inventaire.
    const natureWeaponItemId = 120;
    const tabaxi = RaceOption(
      id: 50,
      name: 'Tabaxi',
      abilityBonuses: {},
      traits: [],
      source: '',
      naturalWeaponItemId: natureWeaponItemId,
    );
    const humain = RaceOption(
      id: 1,
      name: 'Humain',
      abilityBonuses: {},
      traits: [],
      source: '',
    );
    const dague = ItemOption(
      id: 1,
      name: 'Dague',
      category: 'arme',
      costAmount: 2,
    );
    const guerrier = ClassOption(
      id: 5,
      name: 'Guerrier',
      description: '',
      hitDie: 10,
      startingEquipment: [
        ClassEquipmentOption(
          label: 'A',
          items: [(name: 'Dague', quantity: 1)],
          gold: 0,
        ),
      ],
    );
    const backgroundOption = BackgroundOption(
      id: 1,
      name: 'Soldat',
      skillProficiencies: [],
      featureName: '',
      featureDescription: '',
    );

    Future<List<Map<String, dynamic>>> createAndCaptureInventory({
      required CharacterCreationDraft draft,
      required RaceCatalog raceCatalog,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final inventoryInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) {
          if (request.method != 'POST') return;
          if (request.url.pathSegments.last != 'character_inventory') {
            return;
          }
          final body = jsonDecode(request.body);
          if (body is! List) return;
          inventoryInserts.addAll(
            body.map((row) => Map<String, dynamic>.from(row as Map)),
          );
        },
      );

      await SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      ).createCharacter(
        draft: draft,
        characterName: 'Test',
        raceCatalog: raceCatalog,
        classOption: guerrier,
        backgroundOption: backgroundOption,
        skillCatalog: const SkillCatalog(skills: []),
        toolCatalog: const ToolCatalog(tools: []),
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: const ItemCatalog(items: [dague]),
      );

      return inventoryInserts;
    }

    test('Tabaxi : l\'arme naturelle est insérée déjà équipée, l\'arme de '
        'départ de classe (Dague) reste dans l\'inventaire non équipée '
        '(plus de place dans le set principal)', () async {
      final inventory = await createAndCaptureInventory(
        draft: const CharacterCreationDraft(classId: 5, raceId: 50),
        raceCatalog: const RaceCatalog(races: [tabaxi], subraces: []),
      );

      final naturalLine = inventory.firstWhere(
        (row) => row['item_id'] == natureWeaponItemId,
      );
      expect(naturalLine['equipped'], isTrue);
      expect(naturalLine['quantity'], 1);

      final dagueLine = inventory.firstWhere(
        (row) => row['item_id'] == dague.id,
      );
      expect(
        dagueLine['equipped'],
        isFalse,
        reason: 'l\'arme naturelle occupe déjà les 2 mains du set principal',
      );
    });

    test(
      'Humain (pas d\'arme naturelle) : comportement inchangé, l\'arme de '
      'départ de classe s\'équipe normalement dans le set principal',
      () async {
        final inventory = await createAndCaptureInventory(
          draft: const CharacterCreationDraft(classId: 5, raceId: 1),
          raceCatalog: const RaceCatalog(races: [humain], subraces: []),
        );

        expect(
          inventory.any((row) => row['item_id'] == natureWeaponItemId),
          isFalse,
        );
        final dagueLine = inventory.firstWhere(
          (row) => row['item_id'] == dague.id,
        );
        expect(dagueLine['equipped'], isTrue);
      },
    );
  });

  // Ticket Project #7 : défense en profondeur du garde-fou RAW de
  // multiclassage (`docs/regles-creation-niveau-n.md` section 8.1), déjà
  // appliqué côté UI par `presentation/summary_step_screen.dart` (voir ses
  // tests) — ce groupe vérifie que `createCharacter` lève lui-même, AVANT
  // tout appel réseau, si ce garde-fou était un jour contourné côté appelant
  // (bug futur, test, etc.), même discipline que le plafond ASI à 20.
  group('SupabaseCharacterCreationRepository.createCharacter — garde-fou de '
      'prérequis de multiclassage (défense en profondeur, RAW doc section '
      '8.1)', () {
    // Même principe que le harnais JWT/transport HTTP des groupes
    // précédents (`signedInClient`), dupliqué ici plutôt que factorisé —
    // voir la doc de classe de ce fichier.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    // Magicien (int 13 requis) comme classe de départ, satisfait par
    // `abilityScores['int'] == 15` dans les deux tests ci-dessous — seule la
    // classe ADDITIONNELLE diffère (Rôdeur en échec / Guerrier qui réussit).
    const magicien = ClassOption(
      id: 20,
      name: 'Magicien',
      description: '',
      hitDie: 6,
    );
    const abilityScores = {
      'str': 8,
      'dex': 14,
      'con': 13,
      'int': 15,
      'wis': 10,
      'cha': 12,
    };
    const backgroundOption = BackgroundOption(
      id: 1,
      name: 'Sage',
      skillProficiencies: [],
      featureName: '',
      featureDescription: '',
    );

    test('build à 2 classes qui échoue le prérequis (Rôdeur, Sagesse '
        'manquante) : lève une CharacterCreationFailure avant tout appel '
        'réseau, aucune ligne `characters` écrite', () async {
      const rodeur = ClassOption(
        id: 21,
        name: 'Rôdeur',
        description: '',
        hitDie: 10,
      );
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final requestedTables = <String>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) =>
            requestedTables.add(request.url.pathSegments.last),
      );

      final repository = SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      );

      await expectLater(
        repository.createCharacter(
          draft: const CharacterCreationDraft(
            abilityScores: abilityScores,
            primaryClassLevel: 1,
            totalLevel: 2,
            additionalClasses: [ClassLevelEntry(classId: 21, level: 1)],
          ),
          characterName: 'Test',
          raceCatalog: const RaceCatalog(races: [], subraces: []),
          classOption: magicien,
          backgroundOption: backgroundOption,
          skillCatalog: const SkillCatalog(skills: []),
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: const LanguageCatalog(languages: []),
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: const ItemCatalog(items: []),
          classCatalog: const ClassCatalog(classes: [magicien, rodeur]),
        ),
        throwsA(
          isA<CharacterCreationFailure>().having(
            (failure) => failure.message,
            'message',
            'Rôdeur : nécessite Dextérité 13 et Sagesse 13',
          ),
        ),
      );
      expect(
        requestedTables,
        isEmpty,
        reason:
            'le garde-fou doit lever AVANT tout appel réseau, voir la '
            'documentation de `createCharacter`',
      );
    });

    test('build à 2 classes qui remplit le prérequis (Guerrier, clause OU '
        'satisfaite par Dextérité) : crée le personnage normalement, une '
        'ligne `character_classes` par classe du build', () async {
      const guerrier = ClassOption(
        id: 22,
        name: 'Guerrier',
        description: '',
        hitDie: 10,
      );
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final classInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) {
          if (request.method == 'POST' &&
              request.url.pathSegments.last == 'character_classes') {
            final body = jsonDecode(request.body);
            classInserts.addAll(
              (body as List).map(
                (row) => Map<String, dynamic>.from(row as Map),
              ),
            );
          }
        },
      );

      final repository = SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      );

      final characterId = await repository.createCharacter(
        draft: const CharacterCreationDraft(
          abilityScores: abilityScores,
          primaryClassLevel: 1,
          totalLevel: 2,
          additionalClasses: [ClassLevelEntry(classId: 22, level: 1)],
        ),
        characterName: 'Test',
        raceCatalog: const RaceCatalog(races: [], subraces: []),
        classOption: magicien,
        backgroundOption: backgroundOption,
        skillCatalog: const SkillCatalog(skills: []),
        toolCatalog: const ToolCatalog(tools: []),
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: const ItemCatalog(items: []),
        classCatalog: const ClassCatalog(classes: [magicien, guerrier]),
      );

      expect(characterId, 'char-1');
      expect(classInserts, hasLength(2));
      expect(classInserts.map((row) => row['class_id']), containsAll([20, 22]));
    });

    // Ticket Project #7 (RAW doc section 9, §9.1/§9.5) : garde-fou câblé par
    // la PR 4/6 (`character_creation_repository.dart` lignes ~1458-1468)
    // mais jamais revérifié à son site d'appel par aucun test avant ce
    // correctif `qa-testeur`. Vérifié au passage : les clamps de
    // `character_creation_draft_provider.dart` (`setTotalLevel`/
    // `setPrimaryClassLevel`/`setAdditionalClassLevel`) rendent ces deux
    // états RIGOUREUSEMENT inatteignables en passant par les écrans de
    // l'assistant -- la seule façon de les produire est de construire le
    // `CharacterCreationDraft` directement, comme ci-dessous (ex. un futur
    // bug dans ces clamps, ou un appel direct au dépôt). Le garde-fou est
    // donc une pure défense en profondeur, jamais exercée par un parcours
    // utilisateur réel aujourd'hui -- ce qui ne le rend pas inutile (c'est
    // justement son rôle), mais confirme qu'aucun joueur ne peut le
    // déclencher avec l'UI actuelle.
    test('§9.1 : somme des niveaux de classe (2) ≠ niveau total déclaré (3) '
        '-> lève une CharacterCreationFailure avant tout appel réseau, '
        'aucune ligne `characters` écrite', () async {
      const guerrier = ClassOption(
        id: 22,
        name: 'Guerrier',
        description: '',
        hitDie: 10,
      );
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final requestedTables = <String>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) =>
            requestedTables.add(request.url.pathSegments.last),
      );

      final repository = SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      );

      await expectLater(
        repository.createCharacter(
          draft: const CharacterCreationDraft(
            abilityScores: abilityScores,
            primaryClassLevel: 1,
            totalLevel: 3,
            additionalClasses: [ClassLevelEntry(classId: 22, level: 1)],
          ),
          characterName: 'Test',
          raceCatalog: const RaceCatalog(races: [], subraces: []),
          classOption: magicien,
          backgroundOption: backgroundOption,
          skillCatalog: const SkillCatalog(skills: []),
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: const LanguageCatalog(languages: []),
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: const ItemCatalog(items: []),
          classCatalog: const ClassCatalog(classes: [magicien, guerrier]),
        ),
        throwsA(
          isA<CharacterCreationFailure>().having(
            (failure) => failure.message,
            'message',
            'Répartition de niveaux invalide entre les classes du personnage.',
          ),
        ),
      );
      expect(
        requestedTables,
        isEmpty,
        reason:
            'le garde-fou doit lever AVANT tout appel réseau, même rationale '
            'que le garde-fou de prérequis ci-dessus',
      );
    });

    test('§9.5 : une classe individuelle (ici la classe de départ seule) à '
        'un niveau > 20, bien que la somme égale le niveau total déclaré -> '
        'lève une CharacterCreationFailure avant tout appel réseau', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final requestedTables = <String>[];
      final client = await signedInClient(
        tableRows: const {},
        onRequest: (request) =>
            requestedTables.add(request.url.pathSegments.last),
      );

      final repository = SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
      );

      await expectLater(
        repository.createCharacter(
          draft: const CharacterCreationDraft(
            abilityScores: abilityScores,
            primaryClassLevel: 25,
            totalLevel: 25,
          ),
          characterName: 'Test',
          raceCatalog: const RaceCatalog(races: [], subraces: []),
          classOption: magicien,
          backgroundOption: backgroundOption,
          skillCatalog: const SkillCatalog(skills: []),
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: const LanguageCatalog(languages: []),
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: const ItemCatalog(items: []),
          classCatalog: const ClassCatalog(classes: [magicien]),
        ),
        throwsA(
          isA<CharacterCreationFailure>().having(
            (failure) => failure.message,
            'message',
            'Répartition de niveaux invalide entre les classes du personnage.',
          ),
        ),
      );
      expect(requestedTables, isEmpty);
    });
  });

  // Bug signalé par `regles-dnd` (ticket Project #7 PR 4/6) : le bloc
  // historique de sorts (`draft.classCantripChoices`/
  // `classLevelOneSpellChoices`) n'est alimenté par l'UI QUE pour un
  // personnage mono-classe de niveau 1 (`SpellsStepScreen` bascule
  // entièrement sur `MulticlassSpellsStepView`, qui alimente
  // `multiclassSpellSelections` À LA PLACE, dès que `totalLevel > 1`) —
  // MAIS `character_creation_draft_provider.dart::setTotalLevel` ne vide
  // jamais `classCantripChoices`/`classLevelOneSpellChoices` quand le total
  // passe de 1 à plus de 1. Un joueur qui choisit ses sorts à `totalLevel ==
  // 1`, remonte ensuite le total au-delà de 1, puis revisite l'étape Sorts
  // (qui alimente alors `multiclassSpellSelections` en plus, sans jamais
  // vider le champ historique) voyait donc les DEUX chemins écrire pour la
  // MÊME classe de départ dans `character_spells`.
  group(
    'SupabaseCharacterCreationRepository.createCharacter — garde-fou contre '
    'la double écriture de sorts de la classe de départ (navigation '
    'arrière niveau 1 -> niveau N, ticket Project #7 PR 4/6)',
    () {
      // Même principe que le harnais JWT/transport HTTP des groupes
      // précédents (`signedInClient`), dupliqué ici plutôt que factorisé —
      // voir la doc de classe de ce fichier.
      String jwt() {
        String part(Map<String, Object> json) =>
            base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
        return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
            '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
      }

      Future<SupabaseClient> signedInClient({
        required Map<String, List<Map<String, dynamic>>> tableRows,
        void Function(http.Request request)? onRequest,
      }) async {
        final client = SupabaseClient(
          'https://fake.supabase.test',
          'fake-anon-key',
          httpClient: MockClient((request) async {
            onRequest?.call(request);
            final table = request.url.pathSegments.last;
            final Object body = table == 'characters'
                ? const {'id': 'char-1'}
                : (tableRows[table] ?? const <Map<String, dynamic>>[]);
            return http.Response(
              jsonEncode(body),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
          postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
          authOptions: const AuthClientOptions(
            authFlowType: AuthFlowType.implicit,
          ),
        );
        await client.auth.recoverSession(
          jsonEncode({
            'access_token': jwt(),
            'refresh_token': 'r',
            'token_type': 'bearer',
            'expires_in': 3600,
            'expires_at': 4102444800,
            'user': {
              'id': 'user-1',
              'aud': 'authenticated',
              'app_metadata': <String, dynamic>{},
              'user_metadata': <String, dynamic>{},
              'created_at': '2026-01-01T00:00:00Z',
            },
          }),
        );
        return client;
      }

      test('sorts choisis à totalLevel == 1 (classCantripChoices/'
          'classLevelOneSpellChoices) PUIS niveau remonté à 2 et '
          'multiclassSpellSelections rempli pour la même classe de départ : '
          'seule la boucle généralisée écrit, le chemin historique est '
          'ignoré (aucune double écriture)', () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        // Ensorceleur (lanceur "connu", jamais "préparé") : évite
        // d'entraîner `SpellSelectionResolver.capToPreparedLimit` dans ce
        // test, non pertinent pour le bug reproduit ici.
        const ensorceleur = ClassOption(
          id: 6,
          name: 'Ensorceleur',
          description: '',
          hitDie: 6,
        );
        const backgroundOption = BackgroundOption(
          id: 1,
          name: 'Sage',
          skillProficiencies: [],
          featureName: '',
          featureDescription: '',
        );
        // Catalogue historique (passé directement à `createCharacter`,
        // jamais interrogé par réseau) : ce que l'étape Sorts historique
        // aurait résolu à `totalLevel == 1` — des sorts VALIDES,
        // volontairement RÉSOLUBLES, pour prouver que c'est bien le garde-
        // fou de `totalLevel` qui les ignore, pas une absence de
        // correspondance dans le catalogue.
        const historicalCatalog = SpellCatalog(
          spells: [
            SpellOption(
              id: 20,
              name: 'Prestidigitation',
              level: 0,
              school: 'Transmutation',
              castingTime: '1 action',
            ),
            SpellOption(
              id: 21,
              name: 'Bouclier',
              level: 1,
              school: 'Abjuration',
              castingTime: '1 réaction',
            ),
          ],
        );

        final spellInserts = <Map<String, dynamic>>[];
        final client = await signedInClient(
          tableRows: {
            // Catalogue de la boucle généralisée
            // (`fetchSpellCatalog(classId: 6)`, réseau) : sorts DIFFÉRENTS
            // du catalogue historique ci-dessus, pour distinguer sans
            // ambiguïté quel chemin a écrit quoi.
            'spell_classes': [
              {'spell_id': 10},
              {'spell_id': 11},
            ],
            'spells': [
              {
                'id': 10,
                'level': 0,
                'school': 'Évocation',
                'casting_time': '1 action',
              },
              {
                'id': 11,
                'level': 1,
                'school': 'Illusion',
                'casting_time': '1 action',
              },
            ],
            'translations': [
              {'entity_id': '10', 'value': 'Lumières dansantes'},
              {'entity_id': '11', 'value': 'Déguisement astral'},
            ],
          },
          onRequest: (request) {
            if (request.method != 'POST') return;
            if (request.url.pathSegments.last != 'character_spells') return;
            final body = jsonDecode(request.body);
            if (body is! List) return;
            spellInserts.addAll(
              body.map((row) => Map<String, dynamic>.from(row as Map)),
            );
          },
        );

        await SupabaseCharacterCreationRepository(
          client,
          ReferenceDataCache(db),
        ).createCharacter(
          draft: const CharacterCreationDraft(
            classId: 6,
            // Niveau remonté au-delà de 1 APRÈS le choix des sorts
            // historiques ci-dessous (navigation arrière) — jamais vidés
            // par `setTotalLevel`, voir le commentaire de groupe.
            primaryClassLevel: 2,
            totalLevel: 2,
            abilityScores: {
              'str': 8,
              'dex': 10,
              'con': 12,
              'int': 10,
              'wis': 10,
              'cha': 15,
            },
            classCantripChoices: ['Prestidigitation'],
            classLevelOneSpellChoices: ['Bouclier'],
            multiclassSpellSelections: {
              6: ClassSpellSelection(
                cantrips: ['Lumières dansantes'],
                spells: ['Déguisement astral'],
              ),
            },
          ),
          characterName: 'Test',
          raceCatalog: const RaceCatalog(races: [], subraces: []),
          classOption: ensorceleur,
          backgroundOption: backgroundOption,
          skillCatalog: const SkillCatalog(skills: []),
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: const LanguageCatalog(languages: []),
          spellCatalog: historicalCatalog,
          itemCatalog: const ItemCatalog(items: []),
        );

        final insertedSpellIds = spellInserts
            .map((row) => row['spell_id'])
            .toSet();
        expect(
          insertedSpellIds,
          {10, 11},
          reason:
              'seule la boucle généralisée (multiclassSpellSelections) '
              'doit écrire pour la classe de départ dès que totalLevel > '
              '1 ; le chemin historique (classCantripChoices/'
              'classLevelOneSpellChoices, sorts 20/21) ne doit JAMAIS '
              "s'exécuter en même temps",
        );
        expect(
          spellInserts.every((row) => row['source_class_id'] == 6),
          isTrue,
        );
        expect(
          spellInserts.every((row) => row['status'] == 'connu'),
          isTrue,
          reason:
              "l'Ensorceleur est un lanceur \"connu\", jamais "
              '"préparé"',
        );
      });
    },
  );

  // Faveur de pacte de l'Occultiste (niveau 3, `class_features.choice_type =
  // 'pacte'`) — ticket Project #7 PR 4/6, `docs/regles-creation-niveau-n.md`
  // section 5.1. Relu avec un œil neuf par `regles-dnd` (aucune erreur RAW
  // trouvée) mais signalé SANS AUCUN TEST avant cette tâche — le point le
  // plus à risque de la PR. Build à 2 classes (Guerrier classe de départ +
  // Occultiste additionnelle) pour vérifier explicitement que `level` stocké
  // est bien le niveau PROPRE de l'Occultiste (3), jamais le niveau total du
  // personnage (5) — point RAW explicitement cité par `regles-dnd`.
  group('SupabaseCharacterCreationRepository.createCharacter — faveur de pacte '
      "de l'Occultiste (ticket Project #7 PR 4/6, docs/regles-creation-"
      'niveau-n.md section 5.1)', () {
    // Même principe que le harnais JWT/transport HTTP des groupes
    // précédents (`signedInClient`), dupliqué ici plutôt que factorisé —
    // voir la doc de classe de ce fichier.
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    const guerrier = ClassOption(
      id: 5,
      name: 'Guerrier',
      description: '',
      hitDie: 10,
    );
    const occultiste = ClassOption(
      id: 30,
      name: 'Occultiste',
      description: '',
      hitDie: 8,
    );
    const classCatalog = ClassCatalog(classes: [guerrier, occultiste]);
    const backgroundOption = BackgroundOption(
      id: 1,
      name: 'Sage',
      skillProficiencies: [],
      featureName: '',
      featureDescription: '',
    );
    // Guerrier (str OU dex >= 13) + Occultiste (cha >= 13) : garde-fou
    // §8.1 satisfait par les deux classes du build.
    const abilityScores = {
      'str': 15,
      'dex': 10,
      'con': 12,
      'int': 10,
      'wis': 10,
      'cha': 15,
    };
    // Build à 2 classes, totalLevel (5) DIFFÉRENT du niveau propre de
    // l'Occultiste (3) — voir le commentaire de groupe.
    const draft = CharacterCreationDraft(
      classId: 5,
      primaryClassLevel: 2,
      totalLevel: 5,
      abilityScores: abilityScores,
      additionalClasses: [ClassLevelEntry(classId: 30, level: 3)],
    );

    Future<
      ({
        List<Map<String, dynamic>> classOptionInserts,
        List<Map<String, dynamic>> spellInserts,
      })
    >
    createAndCapture({
      required CharacterCreationDraft draft,
      required WarlockPactSpellRepository warlockPactSpellRepository,
      Map<String, List<Map<String, dynamic>>> extraTableRows = const {},
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final classOptionInserts = <Map<String, dynamic>>[];
      final spellInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: {
          'class_features': [
            {'id': 99},
          ],
          ...extraTableRows,
        },
        onRequest: (request) {
          if (request.method != 'POST') return;
          final table = request.url.pathSegments.last;
          final body = jsonDecode(request.body);
          final rows = body is List
              ? body.map((row) => Map<String, dynamic>.from(row as Map))
              : [Map<String, dynamic>.from(body as Map)];
          if (table == 'character_class_options') {
            classOptionInserts.addAll(rows);
          } else if (table == 'character_spells') {
            spellInserts.addAll(rows);
          }
        },
      );

      await SupabaseCharacterCreationRepository(
        client,
        ReferenceDataCache(db),
        null,
        warlockPactSpellRepository,
      ).createCharacter(
        draft: draft,
        characterName: 'Test',
        raceCatalog: const RaceCatalog(races: [], subraces: []),
        classOption: guerrier,
        backgroundOption: backgroundOption,
        skillCatalog: const SkillCatalog(skills: []),
        toolCatalog: const ToolCatalog(tools: []),
        languageCatalog: const LanguageCatalog(languages: []),
        spellCatalog: const SpellCatalog(spells: []),
        itemCatalog: const ItemCatalog(items: []),
        classCatalog: classCatalog,
      );

      return (
        classOptionInserts: classOptionInserts,
        spellInserts: spellInserts,
      );
    }

    test('pacte de la lame : écrit le choix de pacte (level = niveau propre '
        "de l'Occultiste, PAS le niveau total) mais n'ajoute AUCUN sort — "
        "la lame n'accorde RAW aucun sort", () async {
      final result = await createAndCapture(
        draft: draft.copyWith(warlockPactKey: WarlockPact.blade.key),
        warlockPactSpellRepository: const _FakeWarlockPactSpellRepository(),
      );

      expect(result.classOptionInserts, hasLength(1));
      expect(result.classOptionInserts.single['class_feature_id'], 99);
      expect(
        result.classOptionInserts.single['level'],
        3,
        reason:
            "niveau PROPRE de l'Occultiste (3), jamais le niveau total "
            'du personnage (5)',
      );
      expect(
        result.classOptionInserts.single['chosen_value'],
        WarlockPact.blade.key,
      );
      expect(result.spellInserts, isEmpty);
    });

    test('pacte de la chaîne : ajoute le sort Appel de familier (connu, '
        "source_class_id = l'Occultiste), en plus du choix de pacte", () async {
      const familiarSpell = SpellOption(
        id: 777,
        name: 'Appel de familier',
        level: 1,
        school: 'Conjuration',
        castingTime: '1 heure',
      );
      final result = await createAndCapture(
        draft: draft.copyWith(warlockPactKey: WarlockPact.chain.key),
        warlockPactSpellRepository: const _FakeWarlockPactSpellRepository(
          familiarSpell: familiarSpell,
        ),
      );

      expect(
        result.classOptionInserts.single['chosen_value'],
        WarlockPact.chain.key,
      );
      expect(result.spellInserts, hasLength(1));
      expect(result.spellInserts.single['spell_id'], 777);
      expect(result.spellInserts.single['status'], 'connu');
      expect(result.spellInserts.single['source_class_id'], 30);
    });

    test('pacte du grimoire (Tome) : ajoute les cantrips choisis du Livre '
        'des ombres (jusqu\'à 3, toutes classes confondues, connus, '
        "source_class_id = l'Occultiste)", () async {
      const cantripA = SpellOption(
        id: 501,
        name: 'Lumières dansantes',
        level: 0,
        school: 'Illusion',
        castingTime: '1 action',
      );
      const cantripB = SpellOption(
        id: 502,
        name: 'Prestidigitation',
        level: 0,
        school: 'Transmutation',
        castingTime: '1 action',
      );
      final result = await createAndCapture(
        draft: draft.copyWith(
          warlockPactKey: WarlockPact.tome.key,
          warlockPactCantrips: const ['Lumières dansantes', 'Prestidigitation'],
        ),
        warlockPactSpellRepository: const _FakeWarlockPactSpellRepository(
          allCantrips: [cantripA, cantripB],
        ),
      );

      expect(
        result.classOptionInserts.single['chosen_value'],
        WarlockPact.tome.key,
      );
      expect(result.spellInserts, hasLength(2));
      expect(
        result.spellInserts.map((row) => row['spell_id']),
        containsAll([501, 502]),
      );
      expect(
        result.spellInserts.every((row) => row['status'] == 'connu'),
        isTrue,
      );
      expect(
        result.spellInserts.every((row) => row['source_class_id'] == 30),
        isTrue,
      );
    });

    test('pacte du grimoire (Tome) : un cantrip du Livre des ombres déjà '
        "connu (via les sorts ordinaires de l'Occultiste, "
        'multiclassSpellSelections) n\'est JAMAIS inséré deux fois dans '
        'character_spells', () async {
      const sharedCantrip = SpellOption(
        id: 600,
        name: 'Jet de boue',
        level: 0,
        school: 'Transmutation',
        castingTime: '1 action',
      );
      final result = await createAndCapture(
        draft: draft.copyWith(
          warlockPactKey: WarlockPact.tome.key,
          warlockPactCantrips: const ['Jet de boue'],
          multiclassSpellSelections: const {
            30: ClassSpellSelection(cantrips: ['Jet de boue']),
          },
        ),
        warlockPactSpellRepository: const _FakeWarlockPactSpellRepository(
          allCantrips: [sharedCantrip],
        ),
        extraTableRows: {
          // Catalogue de la boucle généralisée
          // (`fetchSpellCatalog(classId: 30)`) : le même sort,
          // DÉJÀ écrit par le chemin ordinaire AVANT le bloc "pacte".
          'spell_classes': [
            {'spell_id': 600},
          ],
          'spells': [
            {
              'id': 600,
              'level': 0,
              'school': 'Transmutation',
              'casting_time': '1 action',
            },
          ],
          'translations': [
            {'entity_id': '600', 'value': 'Jet de boue'},
          ],
        },
      );

      final rowsForSharedSpell = result.spellInserts.where(
        (row) => row['spell_id'] == 600,
      );
      expect(
        rowsForSharedSpell,
        hasLength(1),
        reason:
            'le dédoublonnage (writtenSpellIdsByClassId) doit empêcher '
            'toute seconde ligne pour un sort déjà écrit par la boucle '
            'ordinaire',
      );
      expect(rowsForSharedSpell.single['source_class_id'], 30);
    });
  });

  group(
    'SupabaseCharacterCreationRepository.createCharacter — choix nommés de '
    'niveau 1 faits à la création (correctif D99, docs/dette-technique.md)',
    () {
      // Même principe que le harnais JWT/transport HTTP des groupes
      // précédents (`signedInClient`), dupliqué ici plutôt que factorisé —
      // voir la doc de classe de ce fichier.
      String jwt() {
        String part(Map<String, Object> json) =>
            base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
        return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
            '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
      }

      Future<SupabaseClient> signedInClient({
        required Map<String, List<Map<String, dynamic>>> tableRows,
        void Function(http.Request request)? onRequest,
      }) async {
        final client = SupabaseClient(
          'https://fake.supabase.test',
          'fake-anon-key',
          httpClient: MockClient((request) async {
            onRequest?.call(request);
            final table = request.url.pathSegments.last;
            final Object body = table == 'characters'
                ? const {'id': 'char-1'}
                : (tableRows[table] ?? const <Map<String, dynamic>>[]);
            return http.Response(
              jsonEncode(body),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
          postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
          authOptions: const AuthClientOptions(
            authFlowType: AuthFlowType.implicit,
          ),
        );
        await client.auth.recoverSession(
          jsonEncode({
            'access_token': jwt(),
            'refresh_token': 'r',
            'token_type': 'bearer',
            'expires_in': 3600,
            'expires_at': 4102444800,
            'user': {
              'id': 'user-1',
              'aud': 'authenticated',
              'app_metadata': <String, dynamic>{},
              'user_metadata': <String, dynamic>{},
              'created_at': '2026-01-01T00:00:00Z',
            },
          }),
        );
        return client;
      }

      const raceCatalog = RaceCatalog(races: [], subraces: []);
      const backgroundOption = BackgroundOption(
        id: 1,
        name: 'Soldat',
        skillProficiencies: [],
        featureName: '',
        featureDescription: '',
      );

      /// `class_features.id = 5`, classId du Guerrier (réel) — voir
      /// `domain/class_choice_rules.dart`.
      const guerrier = ClassOption(
        id: 5,
        name: 'Guerrier',
        description: '',
        hitDie: 10,
      );

      /// `classes.id = 9`, le Roublard, avec sa maîtrise d'outils de voleur
      /// toujours accordée automatiquement.
      const roublard = ClassOption(
        id: 9,
        name: 'Roublard',
        description: '',
        hitDie: 8,
        skillChoices: ClassSkillChoices(count: 1, choices: ['Discrétion']),
        grantedToolNames: ['outils de voleur'],
      );

      const skillCatalog = SkillCatalog(
        skills: [SkillOption(id: 50, name: 'Discrétion', abilityId: 'dex')],
      );

      Future<
        ({
          List<Map<String, dynamic>> classOptionInserts,
          List<Map<String, dynamic>> skillInserts,
        })
      >
      createAndCapture({
        required CharacterCreationDraft draft,
        required ClassOption classOption,
        Map<String, List<Map<String, dynamic>>> extraTableRows = const {},
      }) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final classOptionInserts = <Map<String, dynamic>>[];
        final skillInserts = <Map<String, dynamic>>[];
        final client = await signedInClient(
          tableRows: extraTableRows,
          onRequest: (request) {
            if (request.method != 'POST') return;
            final table = request.url.pathSegments.last;
            final body = jsonDecode(request.body);
            // `.insert({...})` (une seule ligne, style_combat/Ancêtre
            // draconique) sérialise un objet JSON nu, pas une liste —
            // contrairement à `.insert([...])` (expertise, plusieurs
            // lignes) : les deux formes doivent être capturées ici.
            final rows = body is List
                ? body.map((row) => Map<String, dynamic>.from(row as Map))
                : [Map<String, dynamic>.from(body as Map)];
            if (table == 'character_class_options') {
              classOptionInserts.addAll(rows);
            } else if (table == 'character_skill_proficiencies') {
              skillInserts.addAll(rows);
            }
          },
        );

        await SupabaseCharacterCreationRepository(
          client,
          ReferenceDataCache(db),
        ).createCharacter(
          draft: draft,
          characterName: 'Test',
          raceCatalog: raceCatalog,
          classOption: classOption,
          backgroundOption: backgroundOption,
          skillCatalog: skillCatalog,
          toolCatalog: const ToolCatalog(tools: []),
          languageCatalog: const LanguageCatalog(languages: []),
          spellCatalog: const SpellCatalog(spells: []),
          itemCatalog: const ItemCatalog(items: []),
        );

        return (
          classOptionInserts: classOptionInserts,
          skillInserts: skillInserts,
        );
      }

      test(
        'Guerrier (Style de combat) : écrit une ligne character_class_options '
        'avec le class_feature_id résolu et le libellé choisi',
        () async {
          final result = await createAndCapture(
            draft: const CharacterCreationDraft(
              classId: 5,
              classFeatureChoiceValue: 'Duel',
            ),
            classOption: guerrier,
            extraTableRows: {
              'class_features': [
                {'id': 15},
              ],
            },
          );

          expect(result.classOptionInserts, hasLength(1));
          expect(result.classOptionInserts.single['class_feature_id'], 15);
          expect(result.classOptionInserts.single['level'], 1);
          expect(result.classOptionInserts.single['chosen_value'], 'Duel');
        },
      );

      test('ligne class_features introuvable (cas défensif) : aucune écriture, '
          'la création réussit malgré tout', () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 5,
            classFeatureChoiceValue: 'Duel',
          ),
          classOption: guerrier,
          extraTableRows: const {},
        );

        expect(result.classOptionInserts, isEmpty);
      });

      test('Roublard (Expertise), édition 2014 (défaut) : '
          'expertiseThievesToolsSubstitution: true écrit 2 lignes '
          'character_class_options (compétence + outils de voleur), ET '
          'rehausse la compétence choisie à \'expertise\' dans '
          'character_skill_proficiencies — réintroduit par le chantier '
          '"choix d\'édition 2014/2024 par personnage" (RAW 2014 PHB, '
          'reverté depuis D100 de docs/dette-technique.md, basé sur une '
          'citation erronée)', () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 9,
            classSkillChoices: ['Discrétion'],
            expertiseSkillChoices: ['Discrétion'],
            expertiseThievesToolsSubstitution: true,
          ),
          classOption: roublard,
          extraTableRows: {
            'class_features': [
              {'id': 33},
            ],
          },
        );

        expect(result.classOptionInserts, hasLength(2));
        expect(
          result.classOptionInserts.map((row) => row['chosen_value']),
          containsAll(<String>['Discrétion', 'outils de voleur']),
        );
        expect(
          result.classOptionInserts.every(
            (row) => row['class_feature_id'] == 33,
          ),
          isTrue,
        );

        final discretionRow = result.skillInserts.singleWhere(
          (row) => row['skill_id'] == 50,
        );
        expect(discretionRow['proficiency'], 'expertise');
      });

      test('Roublard (Expertise), édition 2024 : même si '
          'expertiseThievesToolsSubstitution vaut true dans le brouillon (ne '
          'devrait jamais arriver depuis l\'UI niveau 1 création, cette '
          'substitution n\'existe RAW qu\'en 2014), createCharacter n\'écrit '
          'JAMAIS de ligne \'outils de voleur\' pour un brouillon d\'édition '
          '2024 — discipline défensive revérifiée côté serveur, pas '
          'seulement côté UI', () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 9,
            edition: '2024',
            classSkillChoices: ['Discrétion'],
            expertiseSkillChoices: ['Discrétion'],
            expertiseThievesToolsSubstitution: true,
          ),
          classOption: roublard,
          extraTableRows: {
            'class_features': [
              {'id': 33},
            ],
          },
        );

        expect(result.classOptionInserts, hasLength(1));
        expect(result.classOptionInserts.single['chosen_value'], 'Discrétion');
        expect(result.classOptionInserts.single['class_feature_id'], 33);

        final discretionRow = result.skillInserts.singleWhere(
          (row) => row['skill_id'] == 50,
        );
        expect(discretionRow['proficiency'], 'expertise');
      });

      test('Roublard (Expertise) sans substitution outils : la compétence '
          'choisie est rehaussée, aucune ligne \'outils de voleur\'', () async {
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 9,
            classSkillChoices: ['Discrétion'],
            expertiseSkillChoices: ['Discrétion'],
          ),
          classOption: roublard,
          extraTableRows: {
            'class_features': [
              {'id': 33},
            ],
          },
        );

        expect(result.classOptionInserts, hasLength(1));
        expect(result.classOptionInserts.single['chosen_value'], 'Discrétion');
        final discretionRow = result.skillInserts.singleWhere(
          (row) => row['skill_id'] == 50,
        );
        expect(discretionRow['proficiency'], 'expertise');
      });

      test('Ensorceleur, Lignage draconique (Ancêtre draconique) : écrit une '
          'ligne character_class_options résolue par subclass_id seul (jamais '
          'class_id, NULL sur une ligne de sous-classe)', () async {
        const ensorceleur = ClassOption(
          id: 6,
          name: 'Ensorceleur',
          description: '',
          hitDie: 6,
        );
        final result = await createAndCapture(
          draft: const CharacterCreationDraft(
            classId: 6,
            subclassId: 12,
            subclassFeatureChoiceValue: 'Dragon rouge',
          ),
          classOption: ensorceleur,
          extraTableRows: {
            'class_features': [
              {'id': 368},
            ],
          },
        );

        expect(result.classOptionInserts, hasLength(1));
        expect(result.classOptionInserts.single['class_feature_id'], 368);
        expect(
          result.classOptionInserts.single['chosen_value'],
          'Dragon rouge',
        );
      });
    },
  );

  // Ticket Project #7 PR 5/6 (Groupes A/B/C, `docs/regles-choix-classe-
  // avances.md`/`docs/spec-choix-classe-avances.md`) : signalé explicitement
  // par `dev-flutter` comme AUCUN test au niveau `createCharacter` avant
  // cette tâche qa-testeur (seuls des tests de planners/domaine et de
  // widgets existaient). Même harnais JWT/transport HTTP dupliqué que les
  // groupes précédents (voir la doc de classe de ce fichier).
  group('SupabaseCharacterCreationRepository.createCharacter — Groupe A '
      '(Manœuvres/Tirs arcaniques/Runes/Disciplines élémentaires/Métamagie/'
      'Infusions, draft.classFeatureOptionChoices)', () {
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    test('Guerrier Maître de guerre niveau 10 : écrit une ligne '
        'character_class_options par manœuvre choisie (7, quota RAW à ce '
        'niveau), toutes avec le class_feature_id résolu et level = niveau '
        'DE LA CLASSE où le choix est fait (10), jamais le palier RAW du '
        'premier gain (3) ni le niveau total du personnage', () async {
      const guerrier = ClassOption(
        id: 5,
        name: 'Guerrier',
        description: '',
        hitDie: 10,
      );
      const backgroundOption = BackgroundOption(
        id: 1,
        name: 'Soldat',
        skillProficiencies: [],
        featureName: '',
        featureDescription: '',
      );
      const chosenManeuvers = [
        'Attaque précise',
        'Feinte',
        'Bousculade',
        'Désarçonnement',
        'Interception',
        'Parade',
        'Riposte',
      ];

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final classOptionInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: {
          'class_features': [
            {'id': 150},
          ],
          'translations': [
            {'entity_id': '20', 'value': 'Maître de guerre'},
          ],
        },
        onRequest: (request) {
          if (request.method != 'POST') return;
          final table = request.url.pathSegments.last;
          final body = jsonDecode(request.body);
          final rows = body is List
              ? body.map((row) => Map<String, dynamic>.from(row as Map))
              : [Map<String, dynamic>.from(body as Map)];
          if (table == 'character_class_options') {
            classOptionInserts.addAll(rows);
          }
        },
      );

      final characterId =
          await SupabaseCharacterCreationRepository(
            client,
            ReferenceDataCache(db),
          ).createCharacter(
            draft: CharacterCreationDraft(
              classId: 5,
              subclassId: 20,
              primaryClassLevel: 10,
              totalLevel: 10,
              classFeatureOptionChoices: const {5: chosenManeuvers},
            ),
            characterName: 'Test',
            raceCatalog: const RaceCatalog(races: [], subraces: []),
            classOption: guerrier,
            backgroundOption: backgroundOption,
            skillCatalog: const SkillCatalog(skills: []),
            toolCatalog: const ToolCatalog(tools: []),
            languageCatalog: const LanguageCatalog(languages: []),
            spellCatalog: const SpellCatalog(spells: []),
            itemCatalog: const ItemCatalog(items: []),
          );

      expect(characterId, 'char-1');
      expect(classOptionInserts, hasLength(7));
      expect(
        classOptionInserts.every((row) => row['class_feature_id'] == 150),
        isTrue,
      );
      expect(
        classOptionInserts.every((row) => row['level'] == 10),
        isTrue,
        reason:
            'niveau DE LA CLASSE où les manœuvres sont choisies (10), '
            'jamais le palier RAW de 1er gain (3) ni un éventuel niveau '
            'total différent en multiclasse',
      );
      expect(
        classOptionInserts.map((row) => row['chosen_value']),
        containsAll(chosenManeuvers),
      );
    });
  });

  group('SupabaseCharacterCreationRepository.createCharacter — Groupe B '
      '(Invocations occultistes, ticket Project #7 PR 5/6, '
      'draft.warlockInvocationChoices)', () {
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    test('Occultiste niveau 5 (quota RAW = 3) avec un pacte choisi : écrit la '
        'faveur de pacte PUIS les 3 invocations (ordre d’écriture respecté, '
        'pas seulement en UI), aucune invocation perdue/dupliquée', () async {
      const occultiste = ClassOption(
        id: 30,
        name: 'Occultiste',
        description: '',
        hitDie: 8,
      );
      const backgroundOption = BackgroundOption(
        id: 1,
        name: 'Ermite',
        skillProficiencies: [],
        featureName: '',
        featureDescription: '',
      );

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final classOptionInserts = <Map<String, dynamic>>[];
      final invocationInserts = <Map<String, dynamic>>[];
      final writeOrder = <String>[];
      final client = await signedInClient(
        tableRows: {
          'class_features': [
            {'id': 99},
          ],
          'invocations': [
            {'id': 201, 'prerequisites': <String, dynamic>{}},
            {'id': 202, 'prerequisites': <String, dynamic>{}},
            {'id': 203, 'prerequisites': <String, dynamic>{}},
          ],
          'translations': [
            {'entity_id': '201', 'value': 'Vue dans les ténèbres'},
            {'entity_id': '202', 'value': 'Agile esquive'},
            {'entity_id': '203', 'value': 'Pacte des lames'},
          ],
        },
        onRequest: (request) {
          if (request.method != 'POST') return;
          final table = request.url.pathSegments.last;
          writeOrder.add(table);
          final body = jsonDecode(request.body);
          final rows = body is List
              ? body.map((row) => Map<String, dynamic>.from(row as Map))
              : [Map<String, dynamic>.from(body as Map)];
          if (table == 'character_class_options') {
            classOptionInserts.addAll(rows);
          } else if (table == 'character_invocations') {
            invocationInserts.addAll(rows);
          }
        },
      );

      final characterId =
          await SupabaseCharacterCreationRepository(
            client,
            ReferenceDataCache(db),
            null,
            const _FakeWarlockPactSpellRepository(),
          ).createCharacter(
            draft: CharacterCreationDraft(
              classId: 30,
              primaryClassLevel: 5,
              totalLevel: 5,
              warlockPactKey: WarlockPact.blade.key,
              warlockInvocationChoices: [
                'Vue dans les ténèbres',
                'Agile esquive',
                'Pacte des lames',
              ],
            ),
            characterName: 'Test',
            raceCatalog: const RaceCatalog(races: [], subraces: []),
            classOption: occultiste,
            backgroundOption: backgroundOption,
            skillCatalog: const SkillCatalog(skills: []),
            toolCatalog: const ToolCatalog(tools: []),
            languageCatalog: const LanguageCatalog(languages: []),
            spellCatalog: const SpellCatalog(spells: []),
            itemCatalog: const ItemCatalog(items: []),
          );

      expect(characterId, 'char-1');

      expect(classOptionInserts, hasLength(1));
      expect(classOptionInserts.single['class_feature_id'], 99);
      expect(classOptionInserts.single['level'], 5);
      expect(classOptionInserts.single['chosen_value'], WarlockPact.blade.key);

      expect(invocationInserts, hasLength(3));
      expect(
        invocationInserts.map((row) => row['invocation_id']),
        containsAll([201, 202, 203]),
      );
      expect(
        invocationInserts.every((row) => row['character_id'] == characterId),
        isTrue,
      );

      final pactWriteIndex = writeOrder.indexOf('character_class_options');
      final invocationWriteIndex = writeOrder.indexOf('character_invocations');
      expect(pactWriteIndex, isNonNegative);
      expect(invocationWriteIndex, isNonNegative);
      expect(
        pactWriteIndex,
        lessThan(invocationWriteIndex),
        reason:
            'la faveur de pacte doit être écrite AVANT les invocations '
            '(docs/regles-choix-classe-avances.md Groupe B), pas '
            'seulement respecté par le parcours UI',
      );
    });
  });

  group('SupabaseCharacterCreationRepository.createCharacter — Groupe C '
      '(Expertise niveau >= 6 du Roublard et/ou Barde, ticket Project #7 '
      'PR 5/6, draft.expertiseLevelNSkillChoices)', () {
    String jwt() {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
          '${part({'sub': 'user-1', 'exp': 4102444800})}.sig';
    }

    Future<SupabaseClient> signedInClient({
      required Map<String, List<Map<String, dynamic>>> tableRows,
      void Function(http.Request request)? onRequest,
    }) async {
      final client = SupabaseClient(
        'https://fake.supabase.test',
        'fake-anon-key',
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          final table = request.url.pathSegments.last;
          final Object body = table == 'characters'
              ? const {'id': 'char-1'}
              : (tableRows[table] ?? const <Map<String, dynamic>>[]);
          return http.Response(
            jsonEncode(body),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
        postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': jwt(),
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {
            'id': 'user-1',
            'aud': 'authenticated',
            'app_metadata': <String, dynamic>{},
            'user_metadata': <String, dynamic>{},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      return client;
    }

    test('multiclasse Roublard niveau 6 / Barde niveau 10 : fusionne '
        'l’Expertise niveau 1 du Roublard (draft.expertiseSkillChoices) '
        'ET '
        'celle du Groupe C (draft.expertiseLevelNSkillChoices) sur la MÊME '
        'class_feature_id, sans aucune compétence dupliquée entre les deux '
        'pools, ET le level stocké pour le Groupe C suit la convention '
        'actée par regles-dnd : niveau du Roublard (6) car il atteint le '
        'seuil >= 6, PAS le niveau du Barde (10)', () async {
      const roublard = ClassOption(
        id: 9,
        name: 'Roublard',
        description: '',
        hitDie: 8,
        grantedToolNames: ['outils de voleur'],
      );
      const barde = ClassOption(
        id: 20,
        name: 'Barde',
        description: '',
        hitDie: 8,
      );
      const classCatalog = ClassCatalog(classes: [roublard, barde]);
      const backgroundOption = BackgroundOption(
        id: 1,
        name: 'Artiste',
        skillProficiencies: ['Perception', 'Persuasion', 'Tromperie'],
        featureName: '',
        featureDescription: '',
      );
      const skillCatalog = SkillCatalog(
        skills: [
          SkillOption(id: 50, name: 'Discrétion', abilityId: 'dex'),
          SkillOption(id: 51, name: 'Perception', abilityId: 'wis'),
          SkillOption(id: 52, name: 'Intimidation', abilityId: 'cha'),
          SkillOption(id: 53, name: 'Persuasion', abilityId: 'cha'),
          SkillOption(id: 54, name: 'Tromperie', abilityId: 'cha'),
        ],
      );

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final classOptionInserts = <Map<String, dynamic>>[];
      final skillInserts = <Map<String, dynamic>>[];
      final client = await signedInClient(
        tableRows: {
          'class_features': [
            {'id': 33},
          ],
        },
        onRequest: (request) {
          if (request.method != 'POST') return;
          final table = request.url.pathSegments.last;
          final body = jsonDecode(request.body);
          final rows = body is List
              ? body.map((row) => Map<String, dynamic>.from(row as Map))
              : [Map<String, dynamic>.from(body as Map)];
          if (table == 'character_class_options') {
            classOptionInserts.addAll(rows);
          } else if (table == 'character_skill_proficiencies') {
            skillInserts.addAll(rows);
          }
        },
      );
      final characterId =
          await SupabaseCharacterCreationRepository(
            client,
            ReferenceDataCache(db),
          ).createCharacter(
            draft: const CharacterCreationDraft(
              classId: 9,
              primaryClassLevel: 6,
              totalLevel: 16,
              abilityScores: {
                'str': 10,
                'dex': 15,
                'con': 10,
                'int': 10,
                'wis': 10,
                'cha': 15,
              },
              classSkillChoices: ['Discrétion', 'Intimidation'],
              expertiseSkillChoices: ['Discrétion', 'Perception'],
              expertiseLevelNSkillChoices: [
                'Intimidation',
                'Persuasion',
                'Tromperie',
              ],
              additionalClasses: [ClassLevelEntry(classId: 20, level: 10)],
            ),
            characterName: 'Test',
            raceCatalog: const RaceCatalog(races: [], subraces: []),
            classOption: roublard,
            backgroundOption: backgroundOption,
            skillCatalog: skillCatalog,
            toolCatalog: const ToolCatalog(tools: []),
            languageCatalog: const LanguageCatalog(languages: []),
            spellCatalog: const SpellCatalog(spells: []),
            itemCatalog: const ItemCatalog(items: []),
            classCatalog: classCatalog,
          );
      expect(characterId, 'char-1');

      expect(classOptionInserts, hasLength(5));
      expect(
        classOptionInserts.every((row) => row['class_feature_id'] == 33),
        isTrue,
      );
      final chosenValues = classOptionInserts
          .map((row) => row['chosen_value'] as String)
          .toList();
      expect(
        chosenValues.toSet(),
        hasLength(5),
        reason:
            'aucune compétence ne doit être persistée deux fois entre '
            'le pool niveau 1 du Roublard et celui du Groupe C',
      );
      expect(chosenValues.toSet(), {
        'Discrétion',
        'Perception',
        'Intimidation',
        'Persuasion',
        'Tromperie',
      });

      final levelOneRows = classOptionInserts.where(
        (row) =>
            row['chosen_value'] == 'Discrétion' ||
            row['chosen_value'] == 'Perception',
      );
      expect(levelOneRows, hasLength(2));
      expect(levelOneRows.every((row) => row['level'] == 1), isTrue);

      final levelNRows = classOptionInserts.where(
        (row) =>
            row['chosen_value'] == 'Intimidation' ||
            row['chosen_value'] == 'Persuasion' ||
            row['chosen_value'] == 'Tromperie',
      );
      expect(levelNRows, hasLength(3));
      expect(
        levelNRows.every((row) => row['level'] == 6),
        isTrue,
        reason:
            'convention actée par regles-dnd : level = niveau du '
            'Roublard (6) car il atteint le seuil >= 6, jamais le '
            'niveau du Barde (10) même si celui-ci déclenche aussi le '
            'Groupe C',
      );

      expect(skillInserts, hasLength(5));
      expect(
        skillInserts.every((row) => row['proficiency'] == 'expertise'),
        isTrue,
      );
    });
  });
}

/// Réécrit directement (hors `ReferenceDataCache`, en accédant à [db]) le
/// `cachedAt` de l'entrée [key] pour qu'elle paraisse plus vieille que
/// [olderThan] — `ReferenceDataCache.put` fixe toujours `cachedAt:
/// DateTime.now()` (voir sa doc), donc inutilisable ici pour fabriquer une
/// entrée déjà périmée sans attendre 48h réelles. Suppose qu'une entrée pour
/// [key] existe déjà (typiquement écrite par un premier fetch réseau réussi
/// dans le test appelant) : conserve son payload tel quel, ne change que
/// [cachedAt].
Future<void> _backdateCacheEntry(
  AppDatabase db,
  String key, {
  required Duration olderThan,
}) async {
  final existing = await (db.select(
    db.cachedReferenceEntries,
  )..where((row) => row.key.equals(key))).getSingle();
  await db
      .into(db.cachedReferenceEntries)
      .insertOnConflictUpdate(
        CachedReferenceEntriesCompanion.insert(
          key: key,
          payload: existing.payload,
          cachedAt: DateTime.now().subtract(olderThan),
        ),
      );
}

/// Fabrique un `SupabaseClient` réel, mais dont le transport HTTP est
/// entièrement fabriqué (`MockClient`, voir la doc de classe en tête de ce
/// fichier). [tableRows] route chaque requête par le dernier segment de son
/// chemin (`/rest/v1/<table>`, donc par nom de table PostgREST), sans tenir
/// compte du reste de la query string (`select`/`eq`/`order`/`inFilter`) —
/// suffisant ici puisque ce fichier teste la logique de cache de
/// `SupabaseCharacterCreationRepository`, pas le filtrage PostgREST
/// lui-même (déjà couvert par `test_integration/`).
///
/// [throwOnRequest] simule une coupure réseau totale (n'importe quelle
/// requête échoue par une exception Dart brute, pas une réponse HTTP), pour
/// exercer le chemin de secours "cache" — voir la consigne de la tâche qui a
/// introduit ce cache ("échec réseau, n'importe quelle exception") ; lent
/// (~7s, voir la doc de classe en tête de ce fichier), réservé aux tests qui
/// ont explicitement besoin de ce type d'exception précis.
///
/// [failureStatusCode] simule un échec réseau plus rapide à tester : une
/// vraie réponse HTTP en erreur (`PostgrestException` côté repository), avec
/// un code hors de `PostgrestClient.defaultRetryableStatusCodes` pour ne
/// déclencher aucune retentative (voir la doc de classe).
SupabaseClient _buildFakeSupabaseClient({
  Map<String, List<Map<String, dynamic>>> tableRows = const {},
  bool throwOnRequest = false,
  int? failureStatusCode,
  // Invoqué pour **chaque** requête HTTP effectivement émise par le
  // `SupabaseClient` construit ici, avant toute décision de réponse
  // (succès/échec) — permet aux tests TTL de compter précisément les appels
  // réseau, notamment pour prouver qu'un cache frais n'en déclenche
  // strictement aucun (voir le groupe "TTL (cache d'abord si frais)"), et
  // aux tests de régression de colonne d'inspecter la query string
  // `select=...` réellement envoyée (voir la régression `alignments.name`
  // ci-dessus, même principe que `character_repository_test.dart`).
  void Function(http.Request request)? onRequest,
}) {
  Future<http.Response> handler(http.Request request) async {
    onRequest?.call(request);
    if (throwOnRequest) {
      throw const SocketException('Pas de réseau (double de test).');
    }
    if (failureStatusCode != null) {
      return http.Response(
        jsonEncode({
          'message': 'Erreur simulée (double de test).',
          'code': 'PGRST000',
        }),
        failureStatusCode,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    final table = request.url.pathSegments.last;
    final rows = tableRows[table] ?? const <Map<String, dynamic>>[];
    return http.Response(
      jsonEncode(rows),
      200,
      // `request:` est indispensable : `PostgrestBuilder._parseResponse`
      // fait `response.request!.method` sans vérification — un
      // `http.Response` construit sans `request` fait planter le parsing
      // avec un obscur "Null check operator used on a null value" (constaté
      // en écrivant ce double, avant d'ajouter ce paramètre).
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }

  return SupabaseClient(
    'https://fake.supabase.test',
    'fake-anon-key',
    httpClient: MockClient(handler),
    postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
    // Flow `implicit` plutôt que le `pkce` par défaut, même rationale que
    // `test_environment.dart` (`test_integration/support/`) : PKCE a besoin
    // d'un `GotrueAsyncStorage` (typiquement `shared_preferences`), un
    // plugin Flutter indisponible dans un test VM pur — sans lui, chaque
    // requête passait par plusieurs secondes de tentatives avant d'échouer
    // silencieusement (constaté en écrivant ce double).
    authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
  );
}

/// Double de [WarlockPactSpellRepository] — groupe "faveur de pacte de
/// l'Occultiste" ci-dessus. Contrairement au reste de ce fichier (qui fake
/// uniquement le transport HTTP d'un vrai `SupabaseClient`, voir la doc de
/// classe en tête de ce fichier), [SupabaseCharacterCreationRepository]
/// accepte cette dépendance en paramètre optionnel explicite
/// (`racialInnateSpellRepository`/`warlockPactSpellRepository`) : plus
/// simple et plus direct de l'implémenter ici plutôt que de fabriquer les
/// lignes `spells`/`translations` que
/// `SupabaseWarlockPactSpellRepository.fetchAllCantrips`/`findFamiliarSpellId`
/// liraient réellement.
class _FakeWarlockPactSpellRepository implements WarlockPactSpellRepository {
  const _FakeWarlockPactSpellRepository({
    this.allCantrips = const [],
    this.familiarSpell,
  });

  /// Résultat de [fetchAllCantrips] — Livre des ombres (pacte du grimoire) :
  /// "n'importe quelle classe", jamais filtré par classe.
  final List<SpellOption> allCantrips;

  /// Résultat de [findFamiliarSpellId], `null` si absent du catalogue de cet
  /// environnement de test (voir la doc de l'interface).
  final SpellOption? familiarSpell;

  @override
  Future<List<SpellOption>> fetchAllCantrips() async => allCantrips;

  @override
  Future<int?> findFamiliarSpellId() async => familiarSpell?.id;

  @override
  Future<Map<int, List<PatronExtendedSpell>>> fetchPatronExtendedSpells({
    required List<int> subclassIds,
  }) async => const {};
}
