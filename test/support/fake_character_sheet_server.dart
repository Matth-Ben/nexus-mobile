import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const sheetCharacterId = 'char-1';
const sheetOwnerId = 'owner-1';

/// Identifiants réels de `classes` (voir `CharacterClass`).
const sheetClassIds = <String, int>{
  'Barbare': 1,
  'Clerc': 3,
  'Druide': 4,
  'Guerrier': 5,
  'Paladin': 7,
  'Occultiste': 10,
  'Magicien': 11,
  'Ensorceleur': 12,
};

/// Identifiants réels des sous-classes ci-dessous.
const battleMasterId = 48;
const divinationId = 56;
const devotionId = 83;

typedef SheetFeature = ({
  int id,
  String? className,
  int? subclassId,
  int level,
  String name,
  int? amount,
  String? restType,
  String? choiceType,
  String activation,
});

SheetFeature _feature(
  int id,
  String name,
  int level, {
  String? className,
  int? subclassId,
  int? amount,
  String? rest,
  String? choiceType,
  String activation = 'passive',
}) => (
  id: id,
  className: className,
  subclassId: subclassId,
  level: level,
  name: name,
  amount: amount,
  restType: rest,
  choiceType: choiceType,
  activation: activation,
);

const portentId = 160;

/// Aptitudes à compteur recopiées des migrations DeepCore
/// (`20260825090700`, `20260910100000`, `20260910130000`, activations de
/// `20261222110000`), plus quelques lignes sans compteur au nom proche.
/// Identifiants inventés.
///
/// « Présage » n'a pas de compteur en base : `20260905000000` a créé sa ligne
/// sans, et `20260910130000`, qui le prévoyait, la saute (ticket Nexus #445).
final sheetFeatures = <SheetFeature>[
  _feature(
    101,
    'Rage',
    1,
    className: 'Barbare',
    amount: 2,
    rest: 'repos_long',
    activation: 'action_bonus',
  ),
  _feature(
    110,
    'Conduit divin',
    2,
    className: 'Clerc',
    amount: 1,
    rest: 'repos_court',
  ),
  _feature(
    111,
    'Conduit divin (2/repos)',
    6,
    className: 'Clerc',
    amount: 2,
    rest: 'repos_court',
  ),
  _feature(
    112,
    'Conduit divin (3/repos)',
    18,
    className: 'Clerc',
    amount: 3,
    rest: 'repos_court',
  ),
  _feature(
    120,
    'Forme sauvage',
    2,
    className: 'Druide',
    amount: 2,
    rest: 'repos_court',
  ),
  _feature(
    121,
    'Forme sauvage améliorée',
    4,
    className: 'Druide',
    amount: 2,
    rest: 'repos_court',
  ),
  _feature(
    122,
    'Forme sauvage améliorée',
    8,
    className: 'Druide',
    amount: 2,
    rest: 'repos_court',
  ),
  _feature(123, 'Archidruide', 20, className: 'Druide'),
  _feature(
    130,
    'Récupération au combat',
    1,
    className: 'Guerrier',
    amount: 1,
    rest: 'repos_court',
    activation: 'action_bonus',
  ),
  _feature(
    131,
    'Fougue guerrière',
    2,
    className: 'Guerrier',
    amount: 1,
    rest: 'repos_court',
    activation: 'action_bonus',
  ),
  _feature(
    132,
    'Fougue (2)',
    17,
    className: 'Guerrier',
    amount: 2,
    rest: 'repos_court',
  ),
  _feature(
    133,
    'Inflexible (1)',
    9,
    className: 'Guerrier',
    amount: 1,
    rest: 'repos_long',
  ),
  _feature(
    134,
    'Inflexible (2)',
    13,
    className: 'Guerrier',
    amount: 2,
    rest: 'repos_long',
  ),
  _feature(
    135,
    'Inflexible (3)',
    17,
    className: 'Guerrier',
    amount: 3,
    rest: 'repos_long',
  ),
  _feature(
    136,
    'Supériorité martiale',
    3,
    subclassId: battleMasterId,
    amount: 4,
    rest: 'repos_court',
    choiceType: 'manoeuvre',
  ),
  _feature(
    140,
    'Sens divin',
    1,
    className: 'Paladin',
    amount: 1,
    rest: 'repos_long',
  ),
  _feature(141, 'Conduit divin', 3, subclassId: devotionId),
  for (final (index, level) in [11, 13, 15, 17].indexed)
    _feature(
      150 + index,
      'Arcanum mystique (niveau ${6 + index})',
      level,
      className: 'Occultiste',
      amount: 1,
      rest: 'repos_long',
    ),
  _feature(portentId, 'Présage', 2, subclassId: divinationId),
  _feature(161, 'Présage supérieur', 14, subclassId: divinationId),
  _feature(
    170,
    'Source de magie',
    2,
    className: 'Ensorceleur',
    amount: 2,
    rest: 'repos_long',
  ),
];

