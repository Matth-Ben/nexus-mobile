import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/data/spell_row_mapper.dart';

void main() {
  group('collectSpellIds', () {
    test('normalise les spell_id en int et déduplique', () {
      final rows = [
        {'spell_id': 1},
        {'spell_id': 2},
        {'spell_id': 1},
      ];
      expect(SpellRowMapper.collectSpellIds(rows), {1, 2});
    });

    test('ignore les spell_id absents ou non numériques', () {
      expect(SpellRowMapper.collectSpellIds([{}]), isEmpty);
    });
  });

  group('collectIds', () {
    test('normalise les ids int en String et déduplique', () {
      final rows = [
        {'id': 1},
        {'id': 2},
        {'id': 1},
      ];
      expect(SpellRowMapper.collectIds(rows), {'1', '2'});
    });

    test('ignore les ids nuls', () {
      expect(SpellRowMapper.collectIds([{}]), isEmpty);
    });
  });

  group('parseTranslatedValues', () {
    test('lit les colonnes réelles entity_id/value', () {
      final values = SpellRowMapper.parseTranslatedValues([
        {'entity_id': '1', 'value': 'Trait de feu'},
        {'entity_id': '2', 'value': 'Lumières dansantes'},
      ]);
      expect(values, {'1': 'Trait de feu', '2': 'Lumières dansantes'});
    });

    test('ignore une ligne sans entity_id ou sans value exploitable', () {
      final values = SpellRowMapper.parseTranslatedValues([
        {'entity_id': '1', 'value': null},
        {'entity_id': null, 'value': 'Orphelin'},
        {'entity_id': '3', 'value': 'Réparation'},
      ]);
      expect(values, {'3': 'Réparation'});
    });
  });

  group('toSpellOption', () {
    test("lit les détails affichés dans le panneau d'information (portée, "
        'composantes, durée, concentration, description)', () {
      final spell = SpellRowMapper.toSpellOption(
        {
          'id': 1,
          'level': 1,
          'school': 'Enchantement',
          'casting_time': '1 action',
          'range': '9 mètres',
          'components': {'verbal': true, 'somatic': true},
          'duration': '1 minute',
          'concentration': true,
        },
        names: {'1': 'Charme-personne'},
        descriptions: {'1': 'Tu tentes de charmer un humanoïde.'},
      );

      expect(spell.range, '9 mètres');
      expect(spell.components, {'verbal': true, 'somatic': true});
      expect(spell.duration, '1 minute');
      expect(spell.concentration, isTrue);
      expect(spell.description, 'Tu tentes de charmer un humanoïde.');
    });

    test('résout le nom via la map de traductions et lit les colonnes de '
        'méta', () {
      final spell = SpellRowMapper.toSpellOption(
        {
          'id': 1,
          'level': 0,
          'school': 'Évocation',
          'casting_time': '1 action',
        },
        names: {'1': 'Trait de feu'},
      );

      expect(spell.id, 1);
      expect(spell.name, 'Trait de feu');
      expect(spell.level, 0);
      expect(spell.school, 'Évocation');
      expect(spell.castingTime, '1 action');
      expect(spell.metaLine, 'Évocation · 1 action');
    });

    test(
      'id sans traduction résolue -> libellé générique plutôt que crash',
      () {
        final spell = SpellRowMapper.toSpellOption({
          'id': 99,
          'level': 1,
          'school': 'Divination',
          'casting_time': '1 action',
        }, names: const {});

        expect(spell.name, 'Sort #99');
      },
    );

    test('level/school/casting_time manquants retombent sur des valeurs '
        'neutres plutôt que de crasher', () {
      final spell = SpellRowMapper.toSpellOption(
        {'id': 5},
        names: const {'5': 'Réparation'},
      );

      expect(spell.level, 0);
      expect(spell.school, '');
      expect(spell.castingTime, '');
    });

    test(
      'is_incomplete absent de la ligne -> false (cache offline ancien)',
      () {
        final spell = SpellRowMapper.toSpellOption(
          {'id': 5},
          names: const {'5': 'Réparation'},
        );

        expect(spell.isIncomplete, isFalse);
      },
    );

    test('is_incomplete true -> reporté tel quel sur SpellOption', () {
      final spell = SpellRowMapper.toSpellOption(
        {'id': 5, 'is_incomplete': true},
        names: const {'5': 'Sort maison'},
      );

      expect(spell.isIncomplete, isTrue);
    });

    group('reaction_trigger', () {
      test('colonne présente et non vide : reportée telle quelle', () {
        final spell = SpellRowMapper.toSpellOption(
          {
            'id': 1,
            'level': 1,
            'school': 'Abjuration',
            'casting_time': '1 réaction',
            'reaction_trigger':
                'que vous prenez quand vous êtes touché par une attaque',
          },
          names: {'1': 'Bouclier'},
        );

        expect(
          spell.reactionTrigger,
          'que vous prenez quand vous êtes touché par une attaque',
        );
      });

      test(
        'colonne absente (select sans ce champ, ou cache offline ancien) -> '
        'null, pas de crash',
        () {
          final spell = SpellRowMapper.toSpellOption(
            {'id': 1, 'level': 1, 'school': 'Abjuration'},
            names: {'1': 'Bouclier'},
          );

          expect(spell.reactionTrigger, isNull);
        },
      );

      test('colonne explicitement nulle -> null', () {
        final spell = SpellRowMapper.toSpellOption(
          {'id': 1, 'reaction_trigger': null},
          names: {'1': 'Bouclier'},
        );

        expect(spell.reactionTrigger, isNull);
      });

      test(
        'ne modifie jamais castingTime/range, même sort sans déclencheur',
        () {
          final spell = SpellRowMapper.toSpellOption(
            {'id': 2, 'casting_time': '1 action', 'range': '9 mètres'},
            names: {'2': 'Trait de feu'},
          );

          expect(spell.castingTime, '1 action');
          expect(spell.range, '9 mètres');
          expect(spell.reactionTrigger, isNull);
        },
      );
    });
  });
}
