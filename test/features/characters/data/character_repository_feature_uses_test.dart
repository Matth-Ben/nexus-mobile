// Nombre d'utilisations des aptitudes de classe et des traits raciaux, du
// serveur à la fiche et retour (ticket Nexus #444) : lecture, utilisation,
// repos, hors ligne puis resynchronisation. Règles de 2014.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/reference_data_cache.dart';
import 'package:personnages/features/character_sharing/domain/shared_character_mapper.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/data/pending_character_write_syncer.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';

import '../../../support/fake_character_sheet_server.dart';
import '../../../support/fake_connectivity_checker.dart';

/// Ce que chaque pouvoir donne du niveau 1 au niveau 20. `-` : pas encore
/// obtenu. `∞` : sans compteur. Deux lignes pour un même pouvoir : `1+2`.
const _expectedByLevel =
    <({String className, String power, int? subclassId}), String>{
      (className: 'Clerc', power: 'Conduit divin', subclassId: null):
          '- 1 1 1 1 2 2 2 2 2 2 2 2 2 2 2 2 3 3 3',
      (className: 'Druide', power: 'Forme sauvage', subclassId: null):
          '- 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 ∞',
      (className: 'Guerrier', power: 'Fougue guerrière', subclassId: null):
          '- 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2 2 2 2',
      (className: 'Guerrier', power: 'Inflexible', subclassId: null):
          '- - - - - - - - 1 1 1 1 2 2 2 2 3 3 3 3',
      (
        className: 'Guerrier',
        power: 'Récupération au combat',
        subclassId: null,
      ): '1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1',
      (
        className: 'Guerrier',
        power: 'Supériorité martiale',
        subclassId: battleMasterId,
      ): '- - 4 4 4 4 5 5 5 5 5 5 5 5 6 6 6 6 6 6',
      (className: 'Barbare', power: 'Rage', subclassId: null):
          '2 2 3 3 3 4 4 4 4 4 4 5 5 5 5 5 6 6 6 ∞',
      (className: 'Ensorceleur', power: 'Source de magie', subclassId: null):
          '- 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20',
      // Règle écrite, sans effet tant que la base n'a pas ce compteur (#445).
      (className: 'Magicien', power: 'Présage', subclassId: divinationId):
          '- 2 2 2 2 2 2 2 2 2 2 2 2 3 3 3 3 3 3 3',
    };

/// Noms en base des paliers, pour retrouver un pouvoir dédoublé.
const _tierNames = <String, Set<String>>{
  'Conduit divin': {'Conduit divin (2/repos)', 'Conduit divin (3/repos)'},
  'Forme sauvage': {'Forme sauvage améliorée'},
  'Fougue guerrière': {'Fougue (2)'},
  'Inflexible': {'Inflexible (1)', 'Inflexible (2)', 'Inflexible (3)'},
};

const _aasimarTraits = <Map<String, dynamic>>[
  {'name': 'Mains guérisseuses', 'description': 'Une fois par repos long.'},
  {'name': 'Révélation céleste', 'description': 'Une fois par repos long.'},
  {'name': 'Vision dans le noir', 'description': '18 m.'},
];

Map<String, dynamic> _traitUse(
  int id,
  String name, {
  required String edition,
  int raceId = 30,
  int? subraceId,
  int amount = 1,
  int? minLevel,
}) => {
  'id': id,
  'race_id': subraceId == null ? raceId : null,
  'subrace_id': subraceId,
  'edition': edition,
  'trait_name': name,
  'uses_per_rest': {'amount': amount, 'rest_type': 'repos_long'},
  'counter_kind': 'repos',
  'min_level': minLevel,
};

