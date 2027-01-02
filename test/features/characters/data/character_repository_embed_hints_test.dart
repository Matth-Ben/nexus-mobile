// Ticket Nexus #411 : non-régression PGRST201 (« more than one relationship
// was found for 'characters' and 'character_inventory' »). PostgREST ne
// traite une table comme jonction que si ses deux FK font partie de sa clé
// primaire : `character_magical_tinkering_properties` (DeepCore
// 20261222190000, PK `(character_id, inventory_item_id)`) ajoute ainsi une
// relation plusieurs-à-plusieurs `characters` <-> `character_inventory` en
// plus de la FK directe, et l'embed sans indice est refusé. L'indice sur
// `character_class_options` est posé par précaution :
// `character_infused_items` (20261222220000) a une PK `id` et ne crée pas
// d'ambiguïté. Les selects vérifiés ici nomment donc la FK directe
// (`!<table>_character_id_fkey`).
//
// Même précaution pour `races`/`subraces` joints à `race_trait_limited_uses`
// au repos (#444), FK déclarées en ligne dans 20261222160000.
//
// Le faux serveur ignore le paramètre `select` : ces tests vérifient la
// chaîne envoyée, jamais la résolution par un vrai PostgREST.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';

import '../../../support/fake_character_write_server.dart';
import '../../../support/fake_connectivity_checker.dart';

const _characterId = 'char-1';
const _ownerId = 'owner-1';

/// Embeds indicés attendus (noms de contraintes par défaut de Postgres,
/// FK `character_id` déclarées en ligne dans 20260825090400, jamais
/// renommées).
const _inventoryEmbedHint =
    'character_inventory!character_inventory_character_id_fkey(';
const _classOptionsEmbedHint =
    'character_class_options!character_class_options_character_id_fkey(';

const _raceEmbedHint =
    'races!race_trait_limited_uses_race_id_fkey(traits_2024)';
const _subraceEmbedHint =
    'subraces!race_trait_limited_uses_subrace_id_fkey(traits_2024)';

/// Embed `character_inventory(`/`character_class_options(` SANS indice de FK
/// (le nom de table directement suivi d'une parenthèse).
final _unhintedEmbed = RegExp(
  r'(?<![\w!])(character_inventory|character_class_options)\(',
);

String _compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

/// Vérifie qu'un select [select] (compacté ou non) n'embarque ces deux tables
/// qu'avec l'indice de FK directe.
void _expectHintedEmbeds(String select) {
  final compact = _compact(select);
  expect(compact, contains(_inventoryEmbedHint));
  expect(compact, contains(_classOptionsEmbedHint));
  expect(
    _unhintedEmbed.hasMatch(compact),
    isFalse,
    reason: 'embed sans indice de FK dans : $compact',
  );
}

Map<String, dynamic> _characterRow() => {
  'id': _characterId,
  'owner_id': _ownerId,
  'name': 'Tinker',
  'current_hp': 10,
  'max_hp': 12,
  'temporary_hp': 0,
  'armor_class_bonus': 0,
  'race_id': 1,
  'subrace_id': 2,
  'character_classes': <Map<String, dynamic>>[],
  'character_ability_scores': [
    {'ability_id': 'dex', 'score': 14},
  ],
  'character_class_options': <Map<String, dynamic>>[],
  'character_infused_items': <Map<String, dynamic>>[],
  'character_inventory': <Map<String, dynamic>>[],
};

void main() {
  late AppDatabase db;
  late FakeConnectivityChecker connectivity;
  late FakeCharacterWriteServer server;
  late SupabaseCharacterRepository repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityChecker();
    server = FakeCharacterWriteServer(characterRow: _characterRow());
    final client = await buildSignedInClient(server, ownerId: _ownerId);
    repository = SupabaseCharacterRepository(
      client,
      ReferenceDataCache(db),
      PendingCharacterWriteQueue(db),
      connectivity,
    );
  });

  tearDown(() async {
    await connectivity.close();
    await db.close();
  });

  String firstCharactersSelect() => server.requests
      .firstWhere(
        (request) => request.table == 'characters' && !request.isWrite,
      )
      .query['select']!;

  test('la regex de détection repère un embed sans indice de FK', () {
    expect(
      _unhintedEmbed.hasMatch(
        _compact('id, character_inventory(id), $_classOptionsEmbedHint id)'),
      ),
      isTrue,
    );
    expect(
      _unhintedEmbed.hasMatch(
        _compact('id, $_inventoryEmbedHint id), $_classOptionsEmbedHint id)'),
      ),
      isFalse,
    );
  });

  test('fetchCharacters : inventaire et options de classe embarqués par la '
      'FK directe', () async {
    await repository.fetchCharacters();
    _expectHintedEmbeds(firstCharactersSelect());
  });

  test('fetchCharacterDetail : inventaire et options de classe embarqués par '
      'la FK directe', () async {
    await repository.fetchCharacterDetail(_characterId);
    _expectHintedEmbeds(firstCharactersSelect());
  });

  test('applyRest : texte 2024 de la race et de la sous-race joint par la FK '
      'directe', () async {
    await repository.applyRest(
      characterId: _characterId,
      type: RestType.long,
      className: 'Clerc',
    );
    expect(
      [
        for (final request in server.requests)
          if (request.table == 'race_trait_limited_uses')
            _compact(request.query['select']!).split(',').last,
      ],
      [_raceEmbedHint, _subraceEmbedHint],
    );
  });
}
