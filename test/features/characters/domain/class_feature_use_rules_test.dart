// Règles d'utilisation des aptitudes de classe (ticket Nexus #444). Les tables
// niveau par niveau sont vérifiées de bout en bout dans
// `../data/character_repository_feature_uses_test.dart`.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/class_feature_use_rules.dart';

CharacterClassFeature _tier(
  int id,
  String name,
  int level,
  int? max, {
  int? remaining,
  String activation = 'passive',
}) => CharacterClassFeature(
  id: id,
  name: name,
  level: level,
  usesMax: max,
  usesRemaining: remaining,
  restType: 'repos_court',
  description: 'Texte $id',
  activation: activation,
);

void main() {
  group('usesAt', () {
    ClassFeatureUses usesAt(String? className, String? name, {int? max = 2}) =>
        ClassFeatureUseRules.usesAt(
          className: className,
          name: name,
          level: 20,
          staticMax: max,
        );

    test('classe et nom exacts requis, sinon le nombre en base', () {
      const fromBase = (max: 2, unlimited: false);
      expect(usesAt('Barbare', 'Rage'), (max: null, unlimited: true));
      expect(usesAt('Guerrier', 'Rage'), fromBase);
      expect(usesAt('Barbare', 'Rage implacable'), fromBase);
      expect(usesAt(null, 'Rage'), fromBase);
      expect(usesAt('Barbare', null), fromBase);
    });

    test('une aptitude sans compteur le reste', () {
      expect(usesAt('Barbare', 'Rage', max: null), (
        max: null,
        unlimited: false,
      ));
    });
  });

  test('classNameFor : la classe du personnage visée par la règle', () {
    const classNames = ['Paladin', 'Clerc', 'Barbare'];
    String? of(String name) =>
        ClassFeatureUseRules.classNameFor(name, classNames);
    expect(of('Conduit divin (2/repos)'), 'Clerc');
    expect(of('Rage'), 'Barbare');
    expect(of('Forme sauvage'), isNull);
    expect(of('Sens divin'), isNull);
  });

  group('collapseTiers', () {
    test('garde la ligne du palier le plus haut, sous le nom du pouvoir, au '
        'niveau où il a été obtenu', () {
      // Ordre de la base non garanti.
      final power = ClassFeatureUseRules.collapseTiers([
        (
          className: 'Clerc',
          feature: _tier(3, 'Conduit divin (3/repos)', 18, 3),
        ),
        (className: 'Clerc', feature: _tier(1, 'Conduit divin', 2, 1)),
        (
          className: 'Clerc',
          feature: _tier(2, 'Conduit divin (2/repos)', 6, 2),
        ),
      ]).single;
      expect(
        (power.id, power.name, power.level, power.usesMax, power.description),
        (3, 'Conduit divin', 2, 3, 'Texte 3'),
      );
      expect(power.usesRemaining, isNull);
      expect([1, 2, 3, 4].map(power.covers), [true, true, true, false]);
    });

    test('activation du dernier palier où elle est renseignée', () {
      CharacterClassFeature surge(String high) =>
          ClassFeatureUseRules.collapseTiers([
            (
              className: 'Guerrier',
              feature: _tier(
                1,
                'Fougue guerrière',
                2,
                1,
                activation: 'action_bonus',
              ),
            ),
            (
              className: 'Guerrier',
              feature: _tier(2, 'Fougue (2)', 17, 2, activation: high),
            ),
          ]).single;
      expect(surge('passive').activation, 'action_bonus');
      expect(surge('action').activation, 'action');
    });

    test('jamais regroupés : sous-classe, autre classe, ligne sans compteur, '
        'Arcanum mystique', () {
      final rows = [
        (className: 'Clerc', feature: _tier(1, 'Conduit divin', 2, 1)),
        (className: null, feature: _tier(2, 'Conduit divin', 3, 1)),
        (className: 'Paladin', feature: _tier(3, 'Conduit divin', 3, 1)),
        (
          className: 'Clerc',
          feature: _tier(4, 'Conduit divin (2/repos)', 6, null),
        ),
        for (var level = 6; level <= 9; level++)
          (
            className: 'Occultiste',
            feature: _tier(level, 'Arcanum mystique (niveau $level)', 11, 1),
          ),
      ];
      expect(
        ClassFeatureUseRules.collapseTiers(rows).map((f) => f.id),
        unorderedEquals([1, 2, 3, 4, 6, 7, 8, 9]),
      );
    });

    for (final (low, high, expected) in [
      (null, null, null),
      (1, null, null),
      (0, null, 1),
      (0, 2, 1),
      // La dépense basse est déjà dans la ligne haute : pas d'addition.
      (0, 1, 1),
      (0, 0, 0),
      (1, 0, 0),
      (null, 1, 1),
    ]) {
      test('restant : palier bas ${low ?? '-'}/1, palier haut ${high ?? '-'}/2 '
          '-> ${expected ?? 'plein'}', () {
        final power = ClassFeatureUseRules.collapseTiers([
          (
            className: 'Clerc',
            feature: _tier(1, 'Conduit divin', 2, 1, remaining: low),
          ),
          (
            className: 'Clerc',
            feature: _tier(2, 'Conduit divin (2/repos)', 6, 2, remaining: high),
          ),
        ]).single;
        expect(power.usesRemaining, expected);
      });
    }

    test('réappliquer la même dépense d’un palier masqué ne coûte rien de '
        'plus', () {
      final power = ClassFeatureUseRules.collapseTiers([
        (
          className: 'Clerc',
          feature: _tier(1, 'Conduit divin', 2, 1, remaining: 0),
        ),
        (
          className: 'Clerc',
          feature: _tier(2, 'Conduit divin (2/repos)', 6, 2),
        ),
      ]).single;
      expect(power.copyWithTierUses(1, 0).usesRemaining, 1);
      expect(power.copyWithTierUses(2, 0).usesRemaining, 0);
      expect(power.copyWithTierUses(99, 0).usesRemaining, 1);
    });
  });
}
