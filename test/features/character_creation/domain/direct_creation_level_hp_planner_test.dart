import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_level_hp_planner.dart';

void main() {
  group('DirectCreationLevelHpPlanner.rows', () {
    test('mono-classe niveau 1 : une seule ligne, dé MAXIMUM', () {
      final rows = DirectCreationLevelHpPlanner.rows([
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 1,
          isPrimary: true,
        ),
      ]);

      expect(rows, hasLength(1));
      expect(rows.single.level, 1);
      expect(rows.single.hpRolled, 10);
    });

    test('mono-classe niveau 3 : niveau 1 au dé MAXIMUM, niveaux 2-3 à la '
        'valeur MOYENNE', () {
      final rows = DirectCreationLevelHpPlanner.rows([
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 3,
          isPrimary: true,
        ),
      ]);

      expect(rows, hasLength(3));
      expect(rows[0], (level: 1, hpRolled: 10));
      expect(rows[1], (level: 2, hpRolled: 6));
      expect(rows[2], (level: 3, hpRolled: 6));
    });

    test('multiclasse Guerrier 4 / Rôdeur 3 : classe de départ en premier '
        '(niveau 1 au dé MAXIMUM puis 3 niveaux à la moyenne), puis la classe '
        'additionnelle (tous ses niveaux à la moyenne) — niveaux de personnage '
        '1 à 7 sans trou', () {
      final rows = DirectCreationLevelHpPlanner.rows([
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 4,
          isPrimary: true,
        ),
        (
          className: 'Rôdeur',
          hitDie: 8,
          subclassName: null,
          level: 3,
          isPrimary: false,
        ),
      ]);

      expect(rows, hasLength(7));
      expect(rows.map((r) => r.level).toList(), [1, 2, 3, 4, 5, 6, 7]);
      // Guerrier : niveau 1 (dé max 10), niveaux 2-4 (moyenne d10 = 6).
      expect(rows[0].hpRolled, 10);
      expect(rows[1].hpRolled, 6);
      expect(rows[2].hpRolled, 6);
      expect(rows[3].hpRolled, 6);
      // Rôdeur (additionnelle) : ses 3 niveaux, tous à la moyenne (d8 = 5).
      expect(rows[4].hpRolled, 5);
      expect(rows[5].hpRolled, 5);
      expect(rows[6].hpRolled, 5);
    });

    test('classe de départ qui n\'est pas en première position de la liste '
        'd\'entrée : son niveau 1 reste malgré tout le premier écrit', () {
      final rows = DirectCreationLevelHpPlanner.rows([
        (
          className: 'Roublard',
          hitDie: 8,
          subclassName: null,
          level: 2,
          isPrimary: false,
        ),
        (
          className: 'Clerc',
          hitDie: 8,
          subclassName: null,
          level: 1,
          isPrimary: true,
        ),
      ]);

      expect(rows, hasLength(3));
      expect(rows[0], (level: 1, hpRolled: 8));
      // Clerc (classe de départ) n'a que son niveau 1 : aucun niveau "extra"
      // pour elle, donc les niveaux 2-3 appartiennent au Roublard.
      expect(rows[1].hpRolled, 5);
      expect(rows[2].hpRolled, 5);
    });
  });
}
