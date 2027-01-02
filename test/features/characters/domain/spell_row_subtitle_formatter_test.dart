import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/domain/spell_row_subtitle_formatter.dart';

CharacterSpellEntry _spell({
  String castingTime = '1 action',
  String range = '18 mètres',
  bool ritual = false,
  SpellGrantSource? grantSource,
}) => CharacterSpellEntry(
  id: 1,
  name: 'Test',
  level: 1,
  school: 'peu importe',
  status: SpellStatus.known,
  castingTime: castingTime,
  range: range,
  ritual: ritual,
  grantSource: grantSource,
);

String _format({
  String? school = 'Évocation',
  String castingTime = '1 action',
  String range = '18 mètres',
  bool ritual = false,
  SpellGrantSource? grantSource,
}) => SpellRowSubtitleFormatter.format(
  _spell(
    castingTime: castingTime,
    range: range,
    ritual: ritual,
    grantSource: grantSource,
  ),
  schoolLabel: school,
  ritualLabel: 'rituel',
);

void main() {
  group('formatReady (carte « Sorts prêts », V3Perso.dc.html:204)', () {
    for (final (castingTime, range, expected) in [
      ('1 action', '18 mètres', 'Action · 18 m'),
      ('1 action bonus', 'Contact', 'Action bonus · contact'),
      ('1 réaction', 'Personnelle', 'Réaction'),
      ('', '18 mètres', '18 m'),
      ('', 'Contact', 'Contact'),
      ('', '', ''),
    ]) {
      test('« $castingTime », « $range » : « $expected »', () {
        expect(
          SpellRowSubtitleFormatter.formatReady(
            _spell(castingTime: castingTime, range: range),
          ),
          expected,
        );
      });
    }

    test('ni école, ni rituel, ni origine ; séparateur au choix', () {
      expect(
        SpellRowSubtitleFormatter.formatReady(
          _spell(ritual: true, grantSource: SpellGrantSource.domain),
          separator: ', ',
        ),
        'Action, 18 m',
      );
    });
  });

  group('format', () {
    test('école, temps, portée', () {
      expect(_format(), 'Évocation · action · 18 m');
    });

    test('rituel : à la place de la portée', () {
      expect(_format(ritual: true), 'Évocation · action · rituel');
    });

    test('accordé par une sous-classe : origine à la place de la portée', () {
      expect(
        _format(grantSource: SpellGrantSource.domain),
        'Évocation · action · domaine',
      );
      expect(
        _format(grantSource: SpellGrantSource.subclass),
        'Évocation · action · sous-classe',
      );
    });

    test('rituel et accordé : rituel avant l’origine', () {
      expect(
        _format(ritual: true, grantSource: SpellGrantSource.oath),
        'Évocation · action · rituel · serment',
      );
    });

    test('parties inconnues omises, sans séparateur en trop', () {
      expect(_format(school: null), 'action · 18 m');
      expect(_format(castingTime: ''), 'Évocation · 18 m');
      expect(_format(range: ''), 'Évocation · action');
      expect(_format(range: 'Personnelle'), 'Évocation · action');
      expect(_format(school: null, castingTime: '', range: ''), '');
    });
  });

  group('castingTime', () {
    for (final (input, output) in [
      ('1 action', 'action'),
      ('1 Action', 'action'),
      (' 1 action bonus ', 'action bonus'),
      ('1 réaction', 'réaction'),
      ('1 minute', '1 minute'),
      ('10 minutes', '10 minutes'),
      ('1 heure', '1 heure'),
      // Inconnus : tels quels.
      ('1 action ou 8 heures', '1 action ou 8 heures'),
      ('2 actions', '2 actions'),
      (
        '1 réaction, que vous prenez quand…',
        '1 réaction, que vous prenez quand…',
      ),
      ('1 action (spéciale)', '1 action (spéciale)'),
      ('Un round', 'Un round'),
      ('', ''),
    ]) {
      test('« $input » donne « $output »', () {
        expect(SpellRowSubtitleFormatter.castingTime(input), output);
      });
    }
  });

  group('range', () {
    for (final (input, output) in [
      ('18 mètres', '18 m'),
      ('1 mètre', '1 m'),
      ('1,5 mètre', '1,5 m'),
      ('18 m', '18 m'),
      ('1,5 kilomètre', '1,5 km'),
      ('750 kilomètres', '750 km'),
      ('Contact', 'contact'),
      ('Personnelle', ''),
      ('Personnelle (rayon de 4,50 mètres)', ''),
      // Inconnus : tels quels, aucune conversion.
      ('Vue', 'Vue'),
      ('Illimitée', 'Illimitée'),
      ('60 feet', '60 feet'),
      ('Self', 'Self'),
      ('18 mètres (cube de 3 mètres)', '18 mètres (cube de 3 mètres)'),
      ('', ''),
    ]) {
      test('« $input » donne « $output »', () {
        expect(SpellRowSubtitleFormatter.range(input), output);
      });
    }
  });
}
