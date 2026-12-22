// Tests unitaires de `domain/character_class_feature.dart`.
//
// Verrouille `copyWithUsesRemaining` : point corrigé dans
// `character_detail_screen.dart` (ticket Project #7 #371) pour remplacer une
// reconstruction manuelle à 7 champs — qui aurait effacé silencieusement les
// 4 champs ajoutés après coup (`innateSpellName`/`activation`/
// `reactionTrigger`/`range`) — par un appel à cette méthode. Même rationale
// que `CharacterSpellEntry.copyWithInnateUsesSpent`
// (`test/features/characters/domain/innate_spell_usage_test.dart`).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';

void main() {
  test('copyWithUsesRemaining ne change que le compteur, tous les autres '
      'champs (y compris innateSpellName/activation/reactionTrigger/range) '
      'sont préservés à l\'identique', () {
    const original = CharacterClassFeature(
      id: 7,
      name: 'Mille formes',
      level: 5,
      usesMax: 2,
      usesRemaining: 2,
      restType: 'repos_long',
      description: 'Description de test.',
      innateSpellName: 'Déguisement du basilic',
      activation: 'action_bonus',
      reactionTrigger: 'Déclencheur de test',
      range: '9 m',
    );

    final copy = original.copyWithUsesRemaining(0);

    expect(copy.usesRemaining, 0);
    expect(copy.id, original.id);
    expect(copy.name, original.name);
    expect(copy.level, original.level);
    expect(copy.usesMax, original.usesMax);
    expect(copy.restType, original.restType);
    expect(copy.description, original.description);
    expect(copy.innateSpellName, original.innateSpellName);
    expect(copy.activation, original.activation);
    expect(copy.reactionTrigger, original.reactionTrigger);
    expect(copy.range, original.range);
  });

  test('copyWithUsesRemaining sur une aptitude passive (usesMax/restType '
      'nuls) : les null restent null, seul le compteur change', () {
    const original = CharacterClassFeature(
      id: 3,
      name: 'Aptitude passive',
      level: 1,
    );

    final copy = original.copyWithUsesRemaining(5);

    expect(copy.usesRemaining, 5);
    expect(copy.usesMax, isNull);
    expect(copy.restType, isNull);
    expect(copy.innateSpellName, isNull);
    expect(copy.activation, 'passive');
    expect(copy.reactionTrigger, isNull);
    expect(copy.range, isNull);
  });
}