typedef SheetClass = ({String className, int level, int? subclassId});

SheetClass sheetClass(String className, int level, {int? subclassId}) =>
    (className: className, level: level, subclassId: subclassId);

/// Ligne `races` ou `subraces`.
typedef SheetRace = ({int id, String name, List<Object>? traits2024});

/// Serveur PostgREST en mémoire pour une fiche complète : lit les filtres
/// `eq`/`in`, ne rend que les colonnes demandées par `select`, fusionne les
/// `upsert` sur `on_conflict` et rend à la relecture ce qui a été écrit. Une
/// écriture vers une table inconnue est journalisée.
class FakeCharacterSheetServer {
  FakeCharacterSheetServer({
    required this.classes,
    this.edition = '2014',
    this.race = (id: 1, name: 'Humain', traits2024: null),
    this.subrace,
    this.raceTraits = const [],
    this.subraceTraits = const [],
    this.raceTraitUses = const [],
    this.portentCounter = false,
  });

  List<SheetClass> classes;
  String edition;
  SheetRace race;
  SheetRace? subrace;
  List<Map<String, dynamic>> raceTraits;
  List<Map<String, dynamic>> subraceTraits;

  /// Lignes `race_trait_limited_uses`.
  List<Map<String, dynamic>> raceTraitUses;

  /// « Présage » avec le compteur que la base n'a pas encore (voir
  /// [sheetFeatures]).
  final bool portentCounter;

  /// `character_feature_uses` : `{class_feature_id: uses_remaining}`.
  final featureUses = <int, int>{};

  /// `character_race_trait_uses` : `{race_trait_limited_use_id: restant}`.
  final traitUses = <int, int>{};

  /// `character_classes.hit_dice_spent`, par identifiant de ligne (`cc-0`).
  final hitDiceSpent = <String, int>{};

  /// Écritures reçues, `'<MÉTHODE> <table>'`.
  final writes = <String>[];

  /// Lectures reçues après la première de [writes], par table.
  final readsAfterFirstWrite = <String>[];

  /// Le réseau tombe ([down]) à la première requête que ce test accepte.
  bool Function(http.Request request)? cutAt;

  /// Réseau coupé : toute requête échoue avant d'atteindre le serveur.
  bool down = false;

  Map<String, dynamic> get _characterRow => {
    'id': sheetCharacterId,
    'owner_id': sheetOwnerId,
    'name': 'Essai',
    'edition': edition,
    'current_hp': 10,
    'max_hp': 30,
    'temporary_hp': 0,
    'race_id': race.id,
    'subrace_id': subrace?.id,
    'character_classes': _classRows,
    'character_ability_scores': const <Object>[],
    'character_feature_uses': [
      for (final entry in featureUses.entries)
        {'class_feature_id': entry.key, 'uses_remaining': entry.value},
    ],
    'character_race_trait_uses': [
      for (final entry in traitUses.entries)
        {'race_trait_limited_use_id': entry.key, 'uses_remaining': entry.value},
    ],
  };

