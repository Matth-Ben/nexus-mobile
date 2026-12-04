// Déclencheur des sorts de réaction (ticket Project #7,
// `docs/spec-declencheur-reaction.md`) : lecture de `spells.reaction_trigger`
// par le mapper des sorts du propriétaire (cache hors ligne compris : un
// payload ancien n'a pas cette colonne) et par celui de la vue partagée
// (`get_shared_character`, qui n'expose pas encore cette colonne — repli
// `null`). Même patron que `character_spell_row_mapper_ritual_test.dart`.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/character_sharing/domain/shared_character_mapper.dart';
import 'package:personnages/features/characters/data/character_spell_row_mapper.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';

CharacterSpellEntry _map(Map<String, dynamic> row) =>
    CharacterSpellRowMapper.toCharacterSpellEntries(
      [
        {'id': 1, ...row},
      ],
      names: const {'1': 'Bouclier'},
      descriptions: const {},
      statuses: const {1: SpellStatus.known},
      classes: const [],
    ).single;

void main() {
  group('CharacterSpellRowMapper — reaction_trigger', () {
    test('colonne présente et non vide : reportée telle quelle', () {
      final entry = _map({
        'reaction_trigger': 'que vous prenez quand vous êtes touché par une '
            'attaque',
      });
      expect(
        entry.reactionTrigger,
        'que vous prenez quand vous êtes touché par une attaque',
      );
    });

    test('colonne absente (ligne ancienne / cache hors ligne) : null, sans '
        'crash', () {
      final entry = _map({'casting_time': '1 action'});
      expect(entry.reactionTrigger, isNull);
    });

    test('colonne explicitement nulle : null', () {
      final entry = _map({'reaction_trigger': null});
      expect(entry.reactionTrigger, isNull);
    });

    test(
      'castingTime et range restent inchangés : le déclencheur ne les '
      'remplace jamais',
      () {
        final entry = _map({
          'casting_time': '1 réaction',
          'range': 'Personnelle',
          'reaction_trigger': 'quand vous êtes la cible du sort Trait de '
              'feu',
        });
        expect(entry.castingTime, '1 réaction');
        expect(entry.range, 'Personnelle');
        expect(
          entry.reactionTrigger,
          'quand vous êtes la cible du sort Trait de feu',
        );
      },
    );

    test('les copies conservent le déclencheur', () {
      final entry = _map({'reaction_trigger': 'quand vous êtes touché'});
      for (final copy in [
        entry.copyWithPendingState(prepared: true),
        entry.copyWithInnateUsesSpent(1),
      ]) {
        expect(copy.reactionTrigger, 'quand vous êtes touché');
      }
    });
  });

  group('mapSharedCharacterJson — reaction_trigger', () {
    CharacterSpellEntry shared(Map<String, dynamic> extra) =>
        mapSharedCharacterJson({
          'character': {'id': 'c', 'name': 'T'},
          'spells': [
            {
              'spell_id': 1,
              'spell_name': 'Bouclier',
              'level': 1,
              'status': 'connu',
              ...extra,
            },
          ],
        }).spells.single;

    test('donnée présente : reportée telle quelle, visible en lecture seule', () {
      final entry = shared({'reaction_trigger': 'quand vous êtes touché'});
      expect(entry.reactionTrigger, 'quand vous êtes touché');
    });

    test(
      "build_character_sheet_json (RPC) n'expose pas encore cette colonne : "
      'repli null, pas de crash',
      () {
        final entry = shared({});
        expect(entry.reactionTrigger, isNull);
      },
    );
  });
}
