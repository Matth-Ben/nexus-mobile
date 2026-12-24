// Ticket Nexus #379 (QA) : harmonisation et mode hors ligne, dépôt réel +
// faux serveur PostgREST du harnais (`test/support/`).
// - prérequis et état « invalide » conservés par le cache de la fiche ;
// - plafond réel (Artificier 10 : 4) revérifié hors ligne sur l'état
//   effectif ;
// - « Rompre » puis « Annuler » hors ligne : une seule ligne en file, rejouée
//   sans perte ni doublon ;
// - rupture hors ligne rejouée au retour du réseau.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/app_database.dart'
    hide PendingCharacterWrite;
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/data/pending_character_write_syncer.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../support/fake_character_write_server.dart';
import '../../../support/fake_connectivity_checker.dart';

const _characterId = 'char-1';
const _ownerId = 'owner-1';

String _rowId(int n) => '$n$n$n$n$n$n$n$n-1111-4111-8111-111111111111';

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

Map<String, dynamic> _characterRow(
  List<Map<String, dynamic>> inventory, {
  required int classId,
  required int level,
}) => {
  'id': _characterId,
  'owner_id': _ownerId,
  'name': 'Aria',
  'current_hp': 10,
  'max_hp': 12,
  'temporary_hp': 0,
  'race_id': 3,
  'character_classes': [
    {
      'class_id': classId,
      'level': level,
      'is_primary': true,
      'classes': {
        'saving_throw_proficiencies': ['con', 'int'],
        'hit_die': 8,
      },
    },
  ],
  'character_ability_scores': [
    {'ability_id': 'dex', 'score': 10},
  ],
  'character_inventory': inventory,
};

Map<String, dynamic> _className(int id, String name) => {
  'entity_type': 'class',
  'field_name': 'name',
  'locale': 'fr',
  'entity_id': '$id',
  'value': name,
};

void main() {
  late AppDatabase db;
  late FakeConnectivityChecker connectivity;
  late PendingCharacterWriteQueue queue;
  late ReferenceDataCache cache;
  late SupabaseClient client;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityChecker();
    queue = PendingCharacterWriteQueue(db);
    cache = ReferenceDataCache(db);
  });

  tearDown(() async {
    await connectivity.close();
    await db.close();
  });

  Future<SupabaseCharacterRepository> build(
    FakeCharacterWriteServer server,
  ) async {
    client = await buildSignedInClient(server, ownerId: _ownerId);
    return SupabaseCharacterRepository(client, cache, queue, connectivity);
  }

  PendingCharacterWriteSyncer syncerFor(
    SupabaseCharacterRepository repository,
  ) => PendingCharacterWriteSyncer(client, queue, cache, repository);

  Future<bool> attunedOf(SupabaseCharacterRepository repository) async =>
      (await repository.fetchCharacterDetail(_characterId))
          .inventory
          .single
          .isAttuned;

  test('fiche rouverte hors ligne depuis le cache : prérequis nommés et '
      'harmonisation invalide conservés (aucune écriture)', () async {
    final rows = [_inventoryRow(_rowId(1), 21)];
    final server = FakeCharacterWriteServer(
      characterRow: _characterRow(rows, classId: 5, level: 3),
    );
    server.tables['character_inventory'] = rows;
    server.tables['items'] = [
      {
        'id': 21,
        'attunement_prerequisites': {
          'any_of': [
            {'type': 'class', 'class_id': 11},
          ],
        },
      },
    ];
    server.tables['translations'] = [_className(5, 'Guerrier')];
    final repository = await build(server);
    final online = await repository.fetchCharacterDetail(_characterId);
    expect(online.inventory.single.attunementInvalid, isTrue);

    connectivity.goOffline();
    final offline = await repository.fetchCharacterDetail(_characterId);

    final item = offline.inventory.single;
    expect(
      item.attunementPrerequisites?.anyOf.single.referenceName,
      'Magicien',
    );
    expect(item.attunementInvalid, isTrue);
    expect(offline.invalidAttunedItems, hasLength(1));
    expect(server.writes, isEmpty);
  });

  test('Artificier niveau 10 hors ligne : plafond réel de 4 (3 en base + 1 '
      'en file acceptés, le suivant refusé)', () async {
    final rows = [
      for (var i = 1; i <= 3; i++) _inventoryRow(_rowId(i), 20 + i),
      _inventoryRow(_rowId(4), 24, attuned: false),
      _inventoryRow(_rowId(5), 25, attuned: false),
    ];
    final server = FakeCharacterWriteServer(
      characterRow: _characterRow(rows, classId: 13, level: 10),
    );
    server.tables['character_inventory'] = rows;
    server.tables['translations'] = [_className(13, 'Artificier')];
    final repository = await build(server);
    expect(
      (await repository.fetchCharacterDetail(_characterId)).attunementCap,
      4,
    );

    connectivity.goOffline();
    expect(
      await repository.setInventoryItemAttuned(
        characterId: _characterId,
        inventoryId: _rowId(4),
        attuned: true,
      ),
      WriteOutcome.queued,
    );
    expect(
      (await repository.fetchCharacterDetail(_characterId)).attunedItemCount,
      4,
    );
    await expectLater(
      repository.setInventoryItemAttuned(
        characterId: _characterId,
        inventoryId: _rowId(5),
        attuned: true,
      ),
      throwsA(isA<CharacterFailure>()),
    );
    expect(
      (await repository.fetchCharacterDetail(_characterId)).attunedItemCount,
      4,
    );
  });

  test('« Rompre » puis « Annuler » hors ligne : une seule ligne en file, '
      'rejeu sans perte ni doublon (toujours harmonisé)', () async {
    final ring = _rowId(1);
    final rows = [_inventoryRow(ring, 22)];
    final server = FakeCharacterWriteServer(
      characterRow: _characterRow(rows, classId: 5, level: 3),
    );
    server.tables['character_inventory'] = rows;
    final repository = await build(server);
    await repository.fetchCharacterDetail(_characterId);

    connectivity.goOffline();
    await repository.setInventoryItemAttuned(
      characterId: _characterId,
      inventoryId: ring,
      attuned: false,
    );
    expect(await attunedOf(repository), isFalse);
    await repository.setInventoryItemAttuned(
      characterId: _characterId,
      inventoryId: ring,
      attuned: true,
    );
    expect(
      await queue.forCharacter(ownerId: _ownerId, characterId: _characterId),
      hasLength(1),
      reason: 'fusion par objet, aucun doublon',
    );
    expect(await attunedOf(repository), isTrue);

    connectivity.goOnline();
    await syncerFor(repository).sync();

    expect(rows.single['is_attuned'], isTrue);
    expect(await queue.allForOwner(_ownerId), isEmpty);
  });

  test('rupture hors ligne : rejouée au retour du réseau, état serveur et '
      'cache à jour', () async {
    final ring = _rowId(1);
    final rows = [_inventoryRow(ring, 22)];
    final server = FakeCharacterWriteServer(
      characterRow: _characterRow(rows, classId: 5, level: 3),
    );
    server.tables['character_inventory'] = rows;
    final repository = await build(server);
    await repository.fetchCharacterDetail(_characterId);

    connectivity.goOffline();
    await repository.setInventoryItemAttuned(
      characterId: _characterId,
      inventoryId: ring,
      attuned: false,
    );
    connectivity.goOnline();
    await syncerFor(repository).sync();

    expect(rows.single['is_attuned'], isFalse);
    expect(await queue.allForOwner(_ownerId), isEmpty);
    connectivity.goOffline();
    expect(await attunedOf(repository), isFalse);
  });
}
