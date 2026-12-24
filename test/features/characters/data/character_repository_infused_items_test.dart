// Tests de `SupabaseCharacterRepository.setCharacterInfusedItem` (RPC
// `set_character_infused_item`, ticket Project #7 #375 — lève D93) :
// `SupabaseClient` réel, transport HTTP entièrement fabriqué via `MockClient`
// (même stratégie que `combat_repository_test.dart`). Vérifie les paramètres
// `p_*` exacts, le mapping des erreurs serveur
// (`inventory_item_already_infused`/`infused_items_limit_reached`) en
// `CharacterErrorCode` dédiés, et le refus hors ligne sans appel réseau (cette
// RPC n'a aucune file de synchro, voir la documentation de l'interface).

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../support/fake_connectivity_checker.dart';

class _Harness {
  _Harness({Object? body, this.statusCode = 200, bool connected = true})
    : body = body ?? 'null',
      connectivity = FakeConnectivityChecker(connected: connected),
      db = AppDatabase(NativeDatabase.memory()) {
    client = SupabaseClient(
      'https://fake.supabase.test',
      'fake-anon-key',
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode(this.body),
          statusCode,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
      postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    repository = SupabaseCharacterRepository(
      client,
      ReferenceDataCache(db),
      PendingCharacterWriteQueue(db),
      connectivity,
    );
  }

  Object body;
  final int statusCode;
  final FakeConnectivityChecker connectivity;
  final AppDatabase db;
  final List<http.Request> requests = [];
  late final SupabaseClient client;
  late final SupabaseCharacterRepository repository;

  http.Request get last => requests.last;
  Map<String, dynamic> get lastBody =>
      jsonDecode(last.body) as Map<String, dynamic>;

  Future<void> dispose() => db.close();
}

void main() {
  group('SupabaseCharacterRepository.setCharacterInfusedItem', () {
    test('RPC avec les p_* exacts, inventoryId fourni (assignation)', () async {
      final h = _Harness();
      addTearDown(h.dispose);

      await h.repository.setCharacterInfusedItem(
        characterId: 'char-1',
        characterClassOptionId: 'cco-1',
        inventoryId: 'inv-1',
      );

      expect(h.requests, hasLength(1));
      expect(h.last.method, 'POST');
      expect(
        h.last.url.path,
        endsWith('/rest/v1/rpc/set_character_infused_item'),
      );
      expect(h.lastBody, {
        'p_character_id': 'char-1',
        'p_character_class_option_id': 'cco-1',
        'p_inventory_id': 'inv-1',
      });
    });

    test('réplique : p_replica_requires_attunement envoyé seulement quand il '
        'est fourni (ticket #379)', () async {
      final h = _Harness();
      addTearDown(h.dispose);

      await h.repository.setCharacterInfusedItem(
        characterId: 'char-1',
        characterClassOptionId: 'cco-1',
        inventoryId: 'inv-1',
        replicaRequiresAttunement: true,
      );

      expect(h.lastBody, {
        'p_character_id': 'char-1',
        'p_character_class_option_id': 'cco-1',
        'p_inventory_id': 'inv-1',
        'p_replica_requires_attunement': true,
      });
    });

    test('erreur infusion_attunement_not_configurable -> code dédié', () async {
      final h = _Harness(
        body: {
          'message': 'infusion_attunement_not_configurable',
          'code': 'P0001',
        },
        statusCode: 400,
      );
      addTearDown(h.dispose);

      await expectLater(
        h.repository.setCharacterInfusedItem(
          characterId: 'char-1',
          characterClassOptionId: 'cco-1',
          inventoryId: 'inv-1',
          replicaRequiresAttunement: true,
        ),
        throwsA(
          isA<CharacterFailure>().having(
            (f) => f.code,
            'code',
            CharacterErrorCode.infusionAttunementNotConfigurable,
          ),
        ),
      );
    });

    test(
      'inventoryId null retire l\'infusion (p_inventory_id: null)',
      () async {
        final h = _Harness();
        addTearDown(h.dispose);

        await h.repository.setCharacterInfusedItem(
          characterId: 'char-1',
          characterClassOptionId: 'cco-1',
        );

        expect(h.lastBody, {
          'p_character_id': 'char-1',
          'p_character_class_option_id': 'cco-1',
          'p_inventory_id': null,
        });
      },
    );

    test('erreur inventory_item_already_infused -> '
        'CharacterErrorCode.itemAlreadyInfused', () async {
      final h = _Harness(
        body: {'message': 'inventory_item_already_infused', 'code': 'P0001'},
        statusCode: 400,
      );
      addTearDown(h.dispose);

      await expectLater(
        h.repository.setCharacterInfusedItem(
          characterId: 'char-1',
          characterClassOptionId: 'cco-1',
          inventoryId: 'inv-1',
        ),
        throwsA(
          isA<CharacterFailure>().having(
            (f) => f.code,
            'code',
            CharacterErrorCode.itemAlreadyInfused,
          ),
        ),
      );
    });

    test('erreur infused_items_limit_reached -> '
        'CharacterErrorCode.infusedItemsLimitReached', () async {
      final h = _Harness(
        body: {'message': 'infused_items_limit_reached', 'code': 'P0001'},
        statusCode: 400,
      );
      addTearDown(h.dispose);

      await expectLater(
        h.repository.setCharacterInfusedItem(
          characterId: 'char-1',
          characterClassOptionId: 'cco-1',
          inventoryId: 'inv-2',
        ),
        throwsA(
          isA<CharacterFailure>().having(
            (f) => f.code,
            'code',
            CharacterErrorCode.infusedItemsLimitReached,
          ),
        ),
      );
    });

    test('erreur non reconnue -> CharacterErrorCode.generic (message brut '
        'conservé)', () async {
      final h = _Harness(
        body: {'message': 'infusion_not_known', 'code': 'P0002'},
        statusCode: 400,
      );
      addTearDown(h.dispose);

      await expectLater(
        h.repository.setCharacterInfusedItem(
          characterId: 'char-1',
          characterClassOptionId: 'cco-1',
          inventoryId: 'inv-1',
        ),
        throwsA(
          isA<CharacterFailure>()
              .having((f) => f.code, 'code', CharacterErrorCode.generic)
              .having((f) => f.message, 'message', 'infusion_not_known'),
        ),
      );
    });

    test('hors ligne : refus immédiat, aucun appel réseau', () async {
      final h = _Harness(connected: false);
      addTearDown(h.dispose);

      await expectLater(
        h.repository.setCharacterInfusedItem(
          characterId: 'char-1',
          characterClassOptionId: 'cco-1',
          inventoryId: 'inv-1',
        ),
        throwsA(
          isA<CharacterFailure>().having(
            (f) => f.code,
            'code',
            CharacterErrorCode.network,
          ),
        ),
      );
      expect(h.requests, isEmpty);
    });
  });
}
