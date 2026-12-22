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
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/spell_slot_progression.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// `SupabaseCharacterRepository.applyRest` — recalcul des emplacements de
/// sorts (`character_spell_slots`) et de la magie de pacte
/// (`character_pact_slots`) au repos, personnage multiclassé inclus.
///
/// Non-régression du défaut "repos long multiclassé" : avant correctif,
/// `_resetSpellSlots` calculait les totaux depuis la seule classe primaire
/// (`SpellSlotProgression.slotsForLevel(className, niveau de la classe
/// primaire)`) — un Guerrier 5 / Magicien 3 ne récupérait donc jamais ses
/// emplacements au repos long, et un Clerc 3 / Magicien 2 voyait ses totaux
/// multiclasses écrasés à la baisse.
///
/// Même double `SupabaseClient`/`MockClient` que
/// `character_repository_test.dart` (voir sa documentation de classe pour le
/// rationale de la session factice), enrichi d'un journal des requêtes
/// d'écriture : ces tests vérifient ce qui est *envoyé* à PostgREST (aucune
/// base réelle), le comportement en base réelle relevant de
/// `test_integration/rest_repository_multiclass_integration_test.dart`.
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

  // Identifiants de classe arbitraires (seul le nom traduit compte pour
  // `SpellSlotProgression`).
  const classNamesById = <int, String>{
    1: 'Guerrier',
    2: 'Magicien',
    3: 'Clerc',
    4: 'Paladin',
    5: 'Occultiste',
    6: 'Rôdeur',
    7: 'Barde',
    8: 'Druide',
    9: 'Ensorceleur',
  };
  int idOf(String className) => classNamesById.entries
      .singleWhere((entry) => entry.value == className)
      .key;

  /// Applique un repos sur un personnage dont les classes sont [classes]
  /// (la première est la classe primaire, sauf [hasPrimary] à `false` :
  /// aucune ligne `is_primary`) et retourne le journal des requêtes émises.
  ///
  /// [untranslatedClassNames] : classes sans ligne `translations` (nom non
  /// résolu côté dépôt). [failOn] : requêtes auxquelles le double répond par
  /// une erreur 500. [journal] : journal fourni par l'appelant, pour le
  /// consulter même quand `applyRest` lève.
  ///
  /// [subclassIdByClassName]/[classFeatureRows] : sous-classe déjà choisie
  /// pour une classe de [classes] (`character_classes.subclass_id`) et
  /// lignes `class_features` brutes (classe de base ET/OU sous-classe) —
  /// voir le groupe "réinitialisation character_feature_uses" ci-dessous,
  /// seul endroit qui les utilise.
  Future<List<_Recorded>> applyRest({
    required List<({String className, int level})> classes,
    RestType type = RestType.long,
    List<Map<String, dynamic>> existingSlotRows = const [],
    String? classNameArgument,
    Set<String> untranslatedClassNames = const {},
    bool hasPrimary = true,
    bool Function(String method, String table)? failOn,
    List<_Recorded>? journal,
    // `hit_dice_spent` initial de chaque ligne `character_classes`, par
    // NOM de classe (converti en `class_id` ci-dessous) — `0` par défaut,
    // comme avant l'ajout de ce paramètre.
    Map<String, int> initialHitDiceSpentByClassName = const {},
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
    Map<String, int> subclassIdByClassName = const {},
    List<Map<String, dynamic>> classFeatureRows = const [],
  }) async {
    final recorded = journal ?? <_Recorded>[];
    final client = await _buildSignedInFakeSupabaseClient(
      ownerId: ownerId,
      recorded: recorded,
      failOn: failOn,
      tableRows: {
        'characters': [
          {'id': characterId, 'max_hp': 30, 'current_hp': 12},
        ],
        'character_classes': [
          for (var i = 0; i < classes.length; i++)
            {
              'id': 'cc-$i',
              'class_id': idOf(classes[i].className),
              'subclass_id': subclassIdByClassName[classes[i].className],
              'level': classes[i].level,
              'is_primary': hasPrimary && i == 0,
              'hit_dice_spent':
                  initialHitDiceSpentByClassName[classes[i].className] ?? 0,
            },
        ],
        'translations': [
          for (final entry in classNamesById.entries)
            if (!untranslatedClassNames.contains(entry.value))
              {'entity_id': entry.key.toString(), 'value': entry.value},
        ],
        'character_spell_slots': existingSlotRows,
        'class_features': classFeatureRows,
      },
    );
    final repository = SupabaseCharacterRepository(
      client,
      cache,
      pendingWrites,
      _OnlineConnectivityChecker(),
    );

    await repository.applyRest(
      characterId: characterId,
      type: type,
      // Même résolution que l'appelant réel
      // (`character_detail_screen.dart::_applyRest`) : le nom de la classe
      // primaire.
      className: classNameArgument ?? classes.first.className,
      hitDiceSpentByClassId: hitDiceSpentByClassId,
      appliedGain: appliedGain,
      hitDiceRecoveredByClassId: hitDiceRecoveredByClassId,
    );
    return recorded;
  }

  /// `hitDiceSpentByClassId`/`hitDiceRecoveredByClassId` à une seule entrée,
  /// clé = `idOf(className)` (même convention que `HitDicePool.classId` —
  /// `character_classes.class_id`, converti en chaîne) — pratique pour les
  /// scénarios mono-classe de ce fichier (non-régression), qui n'ont besoin
  /// de viser qu'une seule classe.
  Map<String, int> hitDiceByClassName(String className, int count) => {
    idOf(className).toString(): count,
  };

  /// `{niveau d'emplacement: (total, utilisés)}` réellement upserté dans
  /// `character_spell_slots`, `null` si aucun upsert n'a été émis.
  Map<int, ({int total, int used})>? upsertedSlots(List<_Recorded> recorded) {
    final upserts = recorded
        .where((r) => r.table == 'character_spell_slots' && r.method == 'POST')
        .toList();
    if (upserts.isEmpty) return null;
    expect(
      upserts,
      hasLength(1),
      reason: 'un seul upsert character_spell_slots par repos',
    );
    final rows = (upserts.single.body as List<dynamic>)
        .cast<Map<String, dynamic>>();
    for (final row in rows) {
      expect(row['character_id'], characterId);
    }
    return {
      for (final row in rows)
        (row['slot_level'] as num).toInt(): (
          total: (row['slots_total'] as num).toInt(),
          used: (row['slots_used'] as num).toInt(),
        ),
    };
  }

  List<_Recorded> slotWrites(List<_Recorded> recorded) => recorded
      .where((r) => r.table == 'character_spell_slots' && r.method != 'GET')
      .toList();

  List<_Recorded> pactWrites(List<_Recorded> recorded) => recorded
      .where((r) => r.table == 'character_pact_slots' && r.method != 'GET')
      .toList();

  // D35 du registre de dette technique : `applyRest` relit `current_hp`/
  // `max_hp` depuis le serveur pour y appliquer un delta — avant cette
  // lecture, la méthode doit d'abord forcer la synchronisation de la file
  // hors ligne PV/XP (`PendingCharacterWriteQueue`/`PendingCharacterWriteSyncer`,
  // voir `SupabaseCharacterRepository._blockIfPendingHpOrXpWrites`) et
  // bloquer l'opération si une entrée pour ce personnage y résiste encore.
  group('applyRest — D35 : synchronisation de la file PV/XP avant le repos', () {
    test('cas nominal, aucune entrée en file : comportement inchangé (aucune '
        'tentative de synchronisation superflue, le repos continue '
        'normalement)', () async {
      expect(
        await pendingWrites.forCharacter(
          ownerId: ownerId,
          characterId: characterId,
        ),
        isEmpty,
        reason: 'précondition du scénario nominal',
      );

      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
    });

    test('entrée hp en file synchronisée avec succès avant le repos : la file '
        'est vidée, puis le repos continue normalement', () async {
      await pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.hp,
        targetId: '',
        payload: {'currentHp': 9, 'temporaryHp': 0},
      );

      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(
        await pendingWrites.forCharacter(
          ownerId: ownerId,
          characterId: characterId,
        ),
        isEmpty,
        reason:
            'la synchronisation forcée en tout début de applyRest doit '
            'avoir vidé la file avant que le repos ne continue',
      );
      expect(
        recorded
            .where((r) => r.method == 'PATCH' && r.table == 'characters')
            .first
            .body,
        {'current_hp': 9, 'temporary_hp': 0},
        reason:
            "le premier PATCH 'characters' du journal doit être celui de "
            'la synchronisation (colonnes PV de la file), avant toute '
            'écriture propre à applyRest',
      );
      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
    });

    test(
      'entrée hp en file dont la synchronisation échoue (refus transitoire) '
      ': bloque le repos avec une CharacterFailure explicite, sans rien lire '
      'ni écrire d\'autre — l\'entrée reste en file pour le prochain essai',
      () async {
        await pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.hp,
          targetId: '',
          payload: {'currentHp': 9, 'temporaryHp': 0},
        );
        final journal = <_Recorded>[];

        await expectLater(
          applyRest(
            classes: [(className: 'Magicien', level: 5)],
            journal: journal,
            failOn: (method, table) =>
                method == 'PATCH' && table == 'characters',
          ),
          throwsA(
            isA<CharacterFailure>().having(
              (failure) => failure.message,
              'message',
              contains('en attente de synchronisation'),
            ),
          ),
        );

        expect(
          await pendingWrites.forCharacter(
            ownerId: ownerId,
            characterId: characterId,
          ),
          isNotEmpty,
          reason:
              'la synchronisation a échoué (refus transitoire) : l\'entrée '
              'doit rester en file pour un prochain essai, jamais être '
              'abandonnée ni laissée de côté silencieusement',
        );
        expect(
          journal.where((r) => r.method != 'GET'),
          hasLength(1),
          reason:
              'seule la tentative de synchronisation (PATCH characters '
              'refusé) doit apparaître : applyRest ne doit rien lire ni '
              'écrire de propre à lui-même une fois le blocage détecté '
              '(ni vérification d\'appartenance, ni lecture des classes)',
        );
      },
    );

    test('repos court avec diceSpent == 0 (aucun dé de vie dépensé) : le '
        'blocage ne s\'applique PAS, même avec une entrée hp en file dont la '
        'synchronisation échoue — ce chemin ne relit ni n\'écrit jamais '
        'current_hp/max_hp, il n\'y a donc jamais de valeur périmée à '
        'craindre (correctif qa-testeur : avant lui, ce repos aurait été '
        'bloqué à tort)', () async {
      await pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.hp,
        targetId: '',
        payload: {'currentHp': 9, 'temporaryHp': 0},
      );
      final journal = <_Recorded>[];

      final recorded = await applyRest(
        type: RestType.short,
        classes: [(className: 'Magicien', level: 5)],
        journal: journal,
        // La synchronisation de la file, si elle était tentée, échouerait
        // ici — la preuve que ce repos réussit quand même est la preuve
        // qu'elle n'a jamais été tentée.
        failOn: (method, table) => method == 'PATCH' && table == 'characters',
      );

      expect(
        recorded.where((r) => r.table == 'characters' && r.method != 'GET'),
        isEmpty,
        reason:
            'un repos court sans dé de vie dépensé ne touche jamais '
            '`characters` (ni synchronisation forcée, ni écriture propre)',
      );
      expect(
        await pendingWrites.forCharacter(
          ownerId: ownerId,
          characterId: characterId,
        ),
        isNotEmpty,
        reason:
            'l\'entrée en file n\'a pas été synchronisée (jamais tentée), '
            'elle reste donc en attente — mais elle n\'a pas empêché ce '
            'repos de réussir',
      );
    });

    test('repos court avec diceSpent > 0 ET appliedGain > 0 : le blocage '
        's\'applique bien, comme un repos long — cette branche relit/écrit '
        'current_hp plus bas', () async {
      await pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.hp,
        targetId: '',
        payload: {'currentHp': 9, 'temporaryHp': 0},
      );

      await expectLater(
        applyRest(
          type: RestType.short,
          hitDiceSpentByClassId: hitDiceByClassName('Magicien', 1),
          appliedGain: 4,
          classes: [(className: 'Magicien', level: 5)],
          failOn: (method, table) => method == 'PATCH' && table == 'characters',
        ),
        throwsA(
          isA<CharacterFailure>().having(
            (failure) => failure.message,
            'message',
            contains('en attente de synchronisation'),
          ),
        ),
      );
    });

    test('repos court avec diceSpent > 0 MAIS appliedGain == 0 (PV déjà au '
        'maximum) : le blocage ne s\'applique PAS, même avec une entrée hp en '
        'file dont la synchronisation échoue — ce chemin écrit hit_dice_spent '
        'mais ne relit ni n\'écrit jamais current_hp/max_hp (correctif '
        'code-reviewer : avant lui, ce repos aurait été bloqué à tort, comme '
        'pour diceSpent == 0)', () async {
      await pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.hp,
        targetId: '',
        payload: {'currentHp': 9, 'temporaryHp': 0},
      );
      final journal = <_Recorded>[];

      final recorded = await applyRest(
        type: RestType.short,
        hitDiceSpentByClassId: hitDiceByClassName('Magicien', 1),
        appliedGain: 0,
        classes: [(className: 'Magicien', level: 5)],
        journal: journal,
        // La synchronisation de la file, si elle était tentée,
        // échouerait ici — la preuve que ce repos réussit quand même est
        // la preuve qu'elle n'a jamais été tentée.
        failOn: (method, table) => method == 'PATCH' && table == 'characters',
      );

      expect(
        recorded.where((r) => r.table == 'characters' && r.method != 'GET'),
        isEmpty,
        reason:
            'un repos court avec diceSpent > 0 mais appliedGain == 0 ne '
            'touche jamais `characters` (ni synchronisation forcée, ni '
            'écriture propre), seulement `character_classes.hit_dice_spent`',
      );
      expect(
        await pendingWrites.forCharacter(
          ownerId: ownerId,
          characterId: characterId,
        ),
        isNotEmpty,
        reason:
            'l\'entrée en file n\'a pas été synchronisée (jamais tentée), '
            'elle reste donc en attente — mais elle n\'a pas empêché ce '
            'repos de réussir',
      );
    });

    test('entrée hp abandonnée (D34, refus non rejouable au-delà du seuil) : '
        'jamais prise en compte par le blocage — le repos (long, qui relit '
        'toujours current_hp/max_hp) réussit normalement, comme si la file '
        'était vide', () async {
      await pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.hp,
        targetId: '',
        payload: {'currentHp': 9, 'temporaryHp': 0},
      );
      final write = (await pendingWrites.forCharacter(
        ownerId: ownerId,
        characterId: characterId,
      )).single;
      for (
        var i = 0;
        i < PendingCharacterWriteQueue.abandonAfterConsecutiveFailures;
        i++
      ) {
        await pendingWrites.recordNonRetryableFailure(
          write: write,
          reason: 'Raison de test',
        );
      }
      expect(
        await pendingWrites.forCharacter(
          ownerId: ownerId,
          characterId: characterId,
        ),
        isEmpty,
        reason: 'précondition : entrée bien abandonnée (exclue par D34)',
      );

      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
    });
  });

  group('applyRest(long) — emplacements de sorts classiques', () {
    test('classe unique lanceuse (Magicien 5) : totaux de sa propre table, '
        'utilisés remis à 0 (non-régression)', () async {
      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
      expect(slotWrites(recorded), hasLength(1));
    });

    test('classe unique demi-lanceuse (Rôdeur 5) : table des demi-lanceurs, '
        'pas le calcul combiné (non-régression)', () async {
      final recorded = await applyRest(
        classes: [(className: 'Rôdeur', level: 5)],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 2, used: 0),
      });
    });

    test('classe unique non lanceuse (Guerrier 5) : aucune écriture sur '
        'character_spell_slots, aucune erreur', () async {
      final recorded = await applyRest(
        classes: [(className: 'Guerrier', level: 5)],
      );

      expect(slotWrites(recorded), isEmpty);
      expect(pactWrites(recorded), isEmpty);
    });

    test(
      'multiclassé, primaire non lanceuse et secondaire lanceuse '
      '(Guerrier 5 / Magicien 3) : emplacements du Magicien 3 restaurés',
      () async {
        final recorded = await applyRest(
          classes: [
            (className: 'Guerrier', level: 5),
            (className: 'Magicien', level: 3),
          ],
        );

        expect(upsertedSlots(recorded), {
          1: (total: 4, used: 0),
          2: (total: 2, used: 0),
        });
      },
    );

    test('multiclassé, deux lanceuses complètes (Clerc 3 / Magicien 2) : '
        'niveau de lanceur combiné 5', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Clerc', level: 3),
          (className: 'Magicien', level: 2),
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
    });

    test('multiclassé avec un demi-lanceur primaire (Paladin 4 / Magicien 3) '
        ': niveau de lanceur combiné 3 + 4 ~/ 2 = 5', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Paladin', level: 4),
          (className: 'Magicien', level: 3),
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
    });

    test('multiclassé, demi-lanceur secondaire seul lanceur (Guerrier 3 / '
        'Rôdeur 5) : table propre du Rôdeur', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 3),
          (className: 'Rôdeur', level: 5),
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 2, used: 0),
      });
    });

    test('lignes existantes hors calcul (Magicien 3, ligne de niveau 3 '
        'orpheline et total stocké supérieur au niveau 2) : la ligne '
        'orpheline garde son total mais ses utilisés repassent à 0, jamais '
        'supprimée ; les niveaux calculés sont réécrits', () async {
      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 3)],
        existingSlotRows: [
          {'slot_level': 1, 'slots_total': 4, 'slots_used': 2},
          {'slot_level': 2, 'slots_total': 5, 'slots_used': 3},
          {'slot_level': 3, 'slots_total': 2, 'slots_used': 1},
          {'slot_level': 4, 'slots_total': 1, 'slots_used': 0},
        ],
      );

      // Niveaux calculés (Magicien 3 = [4, 2]) : recalcul complet, comme
      // avant ce correctif — le total stocké 5 au niveau 2 est ramené à 2.
      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 2, used: 0),
      });

      // Niveau 3 (hors calcul, 1 utilisé) : seul `slots_used` est remis à 0.
      // Niveau 4 (hors calcul, déjà 0 utilisé) : aucune écriture.
      final updates = recorded
          .where(
            (r) => r.table == 'character_spell_slots' && r.method == 'PATCH',
          )
          .toList();
      expect(updates, hasLength(1));
      expect(updates.single.body, {'slots_used': 0});
      expect(updates.single.query['character_id'], 'eq.$characterId');
      expect(updates.single.query['slot_level'], 'in.(3)');

      expect(
        recorded.where(
          (r) => r.table == 'character_spell_slots' && r.method == 'DELETE',
        ),
        isEmpty,
      );
    });

    test('classe unique non lanceuse avec une ligne orpheline consommée '
        '(Guerrier 5, ligne de niveau 1 à 2/2) : utilisés remis à 0, total '
        'conservé, aucun upsert', () async {
      final recorded = await applyRest(
        classes: [(className: 'Guerrier', level: 5)],
        existingSlotRows: [
          {'slot_level': 1, 'slots_total': 2, 'slots_used': 2},
        ],
      );

      expect(upsertedSlots(recorded), isNull);
      final writes = slotWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.method, 'PATCH');
      expect(writes.single.body, {'slots_used': 0});
      expect(writes.single.query['slot_level'], 'in.(1)');
    });
  });

  group('applyRest(long) — classe unique, non-régression exhaustive', () {
    // Oracle = formule du code d'origine (avant correctif "repos long
    // multiclassé") : `SpellSlotProgression.slotsForLevel(classe primaire,
    // niveau de la classe primaire)`, un seul upsert, aucune autre écriture.
    const singleCasterClasses = [
      'Barde',
      'Clerc',
      'Druide',
      'Ensorceleur',
      'Magicien',
      'Paladin',
      'Rôdeur',
    ];
    for (final className in singleCasterClasses) {
      for (final level in const [1, 2, 3, 5, 9, 11, 17, 20]) {
        test('$className $level : mêmes écritures que le calcul d\'origine '
            '(slotsForLevel de la classe primaire)', () async {
          final recorded = await applyRest(
            classes: [(className: className, level: level)],
          );

          final legacyTotals = SpellSlotProgression.slotsForLevel(
            className,
            level,
          );
          final expected = {
            for (var i = 0; i < legacyTotals.length; i++)
              if (legacyTotals[i] > 0) i + 1: (total: legacyTotals[i], used: 0),
          };
          expect(upsertedSlots(recorded), expected.isEmpty ? isNull : expected);
          final writes = slotWrites(recorded);
          expect(writes, hasLength(expected.isEmpty ? 0 : 1));
          for (final write in writes) {
            expect(write.method, 'POST');
            expect(write.query['on_conflict'], 'character_id,slot_level');
          }
          expect(pactWrites(recorded), isEmpty);
        });
      }
    }

    test('valeurs littérales de contrôle (indépendantes de la table codée) : '
        'Paladin 1 sans emplacement, Paladin 2, Barde 20', () async {
      final paladin1 = await applyRest(
        classes: [(className: 'Paladin', level: 1)],
      );
      expect(slotWrites(paladin1), isEmpty);

      final paladin2 = await applyRest(
        classes: [(className: 'Paladin', level: 2)],
      );
      expect(upsertedSlots(paladin2), {1: (total: 2, used: 0)});

      final barde20 = await applyRest(
        classes: [(className: 'Barde', level: 20)],
      );
      expect(upsertedSlots(barde20), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 3, used: 0),
        4: (total: 3, used: 0),
        5: (total: 3, used: 0),
        6: (total: 2, used: 0),
        7: (total: 2, used: 0),
        8: (total: 1, used: 0),
        9: (total: 1, used: 0),
      });
    });

    test(
      'la lecture des lignes existantes est filtrée sur le personnage',
      () async {
        final recorded = await applyRest(
          classes: [(className: 'Magicien', level: 5)],
        );

        final reads = recorded
            .where(
              (r) => r.table == 'character_spell_slots' && r.method == 'GET',
            )
            .toList();
        expect(reads, hasLength(1));
        expect(reads.single.query['character_id'], 'eq.$characterId');
      },
    );
  });

  group('applyRest(long) — cas limites du multiclassage', () {
    test('trois classes lanceuses (Clerc 3 / Magicien 2 / Paladin 4) : niveau '
        'de lanceur combiné 3 + 2 + 4 ~/ 2 = 7', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Clerc', level: 3),
          (className: 'Magicien', level: 2),
          (className: 'Paladin', level: 4),
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 3, used: 0),
        4: (total: 1, used: 0),
      });
    });

    test('trois classes dont une seule lanceuse en dernière position '
        '(Guerrier 2 / Occultiste 2 / Magicien 3) : table propre du Magicien, '
        'pacte restauré à part', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 2),
          (className: 'Occultiste', level: 2),
          (className: 'Magicien', level: 3),
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 2, used: 0),
      });
      expect(pactWrites(recorded).single.body, {
        'character_id': characterId,
        'slot_level': 1,
        'slots_total': 2,
        'slots_used': 0,
      });
    });

    test('aucune ligne is_primary (Magicien 5 non primaire) : emplacements '
        'tout de même recalculés, la classe étant nommée depuis translations '
        '(avant correctif : aucune écriture)', () async {
      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
        hasPrimary: false,
        classNameArgument: '',
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
    });

    test('personnage sans aucune classe : repos appliqué sans erreur, aucune '
        'requête sur translations, character_spell_slots ni '
        'character_pact_slots', () async {
      final recorded = await applyRest(
        classes: const [],
        classNameArgument: '',
      );

      expect(
        recorded.where(
          (r) =>
              r.table == 'translations' ||
              r.table == 'character_spell_slots' ||
              r.table == 'character_pact_slots',
        ),
        isEmpty,
      );
      // Le repos lui-même aboutit : PV restaurés.
      final hpWrites = recorded
          .where((r) => r.table == 'characters' && r.method == 'PATCH')
          .toList();
      expect(hpWrites, hasLength(1));
      expect((hpWrites.single.body! as Map<String, dynamic>)['current_hp'], 30);
    });
  });

  group('applyRest(long) — classe secondaire dont la traduction manque '
      '(caractérisation du repli "chaîne vide = non lanceuse")', () {
    test('Guerrier 5 / Magicien 3 non traduit, lignes existantes : aucun '
        'recalcul, mais aucune perte — totaux conservés, utilisés remis à '
        '0, aucune suppression', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        untranslatedClassNames: {'Magicien'},
        existingSlotRows: [
          {'slot_level': 1, 'slots_total': 4, 'slots_used': 3},
          {'slot_level': 2, 'slots_total': 2, 'slots_used': 2},
        ],
      );

      expect(upsertedSlots(recorded), isNull);
      final writes = slotWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.method, 'PATCH');
      expect(writes.single.body, {'slots_used': 0});
      expect(writes.single.query['slot_level'], 'in.(1,2)');
    });

    test('Guerrier 5 / Magicien 3 non traduit, aucune ligne existante : '
        'aucune écriture (les emplacements ne sont pas créés), aucune '
        'erreur', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        untranslatedClassNames: {'Magicien'},
      );

      expect(slotWrites(recorded), isEmpty);
    });

    // Limite connue, pas une exigence : si ce test casse parce que le total
    // du niveau 2 reste à 3, c'est une amélioration ; mettre à jour
    // l'attente. Piste : quand un nom de classe manque, ne pas upserter les
    // totaux et seulement remettre les utilisés à 0.
    test('LIMITE CONNUE — Clerc 3 / Magicien 2 non traduit : repli sur le '
        'Clerc 3 seul — le total du niveau 2 est ramené de 3 à 2, la ligne '
        'de niveau 3 garde son total et n\'est jamais supprimée', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Clerc', level: 3),
          (className: 'Magicien', level: 2),
        ],
        untranslatedClassNames: {'Magicien'},
        existingSlotRows: [
          {'slot_level': 1, 'slots_total': 4, 'slots_used': 4},
          {'slot_level': 2, 'slots_total': 3, 'slots_used': 1},
          {'slot_level': 3, 'slots_total': 2, 'slots_used': 2},
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 2, used: 0),
      });
      final patches = slotWrites(recorded)
          .where((r) => r.method == 'PATCH')
          .toList();
      expect(patches, hasLength(1));
      expect(patches.single.body, {'slots_used': 0});
      expect(patches.single.query['slot_level'], 'in.(3)');
      expect(slotWrites(recorded).where((r) => r.method == 'DELETE'), isEmpty);
    });
  });

  group('applyRest(long) — échecs d\'écriture sur character_spell_slots', () {
    test('échec de l\'upsert : CharacterFailure, et plus aucune écriture '
        'ensuite (PV non restaurés)', () async {
      final journal = <_Recorded>[];
      await expectLater(
        applyRest(
          classes: [(className: 'Magicien', level: 3)],
          failOn: (method, table) =>
              method == 'POST' && table == 'character_spell_slots',
          journal: journal,
        ),
        throwsA(isA<CharacterFailure>()),
      );

      final writes = journal.where((r) => r.method != 'GET').toList();
      expect(writes, hasLength(1));
      expect(writes.single.table, 'character_spell_slots');
      expect(writes.single.method, 'POST');
    });

    test('échec du PATCH des lignes hors calcul après un upsert réussi : '
        'CharacterFailure alors que les niveaux calculés sont déjà écrits, '
        'et plus aucune écriture ensuite (état partiel, rejouable)', () async {
      final journal = <_Recorded>[];
      await expectLater(
        applyRest(
          classes: [(className: 'Magicien', level: 3)],
          existingSlotRows: [
            {'slot_level': 3, 'slots_total': 2, 'slots_used': 1},
          ],
          failOn: (method, table) =>
              method == 'PATCH' && table == 'character_spell_slots',
          journal: journal,
        ),
        throwsA(isA<CharacterFailure>()),
      );

      final writes = journal.where((r) => r.method != 'GET').toList();
      expect(writes.map((r) => '${r.method} ${r.table}'), [
        'POST character_spell_slots',
        'PATCH character_spell_slots',
      ]);
    });
  });

  group('applyRest — magie de pacte et multiclassage', () {
    test('repos long, Occultiste 3 (primaire) / Magicien 2 : emplacements '
        'classiques = Magicien 2 seul (le pacte n\'entre pas dans le niveau '
        'combiné), pacte restauré séparément', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Occultiste', level: 3),
          (className: 'Magicien', level: 2),
        ],
      );

      expect(upsertedSlots(recorded), {1: (total: 3, used: 0)});
      final pact = pactWrites(recorded);
      expect(pact, hasLength(1));
      expect(pact.single.body, {
        'character_id': characterId,
        'slot_level': 2,
        'slots_total': 2,
        'slots_used': 0,
      });
    });

    test('repos long, Magicien 5 (primaire) / Occultiste 2 : emplacements '
        'classiques = Magicien 5 seul, pacte de niveau 1 x2', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Magicien', level: 5),
          (className: 'Occultiste', level: 2),
        ],
      );

      expect(upsertedSlots(recorded), {
        1: (total: 4, used: 0),
        2: (total: 3, used: 0),
        3: (total: 2, used: 0),
      });
      expect(pactWrites(recorded).single.body, {
        'character_id': characterId,
        'slot_level': 1,
        'slots_total': 2,
        'slots_used': 0,
      });
    });

    test('repos long, Occultiste seul : aucune écriture sur '
        'character_spell_slots, pacte restauré', () async {
      final recorded = await applyRest(
        classes: [(className: 'Occultiste', level: 5)],
      );

      expect(slotWrites(recorded), isEmpty);
      expect(pactWrites(recorded).single.body, {
        'character_id': characterId,
        'slot_level': 3,
        'slots_total': 2,
        'slots_used': 0,
      });
    });
  });

  // Sorts innés de niveau >= 1 (D08) : lancés sans emplacement, une fois par
  // repos long — `character_spells.innate_uses_spent` remis à 0 au repos
  // long uniquement.
  group('applyRest — compteur des sorts innés (innate_uses_spent)', () {
    List<_Recorded> innateWrites(List<_Recorded> recorded) => recorded
        .where((r) => r.table == 'character_spells' && r.method != 'GET')
        .toList();

    List<String> writeSequence(List<_Recorded> recorded) => [
      for (final r in recorded)
        if (r.method != 'GET') '${r.method} ${r.table}',
    ];

    /// Même scénario que `applyRest`, mais avec des dés de vie déjà
    /// dépensés : la récupération des dés de vie a donc lieu. [recovered]
    /// (2 par défaut — Magicien niveau 5, 3 dés dépensés : `max(1, 5 ~/ 2) =
    /// 2`, même calcul que `HitDiceRecoveryCalculator.recoveredCount`) est
    /// déjà entièrement calculé côté appelant depuis le correctif
    /// multiclassé du 10/10/2026 (voir `hitDiceRecoveredByClassId` sur
    /// `CharacterRepository.applyRest`) : cette méthode ne fait plus le
    /// calcul elle-même, contrairement à l'ancienne écriture RELATIVE
    /// qu'elle remplace — ce test vérifie donc qu'elle écrit fidèlement le
    /// nombre transmis, pas qu'elle le recalcule.
    Future<List<_Recorded>> longRestWithSpentHitDice({
      bool Function(String method, String table)? failOn,
      List<_Recorded>? journal,
      int recovered = 2,
    }) async {
      final recorded = journal ?? <_Recorded>[];
      final client = await _buildSignedInFakeSupabaseClient(
        ownerId: ownerId,
        recorded: recorded,
        failOn: failOn,
        tableRows: {
          'characters': [
            {'id': characterId, 'max_hp': 30, 'current_hp': 12},
          ],
          'character_classes': [
            {
              'id': 'cc-0',
              'class_id': idOf('Magicien'),
              'level': 5,
              'is_primary': true,
              'hit_dice_spent': 3,
            },
          ],
          'translations': [
            {'entity_id': idOf('Magicien').toString(), 'value': 'Magicien'},
          ],
        },
      );
      await SupabaseCharacterRepository(
        client,
        cache,
        pendingWrites,
        _OnlineConnectivityChecker(),
      ).applyRest(
        characterId: characterId,
        type: RestType.long,
        className: 'Magicien',
        hitDiceRecoveredByClassId: {idOf('Magicien').toString(): recovered},
      );
      return recorded;
    }

    test('repos long : remet à 0 les seules lignes dépensées du '
        'personnage', () async {
      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
      );

      final writes = innateWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.method, 'PATCH');
      expect(writes.single.body, {'innate_uses_spent': 0});
      expect(writes.single.query['character_id'], 'eq.$characterId');
      expect(writes.single.query['innate_uses_spent'], 'gt.0');
      // Aucun filtre sur le sort : tous les sorts innés du personnage.
      expect(writes.single.query.containsKey('spell_id'), isFalse);
    });

    // Retour QA : la récupération des dés de vie est relative
    // (`hit_dice_spent - max(1, level ~/ 2)`), donc non rejouable. La remise
    // à zéro des sorts innés (idempotente) doit passer AVANT elle.
    test('repos long : la remise à 0 est écrite après les emplacements de '
        'sorts et AVANT la récupération des dés de vie et les PV', () async {
      final recorded = await longRestWithSpentHitDice();

      expect(writeSequence(recorded).take(4), [
        'POST character_spell_slots',
        'PATCH character_spells',
        'PATCH character_classes',
        'PATCH characters',
      ]);
      final hitDice = recorded.firstWhere(
        (r) => r.method == 'PATCH' && r.table == 'character_classes',
      );
      // Magicien 5, 3 dés dépensés : max(1, 5 ~/ 2) = 2 récupérés.
      expect(hitDice.body, {'hit_dice_spent': 1});
    });

    test('échec de la remise à 0 : CharacterFailure, et seule une écriture '
        'rejouable (emplacements de sorts) a eu lieu — ni dés de vie, ni PV : '
        'un nouvel essai ne fait rien récupérer deux fois', () async {
      final journal = <_Recorded>[];
      await expectLater(
        longRestWithSpentHitDice(
          failOn: (method, table) =>
              method == 'PATCH' && table == 'character_spells',
          journal: journal,
        ),
        throwsA(isA<CharacterFailure>()),
      );

      expect(writeSequence(journal), [
        'POST character_spell_slots',
        'PATCH character_spells',
      ]);
    });

    test('repos long, personnage sans aucune classe (sort inné racial seul) '
        ': compteur tout de même remis à 0', () async {
      final recorded = await applyRest(
        classes: const [],
        classNameArgument: '',
      );

      expect(innateWrites(recorded), hasLength(1));
      expect(innateWrites(recorded).single.body, {'innate_uses_spent': 0});
    });

    test('repos long, classe non lanceuse (Guerrier 5) : compteur remis à '
        '0', () async {
      final recorded = await applyRest(
        classes: [(className: 'Guerrier', level: 5)],
      );

      expect(innateWrites(recorded), hasLength(1));
    });

    test('repos court : aucune requête sur character_spells', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(recorded.where((r) => r.table == 'character_spells'), isEmpty);
    });

    test('repos court d\'un Occultiste (pacte restauré) : compteur des sorts '
        'innés intact', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [(className: 'Occultiste', level: 3)],
      );

      expect(pactWrites(recorded), hasLength(1));
      expect(recorded.where((r) => r.table == 'character_spells'), isEmpty);
    });
  });

  group('applyRest(short)', () {
    test('multiclassé lanceur (Guerrier 5 / Magicien 3) : aucune requête sur '
        'character_spell_slots, ni lecture ni écriture', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        existingSlotRows: [
          {'slot_level': 1, 'slots_total': 4, 'slots_used': 3},
        ],
      );

      expect(
        recorded.where((r) => r.table == 'character_spell_slots'),
        isEmpty,
      );
      expect(pactWrites(recorded), isEmpty);
    });

    test('Occultiste 3 / Magicien 2 : pacte restauré, emplacements classiques '
        'intacts', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [
          (className: 'Occultiste', level: 3),
          (className: 'Magicien', level: 2),
        ],
      );

      expect(
        recorded.where((r) => r.table == 'character_spell_slots'),
        isEmpty,
      );
      expect(pactWrites(recorded).single.body, {
        'character_id': characterId,
        'slot_level': 2,
        'slots_total': 2,
        'slots_used': 0,
      });
    });
  });

  // Correctif D (dette technique) du 10/10/2026 : avant lui, `applyRest`
  // ne lisait/écrivait QUE `character_classes.hit_dice_spent` de la classe
  // PRIMAIRE — un personnage multiclassé ne pouvait ni dépenser ni
  // récupérer les dés de vie de ses classes secondaires, et la formule de
  // récupération au repos long portait sur le niveau de la seule classe
  // primaire plutôt que le niveau total (RAW 5e). Ce groupe couvre le
  // suivi par classe désormais utilisé par `hitDiceSpentByClassId`/
  // `hitDiceRecoveredByClassId` (déjà entièrement calculés côté appelant,
  // voir `domain/hit_dice_recovery_calculator.dart` — ces tests vérifient
  // seulement que le dépôt écrit fidèlement ce qu'on lui transmet, pas le
  // calcul RAW lui-même, couvert par les tests `domain/`).
  group('applyRest — dés de vie multiclassés', () {
    // La ligne `id` de chaque classe dans la fixture de [applyRest] est
    // `'cc-<index>'` (voir sa construction plus haut) : 'cc-0' est toujours
    // la première classe de la liste passée à [applyRest], 'cc-1' la
    // deuxième, etc. — utilisé ci-dessous pour attribuer chaque PATCH
    // `character_classes` à la bonne classe.
    List<_Recorded> hitDiceWrites(List<_Recorded> recorded) => recorded
        .where((r) => r.table == 'character_classes' && r.method == 'PATCH')
        .toList();

    test('repos court, multiclassé (Guerrier 5 / Magicien 3) : le joueur '
        'dépense un dé de CHAQUE classe, les deux lignes sont écrites '
        'indépendamment', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        hitDiceSpentByClassId: {
          idOf('Guerrier').toString(): 1,
          idOf('Magicien').toString(): 2,
        },
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(2));
      // 'cc-0' = Guerrier (premier de la liste), 'cc-1' = Magicien.
      final guerrierWrite = writes.singleWhere(
        (w) => w.query['id'] == 'eq.cc-0',
      );
      final magicienWrite = writes.singleWhere(
        (w) => w.query['id'] == 'eq.cc-1',
      );
      expect(guerrierWrite.body, {'hit_dice_spent': 1});
      expect(magicienWrite.body, {'hit_dice_spent': 2});
    });

    test('repos court, multiclassé : ne dépenser que la classe secondaire '
        '(la primaire n\'est jamais touchée si le joueur ne la choisit '
        'pas)', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        hitDiceSpentByClassId: {idOf('Magicien').toString(): 1},
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.query['id'], 'eq.cc-1');
      expect(writes.single.body, {'hit_dice_spent': 1});
    });

    test('repos court, multiclassé : la dépense d\'une classe est plafonnée '
        'à SON PROPRE niveau, indépendamment de l\'autre classe', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [
          (className: 'Guerrier', level: 2),
          (className: 'Magicien', level: 5),
        ],
        initialHitDiceSpentByClassName: {'Guerrier': 1},
        // Tente de dépenser 5 dés de Guerrier (il n'a que 2 au total, déjà
        // 1 dépensé) : plafonné à 2, jamais 6.
        hitDiceSpentByClassId: {idOf('Guerrier').toString(): 5},
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.body, {'hit_dice_spent': 2});
    });

    test('repos long, multiclassé (Guerrier 5 / Magicien 3, niveau total 8) '
        ': récupère les dés des DEUX classes quand le joueur les a '
        'choisis', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        initialHitDiceSpentByClassName: {'Guerrier': 2, 'Magicien': 1},
        hitDiceRecoveredByClassId: {
          idOf('Guerrier').toString(): 2,
          idOf('Magicien').toString(): 1,
        },
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(2));
      final guerrierWrite = writes.singleWhere(
        (w) => w.query['id'] == 'eq.cc-0',
      );
      final magicienWrite = writes.singleWhere(
        (w) => w.query['id'] == 'eq.cc-1',
      );
      expect(guerrierWrite.body, {'hit_dice_spent': 0});
      expect(magicienWrite.body, {'hit_dice_spent': 0});
    });

    test('repos long, multiclassé : récupération partielle choisie par le '
        'joueur sur une seule des deux classes (l\'autre reste inchangée, '
        'aucune écriture émise pour elle)', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        initialHitDiceSpentByClassName: {'Guerrier': 2, 'Magicien': 1},
        hitDiceRecoveredByClassId: {idOf('Guerrier').toString(): 1},
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.query['id'], 'eq.cc-0');
      expect(writes.single.body, {'hit_dice_spent': 1});
    });

    test('repos long, multiclassé : la récupération d\'une classe ne '
        'descend jamais sous 0, même si le nombre transmis dépasse son '
        'propre dépensé', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        initialHitDiceSpentByClassName: {'Guerrier': 1},
        hitDiceRecoveredByClassId: {idOf('Guerrier').toString(): 4},
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.body, {'hit_dice_spent': 0});
    });

    test('repos long, multiclassé, aucune entrée dans '
        'hitDiceRecoveredByClassId : aucune écriture sur character_classes '
        '(même si des dés sont dépensés) — la répartition reste entièrement '
        'au choix de l\'appelant', () async {
      final recorded = await applyRest(
        classes: [
          (className: 'Guerrier', level: 5),
          (className: 'Magicien', level: 3),
        ],
        initialHitDiceSpentByClassName: {'Guerrier': 2, 'Magicien': 1},
      );

      expect(hitDiceWrites(recorded), isEmpty);
    });

    test('une clé de hitDiceSpentByClassId qui ne correspond à aucune '
        'classe du personnage est ignorée (défensif), les classes '
        'existantes restent correctement écrites', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [(className: 'Magicien', level: 5)],
        hitDiceSpentByClassId: {idOf('Magicien').toString(): 1, '999999': 3},
      );

      final writes = hitDiceWrites(recorded);
      expect(writes, hasLength(1));
      expect(writes.single.body, {'hit_dice_spent': 1});
    });
  });

  group('applyRest — réinitialisation character_feature_uses, classes ET '
      'sous-classes déjà choisies (bug architectural corrigé, voir '
      'ClassFeatureRowMapper.filterAttained)', () {
    /// Lignes réellement upsertées dans `character_feature_uses` (`POST`,
    /// upsert PostgREST) — `[]` si aucune (payload vide, aucune requête
    /// émise, voir `SupabaseCharacterRepository._resetFeatureUses`).
    List<Map<String, dynamic>> featureUsesUpserts(List<_Recorded> recorded) {
      final upserts = recorded
          .where(
            (r) => r.table == 'character_feature_uses' && r.method == 'POST',
          )
          .toList();
      if (upserts.isEmpty) return const [];
      expect(
        upserts,
        hasLength(1),
        reason: 'un seul upsert character_feature_uses par repos',
      );
      return (upserts.single.body as List<dynamic>)
          .cast<Map<String, dynamic>>();
    }

    test('repos long : réinitialise aussi une aptitude de SOUS-classe déjà '
        'atteinte par le niveau de sa classe — avant ce correctif, '
        '_resetFeatureUses ne requêtait class_features que par class_id, '
        'jamais par subclass_id : cette aptitude ne se rechargeait donc '
        'jamais au repos une fois affichée (et donc utilisable) sur la '
        'carte "APTITUDES DE CLASSE"', () async {
      const subclassId = 99;
      final recorded = await applyRest(
        classes: [(className: 'Rôdeur', level: 6)],
        subclassIdByClassName: {'Rôdeur': subclassId},
        classFeatureRows: [
          {
            'id': 10,
            'class_id': idOf('Rôdeur'),
            'subclass_id': null,
            'level': 1,
            'uses_per_rest': {'amount': 4, 'rest_type': 'repos_long'},
          },
          {
            'id': 20,
            'class_id': null,
            'subclass_id': subclassId,
            'level': 3,
            'uses_per_rest': {'amount': 2, 'rest_type': 'repos_long'},
          },
        ],
      );

      final upserts = featureUsesUpserts(recorded);
      expect(
        upserts.map((row) => row['class_feature_id']).toSet(),
        {10, 20},
        reason:
            "l'aptitude de sous-classe (id 20, niveau 3 atteint par une "
            'classe niveau 6) doit être réinitialisée au même titre que '
            "l'aptitude de classe de base (id 10)",
      );
      final subclassRow = upserts.firstWhere(
        (row) => row['class_feature_id'] == 20,
      );
      expect(subclassRow['uses_remaining'], 2);
    });

    test('une aptitude de sous-classe pas encore atteinte (niveau de la '
        'classe insuffisant) n\'est pas réinitialisée', () async {
      const subclassId = 99;
      final recorded = await applyRest(
        classes: [(className: 'Rôdeur', level: 2)],
        subclassIdByClassName: {'Rôdeur': subclassId},
        classFeatureRows: [
          {
            'id': 20,
            'class_id': null,
            'subclass_id': subclassId,
            'level': 3,
            'uses_per_rest': {'amount': 2, 'rest_type': 'repos_long'},
          },
        ],
      );

      expect(featureUsesUpserts(recorded), isEmpty);
    });

    test('repos court : ne réinitialise une aptitude de sous-classe que si '
        'son rest_type vaut repos_court, même règle que pour une aptitude '
        'de classe de base', () async {
      const subclassId = 99;
      final recorded = await applyRest(
        type: RestType.short,
        classes: [(className: 'Rôdeur', level: 6)],
        subclassIdByClassName: {'Rôdeur': subclassId},
        classFeatureRows: [
          {
            'id': 20,
            'class_id': null,
            'subclass_id': subclassId,
            'level': 3,
            'uses_per_rest': {'amount': 2, 'rest_type': 'repos_long'},
          },
          {
            'id': 21,
            'class_id': null,
            'subclass_id': subclassId,
            'level': 3,
            'uses_per_rest': {'amount': 1, 'rest_type': 'repos_court'},
          },
        ],
      );

      final upserts = featureUsesUpserts(recorded);
      expect(upserts.map((row) => row['class_feature_id']), [21]);
    });

    test('aucune sous-classe choisie : comportement strictement inchangé '
        '(seule la classe de base est réinitialisée)', () async {
      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
        classFeatureRows: [
          {
            'id': 10,
            'class_id': idOf('Magicien'),
            'subclass_id': null,
            'level': 1,
            'uses_per_rest': {'amount': 3, 'rest_type': 'repos_long'},
          },
        ],
      );

      final upserts = featureUsesUpserts(recorded);
      expect(upserts.map((row) => row['class_feature_id']), [10]);
    });
  });

  group('applyRest — ne touche JAMAIS character_magical_tinkering_properties '
      '("Bricolage magique", ticket #374) : plafond de concurrence pur, '
      'sans aucune recharge par repos — test négatif explicite côté Flutter, '
      'symétrique du test pgTAP négatif côté DeepCore', () {
    test('repos long', () async {
      final recorded = await applyRest(
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(
        recorded.where(
          (r) => r.table == 'character_magical_tinkering_properties',
        ),
        isEmpty,
        reason:
            'un repos long ne doit émettre aucune requête (lecture ou '
            'écriture) vers cette table — le plafond est dérivé du '
            'modificateur d\'Intelligence courant, jamais rechargé',
      );
    });

    test('repos court', () async {
      final recorded = await applyRest(
        type: RestType.short,
        classes: [(className: 'Magicien', level: 5)],
      );

      expect(
        recorded.where(
          (r) => r.table == 'character_magical_tinkering_properties',
        ),
        isEmpty,
        reason: 'même garantie qu\'un repos long, voir le test ci-dessus',
      );
    });
  });
}