  List<Map<String, dynamic>> get _classRows => [
    for (final (index, entry) in classes.indexed)
      {
        'id': 'cc-$index',
        'character_id': sheetCharacterId,
        'class_id': sheetClassIds[entry.className],
        'subclass_id': entry.subclassId,
        'level': entry.level,
        'is_primary': index == 0,
        'hit_dice_spent': hitDiceSpent['cc-$index'] ?? 0,
        'classes': const {
          'saving_throw_proficiencies': <String>[],
          'hit_die': 8,
        },
      },
  ];

  /// Réponse de `build_character_sheet_json` (`20261225090000`), réduite aux
  /// classes et à leurs aptitudes : celles des sous-classes n'y sont jamais.
  Map<String, dynamic> get sharedSheet => {
    'character': const {'id': sheetCharacterId, 'name': 'Essai'},
    'classes': [
      for (final entry in classes)
        {
          'class_id': sheetClassIds[entry.className],
          'class_name': entry.className,
          'level': entry.level,
        },
    ],
    'class_features': [
      for (final feature in sheetFeatures)
        if (classes.any(
          (entry) =>
              entry.className == feature.className &&
              entry.level >= feature.level,
        ))
          {
            'id': feature.id,
            'name': feature.name,
            'level': feature.level,
            'uses_max': feature.amount,
            'rest_type': feature.restType,
            'description': null,
            'uses_remaining': feature.amount == null
                ? null
                : featureUses[feature.id],
          },
    ],
  };

  List<Map<String, dynamic>> _rowsOf(String table) => switch (table) {
    'characters' => [_characterRow],
    'character_classes' => _classRows,
    'class_features' => [
      for (final feature in sheetFeatures)
        {
          'id': feature.id,
          'class_id': sheetClassIds[feature.className],
          'subclass_id': feature.subclassId,
          'level': feature.level,
          'uses_per_rest': feature.id == portentId && portentCounter
              ? const {'amount': 2, 'rest_type': 'repos_long'}
              : feature.restType == null
              ? null
              : {'amount': feature.amount, 'rest_type': feature.restType},
          'choice_type': feature.choiceType,
          'edition': null,
          'innate_spell_id': null,
          'activation': feature.activation,
          'reaction_trigger': null,
          'range': null,
          'counter_kind': 'repos',
        },
    ],
    'translations' => [
      for (final entry in sheetClassIds.entries)
        _translation('class', entry.value, entry.key),
      for (final feature in sheetFeatures)
        _translation('class_feature', feature.id, feature.name),
      _translation('race', race.id, race.name),
      if (subrace case final subrace?)
        _translation('subrace', subrace.id, subrace.name),
    ],
    'races' => [
      {
        'id': race.id,
        'speed': 30,
        'traits': raceTraits,
        'traits_2024': race.traits2024,
      },
    ],
    'subraces' => [
      if (subrace case final subrace?)
        {
          'id': subrace.id,
          'traits': subraceTraits,
          'traits_2024': subrace.traits2024,
        },
    ],
    'race_trait_limited_uses' => [
      for (final row in raceTraitUses)
        {
          ...row,
          'races': row['race_id'] == null ? null : _rowsOf('races').single,
          'subraces': row['subrace_id'] == null
              ? null
              : _rowsOf('subraces').single,
        },
    ],
    _ => const [],
  };

  static Map<String, dynamic> _translation(String type, int id, String name) =>
      {
        'entity_type': type,
        'field_name': 'name',
        'locale': 'fr',
        'entity_id': '$id',
        'value': name,
      };

  static bool _matches(Map<String, dynamic> row, String column, String filter) {
    // Une colonne que la fixture ne porte pas n'est pas filtrée.
    if (!row.containsKey(column)) return true;
    final value = '${row[column]}';
    if (filter.startsWith('eq.')) return value == filter.substring(3);
    if (filter.startsWith('in.(')) {
      return filter
          .substring(4, filter.length - 1)
          .split(',')
          .map((item) => item.replaceAll('"', ''))
          .contains(value);
    }
    return true;
  }

