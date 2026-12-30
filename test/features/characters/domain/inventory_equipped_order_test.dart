// Ordre de la carte « ÉQUIPÉ » du Sac (V3Sac.dc.html:60-107, ticket #416).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/inventory_equipped_order.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';

CharacterInventoryItem _item(
  String name,
  String? category, {
  WeaponSlot? slot,
  String? customKind,
  String? armorSlot,
}) => CharacterInventoryItem(
  id: name,
  itemId: customKind == null ? 1 : null,
  name: name,
  category: category,
  quantity: 1,
  equipped: true,
  weaponSlot: slot,
  customKind: customKind,
  armorProperties: armorSlot == null
      ? null
      : CharacterInventoryArmorProperties(
          acBase: 2,
          acDexBonus: 'aucun',
          stealthDisadvantage: false,
          slot: armorSlot,
        ),
);

void main() {
  List<String> order(List<CharacterInventoryItem> items) => [
    for (final item in InventoryEquippedOrder.apply(items)) item.name,
  ];

  test('set principal, armure, bouclier, set 2, reste ; ordre d\'origine dans '
      'chaque groupe', () {
    expect(
      order([
        _item('Bottes', 'objet_magique'),
        _item('Arc', 'arme', slot: WeaponSlot.secondary),
        _item('Bouclier', 'bouclier'),
        _item('Épée', 'arme', slot: WeaponSlot.principal),
        _item('Anneau', 'objet_magique'),
        _item('Cuir', 'armure'),
        _item('Dague', 'arme', slot: WeaponSlot.principal),
        _item('Fronde', 'arme', slot: WeaponSlot.secondary),
      ]),
      [
        'Épée',
        'Dague',
        'Cuir',
        'Bouclier',
        'Arc',
        'Fronde',
        'Bottes',
        'Anneau',
      ],
    );
  });

  test(
    'arme sans set avec le set principal ; objets personnalisés rangés selon '
    'leur type',
    () {
      expect(
        order([
          _item('Cape maison', null, customKind: 'autre'),
          _item('Targe maison', null, customKind: 'bouclier'),
          _item('Cotte maison', null, customKind: 'armure'),
          _item('Lame maison', null, customKind: 'arme'),
        ]),
        ['Lame maison', 'Cotte maison', 'Targe maison', 'Cape maison'],
      );
    },
  );

  test('armure et bouclier magiques : selon l\'emplacement occupé', () {
    expect(
      order([
        _item('Anneau', 'objet_magique'),
        _item('Bouclier +1', 'objet_magique', armorSlot: 'bouclier'),
        _item('Cuir +1', 'objet_magique', armorSlot: 'armure'),
      ]),
      ['Cuir +1', 'Bouclier +1', 'Anneau'],
    );
  });

  test('liste vide', () => expect(order(const []), isEmpty));
}
