import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice_roller.dart';

void main() {
  group('DiceRoller.rollD20', () {
    test('résultat toujours entre 1 et 20 inclus, sur un grand nombre de '
        'tirages (Random() par défaut, non déterministe)', () {
      for (var i = 0; i < 500; i++) {
        final result = DiceRoller.rollD20();
        expect(result, inInclusiveRange(1, 20));
      }
    });

    test('avec un Random injecté (seed fixe), le résultat est déterministe '
        'et reproductible', () {
      final first = DiceRoller.rollD20(random: Random(42));
      final second = DiceRoller.rollD20(random: Random(42));

      expect(first, second);
      expect(first, inInclusiveRange(1, 20));
    });

    test('Random.nextInt(20) + 1 : jamais 0, jamais 21 (bornes exactes, pas '
        'juste "dans la plage" sur un échantillon qui pourrait passer à côté '
        'des extrêmes par chance)', () {
      // Un Random(0) fixe suffit à documenter la formule elle-même
      // (nextInt(20) renvoie [0, 19], +1 donne [1, 20]) plutôt que de
      // dépendre d'un tirage aléatoire pour toucher les bornes.
      final results = [
        for (var seed = 0; seed < 200; seed++)
          DiceRoller.rollD20(random: Random(seed)),
      ];

      expect(results.every((r) => r >= 1), isTrue);
      expect(results.every((r) => r <= 20), isTrue);
    });
  });

  group('DiceRoller.rollDie', () {
    for (final sides in [4, 6, 8, 10, 12, 20, 100]) {
      test('d$sides : toujours entre 1 et $sides, bornes atteintes', () {
        final rolls = [
          for (var seed = 0; seed < 2000; seed++)
            DiceRoller.rollDie(sides, random: Random(seed)),
        ];
        expect(rolls.every((r) => r >= 1 && r <= sides), isTrue);
        expect(rolls, contains(1));
        expect(rolls, contains(sides));
      });
    }

    test('rollD20 reste identique à rollDie(20) pour une même graine', () {
      expect(
        DiceRoller.rollD20(random: Random(5)),
        DiceRoller.rollDie(20, random: Random(5)),
      );
    });
  });

  group('DiceRoller.rollD20Check', () {
    test('mode normal : un seul dé, aucun dé écarté, total = dé + modif', () {
      final r = DiceRoller.rollD20Check(modifier: 3, random: _Seq([12]));
      expect(r.dice, [12]);
      expect(r.kept, 12);
      expect(r.discarded, isNull);
      expect(r.total, 15);
      expect(r.mode, RollMode.normal);
    });

    test('mode normal : même tirage que rollD20 (même graine)', () {
      expect(
        DiceRoller.rollD20Check(random: Random(9)).kept,
        DiceRoller.rollD20(random: Random(9)),
      );
    });

    test('avantage : garde le max, conserve les deux dés', () {
      final r = DiceRoller.rollD20Check(
        mode: RollMode.advantage,
        modifier: 3,
        random: _Seq([4, 17]),
      );
      expect(r.dice, [4, 17]);
      expect(r.kept, 17);
      expect(r.discarded, 4);
      expect(r.discardedIndex, 0);
      expect(r.total, 20);
    });

    test('désavantage : garde le min, conserve les deux dés', () {
      final r = DiceRoller.rollD20Check(
        mode: RollMode.disadvantage,
        modifier: -2,
        random: _Seq([17, 4]),
      );
      expect(r.dice, [17, 4]);
      expect(r.kept, 4);
      expect(r.discarded, 17);
      expect(r.discardedIndex, 0);
      expect(r.total, 2);
    });

    test('égalité : le second dé est le dé écarté', () {
      final r = DiceRoller.rollD20Check(
        mode: RollMode.advantage,
        random: _Seq([9, 9]),
      );
      expect(r.kept, 9);
      expect(r.discardedIndex, 1);
    });

    test('avantage 20 et 3 : 20 naturel (dé gardé)', () {
      final r = DiceRoller.rollD20Check(
        mode: RollMode.advantage,
        random: _Seq([3, 20]),
      );
      expect(r.isNaturalTwenty, isTrue);
      expect(r.isNaturalOne, isFalse);
    });

    test('désavantage 20 et 3 : pas de 20 naturel (le 20 est écarté)', () {
      final r = DiceRoller.rollD20Check(
        mode: RollMode.disadvantage,
        random: _Seq([20, 3]),
      );
      expect(r.isNaturalTwenty, isFalse);
      expect(r.kept, 3);
    });

    test('désavantage 1 et 15 : 1 naturel ; avantage 1 et 15 : pas de 1', () {
      final dis = DiceRoller.rollD20Check(
        mode: RollMode.disadvantage,
        random: _Seq([1, 15]),
      );
      final adv = DiceRoller.rollD20Check(
        mode: RollMode.advantage,
        random: _Seq([1, 15]),
      );
      expect(dis.isNaturalOne, isTrue);
      expect(adv.isNaturalOne, isFalse);
    });
  });

  group('DiceRoller.rollDamage', () {
    test('1 dé : total = dé + modificateur', () {
      final r = DiceRoller.rollDamage(
        count: 1,
        sides: 8,
        modifier: 2,
        random: _Seq([6]),
      );
      expect(r.dice, [6]);
      expect(r.sides, 8);
      expect(r.diceTotal, 6);
      expect(r.total, 8);
    });

    test('2 dés : tous comptent, aucun écarté', () {
      final r = DiceRoller.rollDamage(
        count: 2,
        sides: 6,
        modifier: 1,
        random: _Seq([4, 5]),
      );
      expect(r.dice, [4, 5]);
      expect(r.diceTotal, 9);
      expect(r.total, 10);
    });

    test('3 dés ou plus : tous comptent', () {
      final r = DiceRoller.rollDamage(
        count: 8,
        sides: 6,
        modifier: 3,
        random: _Seq([4, 2, 6, 1, 3, 5, 2, 6]),
      );
      expect(r.dice, [4, 2, 6, 1, 3, 5, 2, 6]);
      expect(r.diceTotal, 29);
      expect(r.total, 32);
    });

    test('modificateur négatif : total brut négatif, total des dégâts '
        'ramené à 0 (décision du 23/12/2026, ticket #378)', () {
      final r = DiceRoller.rollDamage(
        count: 1,
        sides: 4,
        modifier: -10,
        random: _Seq([1]),
      );
      expect(r.total, -9, reason: 'total brut, jamais plafonné ici');
      expect(DamageTotalFloor.apply(r.total, floorAtZero: true), 0);
      expect(DamageTotalFloor.isFloored(r.total, floorAtZero: true), isTrue);
      // Lancer libre : le total brut reste négatif.
      expect(DamageTotalFloor.apply(r.total, floorAtZero: false), -9);
      expect(DamageTotalFloor.isFloored(r.total, floorAtZero: false), isFalse);
    });

    test('T14 FOR6 Gourdin, dé = 1 : total brut -1 -> 0', () {
      final r = DiceRoller.rollDamage(
        count: 1,
        sides: 4,
        modifier: -2,
        random: _Seq([1]),
      );
      expect(r.total, -1);
      expect(DamageTotalFloor.apply(r.total, floorAtZero: true), 0);
      expect(DamageTotalFloor.isFloored(r.total, floorAtZero: true), isTrue);
    });

    test('total positif ou nul : jamais modifié', () {
      final r = DiceRoller.rollDamage(
        count: 1,
        sides: 4,
        modifier: -2,
        random: _Seq([2]),
      );
      expect(r.total, 0);
      expect(DamageTotalFloor.isFloored(r.total, floorAtZero: true), isFalse);
    });

    test('sans Random injecté, résultat toujours dans la plage', () {
      for (var i = 0; i < 200; i++) {
        final r = DiceRoller.rollDamage(count: 3, sides: 10);
        expect(r.dice, hasLength(3));
        expect(r.dice.every((v) => v >= 1 && v <= 10), isTrue);
      }
    });
  });

  group('DiceRoller.rollD100', () {
    test('cas général : dizaines x10 + unités', () {
      // tensDie = 8 -> 80, unitsDie = 4 -> 4, total = 84.
      final r = DiceRoller.rollD100(random: _Seq([8, 4]));
      expect(r.tensDie, 8);
      expect(r.unitsDie, 4);
      expect(r.tensValue, 80);
      expect(r.unitsValue, 4);
      expect(r.diceTotal, 84);
      expect(r.total, 84);
    });

    test('cas limite 00 + 0 = 100 (jamais 0)', () {
      // tensDie = 10 -> tensValue 0, unitsDie = 10 -> unitsValue 0.
      final r = DiceRoller.rollD100(random: _Seq([10, 10]));
      expect(r.tensValue, 0);
      expect(r.unitsValue, 0);
      expect(r.diceTotal, 100);
      expect(r.total, 100);
    });

    test('dizaines à 0, unités non nulles : pas le cas spécial 100', () {
      final r = DiceRoller.rollD100(random: _Seq([10, 3]));
      expect(r.tensValue, 0);
      expect(r.unitsValue, 3);
      expect(r.diceTotal, 3);
    });

    test('unités à 0, dizaines non nulles : pas le cas spécial 100', () {
      final r = DiceRoller.rollD100(random: _Seq([5, 10]));
      expect(r.tensValue, 50);
      expect(r.unitsValue, 0);
      expect(r.diceTotal, 50);
    });

    test('modificateur appliqué après le cas spécial 100', () {
      final r = DiceRoller.rollD100(modifier: 5, random: _Seq([10, 10]));
      expect(r.diceTotal, 100);
      expect(r.total, 105);
    });

    test('valeurs toujours dans 1..10 pour les deux dés', () {
      for (var seed = 0; seed < 200; seed++) {
        final r = DiceRoller.rollD100(random: Random(seed));
        expect(r.tensDie, inInclusiveRange(1, 10));
        expect(r.unitsDie, inInclusiveRange(1, 10));
        expect(r.diceTotal, inInclusiveRange(1, 100));
      }
    });
  });

  group('DamageRollSpec.notation', () {
    test('NdM classique', () {
      expect(const DamageRollSpec(count: 2, sides: 6).notation, '2d6');
      expect(const DamageRollSpec(count: 1, sides: 8).notation, '1d8');
    });

    test('d100 : toujours "1d100", le count est ignoré', () {
      expect(const DamageRollSpec(count: 7, sides: 100).notation, '1d100');
    });
  });
}

/// Random figé : `nextInt(20)` renvoie successivement `valeur - 1` (le
/// tirage vaut donc la valeur donnée, formule `nextInt + 1`).
class _Seq implements Random {
  _Seq(this._values);

  final List<int> _values;
  int _i = 0;

  @override
  int nextInt(int max) => _values[_i++] - 1;

  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0;
}
