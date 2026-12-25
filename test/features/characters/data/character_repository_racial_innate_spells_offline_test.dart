import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/core/network/connectivity_checker.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/innate_spell_usage.dart';
import 'package:personnages/features/characters/domain/spell_cast_block_reason.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// QA ticket Nexus #384 : la fiche du Tieffelin 2024 déjà ouverte reste
/// consultable hors ligne AVEC ses annotations de sorts innés raciaux (lancer
/// avec emplacement, legs, caractéristique et DD), et les lancers faits hors
/// ligne (route gratuite et route « emplacement ») sont mis en file, une
/// entrée par cible, sans doublon ni perte de son annotation.
void main() {
  late AppDatabase db;
  late ReferenceDataCache cache;
  late PendingCharacterWriteQueue pendingWrites;
  late List<http.Request> requests;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = ReferenceDataCache(db);
    pendingWrites = PendingCharacterWriteQueue(db);
    requests = <http.Request>[];
  });

  tearDown(() async {
    await db.close();
  });

  const characterId = 'char-1';
  const ownerId = 'owner-1';

  // 30 : Rayon empoisonné (legs Abyssal 2024, niveau 3, lançable avec
  // emplacement). 31 : Thaumaturgie (ligne commune).
  final tables = <String, List<Map<String, dynamic>>>{
    'characters': [
      {
        'id': characterId,
        'name': 'Lia',
        'edition': '2024',
        'xp': 0,
        'current_hp': 10,
        'max_hp': 10,
        'temporary_hp': 0,
        'race_id': 9,
        'subrace_id': null,
        'lineage_id': 31,
        'racial_spellcasting_ability': 'wis',
        'character_classes': [
          {
            'class_id': 1,
            'subclass_id': null,
            'level': 3,
            'is_primary': true,
            'hit_dice_spent': 0,
            'classes': {
              'saving_throw_proficiencies': <String>[],
              'hit_die': 6,
              'armor_proficiencies': <String>[],
              'weapon_proficiencies': <String>[],
            },
          },
        ],
        'character_ability_scores': [
          {'ability_id': 'wis', 'score': 16},
        ],
        'character_spells': [
          {
            'spell_id': 30,
            'status': 'inné',
            'source_class_id': null,
            'innate_uses_spent': 0,
          },
          {
            'spell_id': 31,
            'status': 'inné',
            'source_class_id': null,
            'innate_uses_spent': 0,
          },
        ],
        'character_spell_slots': [
          {'slot_level': 1, 'slots_total': 4, 'slots_used': 0},
          {'slot_level': 2, 'slots_total': 2, 'slots_used': 0},
        ],
      },
    ],
    'translations': [
      {'entity_id': '30', 'value': 'Rayon empoisonné'},
      {'entity_id': '31', 'value': 'Thaumaturgie'},
    ],
    'spells': [
      {'id': 30, 'level': 1, 'school': ''},
      {'id': 31, 'level': 0, 'school': ''},
    ],
    'racial_innate_spells': [
      {
        'spell_id': 31,
        'subrace_id': null,
        'lineage_id': null,
        'character_level': 1,
        'ability_used_for_dc': 'cha',
        'cast_at_spell_level': null,
        'castable_with_slot': false,
      },
      {
        'spell_id': 30,
        'subrace_id': null,
        'lineage_id': 31,
        'character_level': 3,
        'ability_used_for_dc': 'int|wis|cha',
        'cast_at_spell_level': null,
        'castable_with_slot': true,
      },
    ],
  };

  CharacterSpellEntry spellOf(CharacterDetail detail, int id) =>
      detail.spells.singleWhere((spell) => spell.id == id);

  /// Fiche ouverte une fois en ligne (cache écrit), puis réseau coupé.
  Future<SupabaseCharacterRepository> openedOnlineThenOffline() async {
    final connectivity = _ToggleConnectivity();
    final repo = SupabaseCharacterRepository(
      await _client(ownerId: ownerId, requests: requests, tableRows: tables),
      cache,
      pendingWrites,
      connectivity,
    );
    await repo.fetchCharacterDetail(characterId);
    connectivity.online = false;
    requests.clear();
    return repo;
  }

  test('fiche déjà ouverte relue hors ligne : annotations conservées, '
      'aucune requête réseau', () async {
    final repo = await openedOnlineThenOffline();

    final offline = await repo.fetchCharacterDetail(characterId);

    expect(requests, isEmpty);
    expect(offline.racialSpellcastingAbility, 'wis');
    expect(offline.needsRacialSpellcastingAbilityChoice, isFalse);
    final ray = spellOf(offline, 30).racialInnate!;
    expect(ray.castableWithSlot, isTrue);
    expect(ray.fromLineage, isTrue);
    expect(ray.spellcasting!.abilityKey, 'wis');
    expect(ray.spellcasting!.saveDc, 13);
    expect(spellOf(offline, 31).racialInnate!.spellcasting!.abilityKey, 'wis');
    expect(
      InnateSpellUsage.hasSlotRoute(spellOf(offline, 30), offline.spellSlots),
      isTrue,
    );
  });

  test('lancers hors ligne (route gratuite puis deux lancers avec '
      'emplacement) : mis en file, une entrée par cible, fiche superposée '
      'sans perdre son annotation', () async {
    final repo = await openedOnlineThenOffline();

    expect(
      await repo.setInnateSpellUsesSpent(
        characterId: characterId,
        spellId: 30,
        usesSpent: 1,
      ),
      WriteOutcome.queued,
    );
    expect(
      await repo.castSpell(
        characterId: characterId,
        slotLevel: 1,
        slotsUsed: 1,
      ),
      WriteOutcome.queued,
    );
    expect(
      await repo.castSpell(
        characterId: characterId,
        slotLevel: 1,
        slotsUsed: 2,
      ),
      WriteOutcome.queued,
    );
    expect(requests, isEmpty);

    final queued = await pendingWrites.forCharacter(
      ownerId: ownerId,
      characterId: characterId,
    );
    expect(
      queued.where((w) => w.kind == PendingCharacterWriteKind.innateSpell),
      hasLength(1),
    );
    expect(
      queued.where((w) => w.kind == PendingCharacterWriteKind.spellSlot),
      hasLength(1),
    );

    final offline = await repo.fetchCharacterDetail(characterId);
    final ray = spellOf(offline, 30);
    expect(ray.innateUsesSpent, 1);
    expect(ray.racialInnate?.castableWithSlot, isTrue);
    expect(offline.spellSlots.singleWhere((slot) => slot.level == 1).used, 2);
    // Usage gratuit dépensé : la route gratuite est bloquée, la route
    // « emplacement » reste ouverte (2 emplacements de niveau 1 restants).
    expect(
      SpellCastBlockReason.ofInnateRoute(ray),
      SpellCastBlockReason.innateUseSpent,
    );
    expect(
      SpellCastBlockReason.of(spell: ray, spellSlots: offline.spellSlots),
      isNull,
    );
  });
}

class _ToggleConnectivity implements ConnectivityChecker {
  bool online = true;

  @override
  Future<bool> hasConnection() async => online;

  @override
  Stream<bool> get onConnectivityRestored => const Stream.empty();

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

Future<SupabaseClient> _client({
  required String ownerId,
  required List<http.Request> requests,
  required Map<String, List<Map<String, dynamic>>> tableRows,
}) async {
  Future<http.Response> handler(http.Request request) async {
    requests.add(request);
    final table = request.url.pathSegments.last;
    final rows = tableRows[table] ?? const <Map<String, dynamic>>[];
    return http.Response(
      jsonEncode(request.method == 'GET' ? rows : const <Object>[]),
      200,
      request: request,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  final client = SupabaseClient(
    'https://fake.supabase.test',
    'fake-anon-key',
    httpClient: MockClient(handler),
    postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
    authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
  );

  await client.auth.recoverSession(
    jsonEncode({
      'access_token': 'fake-access-token',
      'token_type': 'bearer',
      'user': {'id': ownerId},
    }),
  );

  return client;
}