  /// Ce que demande [select] dans [value], ligne ou lignes d'une jointure : une
  /// colonne oubliée par le dépôt, jointures comprises, manque à la réponse.
  static Object? _project(Object? value, String select) {
    if (value is List) return [for (final row in value) _project(row, select)];
    if (value is! Map<String, dynamic>) return value;
    final fields = _fieldsOf(select);
    return {
      for (final MapEntry(:key, value: field) in value.entries)
        if (fields.containsKey(key) || fields.containsKey('*'))
          key: switch (fields[key]) {
            final nested? => _project(field, nested),
            null => field,
          },
    };
  }

  /// Champs d'un `select` PostgREST, avec le `select` de chaque jointure.
  static Map<String, String?> _fieldsOf(String select) {
    final fields = <String, String?>{};
    var depth = 0;
    var start = 0;
    for (var i = 0; i <= select.length; i++) {
      final char = i < select.length ? select[i] : ',';
      if (char == '(') depth++;
      if (char == ')') depth--;
      if (char != ',' || depth > 0) continue;
      final field = select.substring(start, i).trim();
      start = i + 1;
      final open = field.indexOf('(');
      // `alias:relation!indice(...)` : seul l'alias ou la relation sert de clé.
      final name = (open < 0 ? field : field.substring(0, open))
          .split(':')
          .first
          .split('!')
          .first;
      fields[name.trim()] = open < 0
          ? null
          : field.substring(open + 1, field.length - 1);
    }
    return fields;
  }

  Future<http.Response> handle(http.Request request) async {
    if (cutAt?.call(request) ?? false) {
      cutAt = null;
      down = true;
      // Seule erreur que `postgrest` remonte tout de suite : il rejoue sinon
      // une lecture perdue pendant 7 s, `retryEnabled: false` étant ignoré par
      // `SupabaseClient.from`.
      throw http.RequestAbortedException(request.url);
    }
    if (down) throw const SocketException('Réseau coupé (faux serveur).');
    final table = request.url.pathSegments.last;
    if (request.method == 'GET') {
      if (writes.isNotEmpty) readsAfterFirstWrite.add(table);
      const reserved = {'select', 'order', 'limit', 'offset'};
      final select = request.url.queryParameters['select'] ?? '*';
      final rows = [
        for (final row in _rowsOf(table))
          if (request.url.queryParameters.entries.every(
            (filter) =>
                reserved.contains(filter.key) ||
                _matches(row, filter.key, filter.value),
          ))
            _project(row, select),
      ];
      return _json(request, rows);
    }

    writes.add('${request.method} $table');
    final body = request.body.isEmpty ? null : jsonDecode(request.body);
    if (table == 'character_classes') {
      final id = request.url.queryParameters['id']!.substring('eq.'.length);
      hitDiceSpent[id] = (body as Map)['hit_dice_spent'] as int;
    }
    final (target, key) = switch (table) {
      'character_feature_uses' => (featureUses, 'class_feature_id'),
      'character_race_trait_uses' => (traitUses, 'race_trait_limited_use_id'),
      _ => (null, ''),
    };
    if (target != null) {
      for (final row in body is List ? body : [body]) {
        target[(row as Map)[key] as int] = row['uses_remaining'] as int;
      }
    }
    return _json(request, const <Object>[]);
  }

  static http.Response _json(http.Request request, Object body) =>
      http.Response(
        jsonEncode(body),
        200,
        request: request,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  /// Client Supabase branché sur ce serveur, session de [sheetOwnerId]
  /// restaurée en mémoire.
  Future<SupabaseClient> buildClient() async {
    final client = SupabaseClient(
      'https://fake.supabase.test',
      'fake-anon-key',
      httpClient: MockClient(handle),
      postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    await client.auth.recoverSession(
      jsonEncode({
        'access_token': 'fake-access-token',
        'token_type': 'bearer',
        'user': {'id': sheetOwnerId},
      }),
    );
    return client;
  }
}
