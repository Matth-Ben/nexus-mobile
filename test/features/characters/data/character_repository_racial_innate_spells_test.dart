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
import 'package:supabase_flutter/supabase_flutter.dart';

/// Sorts innés raciaux sur la fiche (ticket Nexus #384) : lecture tolérante
/// de `racial_innate_spells` (`cast_at_spell_level`, `castable_with_slot`)
/// et de `characters.racial_spellcasting_ability`, annotation des sorts
/// (lancer avec emplacement, legs, caractéristique et DD), lignes communes
/// (`lineage_id IS NULL`) + lignes du legs du personnage.
void main() {
  late AppDatabase db;
  late ReferenceDataCache cache;
  late PendingCharacterWriteQueue pendingWrites;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = ReferenceDataCache(db);
    pendingWrites = PendingCharacterWriteQueue(db);
  });

  tearDown(() async {
    await db.close();
  });

  const characterId = 'char-1';
  const ownerId = 'owner-1';

  // 30 : Rayon empoisonné (legs Abyssal 2024, niveau 1). 31 : Thaumaturgie.
  Map<String, dynamic> characterRow({
    String edition = '2024',
    int? lineageId = 31,
    Object? racialAbility,
    List<Map<String, dynamic>>? spells,
  }) => {
    'id': characterId,
    'name': 'Lia',
    'edition': edition,
    'xp': 0,
    'current_hp': 10,
    'max_hp': 10,
    'temporary_hp': 0,
    'race_id': 9,
    'subrace_id': null,
    'lineage_id': lineageId,
    'racial_spellcasting_ability': racialAbility,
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
      {'ability_id': 'cha', 'score': 12},
    ],
    'character_spells':
        spells ??
        [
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
  };

  const racialRows = [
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
  ];

  Map<String, List<Map<String, dynamic>>> tables({
    Map<String, dynamic>? character,
    List<Map<String, dynamic>> racial = racialRows,
  }) => {
    'characters': [character ?? characterRow()],
    'translations': [
      {'entity_id': '30', 'value': 'Rayon empoisonné'},
      {'entity_id': '31', 'value': 'Thaumaturgie'},
    ],
    'spells': [
      {'id': 30, 'level': 1, 'school': ''},
      {'id': 31, 'level': 0, 'school': ''},
    ],
    'racial_innate_spells': racial,
  };

  Future<SupabaseCharacterRepository> repository({
    required Map<String, List<Map<String, dynamic>>> rows,
    List<_Recorded>? recorded,
    http.Response? Function(http.Request request)? respond,
  }) async => SupabaseCharacterRepository(
    await _client(
      ownerId: ownerId,
      recorded: recorded ?? <_Recorded>[],
      tableRows: rows,
      respond: respond,
    ),
    cache,
    pendingWrites,
    const _Connected(),
  );

  CharacterSpellEntry spellOf(CharacterDetail detail, int id) =>
      detail.spells.singleWhere((spell) => spell.id == id);

  http.Response missingColumn(http.Request request, String code) =>
      http.Response(
        jsonEncode({'message': 'column does not exist', 'code': code}),
        400,
        request: request,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  test(
    'lignes communes + legs du personnage, colonnes #384 demandées',
    () async {
      final recorded = <_Recorded>[];
      final repo = await repository(rows: tables(), recorded: recorded);

      await repo.fetchCharacterDetail(characterId);

      final racial = recorded.singleWhere(
        (r) => r.table == 'racial_innate_spells',
      );
      expect(racial.query['race_id'], 'eq.9');
      expect(racial.query['or'], '(lineage_id.is.null,lineage_id.eq.31)');
      expect(racial.query['select'], contains('cast_at_spell_level'));
      expect(racial.query['select'], contains('castable_with_slot'));
    },
  );

  test('caractéristique stockée (Sagesse) appliquée à tous les sorts innés '
      'raciaux, DD = 8 + maîtrise + mod., legs et lancer avec emplacement '
      'annotés', () async {
    final repo = await repository(
      rows: tables(character: characterRow(racialAbility: 'wis')),
    );

    final detail = await repo.fetchCharacterDetail(characterId);

    expect(detail.racialSpellcastingAbility, 'wis');
    expect(detail.racialSpellcastingAbilityOptions, ['int', 'wis', 'cha']);
    expect(detail.needsRacialSpellcastingAbilityChoice, isFalse);
    final ray = spellOf(detail, 30).racialInnate!;
    expect(ray.castableWithSlot, isTrue);
    expect(ray.fromLineage, isTrue);
    expect(ray.spellcasting!.abilityKey, 'wis');
    // Niveau 3 : maîtrise +2, Sagesse 16 : +3.
    expect(ray.spellcasting!.saveDc, 13);
    expect(ray.spellcasting!.attackBonus, 5);
    final thaumaturgy = spellOf(detail, 31).racialInnate!;
    expect(thaumaturgy.fromLineage, isFalse);
    expect(thaumaturgy.castableWithSlot, isFalse);
    expect(thaumaturgy.spellcasting!.abilityKey, 'wis');
  });

  test('2024 sans caractéristique stockée : à choisir, aucun DD', () async {
    final repo = await repository(rows: tables());

    final detail = await repo.fetchCharacterDetail(characterId);

    expect(detail.racialSpellcastingAbility, isNull);
    expect(detail.needsRacialSpellcastingAbilityChoice, isTrue);
    expect(spellOf(detail, 30).racialInnate!.spellcasting, isNull);
  });

  test('2014 (legs 2014, règle Charisme) : Charisme, aucun choix', () async {
    final repo = await repository(
      rows: tables(
        character: characterRow(edition: '2014', lineageId: 40),
        racial: const [
          {
            'spell_id': 30,
            'subrace_id': null,
            'lineage_id': 40,
            'character_level': 3,
            'ability_used_for_dc': 'cha',
            'cast_at_spell_level': 2,
            'castable_with_slot': false,
          },
        ],
      ),
    );

    final detail = await repo.fetchCharacterDetail(characterId);

    expect(detail.needsRacialSpellcastingAbilityChoice, isFalse);
    final rebuke = spellOf(detail, 30).racialInnate!;
    expect(rebuke.castAtSpellLevel, 2);
    expect(rebuke.castableWithSlot, isFalse);
    expect(rebuke.spellcasting!.abilityKey, 'cha');
    // Thaumaturgie sans ligne correspondante dans cette réponse : intacte.
    expect(spellOf(detail, 31).racialInnate, isNull);
  });

  // Tieffelin 2014 créé en v1.0.12 : `lineage_id` d'un legs 2024.
  for (final known in [false, true]) {
    for (final edition in ['2014', '2024']) {
      final is2024 = edition == '2024';
      test('legs 2024 porté par un personnage $edition, sort '
          '${known ? 'aussi connu, non préparé' : 'seulement inné'} : route '
          'emplacement ${is2024 ? 'ouverte' : 'absente'}, usage gratuit '
          'conservé (ticket Nexus #403)', () async {
        final repo = await repository(
          rows: tables(
            character: {
              ...characterRow(
                edition: edition,
                racialAbility: 'cha',
                spells: [
                  if (known)
                    {
                      'spell_id': 30,
                      'status': 'connu',
                      'source_class_id': 1,
                      'innate_uses_spent': 0,
                    },
                  {
                    'spell_id': 30,
                    'status': 'inné',
                    'source_class_id': null,
                    'innate_uses_spent': 0,
                  },
                ],
              ),
              'character_spell_slots': [
                {'slot_level': 1, 'slots_total': 4, 'slots_used': 0},
              ],
            },
          ),
        );

        final detail = await repo.fetchCharacterDetail(characterId);

        final ray = spellOf(detail, 30);
        final slots = detail.spellSlots;
        expect(slots, isNotEmpty);
        expect(ray.racialInnate!.fromLineage, isTrue);
        expect(ray.racialInnate!.castableWithSlot, is2024);
        expect(InnateSpellUsage.hasSlotRoute(ray, slots), is2024);
        expect(InnateSpellUsage.isKeptPreparedByInnateRoute(ray), is2024);
        expect(InnateSpellUsage.awaitsPreparation(ray), known && !is2024);
        expect(
          SpellCastBlockReason.of(spell: ray, spellSlots: slots),
          known && !is2024 ? SpellCastBlockReason.unprepared : isNull,
        );
        // Lancer gratuit 1/repos long : disponible dans tous les cas.
        expect(InnateSpellUsage.isLimited(ray), isTrue);
        expect(SpellCastBlockReason.ofInnateRoute(ray), isNull);
      });
    }
  }

  test('DeepCore sans 20261225090000 (42703 sur racial_innate_spells) : '
      'repli sans les colonnes, fiche chargée, valeurs par défaut', () async {
    final recorded = <_Recorded>[];
    final repo = await repository(
      rows: tables(
        racial: const [
          {
            'spell_id': 30,
            'subrace_id': null,
            'lineage_id': 31,
            'character_level': 3,
            'ability_used_for_dc': 'int|wis|cha',
          },
        ],
      ),
      recorded: recorded,
      respond: (request) {
        final select = request.url.queryParameters['select'] ?? '';
        if (request.url.pathSegments.last == 'racial_innate_spells' &&
            select.contains('castable_with_slot')) {
          return missingColumn(request, '42703');
        }
        if (request.url.pathSegments.last == 'characters' &&
            select == 'racial_spellcasting_ability') {
          return missingColumn(request, 'PGRST204');
        }
        return null;
      },
    );

    final detail = await repo.fetchCharacterDetail(characterId);

    expect(
      recorded.where((r) => r.table == 'racial_innate_spells'),
      hasLength(2),
    );
    final ray = spellOf(detail, 30).racialInnate!;
    expect(ray.castableWithSlot, isFalse);
    expect(ray.castAtSpellLevel, isNull);
    expect(detail.racialSpellcastingAbility, isNull);
  });

  test('erreur quelconque (500) sur racial_innate_spells : fiche chargée '
      'sans annotation raciale', () async {
    final repo = await repository(
      rows: tables(),
      respond: (request) =>
          request.url.pathSegments.last == 'racial_innate_spells'
          ? http.Response(
              jsonEncode({'message': 'boom', 'code': 'XX000'}),
              500,
              request: request,
              headers: {'content-type': 'application/json; charset=utf-8'},
            )
          : null,
    );

    final detail = await repo.fetchCharacterDetail(characterId);

    expect(detail.spells, hasLength(2));
    expect(spellOf(detail, 30).racialInnate, isNull);
    expect(detail.needsRacialSpellcastingAbilityChoice, isFalse);
  });

  test('aucun sort inné : ni racial_innate_spells ni colonne relues', () async {
    final recorded = <_Recorded>[];
    final repo = await repository(
      rows: tables(character: characterRow(spells: const [])),
      recorded: recorded,
    );

    await repo.fetchCharacterDetail(characterId);

    expect(recorded.where((r) => r.table == 'racial_innate_spells'), isEmpty);
    expect(
      recorded.where(
        (r) =>
            r.table == 'characters' &&
            r.query['select'] == 'racial_spellcasting_ability',
      ),
      isEmpty,
    );
  });
}

class _Recorded {
  _Recorded({required this.method, required this.table, required this.query});

  final String method;
  final String table;
  final Map<String, String> query;
}

class _Connected implements ConnectivityChecker {
  const _Connected();

  @override
  Future<bool> hasConnection() async => true;

  @override
  Stream<bool> get onConnectivityRestored => const Stream.empty();

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

/// Même double que `character_repository_innate_spells_test.dart`, avec une
/// réponse surchargeable ([respond], `null` = réponse par défaut) pour
/// simuler une colonne absente.
Future<SupabaseClient> _client({
  required String ownerId,
  required List<_Recorded> recorded,
  Map<String, List<Map<String, dynamic>>> tableRows = const {},
  http.Response? Function(http.Request request)? respond,
}) async {
  Future<http.Response> handler(http.Request request) async {
    final table = request.url.pathSegments.last;
    recorded.add(
      _Recorded(
        method: request.method,
        table: table,
        query: request.url.queryParameters,
      ),
    );
    final custom = respond?.call(request);
    if (custom != null) return custom;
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
      'access_token': 'fake-access-token-$ownerId',
      'token_type': 'bearer',
      'user': {'id': ownerId},
    }),
  );

  return client;
}
