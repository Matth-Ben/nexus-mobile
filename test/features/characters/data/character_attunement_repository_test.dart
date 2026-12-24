// Ticket Nexus #379 : lecture des prérequis d'harmonisation (lecture séparée
// du `select` principal, tolérante à une base DeepCore sans la colonne),
// repli du catalogue d'objets sans `attunement_prerequisites`, et rupture de
// toutes les harmonisations à la mort. Dépôt réel + faux serveur PostgREST
// du harnais (`test/support/`).

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:personnages/core/cache/app_database.dart'
    hide PendingCharacterWrite;
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/data/inventory_catalog_cache.dart';
import 'package:personnages/features/characters/domain/attunement_prerequisites.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';

import '../../../support/fake_character_write_server.dart';
import '../../../support/fake_connectivity_checker.dart';

const _characterId = 'char-1';
const _ownerId = 'owner-1';
const _staffRow = '11111111-1111-4111-8111-111111111111';
const _ringRow = '22222222-2222-4222-8222-222222222222';
const _staff = 21;
const _ring = 22;

/// Faux serveur dont la base n'a pas encore les colonnes de la migration
/// DeepCore `20261223100000` : tout `select` qui les nomme répond 42703.
class _ServerWithoutAttunementColumns extends FakeCharacterWriteServer {
  _ServerWithoutAttunementColumns({super.characterRow});

  @override
  Future<http.Response> handle(http.Request request) async {
    final select = request.url.queryParameters['select'] ?? '';
    if (request.method == 'GET' &&
        (select.contains('attunement_prerequisites') ||
            select.contains('requires_attunement') &&
                request.url.pathSegments.last == 'class_options')) {
      requests.add(
        RecordedRequest(
          method: request.method,
          table: request.url.pathSegments.last,
          body: null,
          applied: false,
          query: request.url.queryParameters,
        ),
      );
      return http.Response(
        jsonEncode({
          'message': 'column items.attunement_prerequisites does not exist',
          'code': '42703',
        }),
        400,
        request: request,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    return super.handle(request);
  }
}

Map<String, dynamic> _inventoryRow(
  String id,
  int itemId, {
  bool attuned = true,
}) => {
  'id': id,
  'character_id': _characterId,
  'item_id': itemId,
  'quantity': 1,
  'equipped': false,
  'weapon_slot': null,
  'is_attuned': attuned,
  'items': {'category': 'objet_magique', 'requires_attunement': true},
};

Map<String, dynamic> _characterRow(List<Map<String, dynamic>> inventory) => {
  'id': _characterId,
  'owner_id': _ownerId,
  'name': 'Aria',
  'current_hp': 10,
  'max_hp': 12,
  'temporary_hp': 0,
  'race_id': 3,
  'character_classes': [
    {
      'class_id': 5,
      'level': 3,
      'is_primary': true,
      'classes': {
        'saving_throw_proficiencies': ['str', 'con'],
        'hit_die': 10,
      },
    },
  ],
  'character_ability_scores': [
    {'ability_id': 'dex', 'score': 10},
  ],
  'character_inventory': inventory,
};

void main() {
  late AppDatabase db;
  late FakeConnectivityChecker connectivity;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityChecker();
  });

  tearDown(() async {
    await connectivity.close();
    await db.close();
  });

  late PendingCharacterWriteQueue queue;

  Future<SupabaseCharacterRepository> repositoryFor(
    FakeCharacterWriteServer server,
  ) async {
    final client = await buildSignedInClient(server, ownerId: _ownerId);
    queue = PendingCharacterWriteQueue(db);
    return SupabaseCharacterRepository(
      client,
      ReferenceDataCache(db),
      queue,
      connectivity,
    );
  }

  List<Map<String, dynamic>> inventory() => [
    _inventoryRow(_staffRow, _staff),
    _inventoryRow(_ringRow, _ring),
  ];

  test('prérequis lus à part et nommés ; prérequis non rempli -> '
      'harmonisation invalide (calculée, rien écrit)', () async {
    final rows = inventory();
    final server = FakeCharacterWriteServer(characterRow: _characterRow(rows));
    server.tables['character_inventory'] = rows;
    server.tables['items'] = [
      {
        'id': _staff,
        'attunement_prerequisites': {
          'any_of': [
            {'type': 'class', 'class_id': 11},
            {'type': 'species', 'race_id': 7},
          ],
        },
      },
      {'id': _ring, 'attunement_prerequisites': null},
    ];
    server.tables['translations'] = [
      {
        'entity_type': 'race',
        'field_name': 'name',
        'locale': 'fr',
        'entity_id': '7',
        'value': 'Nain',
      },
    ];
    final repository = await repositoryFor(server);

    final detail = await repository.fetchCharacterDetail(_characterId);

    final staff = detail.inventory.firstWhere((item) => item.id == _staffRow);
    final ring = detail.inventory.firstWhere((item) => item.id == _ringRow);
    expect(staff.attunementPrerequisites?.anyOf.map((term) => term.type), [
      AttunementTermType.characterClass,
      AttunementTermType.species,
    ]);
    expect(staff.attunementPrerequisites?.anyOf[0].referenceName, 'Magicien');
    expect(staff.attunementPrerequisites?.anyOf[1].referenceName, 'Nain');
    expect(staff.attunementInvalid, isTrue);
    expect(ring.attunementPrerequisites, isNull);
    expect(ring.attunementInvalid, isFalse);
    expect(server.writes, isEmpty);
  });

