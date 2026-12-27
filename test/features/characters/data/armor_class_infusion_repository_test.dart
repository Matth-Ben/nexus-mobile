// Ticket Nexus #400 (D371, QA) : CA des infusions Défense améliorée et
// Bouclier de répulsion de bout en bout, dépôt réel + faux serveur PostgREST
// du harnais (`test/support/`) :
// - fiche en ligne puis rouverte hors ligne depuis le cache ;
// - liste des personnages en ligne puis hors ligne depuis le cache ;
// - forme des embeds PostgREST de `fetchCharacters` (relations directes déjà
//   lues par la fiche depuis la PR DeepCore #92) ;
// - onglet « Membres » (`GroupMemberRowMapper`) : embed présent, et vide
//   (coéquipier tant que la politique de lecture DeepCore n'est pas
//   appliquée).

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/groups/data/group_member_row_mapper.dart';

import '../../../support/fake_character_write_server.dart';
import '../../../support/fake_connectivity_checker.dart';

const _characterId = 'char-1';
const _ownerId = 'owner-1';
const _artificerClassId = 13;
const _artificerClassKey = '13';
const _infusionFeatureId = 900;
const _edOptionId = 'aaaaaaaa-1111-4111-8111-111111111111';
const _rsOptionId = 'bbbbbbbb-1111-4111-8111-111111111111';
const _chainMailId = 'cccccccc-1111-4111-8111-111111111111';
const _shieldId = 'dddddddd-1111-4111-8111-111111111111';

Map<String, dynamic> _armor(
  String id,
  int itemId,
  String category,
  int base,
  String dex, {
  bool attuned = false,
}) => {
  'id': id,
  'character_id': _characterId,
  'item_id': itemId,
  'quantity': 1,
  'equipped': true,
  'weapon_slot': null,
  'is_attuned': attuned,
  'items': {
    'category': category,
    'requires_attunement': false,
    'armor_properties': {'ac_base': base, 'ac_dex_bonus': dex},
  },
};

/// Artificier [level], DEX 14, cotte de mailles (16) + Défense améliorée,
/// bouclier (2) + Bouclier de répulsion ([shieldAttuned]). Sans
/// [withInfusions] : mêmes objets, aucune infusion connue ni posée.
Map<String, dynamic> _characterRow({
  int level = 10,
  bool shieldAttuned = true,
  bool withInfusions = true,
}) => {
  'id': _characterId,
  'owner_id': _ownerId,
  'name': 'Tinker',
  'current_hp': 10,
  'max_hp': 12,
  'temporary_hp': 0,
  'armor_class_bonus': 0,
  'character_classes': [
    {
      'class_id': _artificerClassId,
      'subclass_id': null,
      'level': level,
      'is_primary': true,
      'classes': {
        'saving_throw_proficiencies': ['con', 'int'],
        'hit_die': 8,
      },
    },
  ],
  'character_ability_scores': [
    {'ability_id': 'dex', 'score': 14},
  ],
  'character_class_options': [
    if (withInfusions) ...[
      {
        'id': _edOptionId,
        'class_feature_id': _infusionFeatureId,
        'class_option_id': 61,
        'level': 2,
        'chosen_value': 'Défense améliorée',
      },
      {
        'id': _rsOptionId,
        'class_feature_id': _infusionFeatureId,
        'class_option_id': 62,
        'level': 2,
        'chosen_value': 'Bouclier de répulsion',
      },
    ],
  ],
  'character_infused_items': [
    if (withInfusions) ...[
      {'character_class_option_id': _edOptionId, 'inventory_id': _chainMailId},
      {'character_class_option_id': _rsOptionId, 'inventory_id': _shieldId},
    ],
  ],
  'character_inventory': [
    _armor(_chainMailId, 104, 'armure', 16, 'aucun'),
    _armor(_shieldId, 106, 'bouclier', 2, 'illimite', attuned: shieldAttuned),
  ],
};

