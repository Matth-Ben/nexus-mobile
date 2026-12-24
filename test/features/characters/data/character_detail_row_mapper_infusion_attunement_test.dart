// Ticket Nexus #379 : lecture de l'harmonisation des infusions
// (`class_options.requires_attunement`, `character_infused_items
// .replica_requires_attunement`) par `CharacterDetailRowMapper`.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/data/character_detail_row_mapper.dart';

void main() {
  const optionRows = [
    {
      'id': 'cco-1',
      'class_feature_id': 7,
      'class_option_id': 31,
      'chosen_value': 'Arme radieuse',
    },
    {
      'id': 'cco-2',
      'class_feature_id': 7,
      'class_option_id': 40,
      'chosen_value': "Réplique d'objet magique",
    },
    {
      'id': 'cco-3',
      'class_feature_id': 7,
      'class_option_id': null,
      'chosen_value': 'Arme améliorée',
    },
  ];

  test(
    'requires_attunement par class_option_id, réplique par ligne infusée',
    () {
      final infusions = CharacterDetailRowMapper.parseKnownInfusions(
        optionRows,
        const [
          {'character_class_option_id': 'cco-2', 'inventory_id': 'inv-2'},
        ],
        infusionFeatureId: 7,
        attunementClassOptionIds:
            CharacterDetailRowMapper.parseAttunementClassOptionIds(const [
              {'id': 31, 'requires_attunement': true},
              {'id': 40, 'requires_attunement': false},
            ]),
        replicaAttunementOptionIds:
            CharacterDetailRowMapper.parseReplicaAttunementOptionIds(const [
              {
                'character_class_option_id': 'cco-2',
                'replica_requires_attunement': true,
              },
            ]),
      );

      expect(infusions.map((i) => i.requiresAttunement), [true, false, false]);
      expect(infusions[1].replicaRequiresAttunement, isTrue);
      expect(infusions[1].effectiveRequiresAttunement, isTrue);
      expect(infusions[2].requiresAttunement, isFalse);
    },
  );

  test('colonnes absentes (lectures vides) : aucune harmonisation', () {
    final infusions = CharacterDetailRowMapper.parseKnownInfusions(
      optionRows,
      const [],
      infusionFeatureId: 7,
    );
    expect(
      infusions.map((i) => i.effectiveRequiresAttunement),
      everyElement(isFalse),
    );
  });
}