  test('base DeepCore sans les colonnes (42703) : la fiche se charge, aucun '
      'prérequis, aucune harmonisation invalide', () async {
    final rows = inventory();
    final server = _ServerWithoutAttunementColumns(
      characterRow: _characterRow(rows),
    );
    server.tables['character_inventory'] = rows;
    final repository = await repositoryFor(server);

    final detail = await repository.fetchCharacterDetail(_characterId);

    expect(detail.inventory, hasLength(2));
    expect(
      detail.inventory.map((item) => item.attunementPrerequisites),
      everyElement(isNull),
    );
    expect(detail.invalidAttunedItems, isEmpty);
    expect(
      server.requests.where((request) => request.table == 'items'),
      isNotEmpty,
    );
  });

  test(
    'catalogue sans `attunement_prerequisites` (42703) : relu sans la '
    'colonne, rangé en version 2 pour être relu après la migration',
    () async {
      final server = _ServerWithoutAttunementColumns();
      server.tables['items'] = [
        {'id': 1, 'category': 'arme', 'requires_attunement': false},
      ];
      final repository = await repositoryFor(server);

      final catalog = await repository.fetchInventoryCatalog();

      expect(catalog, hasLength(1));
      final cached = await ReferenceDataCache(db)
          .get(InventoryCatalogCache.key);
      expect(InventoryCatalogCache.isCurrent(cached), isFalse);
      expect(
        (cached as Map)['version'],
        InventoryCatalogCache.legacyPayloadVersion,
      );
    },
  );

  test('catalogue avec la colonne : version courante en cache', () async {
    final server = FakeCharacterWriteServer();
    server.tables['items'] = [
      {
        'id': 1,
        'category': 'objet_magique',
        'requires_attunement': true,
        'attunement_prerequisites': {
          'any_of': [
            {'type': 'spellcaster'},
          ],
        },
      },
    ];
    final repository = await repositoryFor(server);

    await repository.fetchInventoryCatalog();

    final cached = await ReferenceDataCache(db).get(InventoryCatalogCache.key);
    expect(InventoryCatalogCache.isCurrent(cached), isTrue);
  });

  test('mort : toutes les harmonisations rompues AVANT `is_dead`, jamais '
      'restaurées par la résurrection', () async {
    final rows = inventory();
    final server = FakeCharacterWriteServer(characterRow: _characterRow(rows));
    server.tables['character_inventory'] = rows;
    final repository = await repositoryFor(server);

    final outcome = await repository.setDead(
      characterId: _characterId,
      isDead: true,
    );

    expect(outcome, WriteOutcome.synced);
    expect(rows.map((row) => row['is_attuned']), everyElement(isFalse));
    final writes = server.appliedWrites;
    final attunementIndex = writes.indexWhere(
      (write) => write.table == 'character_inventory',
    );
    final deadIndex = writes.indexWhere(
      (write) =>
          write.table == 'characters' && (write.body as Map)['is_dead'] == true,
    );
    expect(attunementIndex, isNonNegative);
    expect(deadIndex, greaterThan(attunementIndex));

    server.requests.clear();
    await repository.setDead(characterId: _characterId, isDead: false);
    expect(
      server.appliedWrites.where(
        (write) => write.table == 'character_inventory',
      ),
      isEmpty,
    );
  });

  test('mort : une harmonisation encore en file (faite hors ligne) est '
      'remplacée, jamais rejouée après la mort', () async {
    final rows = [_inventoryRow(_ringRow, _ring, attuned: false)];
    final server = FakeCharacterWriteServer(characterRow: _characterRow(rows));
    server.tables['character_inventory'] = rows;
    final repository = await repositoryFor(server);
    await repository.fetchCharacterDetail(_characterId);

    connectivity.goOffline();
    expect(
      await repository.setInventoryItemAttuned(
        characterId: _characterId,
        inventoryId: _ringRow,
        attuned: true,
      ),
      WriteOutcome.queued,
    );
    connectivity.goOnline();

    await repository.setDead(characterId: _characterId, isDead: true);

    final pending = await queue.forCharacter(
      ownerId: _ownerId,
      characterId: _characterId,
    );
    expect(pending.where((write) => write.payload['attuned'] == true), isEmpty);
    expect(rows.single['is_attuned'], isFalse);
    final detail = await repository.fetchCharacterDetail(_characterId);
    expect(detail.attunedItemCount, 0);
  });

  test('mort hors ligne : refusée, aucune rupture', () async {
    final rows = inventory();
    final server = FakeCharacterWriteServer(characterRow: _characterRow(rows));
    server.tables['character_inventory'] = rows;
    final repository = await repositoryFor(server);
    connectivity.goOffline();

    final outcome = await repository.setDead(
      characterId: _characterId,
      isDead: true,
    );

    expect(outcome, WriteOutcome.rejectedOffline);
    expect(rows.map((row) => row['is_attuned']), everyElement(isTrue));
  });
}