void main() {
  late AppDatabase db;
  late FakeConnectivityChecker connectivity;
  late PendingCharacterWriteQueue queue;
  late ReferenceDataCache cache;
  late FakeCharacterWriteServer server;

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
    Map<String, dynamic> characterRow,
  ) async {
    server = FakeCharacterWriteServer(characterRow: characterRow);
    server.tables.addAll(_referenceTables());
    final client = await buildSignedInClient(server, ownerId: _ownerId);
    return SupabaseCharacterRepository(client, cache, queue, connectivity);
  }

  void goOffline() {
    connectivity.goOffline();
    server.down = true;
  }

  Future<int?> detailAc(SupabaseCharacterRepository repository) async {
    final detail = await repository.fetchCharacterDetail(_characterId);
    return detail.armorClass;
  }

  Future<int?> cardAc(SupabaseCharacterRepository repository) async {
    final cards = await repository.fetchCharacters();
    return cards.single.armorClass;
  }

  group('fiche', () {
    test('Artificier 10, cotte et Défense améliorée, bouclier et répulsion '
        'harmonisé : 21, en ligne puis hors ligne', () async {
      // 16 cotte, +2 Défense améliorée niveau 10, +2 bouclier, +1 répulsion.
      final repository = await build(_characterRow());
      final online = await repository.fetchCharacterDetail(_characterId);
      expect(online.knownInfusions, hasLength(2));
      expect(online.armorClass, 21);

      goOffline();
      expect(await detailAc(repository), 21);
    });

    test('Bouclier de répulsion non harmonisé : 20, bonus suspendu mais base '
        'du bouclier comptée, hors ligne compris', () async {
      final repository = await build(_characterRow(shieldAttuned: false));
      expect(await detailAc(repository), 20);
      goOffline();
      expect(await detailAc(repository), 20);
    });

    test('Artificier 3 : Défense améliorée à +1, donc 20', () async {
      final repository = await build(_characterRow(level: 3));
      expect(await detailAc(repository), 20);
    });

    test('sans infusion : 18, inchangé', () async {
      final repository = await build(_characterRow(withInfusions: false));
      expect(await detailAc(repository), 18);
    });
  });

  group('liste des personnages', () {
    test('carte : 21 comme la fiche, en ligne puis hors ligne', () async {
      final repository = await build(_characterRow());
      expect(await cardAc(repository), 21);
      goOffline();
      expect(await cardAc(repository), 21);
    });

    test('carte : répulsion non harmonisé 20, sans infusion 18', () async {
      final notAttuned = await build(_characterRow(shieldAttuned: false));
      expect(await cardAc(notAttuned), 20);
      final plain = await build(_characterRow(withInfusions: false));
      expect(await cardAc(plain), 18);
    });

    test('select : embeds directs depuis characters', () async {
      final repository = await build(_characterRow());
      await repository.fetchCharacters();
      final select = _compact(_firstCharactersSelect(server.requests));
      expect(select, contains(_classOptionsEmbed));
      expect(select, contains(_infusedItemsEmbed));
    });
  });

  group('onglet Membres', () {
    test('embed présent : 21, comme la fiche', () {
      expect(_memberAc(_characterRow()), 21);
    });

    test('embed character_infused_items vide, RLS coéquipier sans la PR '
        'DeepCore 97, ou absent : 18 sans erreur', () {
      expect(_memberAc(_withInfusedItems(const [])), 18);
      expect(_memberAc(_withInfusedItems(null)), 18);
    });
  });
}

// Indice de FK directe depuis #411 (PGRST201, voir
// character_repository_embed_hints_test.dart).
const _classOptionsEmbed =
    'character_class_options!character_class_options_character_id_fkey('
    'id,class_feature_id,class_option_id,chosen_value)';
const _infusedItemsEmbed =
    'character_infused_items(character_class_option_id,inventory_id)';

String _compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

String _firstCharactersSelect(List<RecordedRequest> requests) => requests
    .firstWhere((request) => request.table == 'characters' && !request.isWrite)
    .query['select']!;

// Tables de référence du faux serveur, neuves à chaque appel : nom FR de la
// classe, aptitude Infusion avec choice_type infusion, et requires_attunement
// des infusions (D349) : seul le Bouclier de répulsion requiert
// l'harmonisation.
Map<String, List<Map<String, dynamic>>> _referenceTables() => {
  'translations': [
    {
      'entity_type': 'class',
      'field_name': 'name',
      'locale': 'fr',
      'entity_id': _artificerClassKey,
      'value': 'Artificier',
    },
  ],
  'class_features': [
    {
      'id': _infusionFeatureId,
      'class_id': _artificerClassId,
      'subclass_id': null,
      'level': 2,
      'choice_type': 'infusion',
    },
  ],
  'class_options': [
    {'id': 61, 'requires_attunement': false},
    {'id': 62, 'requires_attunement': true},
  ],
};

// Personnage par défaut, embed character_infused_items remplacé par [rows],
// ou retiré si [rows] est null : ancien cache, forme de ligne antérieure.
Map<String, dynamic> _withInfusedItems(List<Map<String, dynamic>>? rows) => {
  ..._characterRow()..remove('character_infused_items'),
  'character_infused_items': ?rows,
};

// CA calculée par GroupMemberRowMapper, onglet Membres, pour [character].
int? _memberAc(Map<String, dynamic> character) =>
    GroupMemberRowMapper.toGroupMember(
      {
        'id': 'row-1',
        'character_id': _characterId,
        'user_id': 'user-1',
        'role': 'owner',
        'is_game_master': false,
        'display_name': null,
        'characters': character,
      },
      raceNames: const {},
      classNames: const {_artificerClassKey: 'Artificier'},
    ).armorClass;