/// Une requête PostgREST observée par le double de test.
class _Recorded {
  _Recorded({
    required this.method,
    required this.table,
    required this.query,
    required this.body,
  });

  final String method;
  final String table;
  final Map<String, String> query;

  /// Corps JSON décodé, `null` pour une requête sans corps.
  final Object? body;

  @override
  String toString() => '$method $table $query $body';
}

class _OnlineConnectivityChecker implements ConnectivityChecker {
  @override
  Future<bool> hasConnection() async => true;

  @override
  Stream<bool> get onConnectivityRestored => const Stream.empty();

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

/// Même principe que `_buildSignedInFakeSupabaseClient` de
/// `character_repository_test.dart` (routage par nom de table, session
/// factice sans réseau), avec en plus le journal [recorded] de chaque
/// requête. Une requête `maybeSingle()` reçoit le premier élément de
/// [tableRows] sous forme d'objet (en-tête `Accept` PostgREST dédié).
Future<SupabaseClient> _buildSignedInFakeSupabaseClient({
  required String ownerId,
  required List<_Recorded> recorded,
  Map<String, List<Map<String, dynamic>>> tableRows = const {},
  bool Function(String method, String table)? failOn,
}) async {
  Future<http.Response> handler(http.Request request) async {
    final table = request.url.pathSegments.last;
    recorded.add(
      _Recorded(
        method: request.method,
        table: table,
        query: request.url.queryParameters,
        body: request.body.isEmpty ? null : jsonDecode(request.body),
      ),
    );
    if (failOn != null && failOn(request.method, table)) {
      return http.Response(
        jsonEncode({'message': 'erreur simulée', 'code': 'XX000'}),
        500,
        request: request,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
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