void main() {
  late AppDatabase db;
  late ReferenceDataCache cache;
  late PendingCharacterWriteQueue queue;
  late FakeConnectivityChecker connectivity;
  late FakeCharacterSheetServer server;
  late SupabaseCharacterRepository repository;
  late PendingCharacterWriteSyncer syncer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = ReferenceDataCache(db);
    queue = PendingCharacterWriteQueue(db);
    connectivity = FakeConnectivityChecker();
  });

  tearDown(() async {
    await connectivity.close();
    await db.close();
  });

  Future<void> open(FakeCharacterSheetServer sheet) async {
    server = sheet;
    final client = await server.buildClient();
    repository = SupabaseCharacterRepository(
      client,
      cache,
      queue,
      connectivity,
    );
    syncer = PendingCharacterWriteSyncer(client, queue, cache, repository);
  }

  /// Application relancée : il ne reste que la base drift.
  Future<void> restart() {
    cache = ReferenceDataCache(db);
    queue = PendingCharacterWriteQueue(db);
    return open(server);
  }

  Future<List<CharacterClassFeature>> features() async =>
      (await repository.fetchCharacterDetail(sheetCharacterId)).classFeatures;

  Future<CharacterClassFeature> feature(String name) async =>
      (await features()).singleWhere((feature) => feature.name == name);

  /// `restant/maximum` affiché.
  Future<String> counter(String name) async {
    final shown = await feature(name);
    return '${shown.usesRemaining ?? shown.usesMax}/${shown.usesMax}';
  }

  /// Une utilisation, comme l'écran : valeur absolue, depuis la fiche relue.
  Future<void> use(String name) async {
    final shown = await feature(name);
    await repository.useClassFeature(
      characterId: sheetCharacterId,
      classFeatureId: shown.id,
      usesRemaining: (shown.usesRemaining ?? shown.usesMax!) - 1,
    );
  }

  Future<void> rest(RestType type) => repository.applyRest(
    characterId: sheetCharacterId,
    type: type,
    className: server.classes.first.className,
  );

  void goOffline() {
    connectivity.connected = false;
    server.down = true;
  }

  Future<void> goOnlineAndSync() async {
    connectivity.connected = true;
    server.down = false;
    await syncer.sync();
  }

  void levelUp(int level, {int index = 0}) {
    final current = server.classes[index];
    server.classes = [
      for (final (position, entry) in server.classes.indexed)
        if (position == index)
          sheetClass(current.className, level, subclassId: current.subclassId)
        else
          entry,
    ];
  }

  group('valeur par niveau, de 1 à 20', () {
    for (final MapEntry(key: power, value: expected)
        in _expectedByLevel.entries) {
      for (final edition in ['2014', '2024']) {
        test('${power.className}, ${power.power} ($edition) : lecture et '
            'repos long', () async {
          final names = {power.power, ...?_tierNames[power.power]};
          final shown = <String>[];
          final afterRest = <String>[];
          for (var level = 1; level <= 20; level++) {
            await open(
              FakeCharacterSheetServer(
                edition: edition,
                portentCounter: true,
                classes: [
                  sheetClass(
                    power.className,
                    level,
                    subclassId: power.subclassId,
                  ),
                ],
              ),
            );
            String read(
              List<CharacterClassFeature> features,
              int? Function(CharacterClassFeature) value,
            ) {
              final found = features.where((f) => names.contains(f.name));
              if (found.isEmpty) return '-';
              return found.map((f) => value(f) ?? '∞').join('+');
            }

            shown.add(read(await features(), (f) => f.usesMax));
            await rest(RestType.long);
            afterRest.add(
              read(
                await features(),
                (f) => f.usesMax == null ? null : f.usesRemaining,
              ),
            );
          }
          expect(shown.join(' '), expected, reason: 'fiche');
          expect(afterRest.join(' '), expected, reason: 'après repos long');
        });
      }
    }

    test('Présage tel qu’en base, sans compteur : passive, et un repos long '
        'n’écrit rien', () async {
      await open(
        FakeCharacterSheetServer(
          classes: [sheetClass('Magicien', 14, subclassId: divinationId)],
        ),
      );
      final portent = await feature('Présage');
      expect((portent.isPassive, portent.isUnlimited), (true, false));
      await rest(RestType.long);
      expect(server.featureUses, isEmpty);
    });

    test('la vue partagée donne les mêmes compteurs que la fiche', () async {
      List<Object?> counters(List<CharacterClassFeature> features) => [
        for (final f in features)
          (f.id, f.name, f.level, f.usesRemaining, f.usesMax, f.isUnlimited),
      ];
      for (final className in sheetClassIds.keys) {
        final other = sheetClass(className == 'Clerc' ? 'Paladin' : 'Clerc', 6);
        for (var level = 1; level <= 20; level++) {
          await open(
            FakeCharacterSheetServer(
              classes: [sheetClass(className, level), other],
            ),
          );
          // Une utilisation restante partout, paliers masqués compris.
          server.featureUses.addAll({for (final f in sheetFeatures) f.id: 1});
          expect(
            counters(mapSharedCharacterJson(server.sharedSheet).classFeatures),
            unorderedEquals(counters(await features())),
            reason: '$className $level / ${other.className} 6',
          );
        }
      }
    });

    test('chaque pouvoir n’a qu’une ligne, sous son nom', () async {
      await open(
        FakeCharacterSheetServer(classes: [sheetClass('Guerrier', 17)]),
      );
      expect((await features()).map((feature) => feature.name), [
        'Fougue guerrière',
        'Inflexible',
        'Récupération au combat',
      ]);
    });

    test('les quatre « Arcanum mystique » restent séparés', () async {
      await open(
        FakeCharacterSheetServer(classes: [sheetClass('Occultiste', 17)]),
      );
      expect(
        {for (final f in await features()) f.name: f.usesMax},
        {
          for (var level = 6; level <= 9; level++)
            'Arcanum mystique (niveau $level)': 1,
        },
      );
    });
  });

  group('multiclassé : niveau dans la classe', () {
    test('Clerc 6 / Paladin 4 : deux Conduits divins, celui du Paladin reste '
        'une ligne simple', () async {
      await open(
        FakeCharacterSheetServer(
          classes: [
            sheetClass('Clerc', 6),
            sheetClass('Paladin', 4, subclassId: devotionId),
          ],
        ),
      );
      final conduits = (await features()).where(
        (feature) => feature.name.startsWith('Conduit divin'),
      );
      expect(
        {for (final conduit in conduits) conduit.id: conduit.usesMax},
        {111: 2, 141: null},
      );
      expect(conduits.map((conduit) => conduit.name).toSet(), {
        'Conduit divin',
      });
    });

    for (final (classes, name, expected) in [
      (
        [sheetClass('Clerc', 2), sheetClass('Paladin', 3)],
        'Conduit divin',
        '1/1',
      ),
      ([sheetClass('Barbare', 3), sheetClass('Guerrier', 9)], 'Rage', '3/3'),
      (
        [sheetClass('Guerrier', 15), sheetClass('Ensorceleur', 5)],
        'Source de magie',
        '5/5',
      ),
      (
        [
          sheetClass('Guerrier', 7),
          sheetClass('Magicien', 13, subclassId: divinationId),
        ],
        'Présage',
        '2/2',
      ),
      (
        [sheetClass('Druide', 4), sheetClass('Clerc', 6)],
        'Forme sauvage',
        '2/2',
      ),
      (
        [sheetClass('Druide', 4), sheetClass('Clerc', 6)],
        'Conduit divin',
        '2/2',
      ),
      ([sheetClass('Barbare', 19), sheetClass('Clerc', 1)], 'Rage', '6/6'),
    ]) {
      test('${classes.map((c) => '${c.className} ${c.level}').join(' / ')} : '
          '$name $expected, avant et après un repos long', () async {
        await open(
          FakeCharacterSheetServer(classes: classes, portentCounter: true),
        );
        expect(await counter(name), expected);
        await rest(RestType.long);
        expect(await counter(name), expected);
      });
    }
  });

  group('passage de niveau avec des utilisations dépensées', () {
    test('Clerc 5 à 0/1 : 1/2 au niveau 6, puis 0/2, puis 2/2 après un repos '
        'court', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Clerc', 5)]));
      await use('Conduit divin');
      expect(await counter('Conduit divin'), '0/1');

      levelUp(6);
      expect(await counter('Conduit divin'), '1/2');
      await use('Conduit divin');
      expect(await counter('Conduit divin'), '0/2');

      await rest(RestType.short);
      expect(await counter('Conduit divin'), '2/2');
      await use('Conduit divin');
      expect(await counter('Conduit divin'), '1/2');
    });

    test('Druide : la dépense du niveau 3 suit les deux paliers', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Druide', 3)]));
      await use('Forme sauvage');
      levelUp(4);
      expect(await counter('Forme sauvage'), '1/2');
      levelUp(8);
      expect(await counter('Forme sauvage'), '1/2');
      await use('Forme sauvage');
      expect(await counter('Forme sauvage'), '0/2');
      await rest(RestType.short);
      expect(await counter('Forme sauvage'), '2/2');
    });

    test('Guerrier : Inflexible ne revient qu’au repos long', () async {
      await open(
        FakeCharacterSheetServer(classes: [sheetClass('Guerrier', 12)]),
      );
      await use('Inflexible');
      levelUp(13);
      expect(await counter('Inflexible'), '1/2');
      await rest(RestType.short);
      expect(await counter('Inflexible'), '1/2');
      await rest(RestType.long);
      expect(await counter('Inflexible'), '2/2');
    });

    test('plusieurs niveaux d’un coup, puis hors ligne : dépenses gardées, '
        'chaque repos ne rend que les siennes', () async {
      await open(
        FakeCharacterSheetServer(classes: [sheetClass('Guerrier', 9)]),
      );
      await use('Fougue guerrière');
      await use('Inflexible');
      levelUp(17);
      expect(await counter('Fougue guerrière'), '1/2');
      goOffline();
      expect(await counter('Fougue guerrière'), '1/2');
      expect(await counter('Inflexible'), '2/3');

      await rest(RestType.short);
      await goOnlineAndSync();
      expect(await counter('Fougue guerrière'), '2/2');
      expect(await counter('Inflexible'), '2/3');
      await rest(RestType.long);
      expect(await counter('Inflexible'), '3/3');
    });

    test('dépenses des anciennes versions sur chaque palier : jamais plus que '
        'le maximum, jamais négatif, et le repos rend tout', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Clerc', 18)]));
      server.featureUses.addAll({110: 0, 111: 0, 112: 3});
      expect(await counter('Conduit divin'), '1/3');
      server.featureUses.addAll({110: 0, 111: 0, 112: -4});
      expect(await counter('Conduit divin'), '0/3');
      await rest(RestType.short);
      expect(server.featureUses, {110: 1, 111: 2, 112: 3});
      expect(await counter('Conduit divin'), '3/3');
    });

    test('Barbare, Ensorceleur : le total suit le niveau, le restant attend le '
        'repos long', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Barbare', 2)]));
      await rest(RestType.long);
      levelUp(3);
      expect(await counter('Rage'), '2/3');
      await rest(RestType.short);
      expect(await counter('Rage'), '2/3');
      await rest(RestType.long);
      expect(await counter('Rage'), '3/3');
    });
  });

  group('niveau 20 : sans compteur, rien à recharger', () {
    for (final (className, name) in [
      ('Barbare', 'Rage'),
      ('Druide', 'Forme sauvage'),
    ]) {
      test('$className : une vieille dépense est sans effet', () async {
        await open(
          FakeCharacterSheetServer(classes: [sheetClass(className, 19)]),
        );
        await use(name);
        levelUp(20);
        expect((await feature(name)).usesMax, isNull);
        server.writes.clear();
        await rest(RestType.long);
        expect(server.writes, isNot(contains('POST character_feature_uses')));
      });
    }
  });

  group('restant stocké supérieur au maximum', () {
    test(
      'borné à l’affichage, et l’utilisation suivante part du maximum',
      () async {
        await open(
          FakeCharacterSheetServer(classes: [sheetClass('Barbare', 3)]),
        );
        server.featureUses[101] = 6;
        expect(await counter('Rage'), '3/3');
        await use('Rage');
        expect(server.featureUses[101], 2);
      },
    );
  });

  group('hors ligne', () {
    test('la fiche en cache donne les mêmes valeurs', () async {
      await open(
        FakeCharacterSheetServer(
          classes: [sheetClass('Clerc', 6), sheetClass('Ensorceleur', 5)],
        ),
      );
      final online = [
        for (final f in await features()) (f.id, f.name, f.usesMax),
      ];
      goOffline();
      expect([
        for (final f in await features()) (f.id, f.name, f.usesMax),
      ], online);
      expect(await counter('Conduit divin'), '2/2');
      expect(await counter('Source de magie'), '5/5');
    });

    test('deux utilisations en file, puis synchronisées : deux dépensées, '
        'jamais quatre', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Clerc', 18)]));
      await features();
      goOffline();
      await use('Conduit divin');
      await use('Conduit divin');
      expect(await counter('Conduit divin'), '1/3');
      await goOnlineAndSync();
      expect(await counter('Conduit divin'), '1/3');
      expect(await queue.allForOwner(sheetOwnerId), isEmpty);
    });

    test('dépense en file avant le passage de palier : elle compte tout de '
        'suite, et une seule fois', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Clerc', 5)]));
      await features();
      goOffline();
      await use('Conduit divin');

      // Réseau revenu et niveau gagné, file pas encore vidée.
      connectivity.connected = true;
      server.down = false;
      levelUp(6);
      expect(await counter('Conduit divin'), '1/2');
      await use('Conduit divin');
      expect(await counter('Conduit divin'), '0/2');

      await syncer.sync();
      expect(await counter('Conduit divin'), '0/2');
      await rest(RestType.short);
      expect(await counter('Conduit divin'), '2/2');
    });

    test('application relancée : dépenses en file sur un palier masqué et sur '
        'le suivant toujours comptées, puis synchronisées', () async {
      await open(FakeCharacterSheetServer(classes: [sheetClass('Clerc', 5)]));
      await features();
      goOffline();
      await use('Conduit divin');
      await restart();
      expect(await counter('Conduit divin'), '0/1');

      // Fiche relue au niveau 6, puis réseau reperdu avant la synchronisation.
      connectivity.connected = true;
      server.down = false;
      levelUp(6);
      await features();
      goOffline();
      await restart();
      expect(await counter('Conduit divin'), '1/2');
      await use('Conduit divin');
      await restart();
      expect(await counter('Conduit divin'), '0/2');

      await goOnlineAndSync();
      expect(server.featureUses, {110: 0, 111: 0});
      expect(await counter('Conduit divin'), '0/2');
    });

    test('repos mis en file : appliqué au total du niveau', () async {
      await open(
        FakeCharacterSheetServer(classes: [sheetClass('Ensorceleur', 7)]),
      );
      await use('Source de magie');
      goOffline();
      await rest(RestType.long);
      await goOnlineAndSync();
      expect(await counter('Source de magie'), '7/7');
    });

    test(
      'utilisation en file : l’aptitude garde tous ses champs (D332)',
      () async {
        await open(
          FakeCharacterSheetServer(
            classes: [sheetClass('Guerrier', 7, subclassId: battleMasterId)],
          ),
        );
        await features();
        goOffline();
        await use('Supériorité martiale');
        final shown = await feature('Supériorité martiale');
        expect((shown.usesRemaining, shown.usesMax), (4, 5));
        expect(shown.choiceType, 'manoeuvre');
        expect(shown.counterKind, 'repos');
      },
    );
  });

  // Un repos coupé en route est mis en file puis rejoué en entier, et la
  // récupération des dés de vie n'est pas rejouable : une lecture placée après
  // elle peut les rendre deux fois.
  group('repos interrompu par le réseau', () {
    FakeCharacterSheetServer sheet(
      String className, {
      int? subclassId,
      bool aasimar = false,
    }) => FakeCharacterSheetServer(
      classes: [sheetClass(className, 6, subclassId: subclassId)],
      portentCounter: true,
      race: (id: 30, name: aasimar ? 'Aasimar' : 'Humain', traits2024: null),
      raceTraits: aasimar ? _aasimarTraits : const [],
      raceTraitUses: [
        if (aasimar) _traitUse(1, 'Mains guérisseuses', edition: '2024'),
      ],
    )..hitDiceSpent['cc-0'] = 5;

    Future<void> longRest() => repository.applyRest(
      characterId: sheetCharacterId,
      type: RestType.long,
      className: server.classes.first.className,
      hitDiceRecoveredByClassId: {
        '${sheetClassIds[server.classes.first.className]}': 2,
      },
    );

    for (final (className, subclassId) in [
      ('Barbare', null),
      ('Druide', null),
      ('Ensorceleur', null),
      ('Magicien', divinationId),
    ]) {
      test('$className, à la lecture des noms d’aptitudes : deux dés de vie '
          'rendus, pas quatre', () async {
        await open(sheet(className, subclassId: subclassId));
        server.cutAt = (request) =>
            request.url.queryParameters['entity_type'] == 'eq.class_feature';
        await longRest();
        expect(server.down, isTrue);
        await goOnlineAndSync();
        expect(await queue.allForOwner(sheetOwnerId), isEmpty);
        expect(server.hitDiceSpent['cc-0'], 3);
      });
    }

    for (final (className, aasimar) in [
      ('Barbare', false),
      ('Guerrier', true),
    ]) {
      test('$className${aasimar ? ' Aasimar 2014' : ''} : aucune lecture de '
          'plus que les autres après la première écriture', () async {
        Future<List<String>> readsOf(FakeCharacterSheetServer sheet) async {
          await open(sheet);
          await longRest();
          expect(server.hitDiceSpent['cc-0'], 3);
          return server.readsAfterFirstWrite;
        }

        expect(
          await readsOf(sheet(className, aasimar: aasimar)),
          await readsOf(sheet('Guerrier')),
        );
      });
    }
  });

  group('traits raciaux : édition du compteur', () {
    Future<Map<String, String>> counters() async {
      final detail = await repository.fetchCharacterDetail(sheetCharacterId);
      return {
        for (final CharacterRacialTrait trait in detail.racialTraits)
          if (!trait.isPassive)
            trait.name:
                '${trait.usesRemaining ?? trait.usesMax}/${trait.usesMax}',
      };
    }

    FakeCharacterSheetServer aasimar(
      String edition, {
      bool withSubrace = false,
    }) => FakeCharacterSheetServer(
      edition: edition,
      classes: [sheetClass('Clerc', 5)],
      race: (id: 30, name: 'Aasimar', traits2024: null),
      raceTraits: _aasimarTraits,
      subrace: withSubrace
          ? (id: 8, name: 'Protecteur', traits2024: null)
          : null,
      subraceTraits: const [
        {'name': 'Âme radieuse', 'description': ''},
      ],
      raceTraitUses: [
        _traitUse(1, 'Mains guérisseuses', edition: '2024'),
        _traitUse(2, 'Révélation céleste', edition: '2024', minLevel: 3),
      ],
    );

    for (final (edition, withSubrace) in [
      ('2014', false),
      ('2024', false),
      ('2014', true),
      ('2024', true),
    ]) {
      test(
        'Aasimar $edition${withSubrace ? ' avec sous-race' : ''}, sans texte '
        '2024 : compteurs affichés, rendus au repos long, pas au repos '
        'court',
        () async {
          await open(aasimar(edition, withSubrace: withSubrace));
          expect(await counters(), {
            'Mains guérisseuses': '1/1',
            'Révélation céleste': '1/1',
          });

          await repository.useRacialTrait(
            characterId: sheetCharacterId,
            raceTraitLimitedUseId: 1,
            usesRemaining: 0,
          );
          await rest(RestType.short);
          expect(await counters(), {
            'Mains guérisseuses': '0/1',
            'Révélation céleste': '1/1',
          });
          await rest(RestType.long);
          expect(server.traitUses, {1: 1, 2: 1});
          expect(await counters(), {
            'Mains guérisseuses': '1/1',
            'Révélation céleste': '1/1',
          });
        },
      );
    }

    test('sous-race sans texte 2024 : même règle', () async {
      await open(
        FakeCharacterSheetServer(
          classes: [sheetClass('Clerc', 5)],
          subrace: (id: 8, name: 'Protecteur', traits2024: null),
          subraceTraits: _aasimarTraits,
          raceTraitUses: [
            _traitUse(3, 'Mains guérisseuses', edition: '2024', subraceId: 8),
          ],
        ),
      );
      expect(await counters(), {'Mains guérisseuses': '1/1'});
      server.traitUses[3] = 0;
      await rest(RestType.long);
      expect(server.traitUses, {3: 1});
    });

    for (final (edition, expected) in [
      ('2014', {'Souffle': '1/1'}),
      ('2024', {'Souffle': '3/3', 'Vol': '1/1'}),
    ]) {
      test('race qui a un texte 2024 : un personnage $edition garde les seuls '
          'compteurs de son édition', () async {
        const souffle = {'name': 'Souffle', 'description': ''};
        const vol = {'name': 'Vol', 'description': ''};
        await open(
          FakeCharacterSheetServer(
            edition: edition,
            classes: [sheetClass('Clerc', 5)],
            race: (id: 30, name: 'Drakéide', traits2024: const [souffle, vol]),
            raceTraits: const [souffle, vol],
            raceTraitUses: [
              _traitUse(5, 'Souffle', edition: '2014'),
              _traitUse(6, 'Souffle', edition: '2024', amount: 3),
              _traitUse(7, 'Vol', edition: '2024'),
            ],
          ),
        );
        expect(await counters(), expected);
        await rest(RestType.long);
        expect(server.traitUses, edition == '2014' ? {5: 1} : {6: 3, 7: 1});
      });
    }

    test('compteur présent dans les deux éditions, sans texte 2024 : celui du '
        'personnage, une seule fois', () async {
      await open(
        aasimar('2014')
          ..raceTraitUses.insert(
            0,
            _traitUse(9, 'Mains guérisseuses', edition: '2014', amount: 2),
          ),
      );
      expect(await counters(), {
        'Mains guérisseuses': '2/2',
        'Révélation céleste': '1/1',
      });
      await rest(RestType.long);
      expect(server.traitUses, {9: 2, 2: 1});
    });
  });
}
